import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/daos/categories_dao.dart';
import '../../../core/errors/validation.dart';
import '../../../core/services/providers.dart';
import '../../../core/utils/id_generator.dart';

class CategoriesRepository {
  CategoriesRepository(this._dao);

  final CategoriesDao _dao;

  Stream<List<Category>> watchCategories() => _dao.watchCategories();
  Stream<Category?> watchCategoryById(String id) =>
      _dao.watchCategoryById(id);
  Stream<List<Subcategory>> watchSubcategories(String categoryId) =>
      _dao.watchSubcategories(categoryId);

  Future<Category?> findCategoryById(String id) => _dao.findCategoryById(id);
  Future<Subcategory?> findSubcategoryById(String id) =>
      _dao.findSubcategoryById(id);

  Future<String> saveCategory({
    String? id,
    required String name,
    String? icon,
    String? color,
  }) async {
    final now = DateTime.now();
    final cleanName = requireName(name);
    final existing = id == null ? null : await _dao.findCategoryById(id);
    final entryId = id ?? generateId();

    await _dao.upsertCategory(CategoriesCompanion(
      id: Value(entryId),
      name: Value(cleanName),
      icon: Value(trimmedOrNull(icon)),
      color: Value(trimmedOrNull(color)),
      isSystemDefault: Value(existing?.isSystemDefault ?? false),
      createdAt: Value(existing?.createdAt ?? now),
      updatedAt: Value(now),
      deletedAt: Value(existing?.deletedAt),
    ));
    return entryId;
  }

  Future<void> deleteCategory(String id) =>
      _dao.softDeleteCategory(id, DateTime.now());

  Future<String> saveSubcategory({
    String? id,
    required String categoryId,
    required String name,
    String? icon,
  }) async {
    final now = DateTime.now();
    final cleanName = requireName(name);
    final existing = id == null ? null : await _dao.findSubcategoryById(id);
    final entryId = id ?? generateId();

    await _dao.upsertSubcategory(SubcategoriesCompanion(
      id: Value(entryId),
      categoryId: Value(categoryId),
      name: Value(cleanName),
      icon: Value(trimmedOrNull(icon)),
      isSystemDefault: Value(existing?.isSystemDefault ?? false),
      createdAt: Value(existing?.createdAt ?? now),
      updatedAt: Value(now),
      deletedAt: Value(existing?.deletedAt),
    ));
    return entryId;
  }

  Future<void> deleteSubcategory(String id) =>
      _dao.softDeleteSubcategory(id, DateTime.now());
}

final categoriesRepositoryProvider = Provider<CategoriesRepository>(
    (ref) => CategoriesRepository(ref.watch(categoriesDaoProvider)));

final categoriesListProvider = StreamProvider<List<Category>>(
    (ref) => ref.watch(categoriesRepositoryProvider).watchCategories());

final categoryByIdProvider = StreamProvider.family<Category?, String>((ref, id) =>
    ref.watch(categoriesRepositoryProvider).watchCategoryById(id));

final subcategoriesProvider =
    StreamProvider.family<List<Subcategory>, String>((ref, categoryId) =>
        ref.watch(categoriesRepositoryProvider).watchSubcategories(categoryId));
