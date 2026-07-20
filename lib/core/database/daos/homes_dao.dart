import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'homes_dao.g.dart';

@DriftAccessor(tables: [Homes])
class HomesDao extends DatabaseAccessor<AppDatabase> with _$HomesDaoMixin {
  HomesDao(super.db);

  Stream<List<Home>> watchAll() {
    return (select(homes)
          ..where((h) => h.deletedAt.isNull())
          ..orderBy([(h) => OrderingTerm(expression: h.name)]))
        .watch();
  }

  Future<Home?> findById(String id) {
    return (select(homes)..where((h) => h.id.equals(id))).getSingleOrNull();
  }

  Stream<Home?> watchById(String id) {
    return (select(homes)..where((h) => h.id.equals(id))).watchSingleOrNull();
  }

  Future<void> upsertHome(HomesCompanion entry) {
    return into(homes).insertOnConflictUpdate(entry);
  }

  Future<void> softDelete(String id, DateTime now) {
    return (update(homes)..where((h) => h.id.equals(id))).write(
      HomesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }
}
