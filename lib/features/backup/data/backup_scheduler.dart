import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/daos/backup_records_dao.dart';
import '../../../core/services/providers.dart';
import '../../security/data/secure_backup_key_service.dart';
import 'backup_key_session.dart';
import 'backup_manifest.dart';
import 'backup_providers.dart';
import 'backup_service.dart';
import 'backup_settings.dart';

/// Coordinates automatic (in-session) backups and snapshot retention.
///
/// IMPORTANT: This scheduler does NOT run while the app is killed. True OS
/// background execution is deferred to a later phase because it requires
/// persisting the encryption password/key, which the current security model
/// intentionally avoids. Auto-backups therefore only happen while the app is
/// running and a session password has been provided.
class BackupScheduler {
  BackupScheduler(this._service, this._recordsDao);

  final BackupService _service;
  final BackupRecordsDao _recordsDao;

  /// Creates an automatic snapshot backup, then prunes old snapshots so that at
  /// most [retention] remain. Returns the created record id, or null if a
  /// backup was already running.
  Future<String?> runAutomaticSnapshot({
    required String password,
    required int retention,
  }) async {
    try {
      final result = await _service.createBackup(
        type: BackupType.full,
        scope: BackupScope.snapshot,
        password: password,
      );
      await enforceRetention(retention);
      return result.recordId;
    } on BackupInProgressException {
      return null;
    }
  }

  /// Creates an automatic snapshot using a pre-derived stored key (no password
  /// needed). Used by foreground "test backup" and by automatic flows once a
  /// backup key has been securely stored. Returns the created record id, or null
  /// if a backup was already running.
  Future<String?> runStoredKeySnapshot({
    required BackupKeyMaterial material,
    required int retention,
    BackupType type = BackupType.full,
  }) async {
    try {
      final result = await _service.createBackup(
        type: type,
        scope: BackupScope.snapshot,
        keyBytes: material.keyBytes,
        keySalt: material.salt,
      );
      await enforceRetention(retention);
      return result.recordId;
    } on BackupInProgressException {
      return null;
    }
  }

  /// Keeps only the newest [retention] snapshot backups; deletes older snapshot
  /// files and their records. Safe-delete: a missing file is ignored.
  Future<int> enforceRetention(int retention) async {
    if (retention < 1) return 0;
    final snapshots = await _recordsDao.listSnapshots();
    if (snapshots.length <= retention) return 0;
    final toRemove = snapshots.sublist(retention);
    for (final record in toRemove) {
      try {
        final file = File(record.filePath);
        if (await file.exists()) await file.delete();
      } catch (_) {
        // Ignore filesystem errors; still drop the record below.
      }
      await _recordsDao.deleteById(record.id);
    }
    return toRemove.length;
  }
}

final backupSchedulerProvider = Provider<BackupScheduler>((ref) {
  return BackupScheduler(
    ref.watch(backupServiceProvider),
    ref.watch(backupRecordsDaoProvider),
  );
});

/// Triggers an in-session automatic backup if enabled and a session password is
/// available. Returns true if a backup was attempted.
Future<bool> maybeRunAutomaticBackup(
  WidgetRef ref, {
  required String? sessionPassword,
}) async {
  final settings = await ref.read(backupSettingsProvider.future);
  if (!settings.autoBackupEnabled) return false;
  if (sessionPassword == null || sessionPassword.isEmpty) return false;
  await ref.read(backupSchedulerProvider).runAutomaticSnapshot(
        password: sessionPassword,
        retention: settings.snapshotRetention,
      );
  return true;
}

/// Foreground helper that runs a snapshot backup using the securely stored
/// backup key (no password prompt). Returns the created record id, or null if
/// no usable key is stored or a backup was already running.
Future<String?> runStoredKeyBackupNow(WidgetRef ref) async {
  final material = await ref.read(backupKeySessionProvider.notifier).ensureLoaded();
  if (material == null) return null;
  final settings = await ref.read(backupSettingsProvider.future);
  return ref.read(backupSchedulerProvider).runStoredKeySnapshot(
        material: material,
        retention: settings.snapshotRetention,
        type: settings.autoBackupType,
      );
}

/// In-session automatic backup using the stored key, triggered on app pause.
/// Unlike [maybeRunAutomaticBackup] this needs no session password — it uses the
/// securely stored key. No-op when auto-backup is off or no key is stored.
/// Returns true if a backup was attempted.
Future<bool> maybeRunStoredKeyBackup(WidgetRef ref) async {
  final settings = await ref.read(backupSettingsProvider.future);
  if (!settings.autoBackupEnabled) return false;
  final id = await runStoredKeyBackupNow(ref);
  return id != null;
}
