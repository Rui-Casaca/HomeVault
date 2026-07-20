import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;

import '../../../app/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/pending_restore.dart';
import '../../../core/services/file_storage_service.dart';
import '../../../core/utils/id_generator.dart';
import 'backup_archive_service.dart';
import 'backup_encryption_service.dart';
import 'backup_manifest.dart';
import 'backup_service.dart';

/// How an imported backup is applied to the current database.
enum ImportMode { replace, merge }

/// What to do when an imported item already exists locally.
enum DuplicateStrategy { skip, replace, keepBoth, lastWriteWins }

/// Aggregated outcome of a merge import.
class ImportResultSummary {
  int homesImported = 0;
  int roomsImported = 0;
  int categoriesImported = 0;
  int subcategoriesImported = 0;
  int customFieldsImported = 0;
  int itemsImported = 0;
  int duplicatesSkipped = 0;
  int duplicatesReplaced = 0;
  int duplicatesKeptNew = 0;
  int photosRestored = 0;
  int attachmentsRestored = 0;
  final List<String> warnings = [];
}

/// Restores / imports HomeVault backups.
///
/// * Replace mode stages files and defers the swap to next app start
///   (see [PendingRestore]) so the live Drift connection is never corrupted.
/// * Merge mode opens the backup database as a separate read-only Drift
///   instance and imports records via the current database with deduplication.
class RestoreService {
  RestoreService({
    required AppDatabase db,
    required HomeVaultFileStorageService storage,
    required BackupEncryptionService encryption,
    required BackupArchiveService archive,
    required BackupService backupService,
  })  : _db = db,
        _storage = storage,
        _encryption = encryption,
        _archive = archive,
        _backupService = backupService;

  final AppDatabase _db;
  final HomeVaultFileStorageService _storage;
  final BackupEncryptionService _encryption;
  final BackupArchiveService _archive;
  final BackupService _backupService;

  /// Decrypts [file] into a fresh staging directory and returns it with the
  /// parsed manifest. Caller is responsible for deleting the directory.
  Future<_StagedBackup> _stage(File file, String password) async {
    final container = await file.readAsBytes();
    final zipBytes = await _encryption.decrypt(container, password);

    final manifestBytes = _archive.readEntry(zipBytes, 'manifest.json');
    if (manifestBytes == null) {
      throw const InvalidBackupFileException('Backup is missing its manifest.');
    }
    final manifest = BackupManifest.fromJson(
        jsonDecode(utf8.decode(manifestBytes)) as Map<String, dynamic>);

    if (manifest.databaseSchemaVersion > _db.schemaVersion) {
      throw const InvalidBackupFileException(
          'This backup was created by a newer app version and cannot be '
          'restored. Please update HomeVault first.');
    }

    final tempRoot = await _storage.backupsTempDir();
    final staging =
        Directory(p.join(tempRoot.path, 'restore_${generateId()}'));
    await staging.create(recursive: true);
    await _archive.unzipToDirectory(zipBytes, staging);

    final dbFile =
        File(p.join(staging.path, 'database', AppConstants.databaseFileName));
    if (!await dbFile.exists()) {
      await staging.delete(recursive: true);
      throw const InvalidBackupFileException(
          'Backup does not contain a database file.');
    }
    return _StagedBackup(directory: staging, manifest: manifest, dbFile: dbFile);
  }

  /// Replace mode: create a safety backup, stage the decrypted data, and mark
  /// it for application on next start. The safety backup reuses [password] so
  /// the user only ever has to remember one password for this operation.
  Future<void> prepareReplace({
    required File file,
    required String password,
  }) async {
    // 1. Safety backup of current data first (full), using the same password.
    await _backupService.createBackup(
      type: BackupType.full,
      scope: BackupScope.safety,
      password: password,
    );

    // 2. Stage the incoming backup.
    final staged = await _stage(file, password);
    try {
      // 3. Move staged content into the well-known pending-restore directory.
      final pendingDir = await PendingRestore.stagingDir();
      if (await pendingDir.exists()) {
        await pendingDir.delete(recursive: true);
      }
      await pendingDir.create(recursive: true);
      await _copyTree(staged.directory, pendingDir);

      await PendingRestore.writeMarker(
        replaceMedia: staged.manifest.backupType == BackupType.full,
      );
    } finally {
      if (await staged.directory.exists()) {
        await staged.directory.delete(recursive: true);
      }
    }
  }

