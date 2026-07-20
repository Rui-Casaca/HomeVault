import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'backup_records_dao.g.dart';

@DriftAccessor(tables: [BackupRecords])
class BackupRecordsDao extends DatabaseAccessor<AppDatabase>
    with _$BackupRecordsDaoMixin {
  BackupRecordsDao(super.db);

  Stream<List<BackupRecord>> watchAll() {
    return (select(backupRecords)
          ..orderBy([
            (b) => OrderingTerm(
                expression: b.createdAt, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  Future<List<BackupRecord>> listAll() {
    return (select(backupRecords)
          ..orderBy([
            (b) => OrderingTerm(
                expression: b.createdAt, mode: OrderingMode.desc),
          ]))
        .get();
  }

  Future<List<BackupRecord>> listSnapshots() {
    return (select(backupRecords)
          ..where((b) => b.isSnapshot.equals(true))
          ..orderBy([
            (b) => OrderingTerm(
                expression: b.createdAt, mode: OrderingMode.desc),
          ]))
        .get();
  }

  Future<BackupRecord?> findById(String id) {
    return (select(backupRecords)..where((b) => b.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> upsert(BackupRecordsCompanion entry) {
    return into(backupRecords).insertOnConflictUpdate(entry);
  }

  Future<void> deleteById(String id) {
    return (delete(backupRecords)..where((b) => b.id.equals(id))).go();
  }
}
