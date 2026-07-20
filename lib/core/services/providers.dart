import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../database/app_database.dart';
import '../database/daos/attachments_dao.dart';
import '../database/daos/backup_records_dao.dart';
import '../database/daos/categories_dao.dart';
import '../database/daos/custom_fields_dao.dart';
import '../database/daos/homes_dao.dart';
import '../database/daos/items_dao.dart';
import '../database/daos/photos_dao.dart';
import '../database/daos/rooms_dao.dart';
import '../database/daos/sync_dao.dart';
import 'file_storage_service.dart';
import 'media_picker_service.dart';

/// Single database instance for the whole app.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final homesDaoProvider =
    Provider<HomesDao>((ref) => ref.watch(databaseProvider).homesDao);
final roomsDaoProvider =
    Provider<RoomsDao>((ref) => ref.watch(databaseProvider).roomsDao);
final categoriesDaoProvider =
    Provider<CategoriesDao>((ref) => ref.watch(databaseProvider).categoriesDao);
final itemsDaoProvider =
    Provider<ItemsDao>((ref) => ref.watch(databaseProvider).itemsDao);
final customFieldsDaoProvider = Provider<CustomFieldsDao>(
    (ref) => ref.watch(databaseProvider).customFieldsDao);
final photosDaoProvider =
    Provider<PhotosDao>((ref) => ref.watch(databaseProvider).photosDao);
final attachmentsDaoProvider = Provider<AttachmentsDao>(
    (ref) => ref.watch(databaseProvider).attachmentsDao);
final syncDaoProvider =
    Provider<SyncDao>((ref) => ref.watch(databaseProvider).syncDao);
final backupRecordsDaoProvider = Provider<BackupRecordsDao>(
    (ref) => ref.watch(databaseProvider).backupRecordsDao);

/// App theme mode, toggleable from Settings.
final themeModeProvider =
    StateProvider<ThemeMode>((ref) => ThemeMode.system);

/// Shared file storage service for photos, attachments and exports.
final fileStorageServiceProvider =
    Provider<HomeVaultFileStorageService>((ref) => HomeVaultFileStorageService());

/// Shared media picker (camera/gallery/files).
final mediaPickerServiceProvider =
    Provider<MediaPickerService>((ref) => MediaPickerService());