  /// Merge mode: import records from the backup into the current database.
  Future<ImportResultSummary> merge({
    required File file,
    required String password,
    required DuplicateStrategy strategy,
  }) async {
    final staged = await _stage(file, password);
    final summary = ImportResultSummary();
    AppDatabase? source;
    try {
      source = AppDatabase(NativeDatabase(staged.dbFile));
      final runner = _MergeRunner(
        source: source,
        target: _db,
        storage: _storage,
        stagingDir: staged.directory,
        manifest: staged.manifest,
        strategy: strategy,
        summary: summary,
      );
      // Atomic: a failure mid-import rolls back all DB writes.
      await _db.transaction(runner.run);
    } finally {
      await source?.close();
      if (await staged.directory.exists()) {
        await staged.directory.delete(recursive: true);
      }
    }
    return summary;
  }

  Future<void> _copyTree(Directory source, Directory target) async {
    await for (final entity
        in source.list(recursive: true, followLinks: false)) {
      if (entity is! File) continue;
      final rel = p.relative(entity.path, from: source.path);
      final out = File(p.join(target.path, rel));
      await out.parent.create(recursive: true);
      await entity.copy(out.path);
    }
  }
}

class _StagedBackup {
  const _StagedBackup({
    required this.directory,
    required this.manifest,
    required this.dbFile,
  });

  final Directory directory;
  final BackupManifest manifest;
  final File dbFile;
}

/// Performs the actual record-by-record merge.
class _MergeRunner {
  _MergeRunner({
    required this.source,
    required this.target,
    required this.storage,
    required this.stagingDir,
    required this.manifest,
    required this.strategy,
    required this.summary,
  });

  final AppDatabase source;
  final AppDatabase target;
  final HomeVaultFileStorageService storage;
  final Directory stagingDir;
  final BackupManifest manifest;
  final DuplicateStrategy strategy;
  final ImportResultSummary summary;

  /// Maps a staged item id to the resulting target item id (same/new), and
  /// records how the item was handled so children can follow.
  final Map<String, String> _itemIdMap = {};
  final Set<String> _itemsSkipped = {};
  final Set<String> _itemsReplaced = {};

  Future<void> run() async {
    await _mergeCategories();
    await _mergeSubcategories();
    await _mergeHomes();
    await _mergeRooms();
    await _mergeCustomFields();
    await _mergeItems();
    await _mergeCustomFieldValues();
    if (manifest.includesPhotos) await _mergePhotos();
    if (manifest.includesAttachments) await _mergeAttachments();
  }

  // --- Structural entities: merge by UUID (insert if missing). ---

  Future<void> _mergeCategories() async {
    final rows = await source.select(source.categories).get();
    for (final row in rows) {
      final existing = await (target.select(target.categories)
            ..where((c) => c.id.equals(row.id)))
          .getSingleOrNull();
      if (existing != null) continue;
      await target.into(target.categories).insert(row.toCompanion(false));
      summary.categoriesImported++;
    }
  }

  Future<void> _mergeSubcategories() async {
    final rows = await source.select(source.subcategories).get();
    for (final row in rows) {
      final existing = await (target.select(target.subcategories)
            ..where((c) => c.id.equals(row.id)))
          .getSingleOrNull();
      if (existing != null) continue;
      final parent = await (target.select(target.categories)
            ..where((c) => c.id.equals(row.categoryId)))
          .getSingleOrNull();
      if (parent == null) {
        summary.warnings.add('Skipped subcategory "${row.name}" (missing '
            'category).');
        continue;
      }
      await target.into(target.subcategories).insert(row.toCompanion(false));
      summary.subcategoriesImported++;
    }
  }

  Future<void> _mergeHomes() async {
    final rows = await source.select(source.homes).get();
    for (final row in rows) {
      final existing = await (target.select(target.homes)
            ..where((h) => h.id.equals(row.id)))
          .getSingleOrNull();
      if (existing != null) continue;
      // Null user attribution to stay foreign-key safe across devices.
      await target
          .into(target.homes)
          .insert(row.toCompanion(false).copyWith(createdBy: const Value(null)));
      summary.homesImported++;
    }
  }

