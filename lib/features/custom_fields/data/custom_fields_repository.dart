import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/daos/custom_fields_dao.dart';
import '../../../core/errors/validation.dart';
import '../../../core/services/providers.dart';
import '../../../core/utils/id_generator.dart';
import '../../../shared/models/enums.dart';

class CustomFieldsRepository {
  CustomFieldsRepository(this._dao);

  final CustomFieldsDao _dao;

  Stream<List<CustomField>> watchByScope(
          CustomFieldScope scope, String scopeId) =>
      _dao.watchByScope(scope.value, scopeId);

  Future<List<CustomField>> applicableForItem({
    required String itemId,
    String? categoryId,
    String? subcategoryId,
  }) =>
      _dao.getApplicableForItem(
        itemId: itemId,
        categoryId: categoryId,
        subcategoryId: subcategoryId,
      );

  Future<String> saveField({
    String? id,
    required CustomFieldScope scope,
    required String scopeId,
    required String name,
    required CustomFieldType type,
    bool isRequired = false,
    String? defaultValue,
    String? optionsJson,
    int sortOrder = 0,
  }) async {
    final now = DateTime.now();
    final cleanName = requireName(name);
    final entryId = id ?? generateId();
    CustomField? existing;
    if (id != null) {
      final all = await _dao.getByScope(scope.value, scopeId);
      existing = all.where((f) => f.id == id).firstOrNull;
    }

    await _dao.upsertField(CustomFieldsCompanion(
      id: Value(entryId),
      scopeType: Value(scope.value),
      scopeId: Value(scopeId),
      name: Value(cleanName),
      fieldType: Value(type.value),
      isRequired: Value(isRequired),
      defaultValue: Value(trimmedOrNull(defaultValue)),
      optionsJson: Value(trimmedOrNull(optionsJson)),
      sortOrder: Value(sortOrder),
      createdAt: Value(existing?.createdAt ?? now),
      updatedAt: Value(now),
      deletedAt: Value(existing?.deletedAt),
    ));
    return entryId;
  }

  Future<void> deleteField(String id) =>
      _dao.softDeleteField(id, DateTime.now());

  Future<CustomField?> findFieldById(String id) => _dao.findFieldById(id);

  // --- Values ---

  Future<List<CustomFieldValue>> valuesForItem(String itemId) =>
      _dao.getValuesForItem(itemId);

  Stream<List<CustomFieldValue>> watchValuesForItem(String itemId) =>
      _dao.watchValuesForItem(itemId);

  Future<void> saveValue({
    String? id,
    required String itemId,
    required String customFieldId,
    String? valueText,
    double? valueNumber,
    DateTime? valueDate,
    String? valueJson,
  }) async {
    final now = DateTime.now();
    // Idempotent per (item, field): reuse the existing row so repeated edits
    // never create duplicates and the original createdAt is preserved.
    final existing = await _dao.findValue(itemId, customFieldId);
    final entryId = existing?.id ?? id ?? generateId();
    await _dao.upsertValue(CustomFieldValuesCompanion(
      id: Value(entryId),
      itemId: Value(itemId),
      customFieldId: Value(customFieldId),
      valueText: Value(valueText),
      valueNumber: Value(valueNumber),
      valueDate: Value(valueDate),
      valueJson: Value(valueJson),
      createdAt: Value(existing?.createdAt ?? now),
      updatedAt: Value(now),
      deletedAt: const Value(null),
    ));
  }
}

final customFieldsRepositoryProvider = Provider<CustomFieldsRepository>(
    (ref) => CustomFieldsRepository(ref.watch(customFieldsDaoProvider)));

class ScopeArgs {
  const ScopeArgs(this.scope, this.scopeId);
  final CustomFieldScope scope;
  final String scopeId;

  @override
  bool operator ==(Object other) =>
      other is ScopeArgs &&
      other.scope == scope &&
      other.scopeId == scopeId;

  @override
  int get hashCode => Object.hash(scope, scopeId);
}

final customFieldsByScopeProvider =
    StreamProvider.family<List<CustomField>, ScopeArgs>((ref, args) => ref
        .watch(customFieldsRepositoryProvider)
        .watchByScope(args.scope, args.scopeId));

final itemFieldValuesProvider =
    StreamProvider.family<List<CustomFieldValue>, String>((ref, itemId) => ref
        .watch(customFieldsRepositoryProvider)
        .watchValuesForItem(itemId));
