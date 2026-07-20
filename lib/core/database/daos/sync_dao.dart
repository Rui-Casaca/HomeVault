import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'sync_dao.g.dart';

/// Fixed primary-key for the single sync-state row.
const String kSyncStateId = 'local';

@DriftAccessor(tables: [SyncState])
class SyncDao extends DatabaseAccessor<AppDatabase> with _$SyncDaoMixin {
  SyncDao(super.db);

  Future<SyncStateData?> getState() {
    return (select(syncState)..where((s) => s.id.equals(kSyncStateId)))
        .getSingleOrNull();
  }

  Stream<SyncStateData?> watchState() {
    return (select(syncState)..where((s) => s.id.equals(kSyncStateId)))
        .watchSingleOrNull();
  }

  Future<void> upsert(SyncStateCompanion entry) {
    return into(syncState).insertOnConflictUpdate(entry);
  }
}
