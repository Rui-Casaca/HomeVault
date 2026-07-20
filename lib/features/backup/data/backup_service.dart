import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../../app/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/daos/backup_records_dao.dart';
import '../../../core/database/daos/sync_dao.dart';
import '../../../core/services/file_storage_service.dart';
import '../../../core/utils/id_generator.dart';
import 'backup_archive_service.dart';
import 'backup_encryption_service.dart';
import 'backup_manifest.dart';

/// Result of a successful backup creation.
class BackupResult {
  const BackupResult({
    required this.file,
    required this.manifest,
    required this.recordId,
  });

  final File file;
  final BackupManifest manifest;
  final String recordId;
}

/// Result of inspecting (decrypting + reading manifest of) a backup file.
class BackupInspection {
  const BackupInspection({required this.manifest});
  final BackupManifest manifest;
}

/// Thrown when a backup operation is already running.
class BackupInProgressException implements Exception {
  const BackupInProgressException();
  @override
  String toString() => 'A backup operation is already in progress.';
}

/// Orchestrates creation and inspection of encrypted HomeVault backups.
///
/// Kept deliberately separate from the Excel export service. Sync may reuse the
/// artifacts this produces, but does not live here.
class BackupService {
  BackupService({
    required AppDatabase db,
    required HomeVaultFileStorageService storage,
    required BackupEncryptionService encryption,
    required BackupArchiveService archive,
    required BackupRecordsDao recordsDao,
    required SyncDao syncDao,
  })  : _db = db,
        _storage = storage,
        _encryption = encryption,
        _archive = archive,
        _recordsDao = recordsDao,
        _syncDao = syncDao;

  final AppDatabase _db;
  final HomeVaultFileStorageService _storage;
  final BackupEncryptionService _encryption;
  final BackupArchiveService _archive;
  final BackupRecordsDao _recordsDao;
  final SyncDao _syncDao;

  bool _running = false;

  /// True while a backup is being created (used to prevent concurrent runs).
  bool get isRunning => _running;

