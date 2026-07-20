import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'items_dao.g.dart';

enum ItemSort { recentlyUpdated, nameAz, category, estimatedValue }

class ItemFilter {
  const ItemFilter({
    this.homeId,
    this.roomId,
    this.categoryId,
    this.condition,
    this.query,
    this.sort = ItemSort.recentlyUpdated,
  });

  final String? homeId;
  final String? roomId;
  final String? categoryId;
  final String? condition;
  final String? query;
  final ItemSort sort;

  @override
  bool operator ==(Object other) =>
      other is ItemFilter &&
      other.homeId == homeId &&
      other.roomId == roomId &&
      other.categoryId == categoryId &&
      other.condition == condition &&
      other.query == query &&
      other.sort == sort;

  @override
  int get hashCode =>
      Object.hash(homeId, roomId, categoryId, condition, query, sort);
}

@DriftAccessor(tables: [Items])
class ItemsDao extends DatabaseAccessor<AppDatabase> with _$ItemsDaoMixin {
  ItemsDao(super.db);

  Stream<List<Item>> watchAll() {
    return (select(items)..where((i) => i.deletedAt.isNull())).watch();
  }

  Stream<List<Item>> watchFiltered(ItemFilter filter) {
    final query = select(items)..where((i) => i.deletedAt.isNull());

    if (filter.homeId != null) {
      query.where((i) => i.homeId.equals(filter.homeId!));
    }
    if (filter.roomId != null) {
      query.where((i) => i.roomId.equals(filter.roomId!));
    }
    if (filter.categoryId != null) {
      query.where((i) => i.categoryId.equals(filter.categoryId!));
    }
    if (filter.condition != null) {
      query.where((i) => i.condition.equals(filter.condition!));
    }

    final q = filter.query?.trim();
    if (q != null && q.isNotEmpty) {
      final like = '%$q%';
      query.where((i) =>
          i.name.like(like) |
          i.description.like(like) |
          i.brand.like(like) |
          i.model.like(like) |
          i.serialNumber.like(like) |
          i.barcode.like(like) |
          i.notes.like(like));
    }

    switch (filter.sort) {
      case ItemSort.recentlyUpdated:
        query.orderBy([
          (i) => OrderingTerm(expression: i.updatedAt, mode: OrderingMode.desc)
        ]);
        break;
      case ItemSort.nameAz:
        query.orderBy([(i) => OrderingTerm(expression: i.name)]);
        break;
      case ItemSort.category:
        query.orderBy([(i) => OrderingTerm(expression: i.categoryId)]);
        break;
      case ItemSort.estimatedValue:
        query.orderBy([
          (i) => OrderingTerm(
              expression: i.estimatedValue, mode: OrderingMode.desc)
        ]);
        break;
    }

    return query.watch();
  }

  Stream<Item?> watchById(String id) {
    return (select(items)..where((i) => i.id.equals(id))).watchSingleOrNull();
  }

  Future<Item?> findById(String id) {
    return (select(items)..where((i) => i.id.equals(id))).getSingleOrNull();
  }

  /// Active items in a home (for export), ordered by name.
  Future<List<Item>> getByHome(String homeId) {
    return (select(items)
          ..where((i) => i.homeId.equals(homeId) & i.deletedAt.isNull())
          ..orderBy([(i) => OrderingTerm(expression: i.name)]))
        .get();
  }

  Future<void> upsertItem(ItemsCompanion entry) {
    return into(items).insertOnConflictUpdate(entry);
  }

  Future<void> softDelete(String id, DateTime now) {
    return (update(items)..where((i) => i.id.equals(id))).write(
      ItemsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }
}
