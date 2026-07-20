import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/daos/attachments_dao.dart';
import '../../../core/services/file_storage_service.dart';
import '../../../core/services/providers.dart';
import '../../../core/utils/id_generator.dart';

class ItemAttachmentsRepository {
  ItemAttachmentsRepository(this._dao, this._storage);

  final AttachmentsDao _dao;
  final HomeVaultFileStorageService _storage;

  Stream<ItemAttachment?> watchForItem(String itemId) =>
      _dao.watchForItem(itemId);

  Future<File> resolveFile(ItemAttachment attachment) =>
      _storage.resolve(attachment.filePath);

  /// Adds or replaces the single active attachment for an item.
  /// Any previous active attachment is soft-deleted and its file removed.
  Future<void> setAttachment({
    required String itemId,
    required File source,
    required String originalFileName,
    String? mimeType,
    String? attachmentType,
  }) async {
    final previous = await _dao.findActiveForItem(itemId);

    final stored = await _storage.saveAttachment(
      itemId: itemId,
      source: source,
      originalFileName: originalFileName,
    );
    final now = DateTime.now();

    await _dao.insertAttachment(ItemAttachmentsCompanion(
      id: Value(generateId()),
      itemId: Value(itemId),
      filePath: Value(stored.relativePath),
      originalFileName: Value(originalFileName),
      storedFileName: Value(stored.fileName),
      mimeType: Value(mimeType),
      fileSize: Value(stored.fileSize),
      attachmentType: Value(attachmentType),
      createdAt: Value(now),
      updatedAt: Value(now),
    ));

    if (previous != null) {
      await _dao.softDelete(previous.id, now);
      await _storage.deleteRelative(previous.filePath);
    }
  }

  Future<void> removeAttachment(ItemAttachment attachment) async {
    await _dao.softDelete(attachment.id, DateTime.now());
    await _storage.deleteRelative(attachment.filePath);
  }
}

final itemAttachmentsRepositoryProvider = Provider<ItemAttachmentsRepository>(
  (ref) => ItemAttachmentsRepository(
    ref.watch(attachmentsDaoProvider),
    ref.watch(fileStorageServiceProvider),
  ),
);

final itemAttachmentProvider =
    StreamProvider.family<ItemAttachment?, String>((ref, itemId) {
  return ref.watch(itemAttachmentsRepositoryProvider).watchForItem(itemId);
});

/// All active attachments (dashboard metrics).
final allAttachmentsProvider = StreamProvider<List<ItemAttachment>>(
    (ref) => ref.watch(attachmentsDaoProvider).watchAllActive());
