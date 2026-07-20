// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'homes_dao.dart';

// ignore_for_file: type=lint
mixin _$HomesDaoMixin on DatabaseAccessor<AppDatabase> {
  $UsersTable get users => attachedDatabase.users;
  $HomesTable get homes => attachedDatabase.homes;
  HomesDaoManager get managers => HomesDaoManager(this);
}

class HomesDaoManager {
  final _$HomesDaoMixin _db;
  HomesDaoManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db.attachedDatabase, _db.users);
  $$HomesTableTableManager get homes =>
      $$HomesTableTableManager(_db.attachedDatabase, _db.homes);
}
