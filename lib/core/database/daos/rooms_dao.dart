import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'rooms_dao.g.dart';

@DriftAccessor(tables: [Rooms])
class RoomsDao extends DatabaseAccessor<AppDatabase> with _$RoomsDaoMixin {
  RoomsDao(super.db);

  Stream<List<Room>> watchByHome(String homeId) {
    return (select(rooms)
          ..where((r) => r.homeId.equals(homeId) & r.deletedAt.isNull())
          ..orderBy([(r) => OrderingTerm(expression: r.name)]))
        .watch();
  }

  Stream<List<Room>> watchAll() {
    return (select(rooms)..where((r) => r.deletedAt.isNull())).watch();
  }

  Future<List<Room>> getByHome(String homeId) {
    return (select(rooms)
          ..where((r) => r.homeId.equals(homeId) & r.deletedAt.isNull())
          ..orderBy([(r) => OrderingTerm(expression: r.name)]))
        .get();
  }

  Stream<Room?> watchById(String id) {
    return (select(rooms)..where((r) => r.id.equals(id))).watchSingleOrNull();
  }

  Future<Room?> findById(String id) {
    return (select(rooms)..where((r) => r.id.equals(id))).getSingleOrNull();
  }

  Future<void> upsertRoom(RoomsCompanion entry) {
    return into(rooms).insertOnConflictUpdate(entry);
  }

  Future<void> softDelete(String id, DateTime now) {
    return (update(rooms)..where((r) => r.id.equals(id))).write(
      RoomsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }
}
