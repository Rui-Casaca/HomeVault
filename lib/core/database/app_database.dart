import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../app/constants/app_constants.dart';
import '../../features/vehicles/vehicle_seed.dart';
import 'daos/attachments_dao.dart';
import 'daos/backup_records_dao.dart';
import 'daos/categories_dao.dart';
import 'daos/custom_fields_dao.dart';
import 'daos/homes_dao.dart';
import 'daos/items_dao.dart';
import 'daos/photos_dao.dart';
import 'daos/rooms_dao.dart';
import 'daos/sync_dao.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Users,
    Devices,
    Homes,
    Rooms,
    Categories,
    Subcategories,
    Items,
    CustomFields,
    CustomFieldValues,
    ItemPhotos,
    ItemAttachments,
    SyncState,
    BackupRecords,
  ],
  daos: [
    HomesDao,
    RoomsDao,
    CategoriesDao,
    ItemsDao,
    CustomFieldsDao,
    PhotosDao,
    AttachmentsDao,
    SyncDao,
    BackupRecordsDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedDefaults();
        },
        onUpgrade: (m, from, to) async {
          // v1 -> v2: photos & attachments (Phase 5). Additive, non-destructive.
          if (from < 2) {
            await m.createTable(itemPhotos);
            await m.createTable(itemAttachments);
          }
          // v2 -> v3: sync state & backup history (Phases 11/12). Additive.
          if (from < 3) {
            await m.createTable(syncState);
            await m.createTable(backupRecords);
          }
          // v3 -> v4: per-item material (additive, non-destructive).
          if (from < 4) {
            await m.addColumn(items, items.material);
          }
          // v4 -> v5: icon/color customization + built-in Vehicles category.
          // All additive; existing rows keep NULL for the new columns.
          if (from < 5) {
            await m.addColumn(rooms, rooms.color);
            await m.addColumn(items, items.icon);
            await m.addColumn(items, items.color);
          }
          // v5 -> v6: built-in vehicle subcategories + refreshed fuel options.
          // _seedVehicleCategory is idempotent, so it also (re)creates the
          // Vehicles category/fields for databases upgrading straight from v4.
          if (from < 6) {
            await _seedVehicleCategory();
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: AppConstants.databaseName);
  }

  /// Writes a transactionally-consistent copy of the live database to [path]
  /// using SQLite `VACUUM INTO`. Safe to call while the database is open and
  /// avoids WAL/SHM inconsistencies of a raw file copy.
  Future<void> vacuumInto(String path) async {
    final escaped = path.replaceAll("'", "''");
    await customStatement("VACUUM INTO '$escaped'");
  }

  Future<void> _seedDefaults() async {
    const uuid = Uuid();
    final now = DateTime.now();

    // categoryName -> list of subcategory names
    const seed = <String, List<String>>{
      'Furniture': ['Sofa', 'Table', 'Chair', 'Bed', 'Wardrobe'],
      'Appliances': [
        'Refrigerator',
        'Washing Machine',
        'Dishwasher',
        'Microwave',
        'Coffee Machine'
      ],
      'Electronics': [
        'Television',
        'Computer',
        'Router',
        'Console',
        'Speaker'
      ],
      'Tools': [
        'Drill',
        'Screwdriver',
        'Hammer',
        'Saw',
        'Measuring Tool'
      ],
      'Decoration': [],
      'Kitchen': [],
      'Clothing and Textiles': [],
      'Documents': [],
      'Garden': [],
      'Sports Equipment': [],
      'Toys': [],
      'Other': [],
    };

    await batch((b) {
      seed.forEach((categoryName, subs) {
        final categoryId = uuid.v4();
        b.insert(
          categories,
          CategoriesCompanion.insert(
            id: categoryId,
            name: categoryName,
            isSystemDefault: const Value(true),
            createdAt: now,
            updatedAt: now,
          ),
        );
        for (final subName in subs) {
          b.insert(
            subcategories,
            SubcategoriesCompanion.insert(
              id: uuid.v4(),
              categoryId: categoryId,
              name: subName,
              isSystemDefault: const Value(true),
              createdAt: now,
              updatedAt: now,
            ),
          );
        }
      });
    });

    await _seedVehicleCategory();
  }

  /// Seeds the built-in "Vehicles" category and its custom fields. Idempotent
  /// (insert-or-ignore on fixed IDs) so it is safe to run on fresh installs and
  /// when upgrading existing databases.
  Future<void> _seedVehicleCategory() async {
    final now = DateTime.now();
    await batch((b) {
      b.insert(
        categories,
        CategoriesCompanion.insert(
          id: VehicleSeed.categoryId,
          name: VehicleSeed.categoryName,
          icon: const Value(VehicleSeed.categoryIcon),
          color: const Value(VehicleSeed.categoryColor),
          isSystemDefault: const Value(true),
          createdAt: now,
          updatedAt: now,
        ),
        mode: InsertMode.insertOrIgnore,
      );
      var order = 0;
      for (final f in VehicleSeed.fields) {
        b.insert(
          customFields,
          CustomFieldsCompanion.insert(
            id: f.id,
            scopeType: 'category',
            scopeId: const Value(VehicleSeed.categoryId),
            name: f.name,
            fieldType: f.type,
            sortOrder: Value(order++),
            optionsJson: f.options == null
                ? const Value.absent()
                : Value(jsonEncode(f.options)),
            createdAt: now,
            updatedAt: now,
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
      for (final s in VehicleSeed.subcategories) {
        b.insert(
          subcategories,
          SubcategoriesCompanion.insert(
            id: s.id,
            categoryId: VehicleSeed.categoryId,
            name: s.name,
            isSystemDefault: const Value(true),
            createdAt: now,
            updatedAt: now,
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });

    // Refresh the fuel option list for databases seeded by an older version
    // (insert-or-ignore above never updates an existing field row).
    await (update(customFields)
          ..where((t) => t.id.equals(VehicleSeed.fieldFuel)))
        .write(
      CustomFieldsCompanion(
        optionsJson: Value(jsonEncode(VehicleSeed.fuelOptions)),
        updatedAt: Value(now),
      ),
    );
  }

  /// Lightweight database info for the settings screen.
  Future<int> tableCount() async {
    final result = await customSelect(
      "SELECT count(*) AS c FROM sqlite_master WHERE type = 'table'",
    ).getSingle();
    return result.read<int>('c');
  }
}
