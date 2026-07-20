import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../app/constants/app_constants.dart';

/// Coordinates "replace restore on next app start".
///
/// Replacing the live SQLite file while Drift holds an open connection is
/// risky. Instead, the restore flow stages the decrypted database (and, for
/// full backups, media) and writes a marker. On the next launch — before the
/// database is opened — [applyPendingRestoreIfAny] swaps the files in.
class PendingRestore {
  PendingRestore._();

  static const String _markerName = 'pending_restore.json';
  static const String _stagingDirName = 'pending_restore';

  static Future<Directory> stagingDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(
      docs.path,
      AppConstants.storageRootDir,
      AppConstants.backupsTempDir,
      _stagingDirName,
    ));
    return dir;
  }

  static Future<File> _markerFile() async {
    final docs = await getApplicationDocumentsDirectory();
    return File(p.join(
      docs.path,
      AppConstants.storageRootDir,
      AppConstants.backupsTempDir,
      _markerName,
    ));
  }

  /// Records that a staged restore is ready to be applied on next start.
  static Future<void> writeMarker({required bool replaceMedia}) async {
    final marker = await _markerFile();
    await marker.parent.create(recursive: true);
    await marker.writeAsString(jsonEncode({
      'replace_media': replaceMedia,
      'staged_at': DateTime.now().toIso8601String(),
    }));
  }

  /// Applies a staged restore if a marker is present. Safe to call on every
  /// launch *before* the database is opened. Never throws.
  static Future<bool> applyPendingRestoreIfAny() async {
    try {
      final marker = await _markerFile();
      if (!await marker.exists()) return false;

      final config =
          jsonDecode(await marker.readAsString()) as Map<String, dynamic>;
      final replaceMedia = config['replace_media'] as bool? ?? false;

      final docs = await getApplicationDocumentsDirectory();
      final staging = await stagingDir();
      final root = Directory(p.join(docs.path, AppConstants.storageRootDir));

      // 1. Swap the database file atomically (write to .new then rename), and
      //    remove WAL/SHM/journal so a stale journal can't resurrect old data.
      final stagedDb = File(
          p.join(staging.path, 'database', AppConstants.databaseFileName));
      if (await stagedDb.exists()) {
        final liveDb =
            File(p.join(docs.path, AppConstants.databaseFileName));
        final newDb = File('${liveDb.path}.new');
        await _safeDelete(newDb);
        await stagedDb.copy(newDb.path);
        await _safeDelete(File('${liveDb.path}-wal'));
        await _safeDelete(File('${liveDb.path}-shm'));
        await _safeDelete(File('${liveDb.path}-journal'));
        await newDb.rename(liveDb.path);
      }

      // 2. Replace media only for full backups, using rename-with-rollback so a
      //    crash can't leave a half-copied media directory.
      if (replaceMedia) {
        await _replaceDir(
          Directory(p.join(staging.path, AppConstants.photosDir)),
          Directory(p.join(root.path, AppConstants.photosDir)),
        );
        await _replaceDir(
          Directory(p.join(staging.path, AppConstants.attachmentsDir)),
          Directory(p.join(root.path, AppConstants.attachmentsDir)),
        );
      }

      // 3. Clean up.
      if (await staging.exists()) {
        await staging.delete(recursive: true);
      }
      await _safeDelete(marker);
      return true;
    } catch (_) {
      // A failed restore must not brick startup; leave existing data in place.
      return false;
    }
  }

  static Future<void> _replaceDir(Directory source, Directory target) async {
    if (!await source.exists()) return;
    final backup = Directory('${target.path}.old');
    // Move current dir aside (rollback point), move staged into place.
    if (await backup.exists()) await backup.delete(recursive: true);
    if (await target.exists()) {
      await target.rename(backup.path);
    }
    try {
      await target.create(recursive: true);
      await for (final entity
          in source.list(recursive: true, followLinks: false)) {
        if (entity is! File) continue;
        final rel = p.relative(entity.path, from: source.path);
        final out = File(p.join(target.path, rel));
        await out.parent.create(recursive: true);
        await entity.copy(out.path);
      }
      // Success: discard the old copy.
      if (await backup.exists()) await backup.delete(recursive: true);
    } catch (_) {
      // Roll back to the previous directory on failure.
      if (await target.exists()) await target.delete(recursive: true);
      if (await backup.exists()) await backup.rename(target.path);
    }
  }

  static Future<void> _safeDelete(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (_) {/* best effort */}
  }
}
