import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/daos/homes_dao.dart';
import '../../../core/errors/validation.dart';
import '../../../core/services/providers.dart';
import '../../../core/utils/id_generator.dart';

class HomesRepository {
  HomesRepository(this._dao);

  final HomesDao _dao;

  Stream<List<Home>> watchAll() => _dao.watchAll();
  Stream<Home?> watchById(String id) => _dao.watchById(id);
  Future<Home?> findById(String id) => _dao.findById(id);

  Future<String> save({
    String? id,
    required String name,
    String? description,
    String? address,
    String? icon,
    String? color,
  }) async {
    final now = DateTime.now();
    final cleanName = requireName(name);
    final existing = id == null ? null : await _dao.findById(id);
    final entryId = id ?? generateId();

    await _dao.upsertHome(HomesCompanion(
      id: Value(entryId),
      name: Value(cleanName),
      description: Value(trimmedOrNull(description)),
      addressOptional: Value(trimmedOrNull(address)),
      icon: Value(trimmedOrNull(icon)),
      color: Value(trimmedOrNull(color)),
      createdAt: Value(existing?.createdAt ?? now),
      updatedAt: Value(now),
      deletedAt: Value(existing?.deletedAt),
    ));
    return entryId;
  }

  Future<void> delete(String id) => _dao.softDelete(id, DateTime.now());
}

final homesRepositoryProvider = Provider<HomesRepository>(
    (ref) => HomesRepository(ref.watch(homesDaoProvider)));

final homesListProvider = StreamProvider<List<Home>>(
    (ref) => ref.watch(homesRepositoryProvider).watchAll());

final homeByIdProvider = StreamProvider.family<Home?, String>(
    (ref, id) => ref.watch(homesRepositoryProvider).watchById(id));
