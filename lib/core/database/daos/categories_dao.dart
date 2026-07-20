import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'categories_dao.g.dart';

@DriftAccessor(tables: [Categories, Subcategories])
class CategoriesDao extends DatabaseAccessor<AppDatabase>
    with _$CategoriesDaoMixin {
  CategoriesDao(super.db);

  Stream<List<Category>> watchCategories() {
    return (select(categories)
          ..where((c) => c.deletedAt.isNull())
          ..orderBy([(c) => OrderingTerm(expression: c.name)]))
        .watch();
  }

  Future<List<Category>> getCategories() {
    return (select(categories)..where((c) => c.deletedAt.isNull())).get();
  }

  Stream<Category?> watchCategoryById(String id) {
    return (select(categories)..where((c) => c.id.equals(id)))
        .watchSingleOrNull();
  }

  Future<void> upsertCategory(CategoriesCompanion entry) {
    return into(categories).insertOnConflictUpdate(entry);
  }

  Future<Category?> findCategoryById(String id) {
    return (select(categories)..where((c) => c.id.equals(id)))
        .getSingleOrNull();
  }

  Future<Subcategory?> findSubcategoryById(String id) {
    return (select(subcategories)..where((s) => s.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> softDeleteCategory(String id, DateTime now) {
    return (update(categories)..where((c) => c.id.equals(id))).write(
      CategoriesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  // --- Subcategories ---

  Stream<List<Subcategory>> watchSubcategories(String categoryId) {
    return (select(subcategories)
          ..where(
              (s) => s.categoryId.equals(categoryId) & s.deletedAt.isNull())
          ..orderBy([(s) => OrderingTerm(expression: s.name)]))
        .watch();
  }

  Future<List<Subcategory>> getSubcategories(String categoryId) {
    return (select(subcategories)
          ..where(
              (s) => s.categoryId.equals(categoryId) & s.deletedAt.isNull()))
        .get();
  }

  Future<List<Subcategory>> getAllSubcategories() {
    return (select(subcategories)..where((s) => s.deletedAt.isNull())).get();
  }

  Future<void> upsertSubcategory(SubcategoriesCompanion entry) {
    return into(subcategories).insertOnConflictUpdate(entry);
  }

  Future<void> softDeleteSubcategory(String id, DateTime now) {
    return (update(subcategories)..where((s) => s.id.equals(id))).write(
      SubcategoriesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }
}
