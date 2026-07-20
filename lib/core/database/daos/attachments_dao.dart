import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'attachments_dao.g.dart';

@DriftAccessor(tables: [ItemAttachments])
class AttachmentsDao extends DatabaseAccessor<AppDatabase>
    with _$AttachmentsDaoMixin {
  AttachmentsDao(super.db);

  Stream<ItemAttachment?> watchForItem(String itemId) {
    return (select(itemAttachments)
          ..where((a) => a.itemId.equals(itemId) & a.deletedAt.isNull())
          ..orderBy([
            (a) => OrderingTerm(
                expression: a.updatedAt, mode: OrderingMode.desc),
          ])
          ..limit(1))
        .watchSingleOrNull();
  }

  Future<ItemAttachment?> findActiveForItem(String itemId) {
    return (select(itemAttachments)
          ..where((a) => a.itemId.equals(itemId) & a.deletedAt.isNull())
          ..orderBy([
            (a) => OrderingTerm(
                expression: a.updatedAt, mode: OrderingMode.desc),
          ])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<ItemAttachment?> findById(String id) {
    return (select(itemAttachments)..where((a) => a.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> insertAttachment(ItemAttachmentsCompanion entry) {
    return into(itemAttachments).insert(entry);
  }

  Future<void> softDelete(String id, DateTime now) {
    return (update(itemAttachments)..where((a) => a.id.equals(id))).write(
      ItemAttachmentsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  /// All active attachments across all items (for dashboard metrics).
  Future<List<ItemAttachment>> listAllActive() {
    return (select(itemAttachments)..where((a) => a.deletedAt.isNull())).get();
  }

  Stream<List<ItemAttachment>> watchAllActive() {
    return (select(itemAttachments)..where((a) => a.deletedAt.isNull()))
        .watch();
  }
}
