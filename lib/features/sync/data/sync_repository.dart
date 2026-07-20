import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/daos/sync_dao.dart';
import '../../../core/services/providers.dart';
import '../../../core/utils/id_generator.dart';
import 'sync_models.dart';

/// Reads and updates the single local sync-state row, and infers pending
/// changes from entity `updatedAt` timestamps (no invasive repository hooks).
class SyncRepository {
  SyncRepository(this._db, this._dao);

  final AppDatabase _db;
  final SyncDao _dao;

  Future<SyncStateData> _ensureState() async {
    final existing = await _dao.getState();
    if (existing != null) return existing;
    final now = DateTime.now();
    await _dao.upsert(SyncStateCompanion(
      id: const Value(kSyncStateId),
      deviceId: Value(generateId()),
      createdAt: Value(now),
      updatedAt: Value(now),
    ));
    return (await _dao.getState())!;
  }

  /// The most recent change timestamp across all business tables.
  Future<DateTime?> _latestChange() async {
    DateTime? latest;
    void consider(DateTime? value) {
      if (value == null) return;
      if (latest == null || value.isAfter(latest!)) latest = value;
    }

    consider(await _maxUpdated(_db.homes, _db.homes.updatedAt));
    consider(await _maxUpdated(_db.rooms, _db.rooms.updatedAt));
    consider(await _maxUpdated(_db.categories, _db.categories.updatedAt));
    consider(
        await _maxUpdated(_db.subcategories, _db.subcategories.updatedAt));
    consider(await _maxUpdated(_db.items, _db.items.updatedAt));
    consider(await _maxUpdated(_db.customFields, _db.customFields.updatedAt));
    consider(await _maxUpdated(
        _db.customFieldValues, _db.customFieldValues.updatedAt));
    consider(await _maxUpdated(_db.itemPhotos, _db.itemPhotos.updatedAt));
    consider(
        await _maxUpdated(_db.itemAttachments, _db.itemAttachments.updatedAt));
    return latest;
  }

  Future<DateTime?> _maxUpdated(
      TableInfo table, GeneratedColumn<DateTime> column) async {
    final max = column.max();
    final query = _db.selectOnly(table)..addColumns([max]);
    final row = await query.getSingleOrNull();
    return row?.read(max);
  }

  Future<bool> _computePending(SyncStateData state) async {
    final latest = await _latestChange();
    if (latest == null) return false;
    final lastBackup = state.lastBackupCreatedAt;
    if (lastBackup == null) return true;
    return latest.isAfter(lastBackup);
  }

  /// Emits a fresh [SyncSnapshot] whenever the sync state row changes.
  Stream<SyncSnapshot> watch() async* {
    await _ensureState();
    yield* _dao.watchState().asyncMap((state) async {
      final s = state ?? await _ensureState();
      final pending = await _computePending(s);
      return SyncSnapshot(
        status: _statusFor(s, pending),
        pendingChanges: pending,
        canPublish: s.canPublishSync,
        lastBackupCreatedAt: s.lastBackupCreatedAt,
        lastSuccessfulSyncAt: s.lastSuccessfulSyncAt,
        lastSyncAttemptAt: s.lastSyncAttemptAt,
        lastSyncError: s.lastSyncError,
        deviceId: s.deviceId,
      );
    });
  }

  SyncStatus _statusFor(SyncStateData state, bool pending) {
    if (state.lastSyncError != null && state.lastSyncError!.isNotEmpty) {
      return SyncStatus.error;
    }
    if (pending) return SyncStatus.pending;
    if (state.lastBackupCreatedAt != null) return SyncStatus.updated;
    return SyncStatus.manual;
  }

  Future<void> setPublisher(bool enabled) async {
    final state = await _ensureState();
    await _dao.upsert(SyncStateCompanion(
      id: const Value(kSyncStateId),
      canPublishSync: Value(enabled),
      createdAt: Value(state.createdAt),
      updatedAt: Value(DateTime.now()),
    ));
  }

  Future<void> recordSyncResult({String? error}) async {
    final state = await _ensureState();
    final now = DateTime.now();
    await _dao.upsert(SyncStateCompanion(
      id: const Value(kSyncStateId),
      lastSyncAttemptAt: Value(now),
      lastSuccessfulSyncAt:
          error == null ? Value(now) : Value(state.lastSuccessfulSyncAt),
      lastSyncError: Value(error),
      createdAt: Value(state.createdAt),
      updatedAt: Value(now),
    ));
  }

  /// Clears a sticky sync error without recording a successful publish, used
  /// after a successful read-only remote refresh.
  Future<void> clearSyncError() async {
    final state = await _ensureState();
    if (state.lastSyncError == null || state.lastSyncError!.isEmpty) return;
    await _dao.upsert(SyncStateCompanion(
      id: const Value(kSyncStateId),
      lastSyncError: const Value(null),
      createdAt: Value(state.createdAt),
      updatedAt: Value(DateTime.now()),
    ));
  }

  Future<SyncSnapshot> current() async {
    final state = await _ensureState();
    final pending = await _computePending(state);
    return SyncSnapshot(
      status: _statusFor(state, pending),
      pendingChanges: pending,
      canPublish: state.canPublishSync,
      lastBackupCreatedAt: state.lastBackupCreatedAt,
      lastSuccessfulSyncAt: state.lastSuccessfulSyncAt,
      lastSyncAttemptAt: state.lastSyncAttemptAt,
      lastSyncError: state.lastSyncError,
      deviceId: state.deviceId,
    );
  }
}

final syncRepositoryProvider = Provider<SyncRepository>((ref) =>
    SyncRepository(ref.watch(databaseProvider), ref.watch(syncDaoProvider)));

final syncSnapshotProvider = StreamProvider<SyncSnapshot>(
    (ref) => ref.watch(syncRepositoryProvider).watch());
