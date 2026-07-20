import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../app/constants/app_constants.dart';
import '../utils/id_generator.dart';

/// Result of copying a file into private storage.
class StoredFile {
  const StoredFile({
    required this.relativePath,
    required this.fileName,
    required this.fileSize,
    this.width,
    this.height,
  });

  /// Path relative to the HomeVault storage root (stored in the DB).
  final String relativePath;
  final String fileName;
  final int fileSize;
  final int? width;
  final int? height;
}

/// Centralizes all file-system handling for HomeVault private storage.
///
/// Logical layout under the app documents directory:
///   homevault/
///     photos/{itemId}/{uuid}.jpg
///     attachments/{itemId}/{uuid}_{safeName}
///     exports/excel/HomeVault_{home}_{timestamp}.xlsx
///     temp/
class HomeVaultFileStorageService {
  Directory? _rootCache;

  /// Absolute HomeVault storage root, created on first use.
  Future<Directory> _root() async {
    if (_rootCache != null) return _rootCache!;
    final base = await getApplicationDocumentsDirectory();
    final root = Directory(p.join(base.path, AppConstants.storageRootDir));
    if (!await root.exists()) {
      await root.create(recursive: true);
    }
    _rootCache = root;
    return root;
  }

  Future<Directory> _ensureDir(String relativeDir) async {
    final root = await _root();
    final dir = Directory(p.join(root.path, relativeDir));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Resolve a stored relative path to an absolute [File].
  Future<File> resolve(String relativePath) async {
    final root = await _root();
    return File(p.join(root.path, relativePath));
  }

  /// Copy a picked image into photos/{itemId} with a UUID name.
  ///
  /// [source] is expected to already be compressed by the picker; this method
  /// only copies it into private storage and records metadata.
  Future<StoredFile> savePhoto({
    required String itemId,
    required File source,
  }) async {
    final dir = await _ensureDir(p.join(AppConstants.photosDir, itemId));
    final fileName = '${generateId()}.jpg';
    final target = File(p.join(dir.path, fileName));
    await source.copy(target.path);

    final size = await target.length();
    final dimensions = await _imageDimensions(target);

    return StoredFile(
      relativePath: p.join(AppConstants.photosDir, itemId, fileName),
      fileName: fileName,
      fileSize: size,
      width: dimensions?.$1,
      height: dimensions?.$2,
    );
  }

  /// Copy a picked attachment into attachments/{itemId} with a UUID prefix.
  Future<StoredFile> saveAttachment({
    required String itemId,
    required File source,
    required String originalFileName,
  }) async {
    final dir = await _ensureDir(p.join(AppConstants.attachmentsDir, itemId));
    final safeName = _sanitizeFileName(originalFileName);
    final storedName = '${generateId()}_$safeName';
    final target = File(p.join(dir.path, storedName));
    await source.copy(target.path);

    final size = await target.length();

    return StoredFile(
      relativePath: p.join(AppConstants.attachmentsDir, itemId, storedName),
      fileName: storedName,
      fileSize: size,
    );
  }

  /// Directory where Excel exports are written (created if missing).
  Future<Directory> excelExportDir() =>
      _ensureDir(AppConstants.excelExportsDir);

  /// Directory where PDF exports are written (created if missing).
  Future<Directory> pdfExportDir() =>
      _ensureDir(AppConstants.pdfExportsDir);

  /// Writes imported media bytes into `{subDir}/{itemId}/{fileName}` and
  /// returns the path relative to the storage root. Used during restore/merge.
  Future<String> writeImportedMedia({
    required String subDir,
    required String itemId,
    required String fileName,
    required List<int> bytes,
  }) async {
    final dir = await _ensureDir(p.join(subDir, itemId));
    final target = File(p.join(dir.path, fileName));
    await target.writeAsBytes(bytes, flush: true);
    return p.join(subDir, itemId, fileName);
  }

  /// Backup directories (created on demand).
  Future<Directory> backupsLocalDir() =>
      _ensureDir(AppConstants.backupsLocalDir);
  Future<Directory> backupsSnapshotsDir() =>
      _ensureDir(AppConstants.backupsSnapshotsDir);
  Future<Directory> backupsSafetyDir() =>
      _ensureDir(AppConstants.backupsSafetyDir);
  Future<Directory> backupsTempDir() =>
      _ensureDir(AppConstants.backupsTempDir);

  /// Absolute path of the HomeVault storage root.
  Future<String> rootPath() async => (await _root()).path;

  /// Roots for media, used when collecting/restoring full backups.
  Future<Directory> photosRoot() => _ensureDir(AppConstants.photosDir);
  Future<Directory> attachmentsRoot() =>
      _ensureDir(AppConstants.attachmentsDir);

  /// The live SQLite database file (sibling of the storage root).
  Future<File> databaseFile() async {
    final base = await getApplicationDocumentsDirectory();
    return File(p.join(base.path, AppConstants.databaseFileName));
  }

  /// Directory containing the live database (the app documents directory).
  Future<Directory> databaseDirectory() => getApplicationDocumentsDirectory();

  /// Delete a stored file by relative path. Never throws.
  Future<void> deleteRelative(String? relativePath) async {
    if (relativePath == null || relativePath.isEmpty) return;
    try {
      final file = await resolve(relativePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Best-effort cleanup; a missing/locked file must not crash the app.
    }
  }

  Future<(int, int)?> _imageDimensions(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final image = frame.image;
      final result = (image.width, image.height);
      image.dispose();
      codec.dispose();
      return result;
    } catch (_) {
      return null;
    }
  }

  String _sanitizeFileName(String name) {
    final base = p.basename(name);
    final sanitized = base.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    if (sanitized.isEmpty) return 'file';
    return sanitized.length > 80 ? sanitized.substring(0, 80) : sanitized;
  }
}
