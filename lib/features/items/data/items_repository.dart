import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/daos/items_dao.dart';
import '../../../core/errors/validation.dart';
import '../../../core/services/providers.dart';
import '../../../core/utils/id_generator.dart';

class ItemsRepository {
  ItemsRepository(this._dao);

  final ItemsDao _dao;

  Stream<List<Item>> watchAll() => _dao.watchAll();
  Stream<List<Item>> watchFiltered(ItemFilter filter) =>
      _dao.watchFiltered(filter);
  Stream<Item?> watchById(String id) => _dao.watchById(id);
  Future<Item?> findById(String id) => _dao.findById(id);

  Future<String> save({
    String? id,
    required String homeId,
    required String roomId,
    String? categoryId,
    String? subcategoryId,
    required String name,
    String? description,
    String? brand,
    String? model,
    String? serialNumber,
    String? barcode,
    int quantity = 1,
    String? condition,
    String? material,
    String? icon,
    String? color,
    DateTime? purchaseDate,
    double? purchasePrice,
    double? estimatedValue,
    DateTime? warrantyUntil,
    String? notes,
  }) async {
    final now = DateTime.now();
    final cleanName = requireName(name);
    final existing = id == null ? null : await _dao.findById(id);
    final entryId = id ?? generateId();

    await _dao.upsertItem(ItemsCompanion(
      id: Value(entryId),
      homeId: Value(homeId),
      roomId: Value(roomId),
      categoryId: Value(categoryId),
      subcategoryId: Value(subcategoryId),
      name: Value(cleanName),
      description: Value(trimmedOrNull(description)),
      brand: Value(trimmedOrNull(brand)),
      model: Value(trimmedOrNull(model)),
      serialNumber: Value(trimmedOrNull(serialNumber)),
      barcode: Value(trimmedOrNull(barcode)),
      icon: Value(trimmedOrNull(icon)),
      color: Value(trimmedOrNull(color)),
      quantity: Value(quantity < 1 ? 1 : quantity),
      condition: Value(condition),
      material: Value(material),
      purchaseDate: Value(purchaseDate),
      purchasePrice: Value(purchasePrice),
      estimatedValue: Value(estimatedValue),
      warrantyUntil: Value(warrantyUntil),
      notes: Value(trimmedOrNull(notes)),
      qrCodeValue: Value(AppConstants.itemQrValue(entryId)),
      createdAt: Value(existing?.createdAt ?? now),
      updatedAt: Value(now),
      deletedAt: Value(existing?.deletedAt),
    ));
    return entryId;
  }

  Future<void> delete(String id) => _dao.softDelete(id, DateTime.now());
}

/// Total estimated value of an item (quantity * estimatedValue, null -> 0).
double itemTotalValue(Item item) {
  final value = item.estimatedValue;
  if (value == null) return 0;
  return item.quantity * value;
}

final itemsRepositoryProvider = Provider<ItemsRepository>(
    (ref) => ItemsRepository(ref.watch(itemsDaoProvider)));

final allItemsProvider = StreamProvider<List<Item>>(
    (ref) => ref.watch(itemsRepositoryProvider).watchAll());

final filteredItemsProvider =
    StreamProvider.family<List<Item>, ItemFilter>((ref, filter) =>
        ref.watch(itemsRepositoryProvider).watchFiltered(filter));

final itemByIdProvider = StreamProvider.family<Item?, String>(
    (ref, id) => ref.watch(itemsRepositoryProvider).watchById(id));
