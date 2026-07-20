import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/services/providers.dart';
import 'backup_archive_service.dart';
import 'backup_encryption_service.dart';
import 'backup_service.dart';
import 'restore_service.dart';

final backupEncryptionServiceProvider =
    Provider<BackupEncryptionService>((ref) => BackupEncryptionService());

final backupArchiveServiceProvider =
    Provider<BackupArchiveService>((ref) => BackupArchiveService());

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(
    db: ref.watch(databaseProvider),
    storage: ref.watch(fileStorageServiceProvider),
    encryption: ref.watch(backupEncryptionServiceProvider),
    archive: ref.watch(backupArchiveServiceProvider),
    recordsDao: ref.watch(backupRecordsDaoProvider),
    syncDao: ref.watch(syncDaoProvider),
  );
});

final restoreServiceProvider = Provider<RestoreService>((ref) {
  return RestoreService(
    db: ref.watch(databaseProvider),
    storage: ref.watch(fileStorageServiceProvider),
    encryption: ref.watch(backupEncryptionServiceProvider),
    archive: ref.watch(backupArchiveServiceProvider),
    backupService: ref.watch(backupServiceProvider),
  );
});

/// Backup history (most recent first), backed by the backup_records table.
final backupHistoryProvider = StreamProvider<List<BackupRecord>>(
    (ref) => ref.watch(backupRecordsDaoProvider).watchAll());