  Future<void> _mergeRooms() async {
    final rows = await source.select(source.rooms).get();
    for (final row in rows) {
      final existing = await (target.select(target.rooms)
            ..where((r) => r.id.equals(row.id)))
          .getSingleOrNull();
      if (existing != null) continue;
      final home = await (target.select(target.homes)
            ..where((h) => h.id.equals(row.homeId)))
          .getSingleOrNull();
      if (home == null) {
        summary.warnings.add('Skipped room "${row.name}" (missing home).');
        continue;
      }
      await target.into(target.rooms).insert(row.toCompanion(false));
      summary.roomsImported++;
    }
  }

  Future<void> _mergeCustomFields() async {
    final rows = await source.select(source.customFields).get();
    for (final row in rows) {
      final existing = await (target.select(target.customFields)
            ..where((c) => c.id.equals(row.id)))
          .getSingleOrNull();
      if (existing != null) continue;
      await target.into(target.customFields).insert(row.toCompanion(false));
      summary.customFieldsImported++;
    }
  }

  // --- Items: full duplicate-priority detection + chosen strategy. ---

  Future<void> _mergeItems() async {
    final stagedItems = await source.select(source.items).get();
    final targetItems = await target.select(target.items).get();

    final homeNames = await _homeNameMap(target);
    final roomNames = await _roomNameMap(target);
    final sourceHomeNames = await _homeNameMap(source);
    final sourceRoomNames = await _roomNameMap(source);

    for (final staged in stagedItems) {
      final match = _findDuplicate(
        staged: staged,
        targetItems: targetItems,
        targetHomeNames: homeNames,
        targetRoomNames: roomNames,
        sourceHomeNames: sourceHomeNames,
        sourceRoomNames: sourceRoomNames,
      );

      if (match == null) {
        final newId = await _insertItem(staged, staged.id);
        if (newId != null) {
          _itemIdMap[staged.id] = newId;
          summary.itemsImported++;
        }
        continue;
      }

      switch (strategy) {
        case DuplicateStrategy.skip:
          _itemIdMap[staged.id] = match.id;
          _itemsSkipped.add(staged.id);
          summary.duplicatesSkipped++;
          break;
        case DuplicateStrategy.lastWriteWins:
          if (staged.updatedAt.isAfter(match.updatedAt)) {
            await _updateItem(staged, match);
            _itemIdMap[staged.id] = match.id;
            _itemsReplaced.add(staged.id);
            summary.duplicatesReplaced++;
          } else {
            _itemIdMap[staged.id] = match.id;
            _itemsSkipped.add(staged.id);
            summary.duplicatesSkipped++;
          }
          break;
        case DuplicateStrategy.replace:
          await _updateItem(staged, match);
          _itemIdMap[staged.id] = match.id;
          _itemsReplaced.add(staged.id);
          summary.duplicatesReplaced++;
          break;
        case DuplicateStrategy.keepBoth:
          final newId = await _insertItem(staged, generateId());
          if (newId != null) {
            _itemIdMap[staged.id] = newId;
            summary.duplicatesKeptNew++;
          }
          break;
      }
    }
  }

  /// Inserts a staged item under [targetId], validating/repairing references.
  /// Returns the inserted id, or null if it had to be skipped.
  Future<String?> _insertItem(Item staged, String targetId) async {
    final home = await (target.select(target.homes)
          ..where((h) => h.id.equals(staged.homeId)))
        .getSingleOrNull();
    final room = await (target.select(target.rooms)
          ..where((r) => r.id.equals(staged.roomId)))
        .getSingleOrNull();
    if (home == null || room == null) {
      summary.warnings
          .add('Skipped item "${staged.name}" (missing home/room).');
      return null;
    }
    final categoryId = await _existingCategoryId(staged.categoryId);
    final subcategoryId = await _existingSubcategoryId(staged.subcategoryId);

    await target.into(target.items).insert(ItemsCompanion(
          id: Value(targetId),
          homeId: Value(staged.homeId),
          roomId: Value(staged.roomId),
          categoryId: Value(categoryId),
          subcategoryId: Value(subcategoryId),
          name: Value(staged.name),
          description: Value(staged.description),
          brand: Value(staged.brand),
          model: Value(staged.model),
          serialNumber: Value(staged.serialNumber),
          barcode: Value(staged.barcode),
          quantity: Value(staged.quantity),
          condition: Value(staged.condition),
          purchaseDate: Value(staged.purchaseDate),
          purchasePrice: Value(staged.purchasePrice),
          estimatedValue: Value(staged.estimatedValue),
          warrantyUntil: Value(staged.warrantyUntil),
          notes: Value(staged.notes),
          qrCodeValue: Value(AppConstants.itemQrValue(targetId)),
          createdAt: Value(staged.createdAt),
          updatedAt: Value(staged.updatedAt),
          deletedAt: Value(staged.deletedAt),
        ));
    return targetId;
  }