  /// Creates an encrypted `.hvbackup` file and records it.
  ///
  /// Provide exactly one of [password] (the user types it) or [keyBytes]+[keySalt]
  /// (a pre-derived key from the secure key store, used by automatic/background
  /// jobs). The keyed path embeds [keySalt] in the container so the result stays
  /// decryptable with the ORIGINAL backup password.
  Future<BackupResult> createBackup({
    required BackupType type,
    required BackupScope scope,
    String? password,
    List<int>? keyBytes,
    List<int>? keySalt,
    String? createdByUserName,
    String? deviceId,
  }) async {
    final usingKey = keyBytes != null && keySalt != null;
    if (usingKey == (password != null)) {
      throw ArgumentError(
          'Provide either a password or a stored key, but not both.');
    }
    if (_running) throw const BackupInProgressException();
    // Cross-PROCESS guard: the foreground app and the headless WorkManager
    // isolate each have their own BackupService instance, so the in-memory
    // `_running` flag is not enough. A lock file in the temp dir serializes
    // backups across isolates and is treated as a transient condition (the
    // caller may retry). Acquired BEFORE marking `_running` / writing any record
    // so pure contention never produces a spurious failed-backup row.
    final lockFile = await _acquireProcessLock();
    _running = true;
    final recordId = generateId();
    final now = DateTime.now();
    File? snapshotDbFile;
    try {
      final targetDir = await _dirForScope(scope);
      final fileName = _fileName(type, scope, now, recordId);
      final finalFile = File(p.join(targetDir.path, fileName));

      // 1. Consistent DB snapshot via VACUUM INTO (WAL-safe).
      final tempDir = await _storage.backupsTempDir();
      snapshotDbFile = File(p.join(tempDir.path, '${generateId()}.sqlite'));
      if (await snapshotDbFile.exists()) await snapshotDbFile.delete();
      await _db.vacuumInto(snapshotDbFile.path);
      final dbBytes = await snapshotDbFile.readAsBytes();

      // 2. Gather metrics for the manifest.
      final metrics = await _gatherMetrics();
      final includeMedia = type == BackupType.full;

      // 3. Assemble the ZIP payload (relative path -> bytes).
      final files = <String, List<int>>{};
      final inventory = <FileInventoryEntry>[];

      files['database/${AppConstants.databaseFileName}'] = dbBytes;
      inventory.add(FileInventoryEntry(
        relativePath: 'database/${AppConstants.databaseFileName}',
        fileSize: dbBytes.length,
        type: 'database',
        checksum: sha256.convert(dbBytes).toString(),
      ));

      var photoFileCount = 0;
      var attachmentFileCount = 0;
      if (includeMedia) {
        photoFileCount = await _collectDir(
          await _storage.photosRoot(),
          AppConstants.photosDir,
          'photo',
          files,
          inventory,
        );
        attachmentFileCount = await _collectDir(
          await _storage.attachmentsRoot(),
          AppConstants.attachmentsDir,
          'attachment',
          files,
          inventory,
        );
      }

      final manifest = BackupManifest(
        backupId: recordId,
        backupType: type,
        createdAt: now,
        createdByUserName: createdByUserName,
        deviceId: deviceId,
        databaseSchemaVersion: _db.schemaVersion,
        includesPhotos: includeMedia,
        includesAttachments: includeMedia,
        photoCount: metrics.photoCount,
        attachmentCount: metrics.attachmentCount,
        homesCount: metrics.homesCount,
        roomsCount: metrics.roomsCount,
        itemsCount: metrics.itemsCount,
        estimatedTotalValue: metrics.estimatedTotalValue,
        databaseChecksum: sha256.convert(dbBytes).toString(),
      );

      const encoder = JsonEncoder.withIndent('  ');
      files['manifest.json'] = utf8.encode(encoder.convert(manifest.toJson()));
      files['metadata/app_info.json'] = utf8.encode(encoder.convert({
        'app_name': AppConstants.appName,
        'backup_format_version': AppConstants.backupFormatVersion,
        'database_schema_version': _db.schemaVersion,
      }));
      files['metadata/export_info.json'] = utf8.encode(encoder.convert({
        'created_at': now.toIso8601String(),
        'created_by_user_name': createdByUserName ?? 'Local user',
        'backup_type': type.value,
        'backup_scope': scope.value,
        'photo_files': photoFileCount,
        'attachment_files': attachmentFileCount,
      }));
      files['metadata/file_inventory.json'] = utf8.encode(encoder
          .convert({'files': inventory.map((e) => e.toJson()).toList()}));

      // 4. Zip + encrypt, writing to a temp file then atomically renaming.
      final zipBytes = _archive.zip(files);
      final encrypted = usingKey
          ? await _encryption.encryptWithKey(zipBytes, keyBytes, keySalt)
          : await _encryption.encrypt(zipBytes, password!);
      final tempOut = File('${finalFile.path}.tmp');
      if (await tempOut.exists()) await tempOut.delete();
      await tempOut.writeAsBytes(encrypted, flush: true);
      if (await finalFile.exists()) await finalFile.delete();
      await tempOut.rename(finalFile.path);

      final size = await finalFile.length();
      await _recordsDao.upsert(BackupRecordsCompanion(
        id: Value(recordId),
        backupType: Value(type.value),
        backupScope: Value(scope.value),
        filePath: Value(finalFile.path),
        fileName: Value(fileName),
        fileSize: Value(size),
        createdAt: Value(now),
        completedAt: Value(DateTime.now()),
        status: const Value('completed'),
        isSnapshot: Value(scope == BackupScope.snapshot),
        manifestJson: Value(jsonEncode(manifest.toJson())),
      ));

      await _markBackupCreated(now, scope);

      return BackupResult(
          file: finalFile, manifest: manifest, recordId: recordId);
    } catch (e) {
      await _recordsDao.upsert(BackupRecordsCompanion(
        id: Value(recordId),
        backupType: Value(type.value),
        backupScope: Value(scope.value),
        filePath: const Value(''),
        fileName: const Value(''),
        createdAt: Value(now),
        status: const Value('failed'),
        errorMessage: Value(e.toString()),
        isSnapshot: Value(scope == BackupScope.snapshot),
      ));
      rethrow;
    } finally {
      if (snapshotDbFile != null && await snapshotDbFile.exists()) {
        try {
          await snapshotDbFile.delete();
        } catch (_) {/* best effort */}
      }
      await _releaseProcessLock(lockFile);
      _running = false;
    }
  }

  /// Decrypts [file] with [password] and returns its manifest. Does not restore.
  Future<BackupInspection> inspectBackup(File file, String password) async {
    final container = await file.readAsBytes();
    final zipBytes = await _encryption.decrypt(container, password);
    final manifestBytes = _archive.readEntry(zipBytes, 'manifest.json');
    if (manifestBytes == null) {
      throw const InvalidBackupFileException(
          'Backup is missing its manifest.');
    }
    final json = jsonDecode(utf8.decode(manifestBytes)) as Map<String, dynamic>;
    return BackupInspection(manifest: BackupManifest.fromJson(json));
  }

  /// Deletes a backup record and its underlying file (safe-delete). A missing
  /// file is ignored so bookkeeping stays consistent.
  Future<void> deleteRecord(String recordId) async {
    final record = await _recordsDao.findById(recordId);
    if (record != null) {
      try {
        final file = File(record.filePath);
        if (await file.exists()) await file.delete();
      } catch (_) {
        // Ignore filesystem errors; still drop the record below.
      }
    }
    await _recordsDao.deleteById(recordId);
  }

  Future<Directory> _dirForScope(BackupScope scope) {
    switch (scope) {
      case BackupScope.manual:
        return _storage.backupsLocalDir();
      case BackupScope.snapshot:
        return _storage.backupsSnapshotsDir();
      case BackupScope.safety:
        return _storage.backupsSafetyDir();
    }
  }

