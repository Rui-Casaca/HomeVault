import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/services/providers.dart';
import '../../items/data/items_repository.dart';

/// A single item row prepared for export (names resolved, counts computed).
class ExportItem {
  const ExportItem({
    required this.item,
    required this.categoryName,
    required this.subcategoryName,
    required this.photoCount,
    required this.attachmentName,
  });

  final Item item;
  final String categoryName;
  final String subcategoryName;
  final int photoCount;
  final String? attachmentName;

  bool get hasPhotos => photoCount > 0;
  bool get hasAttachment => attachmentName != null;
  double get totalValue => itemTotalValue(item);
}

/// One room with its exportable items.
class ExportRoom {
  const ExportRoom({required this.room, required this.items});

  final Room room;
  final List<ExportItem> items;

  int get itemCount => items.length;
  double get totalValue =>
      items.fold<double>(0, (sum, e) => sum + e.totalValue);
}

/// Full data set for exporting one home to Excel.
class HomeExportData {
  const HomeExportData({
    required this.home,
    required this.rooms,
    required this.generatedAt,
    required this.userName,
  });

  final Home home;
  final List<ExportRoom> rooms;
  final DateTime generatedAt;
  final String userName;

  int get totalRooms => rooms.length;
  int get totalItems => rooms.fold<int>(0, (sum, r) => sum + r.itemCount);
  double get totalValue =>
      rooms.fold<double>(0, (sum, r) => sum + r.totalValue);

  int get totalPhotos => rooms.fold<int>(
      0, (sum, r) => sum + r.items.fold<int>(0, (s, e) => s + e.photoCount));

  int get itemsWithPhotos => _allItems.where((e) => e.hasPhotos).length;
  int get itemsWithoutPhotos => totalItems - itemsWithPhotos;
  int get itemsWithAttachments =>
      _allItems.where((e) => e.hasAttachment).length;
  int get itemsWithoutAttachments => totalItems - itemsWithAttachments;

  Iterable<ExportItem> get _allItems => rooms.expand((r) => r.items);

  Map<String, int> get itemsByCategory {
    final map = <String, int>{};
    for (final e in _allItems) {
      map[e.categoryName] = (map[e.categoryName] ?? 0) + 1;
    }
    return map;
  }

  Map<String, int> get itemsByCondition {
    final map = <String, int>{};
    for (final e in _allItems) {
      final c = (e.item.condition == null || e.item.condition!.isEmpty)
          ? 'Unspecified'
          : e.item.condition!;
      map[c] = (map[c] ?? 0) + 1;
    }
    return map;
  }
}

/// Resolves a display name for a (possibly system-default) seed entity. Lets
/// the UI layer inject localization without coupling the repository to l10n.
typedef SeedNameLocalizer = String Function(String name, bool isSystemDefault);

/// Gathers all data required to export a home, resolving names and counts.
class InventoryExportRepository {
  InventoryExportRepository(this._db);

  final AppDatabase _db;

  Future<HomeExportData> buildForHome(
    String homeId, {
    SeedNameLocalizer? categoryLocalizer,
    SeedNameLocalizer? subcategoryLocalizer,
  }) async {
    final home = await _db.homesDao.findById(homeId);
    if (home == null) {
      throw StateError('Home not found.');
    }

    final categories = await _db.categoriesDao.getCategories();
    final subcategories = await _db.categoriesDao.getAllSubcategories();
    final categoryNames = {
      for (final c in categories)
        c.id: categoryLocalizer?.call(c.name, c.isSystemDefault) ?? c.name
    };
    final subcategoryNames = {
      for (final s in subcategories)
        s.id: subcategoryLocalizer?.call(s.name, s.isSystemDefault) ?? s.name
    };

    final photos = await _db.photosDao.listAllActive();
    final attachments = await _db.attachmentsDao.listAllActive();
    final photoCountByItem = <String, int>{};
    for (final p in photos) {
      photoCountByItem[p.itemId] = (photoCountByItem[p.itemId] ?? 0) + 1;
    }
    final attachmentNameByItem = <String, String>{};
    for (final a in attachments) {
      attachmentNameByItem[a.itemId] = a.originalFileName;
    }

    final rooms = await _db.roomsDao.getByHome(homeId);
    final items = await _db.itemsDao.getByHome(homeId);
    final itemsByRoom = <String, List<Item>>{};
    for (final it in items) {
      itemsByRoom.putIfAbsent(it.roomId, () => []).add(it);
    }

    ExportItem toExportItem(Item it) => ExportItem(
          item: it,
          categoryName: it.categoryId == null
              ? ''
              : (categoryNames[it.categoryId] ?? ''),
          subcategoryName: it.subcategoryId == null
              ? ''
              : (subcategoryNames[it.subcategoryId] ?? ''),
          photoCount: photoCountByItem[it.id] ?? 0,
          attachmentName: attachmentNameByItem[it.id],
        );

    final exportRooms = [
      for (final room in rooms)
        ExportRoom(
          room: room,
          items: (itemsByRoom[room.id] ?? const <Item>[])
              .map(toExportItem)
              .toList(),
        ),
    ];

    return HomeExportData(
      home: home,
      rooms: exportRooms,
      generatedAt: DateTime.now(),
      userName: 'Local user',
    );
  }

  /// Same as [buildForHome] but limited to a single room (for per-room export).
  Future<HomeExportData> buildForRoom(
    String homeId,
    String roomId, {
    SeedNameLocalizer? categoryLocalizer,
    SeedNameLocalizer? subcategoryLocalizer,
  }) async {
    final data = await buildForHome(
      homeId,
      categoryLocalizer: categoryLocalizer,
      subcategoryLocalizer: subcategoryLocalizer,
    );
    final rooms =
        data.rooms.where((r) => r.room.id == roomId).toList(growable: false);
    return HomeExportData(
      home: data.home,
      rooms: rooms,
      generatedAt: data.generatedAt,
      userName: data.userName,
    );
  }
}

final inventoryExportRepositoryProvider = Provider<InventoryExportRepository>(
    (ref) => InventoryExportRepository(ref.watch(databaseProvider)));