  Future<void> _updateItem(Item staged, Item existing) async {
    final categoryId = await _existingCategoryId(staged.categoryId);
    final subcategoryId = await _existingSubcategoryId(staged.subcategoryId);
    await (target.update(target.items)..where((i) => i.id.equals(existing.id)))
        .write(ItemsCompanion(
      name: Value(staged.name),
      description: Value(staged.description),
      brand: Value(staged.brand),
      model: Value(staged.model),
      serialNumber: Value(staged.serialNumber),
      barcode: Value(staged.barcode),
      quantity: Value(staged.quantity),
      condition: Value(staged.condition),
      categoryId: Value(categoryId),
      subcategoryId: Value(subcategoryId),
      purchaseDate: Value(staged.purchaseDate),
      purchasePrice: Value(staged.purchasePrice),
      estimatedValue: Value(staged.estimatedValue),
      warrantyUntil: Value(staged.warrantyUntil),
      notes: Value(staged.notes),
      updatedAt: Value(DateTime.now()),
      deletedAt: Value(staged.deletedAt),
    ));
  }

  Item? _findDuplicate({
    required Item staged,
    required List<Item> targetItems,
    required Map<String, String> targetHomeNames,
    required Map<String, String> targetRoomNames,
    required Map<String, String> sourceHomeNames,
    required Map<String, String> sourceRoomNames,
  }) {
    // 1. Same UUID.
    for (final t in targetItems) {
      if (t.id == staged.id) return t;
    }
    // 2. Same barcode.
    final barcode = staged.barcode?.trim();
    if (barcode != null && barcode.isNotEmpty) {
      for (final t in targetItems) {
        if ((t.barcode?.trim() ?? '') == barcode) return t;
      }
    }
    // 3. Same serial number.
    final serial = staged.serialNumber?.trim();
    if (serial != null && serial.isNotEmpty) {
      for (final t in targetItems) {
        if ((t.serialNumber?.trim() ?? '') == serial) return t;
      }
    }
    // 4. Same normalized item + room + home names.
    final stagedKey = '${_normalize(staged.name)}|'
        '${_normalize(sourceRoomNames[staged.roomId] ?? '')}|'
        '${_normalize(sourceHomeNames[staged.homeId] ?? '')}';
    for (final t in targetItems) {
      final key = '${_normalize(t.name)}|'
          '${_normalize(targetRoomNames[t.roomId] ?? '')}|'
          '${_normalize(targetHomeNames[t.homeId] ?? '')}';
      if (key == stagedKey) return t;
    }
    return null;
  }

  Future<void> _mergeCustomFieldValues() async {
    final rows = await source.select(source.customFieldValues).get();
    for (final row in rows) {
      final targetItemId = _itemIdMap[row.itemId];
      if (targetItemId == null) continue; // parent item not imported
      if (_itemsSkipped.contains(row.itemId)) continue;
      final field = await (target.select(target.customFields)
            ..where((c) => c.id.equals(row.customFieldId)))
          .getSingleOrNull();
      if (field == null) continue;
      // Unique (itemId, customFieldId): upsert by replacing any existing value.
      await (target.delete(target.customFieldValues)
            ..where((v) =>
                v.itemId.equals(targetItemId) &
                v.customFieldId.equals(row.customFieldId)))
          .go();
      await target.into(target.customFieldValues).insert(CustomFieldValuesCompanion(
            id: Value(generateId()),
            itemId: Value(targetItemId),
            customFieldId: Value(row.customFieldId),
            valueText: Value(row.valueText),
            valueNumber: Value(row.valueNumber),
            valueDate: Value(row.valueDate),
            valueJson: Value(row.valueJson),
            createdAt: Value(row.createdAt),
            updatedAt: Value(row.updatedAt),
            deletedAt: Value(row.deletedAt),
          ));
    }
  }

