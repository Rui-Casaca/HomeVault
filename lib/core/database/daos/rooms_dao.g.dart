// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rooms_dao.dart';

// ignore_for_file: type=lint
mixin _$RoomsDaoMixin on DatabaseAccessor<AppDatabase> {
  $UsersTable get users => attachedDatabase.users;
  $HomesTable get homes => attachedDatabase.homes;
  $RoomsTable get rooms => attachedDatabase.rooms;
  RoomsDaoManager get managers => RoomsDaoManager(this);
}

class RoomsDaoManager {
  final _$RoomsDaoMixin _db;
  RoomsDaoManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db.attachedDatabase, _db.users);
  $$HomesTableTableManager get homes =>
      $$HomesTableTableManager(_db.attachedDatabase, _db.homes);
  $$RoomsTableTableManager get rooms =>
      $$RoomsTableTableManager(_db.attachedDatabase, _db.rooms);
}