  String _fileName(BackupType type, BackupScope scope, DateTime now,
      String recordId) {
    // Second precision + a short recordId suffix guarantees uniqueness even when
    // two backups (e.g. foreground snapshot + background job) land in the same
    // minute, preventing final-path collisions and retention deleting the wrong
    // file.
    final ts = DateFormat('yyyyMMdd_HHmmss').format(now);
    final suffix =
        recordId.length >= 8 ? recordId.substring(0, 8) : recordId;
    final ext = AppConstants.backupFileExtension;
    switch (scope) {
      case BackupScope.snapshot:
        return 'HomeVault_Snapshot_${ts}_$suffix.$ext';
      case BackupScope.safety:
        return 'HomeVault_Safety_${ts}_$suffix.$ext';
      case BackupScope.manual:
        return 'HomeVault_Backup_${type.value}_${ts}_$suffix.$ext';
    }
  }

  static const String _lockFileName = 'homevault_backup.lock';
  static const Duration _lockStaleAfter = Duration(minutes: 30);

  /// Acquires the cross-process backup lock. Throws [BackupInProgressException]
  /// if another isolate/process currently holds it. A lock older than
  /// [_lockStaleAfter] is considered orphaned (previous run crashed or was
  /// killed mid-operation) and is reclaimed.
  Future<File> _acquireProcessLock() async {
    final tempDir = await _storage.backupsTempDir();
    final lockFile = File(p.join(tempDir.path, _lockFileName));
    try {
      await lockFile.create(exclusive: true);
    } on FileSystemException {
      try {
        final stat = await lockFile.stat();
        final age = DateTime.now().difference(stat.modified);
        if (age > _lockStaleAfter) {
          await lockFile.writeAsString(
              DateTime.now().toIso8601String(), flush: true);
          return lockFile;
        }
      } catch (_) {/* fall through to contention */}
      throw const BackupInProgressException();
    }
    await lockFile.writeAsString(
        DateTime.now().toIso8601String(), flush: true);
    return lockFile;
  }

  Future<void> _releaseProcessLock(File? lockFile) async {
    if (lockFile == null) return;
    try {
      if (await lockFile.exists()) await lockFile.delete();
    } catch (_) {/* best effort */}
  }

  /// Adds every file under [dir] to [files] using paths relative to the
  /// storage root prefixed by [logicalPrefix]. Returns the file count.
  Future<int> _collectDir(
    Directory dir,
    String logicalPrefix,
    String inventoryType,
    Map<String, List<int>> files,
    List<FileInventoryEntry> inventory,
  ) async {
    if (!await dir.exists()) return 0;
    var count = 0;
    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is! File) continue;
      final rel = p.posix.joinAll(
          p.split(p.relative(entity.path, from: dir.path)));
      final logical = '$logicalPrefix/$rel';
      final bytes = await entity.readAsBytes();
      files[logical] = bytes;
      inventory.add(FileInventoryEntry(
        relativePath: logical,
        fileSize: bytes.length,
        type: inventoryType,
        checksum: sha256.convert(bytes).toString(),
      ));
      count++;
    }
    return count;
  }

  Future<_BackupMetrics> _gatherMetrics() async {
    final homes =
        await (_db.select(_db.homes)..where((h) => h.deletedAt.isNull())).get();
    final rooms =
        await (_db.select(_db.rooms)..where((r) => r.deletedAt.isNull())).get();
    final items =
        await (_db.select(_db.items)..where((i) => i.deletedAt.isNull())).get();
    final photos = await (_db.select(_db.itemPhotos)
          ..where((ph) => ph.deletedAt.isNull()))
        .get();
    final attachments = await (_db.select(_db.itemAttachments)
          ..where((a) => a.deletedAt.isNull()))
        .get();

    var total = 0.0;
    for (final item in items) {
      final value = item.estimatedValue;
      if (value != null) total += item.quantity * value;
    }

    return _BackupMetrics(
      homesCount: homes.length,
      roomsCount: rooms.length,
      itemsCount: items.length,
      photoCount: photos.length,
      attachmentCount: attachments.length,
      estimatedTotalValue: total,
    );
  }

  /// Updates sync bookkeeping after a backup. Local SNAPSHOTS are intentionally
  /// skipped: they must NOT clear the Drive `pendingChanges` flag, otherwise a
  /// background/pause snapshot would suppress the next publisher auto-sync. Only
  /// manual/safety backups (which represent a deliberate, restorable artifact)
  /// update sync state.
  Future<void> _markBackupCreated(DateTime now, BackupScope scope) async {
    if (scope == BackupScope.snapshot) return;
    final existing = await _syncDao.getState();
    await _syncDao.upsert(SyncStateCompanion(
      id: const Value(kSyncStateId),
      lastBackupCreatedAt: Value(now),
      pendingChanges: const Value(false),
      createdAt: Value(existing?.createdAt ?? now),
      updatedAt: Value(now),
    ));
  }
}

class _BackupMetrics {
  const _BackupMetrics({
    required this.homesCount,
    required this.roomsCount,
    required this.itemsCount,
    required this.photoCount,
    required this.attachmentCount,
    required this.estimatedTotalValue,
  });

  final int homesCount;
  final int roomsCount;
  final int itemsCount;
  final int photoCount;
  final int attachmentCount;
  final double estimatedTotalValue;
}
