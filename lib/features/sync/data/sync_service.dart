import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../backup/data/backup_manifest.dart';
import '../../backup/data/backup_providers.dart';
import '../../backup/data/backup_service.dart';
import 'sync_repository.dart';

/// Result of a manual sync attempt.
class SyncResult {
  const SyncResult({required this.success, this.recordId, this.error});

  final bool success;
  final String? recordId;
  final String? error;
}

/// Local-folder / manual sync foundation.
///
/// No Google Drive integration yet. "Sync" currently means: produce a full
/// encrypted backup artifact (the unit a future remote provider would upload)
/// and record the attempt outcome on the local sync state. The publishing
/// transport (Drive, local folder copy, etc.) is intentionally deferred.
class SyncService {
  SyncService(this._backupService, this._repository);

  final BackupService _backupService;
  final SyncRepository _repository;

  Future<SyncResult> syncNow({required String password}) async {
    try {
      final result = await _backupService.createBackup(
        type: BackupType.full,
        scope: BackupScope.manual,
        password: password,
      );
      await _repository.recordSyncResult();
      return SyncResult(success: true, recordId: result.recordId);
    } on BackupInProgressException catch (e) {
      await _repository.recordSyncResult(error: e.toString());
      return SyncResult(success: false, error: e.toString());
    } catch (e) {
      await _repository.recordSyncResult(error: e.toString());
      return SyncResult(success: false, error: e.toString());
    }
  }

  Future<void> setPublisher(bool enabled) => _repository.setPublisher(enabled);
}

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(
    ref.watch(backupServiceProvider),
    ref.watch(syncRepositoryProvider),
  );
});
