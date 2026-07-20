// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custom_fields_dao.dart';

// ignore_for_file: type=lint
mixin _$CustomFieldsDaoMixin on DatabaseAccessor<AppDatabase> {
  $CustomFieldsTable get customFields => attachedDatabase.customFields;
  $UsersTable get users => attachedDatabase.users;
  $HomesTable get homes => attachedDatabase.homes;
  $RoomsTable get rooms => attachedDatabase.rooms;
  $CategoriesTable get categories => attachedDatabase.categories;
  $SubcategoriesTable get subcategories => attachedDatabase.subcategories;
  $DevicesTable get devices => attachedDatabase.devices;
  $ItemsTable get items => attachedDatabase.items;
  $CustomFieldValuesTable get customFieldValues =>
      attachedDatabase.customFieldValues;
  CustomFieldsDaoManager get managers => CustomFieldsDaoManager(this);
}

class CustomFieldsDaoManager {
  final _$CustomFieldsDaoMixin _db;
  CustomFieldsDaoManager(this._db);
  $$CustomFieldsTableTableManager get customFields =>
      $$CustomFieldsTableTableManager(_db.attachedDatabase, _db.customFields);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db.attachedDatabase, _db.users);
  $$HomesTableTableManager get homes =>
      $$HomesTableTableManager(_db.attachedDatabase, _db.homes);
  $$RoomsTableTableManager get rooms =>
      $$RoomsTableTableManager(_db.attachedDatabase, _db.rooms);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db.attachedDatabase, _db.categories);
  $$SubcategoriesTableTableManager get subcategories =>
      $$SubcategoriesTableTableManager(_db.attachedDatabase, _db.subcategories);
  $$DevicesTableTableManager get devices =>
      $$DevicesTableTableManager(_db.attachedDatabase, _db.devices);
  $$ItemsTableTableManager get items =>
      $$ItemsTableTableManager(_db.attachedDatabase, _db.items);
  $$CustomFieldValuesTableTableManager get customFieldValues =>
      $$CustomFieldValuesTableTableManager(
        _db.attachedDatabase,
        _db.customFieldValues,
      );
}