  Future<void> _mergePhotos() async {
    // For replaced items, clear existing active photos once before importing.
    for (final stagedId in _itemsReplaced) {
      final targetItemId = _itemIdMap[stagedId];
      if (targetItemId == null) continue;
      await (target.update(target.itemPhotos)
            ..where((ph) =>
                ph.itemId.equals(targetItemId) & ph.deletedAt.isNull()))
          .write(ItemPhotosCompanion(
        deletedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ));
    }

    final rows = await source.select(source.itemPhotos).get();
    for (final row in rows) {
      final targetItemId = _itemIdMap[row.itemId];
      if (targetItemId == null) continue;
      if (_itemsSkipped.contains(row.itemId)) continue;

      final bytes = await _readStagedFile(row.filePath);
      if (bytes == null) continue; // light backup or missing file

      final newId = generateId();
      final relative = await storage.writeImportedMedia(
        subDir: AppConstants.photosDir,
        itemId: targetItemId,
        fileName: '$newId.jpg',
        bytes: bytes,
      );
      await target.into(target.itemPhotos).insert(ItemPhotosCompanion(
            id: Value(newId),
            itemId: Value(targetItemId),
            filePath: Value(relative),
            fileName: Value('$newId.jpg'),
            mimeType: Value(row.mimeType),
            fileSize: Value(bytes.length),
            width: Value(row.width),
            height: Value(row.height),
            sortOrder: Value(row.sortOrder),
            createdAt: Value(row.createdAt),
            updatedAt: Value(row.updatedAt),
            deletedAt: Value(row.deletedAt),
          ));
      summary.photosRestored++;
    }
  }

  Future<void> _mergeAttachments() async {
    final rows = await source.select(source.itemAttachments).get();
    for (final row in rows) {
      final targetItemId = _itemIdMap[row.itemId];
      if (targetItemId == null) continue;
      if (_itemsSkipped.contains(row.itemId)) continue;

      final bytes = await _readStagedFile(row.filePath);
      if (bytes == null) continue;

      final newId = generateId();
      final storedName = '${newId}_${row.originalFileName}';
      final relative = await storage.writeImportedMedia(
        subDir: AppConstants.attachmentsDir,
        itemId: targetItemId,
        fileName: storedName,
        bytes: bytes,
      );
      // One active attachment per item: soft-delete any existing before insert.
      await (target.update(target.itemAttachments)
            ..where((a) =>
                a.itemId.equals(targetItemId) & a.deletedAt.isNull()))
          .write(ItemAttachmentsCompanion(
        deletedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ));
      await target.into(target.itemAttachments).insert(ItemAttachmentsCompanion(
            id: Value(newId),
            itemId: Value(targetItemId),
            filePath: Value(relative),
            originalFileName: Value(row.originalFileName),
            storedFileName: Value(storedName),
            mimeType: Value(row.mimeType),
            fileSize: Value(bytes.length),
            attachmentType: Value(row.attachmentType),
            createdAt: Value(row.createdAt),
            updatedAt: Value(row.updatedAt),
            deletedAt: Value(row.deletedAt),
          ));
      summary.attachmentsRestored++;
    }
  }

  Future<Uint8List?> _readStagedFile(String relativePath) async {
    try {
      final file = File(p.join(stagingDir.path, relativePath));
      if (!await file.exists()) return null;
      return await file.readAsBytes();
    } catch (_) {
      return null;
    }
  }

  Future<String?> _existingCategoryId(String? id) async {
    if (id == null) return null;
    final row = await (target.select(target.categories)
          ..where((c) => c.id.equals(id)))
        .getSingleOrNull();
    return row?.id;
  }

  Future<String?> _existingSubcategoryId(String? id) async {
    if (id == null) return null;
    final row = await (target.select(target.subcategories)
          ..where((c) => c.id.equals(id)))
        .getSingleOrNull();
    return row?.id;
  }

  Future<Map<String, String>> _homeNameMap(AppDatabase db) async {
    final rows = await db.select(db.homes).get();
    return {for (final h in rows) h.id: h.name};
  }

  Future<Map<String, String>> _roomNameMap(AppDatabase db) async {
    final rows = await db.select(db.rooms).get();
    return {for (final r in rows) r.id: r.name};
  }

  String _normalize(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}
