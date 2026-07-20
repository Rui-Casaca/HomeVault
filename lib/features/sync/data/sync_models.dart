import '../../../core/database/daos/sync_dao.dart' show kSyncStateId;

/// High-level synchronization status shown to the user.
enum SyncStatus {
  updated,
  pending,
  syncing,
  error,
  notConfigured,
  manual;

  String get label {
    switch (this) {
      case SyncStatus.updated:
        return 'Up to date';
      case SyncStatus.pending:
        return 'Pending changes';
      case SyncStatus.syncing:
        return 'Syncing…';
      case SyncStatus.error:
        return 'Sync error';
      case SyncStatus.notConfigured:
        return 'Not configured';
      case SyncStatus.manual:
        return 'Manual mode';
    }
  }
}

/// Immutable view of sync state for the UI.
class SyncSnapshot {
  const SyncSnapshot({
    required this.status,
    required this.pendingChanges,
    required this.canPublish,
    this.lastBackupCreatedAt,
    this.lastSuccessfulSyncAt,
    this.lastSyncAttemptAt,
    this.lastSyncError,
    this.deviceId,
  });

  final SyncStatus status;
  final bool pendingChanges;
  final bool canPublish;
  final DateTime? lastBackupCreatedAt;
  final DateTime? lastSuccessfulSyncAt;
  final DateTime? lastSyncAttemptAt;
  final String? lastSyncError;
  final String? deviceId;

  static const String stateId = kSyncStateId;
}
