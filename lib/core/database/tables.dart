import 'package:drift/drift.dart';

/// Shared columns reused across business entities.
mixin _Timestamps on Table {
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
}

class Users extends Table with _Timestamps {
  TextColumn get id => text()();
  TextColumn get displayName => text()();
  TextColumn get googleAccountEmail => text().nullable()();
  BoolColumn get isPrimaryDeviceOwner =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class Devices extends Table with _Timestamps {
  TextColumn get id => text()();
  TextColumn get deviceName => text()();
  TextColumn get deviceUuid => text().unique()();
  TextColumn get ownerUserId => text().nullable().references(Users, #id)();
  BoolColumn get isPrimaryDevice =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get canPublishSync =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get lastSyncAt => dateTime().nullable()();
  DateTimeColumn get lastSeenAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Homes extends Table with _Timestamps {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get addressOptional => text().nullable()();
  TextColumn get icon => text().nullable()();
  TextColumn get color => text().nullable()();
  TextColumn get createdBy => text().nullable().references(Users, #id)();

  @override
  Set<Column> get primaryKey => {id};
}

class Rooms extends Table with _Timestamps {
  TextColumn get id => text()();
  TextColumn get homeId => text().references(Homes, #id)();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get icon => text().nullable()();
  TextColumn get color => text().nullable()();
  TextColumn get floorOptional => text().nullable()();
  TextColumn get qrCodeValue => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Categories extends Table with _Timestamps {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get icon => text().nullable()();
  TextColumn get color => text().nullable()();
  BoolColumn get isSystemDefault =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class Subcategories extends Table with _Timestamps {
  TextColumn get id => text()();
  TextColumn get categoryId => text().references(Categories, #id)();
  TextColumn get name => text()();
  TextColumn get icon => text().nullable()();
  BoolColumn get isSystemDefault =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class Items extends Table with _Timestamps {
  TextColumn get id => text()();
  TextColumn get homeId => text().references(Homes, #id)();
  TextColumn get roomId => text().references(Rooms, #id)();
  TextColumn get categoryId => text().nullable().references(Categories, #id)();
  TextColumn get subcategoryId =>
      text().nullable().references(Subcategories, #id)();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get brand => text().nullable()();
  TextColumn get model => text().nullable()();
  TextColumn get serialNumber => text().nullable()();
  TextColumn get barcode => text().nullable()();
  TextColumn get icon => text().nullable()();
  TextColumn get color => text().nullable()();
  IntColumn get quantity => integer().withDefault(const Constant(1))();
  TextColumn get condition => text().nullable()();
  TextColumn get material => text().nullable()();
  DateTimeColumn get purchaseDate => dateTime().nullable()();
  RealColumn get purchasePrice => real().nullable()();
  RealColumn get estimatedValue => real().nullable()();
  DateTimeColumn get warrantyUntil => dateTime().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get qrCodeValue => text().nullable()();
  TextColumn get createdBy => text().nullable().references(Users, #id)();
  TextColumn get updatedBy => text().nullable().references(Users, #id)();
  TextColumn get deviceId => text().nullable().references(Devices, #id)();

  @override
  Set<Column> get primaryKey => {id};
}

class CustomFields extends Table with _Timestamps {
  TextColumn get id => text()();
  TextColumn get scopeType => text()();
  TextColumn get scopeId => text().nullable()();
  TextColumn get name => text()();
  TextColumn get fieldType => text()();
  BoolColumn get isRequired =>
      boolean().withDefault(const Constant(false))();
  TextColumn get defaultValue => text().nullable()();
  TextColumn get optionsJson => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

class CustomFieldValues extends Table with _Timestamps {
  TextColumn get id => text()();
  TextColumn get itemId => text().references(Items, #id)();
  TextColumn get customFieldId => text().references(CustomFields, #id)();
  TextColumn get valueText => text().nullable()();
  RealColumn get valueNumber => real().nullable()();
  DateTimeColumn get valueDate => dateTime().nullable()();
  TextColumn get valueJson => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {itemId, customFieldId}
      ];
}

/// Photos attached to an item (max 5 enforced at application level).
class ItemPhotos extends Table with _Timestamps {
  TextColumn get id => text()();
  TextColumn get itemId => text().references(Items, #id)();

  /// Path relative to the HomeVault storage root (not an external picker path).
  TextColumn get filePath => text()();
  TextColumn get fileName => text()();
  TextColumn get mimeType => text().nullable()();
  IntColumn get fileSize => integer().nullable()();
  IntColumn get width => integer().nullable()();
  IntColumn get height => integer().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// A single main attachment per item (one active row enforced at app level).
class ItemAttachments extends Table with _Timestamps {
  TextColumn get id => text()();
  TextColumn get itemId => text().references(Items, #id)();

  /// Path relative to the HomeVault storage root.
  TextColumn get filePath => text()();
  TextColumn get originalFileName => text()();
  TextColumn get storedFileName => text()();
  TextColumn get mimeType => text().nullable()();
  IntColumn get fileSize => integer().nullable()();
  TextColumn get attachmentType => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Single-row local synchronization state (Phase 11). Not synced/exported.
class SyncState extends Table {
  TextColumn get id => text()();
  DateTimeColumn get lastLocalChangeAt => dateTime().nullable()();
  DateTimeColumn get lastBackupCreatedAt => dateTime().nullable()();
  DateTimeColumn get lastSyncAttemptAt => dateTime().nullable()();
  DateTimeColumn get lastSuccessfulSyncAt => dateTime().nullable()();
  TextColumn get lastSyncError => text().nullable()();
  BoolColumn get pendingChanges =>
      boolean().withDefault(const Constant(false))();
  TextColumn get deviceId => text().nullable()();
  BoolColumn get canPublishSync =>
      boolean().withDefault(const Constant(false))();
  TextColumn get syncMode => text().withDefault(const Constant('manual'))();
  TextColumn get configuredFolderUri => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// History of created backups (Phase 9/12). Local bookkeeping only.
class BackupRecords extends Table {
  TextColumn get id => text()();
  TextColumn get backupType => text()();
  TextColumn get backupScope => text()();
  TextColumn get filePath => text()();
  TextColumn get fileName => text()();
  IntColumn get fileSize => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  TextColumn get status => text()();
  TextColumn get errorMessage => text().nullable()();
  BoolColumn get isSnapshot =>
      boolean().withDefault(const Constant(false))();
  TextColumn get manifestJson => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
