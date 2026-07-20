import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'photos_dao.g.dart';

@DriftAccessor(tables: [ItemPhotos])
class PhotosDao extends DatabaseAccessor<AppDatabase> with _$PhotosDaoMixin {
  PhotosDao(super.db);

  Stream<List<ItemPhoto>> watchForItem(String itemId) {
    return (select(itemPhotos)
          ..where((p) => p.itemId.equals(itemId) & p.deletedAt.isNull())
          ..orderBy([
            (p) => OrderingTerm(expression: p.sortOrder),
            (p) => OrderingTerm(expression: p.createdAt),
          ]))
        .watch();
  }

  Future<List<ItemPhoto>> listForItem(String itemId) {
    return (select(itemPhotos)
          ..where((p) => p.itemId.equals(itemId) & p.deletedAt.isNull())
          ..orderBy([
            (p) => OrderingTerm(expression: p.sortOrder),
            (p) => OrderingTerm(expression: p.createdAt),
          ]))
        .get();
  }

  Future<int> countForItem(String itemId) async {
    final rows = await listForItem(itemId);
    return rows.length;
  }

  Future<ItemPhoto?> findById(String id) {
    return (select(itemPhotos)..where((p) => p.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> insertPhoto(ItemPhotosCompanion entry) {
    return into(itemPhotos).insert(entry);
  }

  Future<void> updatePhoto(ItemPhotosCompanion entry) {
    return update(itemPhotos).replace(entry);
  }

  Future<void> softDelete(String id, DateTime now) {
    return (update(itemPhotos)..where((p) => p.id.equals(id))).write(
      ItemPhotosCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  /// All active photos across all items (for dashboard metrics).
  Future<List<ItemPhoto>> listAllActive() {
    return (select(itemPhotos)..where((p) => p.deletedAt.isNull())).get();
  }

  Stream<List<ItemPhoto>> watchAllActive() {
    return (select(itemPhotos)..where((p) => p.deletedAt.isNull())).watch();
  }
}
