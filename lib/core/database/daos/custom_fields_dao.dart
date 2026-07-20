import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'custom_fields_dao.g.dart';

@DriftAccessor(tables: [CustomFields, CustomFieldValues])
class CustomFieldsDao extends DatabaseAccessor<AppDatabase>
    with _$CustomFieldsDaoMixin {
  CustomFieldsDao(super.db);

  Stream<List<CustomField>> watchByScope(String scopeType, String scopeId) {
    return (select(customFields)
          ..where((f) =>
              f.scopeType.equals(scopeType) &
              f.scopeId.equals(scopeId) &
              f.deletedAt.isNull())
          ..orderBy([(f) => OrderingTerm(expression: f.sortOrder)]))
        .watch();
  }

  Future<List<CustomField>> getByScope(String scopeType, String scopeId) {
    return (select(customFields)
          ..where((f) =>
              f.scopeType.equals(scopeType) &
              f.scopeId.equals(scopeId) &
              f.deletedAt.isNull())
          ..orderBy([(f) => OrderingTerm(expression: f.sortOrder)]))
        .get();
  }

  /// Resolves all field definitions applicable to an item: its category fields,
  /// subcategory fields and item-specific fields, ordered by sort_order.
  Future<List<CustomField>> getApplicableForItem({
    required String itemId,
    String? categoryId,
    String? subcategoryId,
  }) async {
    final result = <CustomField>[];
    if (categoryId != null) {
      result.addAll(await getByScope('category', categoryId));
    }
    if (subcategoryId != null) {
      result.addAll(await getByScope('subcategory', subcategoryId));
    }
    result.addAll(await getByScope('item', itemId));
    result.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return result;
  }

  Future<void> upsertField(CustomFieldsCompanion entry) {
    return into(customFields).insertOnConflictUpdate(entry);
  }

  Future<CustomField?> findFieldById(String id) {
    return (select(customFields)..where((f) => f.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> softDeleteField(String id, DateTime now) {
    return (update(customFields)..where((f) => f.id.equals(id))).write(
      CustomFieldsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  // --- Values ---

  Stream<List<CustomFieldValue>> watchValuesForItem(String itemId) {
    return (select(customFieldValues)
          ..where((v) => v.itemId.equals(itemId) & v.deletedAt.isNull()))
        .watch();
  }

  Future<List<CustomFieldValue>> getValuesForItem(String itemId) {
    return (select(customFieldValues)
          ..where((v) => v.itemId.equals(itemId) & v.deletedAt.isNull()))
        .get();
  }

  Future<CustomFieldValue?> findValue(String itemId, String customFieldId) {
    return (select(customFieldValues)
          ..where((v) =>
              v.itemId.equals(itemId) & v.customFieldId.equals(customFieldId)))
        .getSingleOrNull();
  }

  Future<void> upsertValue(CustomFieldValuesCompanion entry) {
    return into(customFieldValues).insertOnConflictUpdate(entry);
  }
}
