import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../categories/data/categories_repository.dart';
import '../../homes/data/homes_repository.dart';
import '../../items/data/item_attachments_repository.dart';
import '../../items/data/item_photos_repository.dart';
import '../../items/data/items_repository.dart';
import '../../rooms/data/rooms_repository.dart';

/// Aggregated, pre-computed dashboard metrics.
class DashboardMetrics {
  const DashboardMetrics({
    required this.totalHomes,
    required this.totalRooms,
    required this.totalItems,
    required this.totalValue,
    required this.totalPhotos,
    required this.itemsWithPhotos,
    required this.itemsWithoutPhotos,
    required this.itemsWithAttachments,
    required this.itemsWithoutAttachments,
    required this.itemsWithoutBarcode,
    required this.byCategory,
    required this.byCondition,
    required this.valueByHome,
    required this.valueByRoom,
    required this.warrantyExpiringSoon,
    required this.recentlyAdded,
    required this.recentlyUpdated,
  });

  final int totalHomes;
  final int totalRooms;
  final int totalItems;
  final double totalValue;
  final int totalPhotos;
  final int itemsWithPhotos;
  final int itemsWithoutPhotos;
  final int itemsWithAttachments;
  final int itemsWithoutAttachments;
  final int itemsWithoutBarcode;

  /// Label -> count, sorted descending by count.
  final List<MapEntry<String, int>> byCategory;
  final List<MapEntry<String, int>> byCondition;

  /// Label -> value, sorted descending by value.
  final List<MapEntry<String, double>> valueByHome;
  final List<MapEntry<String, double>> valueByRoom;

  final List<Item> warrantyExpiringSoon;
  final List<Item> recentlyAdded;
  final List<Item> recentlyUpdated;
}

const _warrantyWindowDays = 30;

DashboardMetrics _compute({
  required List<Home> homes,
  required List<Room> rooms,
  required List<Category> categories,
  required List<Item> items,
  required List<ItemPhoto> photos,
  required List<ItemAttachment> attachments,
}) {
  final categoryNames = {for (final c in categories) c.id: c.name};
  final homeNames = {for (final h in homes) h.id: h.name};
  final roomNames = {for (final r in rooms) r.id: r.name};

  final photoCountByItem = <String, int>{};
  for (final p in photos) {
    photoCountByItem[p.itemId] = (photoCountByItem[p.itemId] ?? 0) + 1;
  }
  final itemsWithAttachmentIds = attachments.map((a) => a.itemId).toSet();

  final byCategory = <String, int>{};
  final byCondition = <String, int>{};
  final valueByHome = <String, double>{};
  final valueByRoom = <String, double>{};
  var totalValue = 0.0;
  var itemsWithPhotos = 0;
  var itemsWithAttachments = 0;
  var itemsWithoutBarcode = 0;

  final now = DateTime.now();
  final warrantyLimit = now.add(const Duration(days: _warrantyWindowDays));
  final warrantyExpiringSoon = <Item>[];

  for (final it in items) {
    final value = itemTotalValue(it);
    totalValue += value;

    final catKey = it.categoryId == null
        ? 'Uncategorized'
        : (categoryNames[it.categoryId] ?? 'Uncategorized');
    byCategory[catKey] = (byCategory[catKey] ?? 0) + 1;

    final condKey = (it.condition == null || it.condition!.isEmpty)
        ? 'Unspecified'
        : it.condition!;
    byCondition[condKey] = (byCondition[condKey] ?? 0) + 1;

    final homeKey = homeNames[it.homeId] ?? 'Unknown home';
    valueByHome[homeKey] = (valueByHome[homeKey] ?? 0) + value;

    final roomKey = roomNames[it.roomId] ?? 'Unknown room';
    valueByRoom[roomKey] = (valueByRoom[roomKey] ?? 0) + value;

    if ((photoCountByItem[it.id] ?? 0) > 0) itemsWithPhotos++;
    if (itemsWithAttachmentIds.contains(it.id)) itemsWithAttachments++;
    if (it.barcode == null || it.barcode!.isEmpty) itemsWithoutBarcode++;

    final warranty = it.warrantyUntil;
    if (warranty != null &&
        !warranty.isBefore(now) &&
        warranty.isBefore(warrantyLimit)) {
      warrantyExpiringSoon.add(it);
    }
  }

  warrantyExpiringSoon
      .sort((a, b) => a.warrantyUntil!.compareTo(b.warrantyUntil!));

  final recentlyAdded = [...items]
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  final recentlyUpdated = [...items]
    ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  List<MapEntry<String, int>> sortedInt(Map<String, int> m) {
    final list = m.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return list;
  }

  List<MapEntry<String, double>> sortedDouble(Map<String, double> m) {
    final list = m.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return list;
  }

  return DashboardMetrics(
    totalHomes: homes.length,
    totalRooms: rooms.length,
    totalItems: items.length,
    totalValue: totalValue,
    totalPhotos: photos.length,
    itemsWithPhotos: itemsWithPhotos,
    itemsWithoutPhotos: items.length - itemsWithPhotos,
    itemsWithAttachments: itemsWithAttachments,
    itemsWithoutAttachments: items.length - itemsWithAttachments,
    itemsWithoutBarcode: itemsWithoutBarcode,
    byCategory: sortedInt(byCategory),
    byCondition: sortedInt(byCondition),
    valueByHome: sortedDouble(valueByHome),
    valueByRoom: sortedDouble(valueByRoom),
    warrantyExpiringSoon: warrantyExpiringSoon,
    recentlyAdded: recentlyAdded.take(5).toList(),
    recentlyUpdated: recentlyUpdated.take(5).toList(),
  );
}

/// Pre-computed dashboard metrics derived from the live data streams.
/// Recomputes only when an underlying stream emits.
final dashboardMetricsProvider = Provider<DashboardMetrics>((ref) {
  final homes = ref.watch(homesListProvider).value ?? const <Home>[];
  final rooms = ref.watch(allRoomsProvider).value ?? const <Room>[];
  final categories =
      ref.watch(categoriesListProvider).value ?? const <Category>[];
  final items = ref.watch(allItemsProvider).value ?? const <Item>[];
  final photos = ref.watch(allPhotosProvider).value ?? const <ItemPhoto>[];
  final attachments =
      ref.watch(allAttachmentsProvider).value ?? const <ItemAttachment>[];

  return _compute(
    homes: homes,
    rooms: rooms,
    categories: categories,
    items: items,
    photos: photos,
    attachments: attachments,
  );
});
