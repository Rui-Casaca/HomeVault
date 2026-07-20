import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/daos/photos_dao.dart';
import '../../../core/services/file_storage_service.dart';
import '../../../core/services/providers.dart';
import '../../../core/utils/id_generator.dart';

/// Raised when an operation would exceed the per-item photo limit.
class PhotoLimitException implements Exception {
  const PhotoLimitException(this.max);
  final int max;
  @override
  String toString() => 'Maximum of $max photos per item reached.';
}

class ItemPhotosRepository {
  ItemPhotosRepository(this._dao, this._storage);

  final PhotosDao _dao;
  final HomeVaultFileStorageService _storage;

  Stream<List<ItemPhoto>> watchForItem(String itemId) =>
      _dao.watchForItem(itemId);

  Future<File> resolveFile(ItemPhoto photo) => _storage.resolve(photo.filePath);

  /// Copies [source] into private storage and inserts a photo row.
  /// Throws [PhotoLimitException] when the item already has the max photos.
  Future<void> addPhoto({
    required String itemId,
    required File source,
  }) async {
    final existing = await _dao.listForItem(itemId);
    if (existing.length >= AppConstants.maxPhotosPerItem) {
      throw const PhotoLimitException(AppConstants.maxPhotosPerItem);
    }

    final stored = await _storage.savePhoto(itemId: itemId, source: source);
    final now = DateTime.now();
    final nextSort =
        existing.isEmpty ? 0 : existing.last.sortOrder + 1;

    await _dao.insertPhoto(ItemPhotosCompanion(
      id: Value(generateId()),
      itemId: Value(itemId),
      filePath: Value(stored.relativePath),
      fileName: Value(stored.fileName),
      mimeType: const Value('image/jpeg'),
      fileSize: Value(stored.fileSize),
      width: Value(stored.width),
      height: Value(stored.height),
      sortOrder: Value(nextSort),
      createdAt: Value(now),
      updatedAt: Value(now),
    ));
  }

  /// Soft-deletes the DB row and removes the physical file (best effort).
  Future<void> removePhoto(ItemPhoto photo) async {
    await _dao.softDelete(photo.id, DateTime.now());
    await _storage.deleteRelative(photo.filePath);
  }
}

final itemPhotosRepositoryProvider = Provider<ItemPhotosRepository>(
  (ref) => ItemPhotosRepository(
    ref.watch(photosDaoProvider),
    ref.watch(fileStorageServiceProvider),
  ),
);

final itemPhotosProvider =
    StreamProvider.family<List<ItemPhoto>, String>((ref, itemId) {
  return ref.watch(itemPhotosRepositoryProvider).watchForItem(itemId);
});

/// All active photos (dashboard metrics).
final allPhotosProvider = StreamProvider<List<ItemPhoto>>(
    (ref) => ref.watch(photosDaoProvider).watchAllActive());
