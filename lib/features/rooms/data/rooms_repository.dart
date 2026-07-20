import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/daos/rooms_dao.dart';
import '../../../core/errors/validation.dart';
import '../../../core/services/providers.dart';
import '../../../core/utils/id_generator.dart';

class RoomsRepository {
  RoomsRepository(this._dao);

  final RoomsDao _dao;

  Stream<List<Room>> watchByHome(String homeId) => _dao.watchByHome(homeId);
  Stream<List<Room>> watchAll() => _dao.watchAll();
  Stream<Room?> watchById(String id) => _dao.watchById(id);
  Future<Room?> findById(String id) => _dao.findById(id);

  Future<String> save({
    String? id,
    required String homeId,
    required String name,
    String? description,
    String? icon,
    String? color,
    String? floor,
  }) async {
    final now = DateTime.now();
    final cleanName = requireName(name);
    final existing = id == null ? null : await _dao.findById(id);
    final entryId = id ?? generateId();

    await _dao.upsertRoom(RoomsCompanion(
      id: Value(entryId),
      homeId: Value(homeId),
      name: Value(cleanName),
      description: Value(trimmedOrNull(description)),
      icon: Value(trimmedOrNull(icon)),
      color: Value(trimmedOrNull(color)),
      floorOptional: Value(trimmedOrNull(floor)),
      qrCodeValue: Value(AppConstants.roomQrValue(entryId)),
      createdAt: Value(existing?.createdAt ?? now),
      updatedAt: Value(now),
      deletedAt: Value(existing?.deletedAt),
    ));
    return entryId;
  }

  Future<void> delete(String id) => _dao.softDelete(id, DateTime.now());
}

final roomsRepositoryProvider = Provider<RoomsRepository>(
    (ref) => RoomsRepository(ref.watch(roomsDaoProvider)));

final roomsByHomeProvider = StreamProvider.family<List<Room>, String>(
    (ref, homeId) =>
        ref.watch(roomsRepositoryProvider).watchByHome(homeId));

final allRoomsProvider = StreamProvider<List<Room>>(
    (ref) => ref.watch(roomsRepositoryProvider).watchAll());

final roomByIdProvider = StreamProvider.family<Room?, String>(
    (ref, id) => ref.watch(roomsRepositoryProvider).watchById(id));
