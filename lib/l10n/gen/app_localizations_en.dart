// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonClose => 'Close';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonRemove => 'Remove';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get commonOk => 'OK';

  @override
  String get commonDone => 'Done';

  @override
  String get commonError => 'Error';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonNever => 'never';

  @override
  String get commonOn => 'On';

  @override
  String get commonOff => 'Off';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonBack => 'Back';

  @override
  String get commonNext => 'Next';

  @override
  String get commonSkip => 'Skip';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonShare => 'Share';

  @override
  String get commonOpen => 'Open';

  @override
  String get commonRename => 'Rename';

  @override
  String get commonRefresh => 'Refresh';

  @override
  String get commonNotConfigured => 'Not configured';

  @override
  String get commonStored => 'Stored';

  @override
  String get commonNone => 'None';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navHomes => 'Homes';

  @override
  String get navSearch => 'Search';

  @override
  String get navSettings => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsThemeSystem => 'System default';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'System default';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguagePortuguese => 'Português (Portugal)';

  @override
  String get settingsCurrency => 'Currency';

  @override
  String get settingsCurrencySubtitle =>
      'Used for item values, dashboard totals and exports';

  @override
  String get settingsCurrencySelectTitle => 'Select currency';

  @override
  String get settingsSectionData => 'Data';

  @override
  String get settingsManageCategories => 'Manage categories';

  @override
  String get settingsDatabase => 'Database';

  @override
  String get settingsDatabaseLocal => 'Local SQLite (Drift)';

  @override
  String settingsDatabaseTables(int count) {
    return 'Local SQLite · $count tables';
  }

  @override
  String get settingsExportExcel => 'Export to Excel';

  @override
  String get settingsExportExcelSubtitle =>
      'Export a home to a formatted .xlsx file';

  @override
  String get settingsScanQr => 'Scan QR code';

  @override
  String get settingsScanQrSubtitle => 'Open an item or room from its QR code';

  @override
  String get settingsSectionBackupSync => 'Backup & sync';

  @override
  String get settingsBackupRestore => 'Backup and restore';

  @override
  String get settingsBackupRestoreSubtitle =>
      'Encrypted backups, restore and sync';

  @override
  String get settingsAutomaticBackups => 'Automatic backups';

  @override
  String get settingsAutomaticBackupsSubtitle =>
      'Background encrypted backups and key storage';

  @override
  String get settingsDriveSync => 'Google Drive sync';

  @override
  String get settingsDriveSyncSubtitle =>
      'Connect Drive to upload/restore backups';

  @override
  String get settingsSectionSecurity => 'Security';

  @override
  String get settingsSecurity => 'Security';

  @override
  String get settingsSecuritySubtitle => 'App lock, PIN and biometric unlock';

  @override
  String get settingsSectionAppStatus => 'App status';

  @override
  String get settingsAppVersion => 'App version';

  @override
  String get settingsDatabaseSchema => 'Database schema';

  @override
  String settingsSchemaVersion(Object version) {
    return 'Version $version';
  }

  @override
  String get settingsBackupFormat => 'Backup format';

  @override
  String settingsBackupFormatVersion(Object version) {
    return 'Version $version';
  }

  @override
  String get settingsSectionHelpAbout => 'Help & about';

  @override
  String get settingsAbout => 'About HomeVault';

  @override
  String get settingsAboutSubtitle => 'Privacy summary and what HomeVault does';

  @override
  String get settingsHelpSupport => 'Help & support';

  @override
  String get settingsHelpSupportSubtitle =>
      'Setup, security and troubleshooting guides';

  @override
  String get settingsHelpDialogContent =>
      'HomeVault ships with step-by-step guides in the project\'s docs/ folder:\n\n• Google Drive setup and OAuth\n• Privacy and security notes\n• Secure backup key and automation\n• Troubleshooting Drive sync\n• Release build, signing and device testing\n\nFor live Drive status, open Google Drive sync → Diagnostics.';

  @override
  String get settingsBackupSyncStatus => 'Backup & sync status';

  @override
  String get settingsStatusAutomaticBackups => 'Automatic backups';

  @override
  String get settingsStatusBackupKey => 'Backup key';

  @override
  String get settingsStatusLastBackup => 'Last automatic backup';

  @override
  String get settingsStatusLastSync => 'Last automatic sync';

  @override
  String get conditionNew => 'New';

  @override
  String get conditionGood => 'Good';

  @override
  String get conditionUsed => 'Used';

  @override
  String get conditionNeedsRepair => 'Needs repair';

  @override
  String get conditionDamaged => 'Damaged';

  @override
  String get conditionUnknown => 'Unknown';

  @override
  String get fieldTypeText => 'Text';

  @override
  String get fieldTypeLongText => 'Long text';

  @override
  String get fieldTypeInteger => 'Integer';

  @override
  String get fieldTypeDecimal => 'Decimal';

  @override
  String get fieldTypeCurrency => 'Currency';

  @override
  String get fieldTypeDate => 'Date';

  @override
  String get fieldTypeBoolean => 'Yes / No';

  @override
  String get fieldTypeSingleSelect => 'Single select';

  @override
  String get fieldTypeMultiSelect => 'Multi select';

  @override
  String get fieldTypeBarcode => 'Barcode';

  @override
  String get fieldTypeUrl => 'URL';

  @override
  String get fieldTypeDimensions => 'Dimensions';

  @override
  String get fieldTypeWeight => 'Weight';

  @override
  String get backupConfirmStoreKeyReason => 'Confirm to store a backup key';

  @override
  String get backupPasswordTitle => 'Backup password';

  @override
  String get backupStoreKeyMessage =>
      'Enter the password used to encrypt your backups. HomeVault will store only an encrypted KEY (never the password) so automatic backups can run. Use the same password you use for manual backups and Drive sync.';

  @override
  String get backupKeyStoredSecurely => 'Backup key stored securely.';

  @override
  String get backupCouldNotStoreKey => 'Could not store the backup key.';

  @override
  String get backupConfirmRemoveStoredKeyReason =>
      'Confirm to remove the stored backup key';

  @override
  String get backupRemoveStoredKeyTitle => 'Remove stored backup key?';

  @override
  String get backupRemoveStoredKeyMessage =>
      'Automatic and background backups will stop until you store a key again. Your existing backups and inventory are NOT deleted.';

  @override
  String get backupStoredKeyRemoved => 'Stored backup key removed.';

  @override
  String get backupAutoSyncDriveFailedStatus =>
      'Automatic Drive sync did not complete. Open Google Drive to sync manually.';

  @override
  String get backupRunningTestBackup => 'Running test backup…';

  @override
  String get backupTestNotCreated =>
      'Test backup not created: no usable key, or a backup is already running. Try again in a moment.';

  @override
  String get backupTestSkippedStatus =>
      'Test backup skipped: no usable key or backup already running.';

  @override
  String get backupTestCreated => 'Test backup created successfully.';

  @override
  String get backupTestFailed => 'Test backup failed.';

  @override
  String get backupTestFailedStatus => 'Test backup failed.';

  @override
  String get backupConfirmCreateReason => 'Confirm to create a backup';

  @override
  String get backupSetPasswordTitle => 'Set backup password';

  @override
  String get backupCreatePasswordMessage =>
      'This password encrypts your backup. If you lose it, the backup cannot be recovered.';

  @override
  String backupCreateFailed(String error) {
    return 'Backup failed: $error';
  }

  @override
  String backupCreated(int itemsCount) {
    return 'Backup created: $itemsCount items';
  }

  @override
  String backupShareFailed(String error) {
    return 'Share failed: $error';
  }

  @override
  String get backupDeleteTitle => 'Delete backup?';

  @override
  String get backupDeleted => 'Backup deleted';

  @override
  String backupDeleteFailed(String error) {
    return 'Delete failed: $error';
  }

  @override
  String get backupConfirmInspectReason => 'Confirm to inspect this backup';

  @override
  String backupReadFailed(String error) {
    return 'Could not read backup: $error';
  }

  @override
  String get backupConfirmRestoreReason => 'Confirm to restore a backup';

  @override
  String get backupReplaceAllDataTitle => 'Replace all data?';

  @override
  String get backupReplaceAllDataMessage =>
      'This replaces ALL current data with the backup. A safety backup of your current data is created first. The app will apply the restore on the next launch.';

  @override
  String get backupReplaceAction => 'Replace';

  @override
  String backupRestoreFailed(String error) {
    return 'Restore failed: $error';
  }

  @override
  String get backupRestartRequiredTitle => 'Restart required';

  @override
  String get backupRestartRequiredMessage =>
      'The backup will be applied next time you open HomeVault. Please close and reopen the app.';

  @override
  String backupMergeFailed(String error) {
    return 'Merge failed: $error';
  }

  @override
  String get backupImportCompleteTitle => 'Import complete';

  @override
  String backupImportCompleteSummary(
    int itemsImported,
    int homesImported,
    int roomsImported,
    int duplicatesSkipped,
    int duplicatesReplaced,
    int photosRestored,
    int attachmentsRestored,
    int warningsCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      warningsCount,
      locale: localeName,
      other: '\n\n$warningsCount warnings.',
      one: '\n\n1 warning.',
      zero: '',
    );
    return 'Items imported: $itemsImported\nHomes: $homesImported  Rooms: $roomsImported\nDuplicates skipped: $duplicatesSkipped\nDuplicates replaced: $duplicatesReplaced\nPhotos: $photosRestored  Attachments: $attachmentsRestored$_temp0';
  }

  @override
  String get backupEnterPasswordTitle => 'Enter backup password';

  @override
  String get backupEnterPasswordMessage =>
      'Enter the password used to create this backup.';

  @override
  String get backupChooseImportModeTitle =>
      'How should this backup be applied?';

  @override
  String get backupReplaceAllData => 'Replace all data';

  @override
  String get backupReplaceAllDataSubtitle =>
      'Wipe current data and restore the backup';

  @override
  String get backupMergeIntoCurrentData => 'Merge into current data';

  @override
  String get backupMergeIntoCurrentDataSubtitle =>
      'Add new records, handle duplicates';

  @override
  String get backupChooseDuplicateStrategyTitle =>
      'When an item already exists…';

  @override
  String get backupSkipDuplicatesSafest => 'Skip duplicates (safest)';

  @override
  String get backupKeepBoth => 'Keep both';

  @override
  String get backupReplaceWithImported => 'Replace with imported';

  @override
  String get backupReplaceWithImportedSubtitle => 'Overwrites existing items';

  @override
  String get backupKeepMostRecentlyUpdated => 'Keep most recently updated';

  @override
  String get backupDetailsTitle => 'Backup details';

  @override
  String get backupTypeLabel => 'Type';

  @override
  String get backupCreatedLabel => 'Created';

  @override
  String get backupSchemaVersionLabel => 'Schema version';

  @override
  String get backupHomesLabel => 'Homes';

  @override
  String get backupRoomsLabel => 'Rooms';

  @override
  String get backupItemsLabel => 'Items';

  @override
  String get backupPhotosLabel => 'Photos';

  @override
  String get backupAttachmentsLabel => 'Attachments';

  @override
  String get backupEncryptionLabel => 'Encryption';

  @override
  String get backupAutomaticBackupsTitle => 'Automatic backups';

  @override
  String get backupStatusSection => 'Status';

  @override
  String backupStatusError(String error) {
    return 'Status error: $error';
  }

  @override
  String backupKeyError(String error) {
    return 'Key error: $error';
  }

  @override
  String get backupSecureBackupKeySection => 'Secure backup key';

  @override
  String get backupBackgroundBackupsSection => 'Background backups';

  @override
  String backupSettingsError(String error) {
    return 'Settings error: $error';
  }

  @override
  String get backupTestSection => 'Test';

  @override
  String get backupRunTestNow => 'Run test backup now';

  @override
  String get backupTestNowSubtitle =>
      'Creates an encrypted snapshot using the stored key';

  @override
  String get backupHowThisWorks => 'How this works';

  @override
  String get backupAutomaticIntro =>
      'HomeVault never stores your backup password. To run backups automatically, it stores an encrypted KEY derived from your password, protected by the Android Keystore. You can remove it at any time. This is for personal/family convenience, not high-security use.';

  @override
  String get backupLastAutomaticBackup => 'Last automatic backup';

  @override
  String get backupLastAutomaticSync => 'Last automatic sync';

  @override
  String get backupLastAttempt => 'Last attempt';

  @override
  String get backupOutcomeSuccess => 'Success';

  @override
  String get backupOutcomeSkipped => 'Skipped';

  @override
  String get backupOutcomeFailed => 'Failed';

  @override
  String backupLastAttemptValue(String when, String outcome) {
    return '$when · $outcome';
  }

  @override
  String get backupKeyStoredBackgroundEnabled =>
      'Secure key stored · background enabled';

  @override
  String get backupKeyStoredForegroundOnly =>
      'Secure key stored · foreground only';

  @override
  String get backupKeyTitle => 'Backup key';

  @override
  String backupSinceDate(String date) {
    return 'since\n$date';
  }

  @override
  String get backupReplaceStoredKey => 'Replace stored backup key';

  @override
  String get backupStoreKey => 'Store backup key';

  @override
  String get backupKeyRequiresPin =>
      'Requires PIN/biometric · password not stored';

  @override
  String get backupRemoveStoredKey => 'Remove stored backup key';

  @override
  String get backupRemoveStoredKeySubtitle =>
      'Stops automatic backups; keeps your data';

  @override
  String get backupAllowBackgroundKeyUse => 'Allow background use of the key';

  @override
  String get backupAllowBackgroundKeyUseSubtitle =>
      'Let scheduled backups use the stored key while the app is closed';

  @override
  String get backupScheduledBackground => 'Scheduled background backups';

  @override
  String backupScheduledBackgroundInterval(int hours) {
    return 'About every ${hours}h when conditions allow';
  }

  @override
  String get backupRequiresBackgroundEnabledKey =>
      'Requires a background-enabled key above';

  @override
  String get backupWifiOnly => 'Wi-Fi (unmetered) only';

  @override
  String get backupOnlyWhileCharging => 'Only while charging';

  @override
  String get backupAutoUploadDrivePublisher =>
      'Auto-upload to Google Drive (publisher)';

  @override
  String get backupAutoUploadDrivePublisherSubtitle =>
      'Uploads on the next foreground sync; background upload is best-effort';

  @override
  String get backupPasswordExplainer =>
      'App PIN vs backup password: the app PIN unlocks HomeVault on this device. The backup password encrypts your .hvbackup files and is required to restore them. They are different secrets. HomeVault stores only a salted hash of your PIN and an encrypted key derived from your backup password — never the password itself.';

  @override
  String get backupRestoreTitle => 'Backup & restore';

  @override
  String get backupCreateSection => 'Create backup';

  @override
  String get backupCreateIntro =>
      'Backups are encrypted with a password you choose. Keep it safe — it cannot be recovered.';

  @override
  String get backupFullBackup => 'Full backup';

  @override
  String get backupLightDataOnly => 'Light (data only)';

  @override
  String get backupRestoreFromFile => 'Restore from file';

  @override
  String get backupRestoreFromFileSubtitle =>
      'Import a .hvbackup file from your device';

  @override
  String get backupAutomaticBackupsInSessionSection =>
      'Automatic backups (in-session)';

  @override
  String get backupSyncSection => 'Sync';

  @override
  String get backupHistorySection => 'Backup history';

  @override
  String backupHistoryError(String error) {
    return 'History error: $error';
  }

  @override
  String get backupNoBackupsYet => 'No backups yet.';

  @override
  String get backupAutomaticSnapshots => 'Automatic snapshots';

  @override
  String get backupAutomaticSnapshotsSubtitle =>
      'Runs while the app is open and a password is set this session';

  @override
  String get backupSnapshotsToKeep => 'Snapshots to keep';

  @override
  String backupSnapshotsMostRecent(int count) {
    return '$count most recent';
  }

  @override
  String get backupInSessionSnapshotsNote =>
      'In-session snapshots run only while the app is open and a password is set this session. For backups that run while the app is closed, store a backup key under \"Automatic backups\".';

  @override
  String get backupAutomaticBackupsSubtitle =>
      'Secure key, background scheduling and status';

  @override
  String backupRecordSizeSuffix(String size) {
    return ' · $size MB';
  }

  @override
  String backupRecordSubtitle(String type, String date, String sizeSuffix) {
    return '$type · $date$sizeSuffix';
  }

  @override
  String get backupRestoreAction => 'Restore';

  @override
  String get backupInspectAction => 'Inspect';

  @override
  String get backupPasswordMinLengthError => 'Use at least 6 characters.';

  @override
  String get backupPasswordsDoNotMatch => 'Passwords do not match.';

  @override
  String get backupPasswordLabel => 'Password';

  @override
  String get backupRepeatPasswordLabel => 'Repeat password';

  @override
  String get backupTypeFull => 'Full';

  @override
  String get backupTypeLight => 'Light';

  @override
  String get dashboardMetricHomes => 'Homes';

  @override
  String get dashboardMetricRooms => 'Rooms';

  @override
  String get dashboardMetricItems => 'Items';

  @override
  String get dashboardMetricEstimatedValue => 'Est. value';

  @override
  String get dashboardMetricPhotos => 'Photos';

  @override
  String get dashboardMetricWithAttachment => 'With attachment';

  @override
  String get dashboardMetricNoPhotos => 'No photos';

  @override
  String get dashboardMetricNoAttachment => 'No attachment';

  @override
  String dashboardWarrantyExpiringSoon(int count) {
    return 'Warranty expiring soon ($count)';
  }

  @override
  String get dashboardNoWarrantiesExpiring =>
      'No warranties expiring in 30 days';

  @override
  String get dashboardValueByHome => 'Value by home';

  @override
  String get dashboardNoItemsYet => 'No items yet';

  @override
  String get dashboardTopRoomsByValue => 'Top rooms by value';

  @override
  String get dashboardTopCategories => 'Top categories';

  @override
  String get dashboardItemsByCondition => 'Items by condition';

  @override
  String get dashboardRecentlyAdded => 'Recently added';

  @override
  String get dashboardNothingYet => 'Nothing yet';

  @override
  String get dashboardRecentlyUpdated => 'Recently updated';

  @override
  String dashboardItemsWithoutBarcode(int count) {
    return 'Items without barcode ($count)';
  }

  @override
  String get dashboardAllItemsHaveBarcode => 'All items have a barcode';

  @override
  String get dashboardOpenSearchReviewBarcode =>
      'Open Search to review items by barcode';

  @override
  String get homesTitle => 'Homes';

  @override
  String get homesNewHome => 'New home';

  @override
  String get homesEmptyTitle => 'No homes yet';

  @override
  String get homesEmptyMessage =>
      'Create your first home or inventory to get started.';

  @override
  String get homesDetailTitle => 'Home';

  @override
  String get homesExportToExcel => 'Export to Excel';

  @override
  String get homesNewRoom => 'New room';

  @override
  String get homesNotFound => 'Home not found';

  @override
  String get homesRooms => 'Rooms';

  @override
  String get homesNoRoomsYet => 'No rooms yet';

  @override
  String get homesNoRoomsMessage =>
      'Add rooms such as Kitchen, Bedroom, Garage.';

  @override
  String homesFloorLabel(String floor) {
    return 'Floor: $floor';
  }

  @override
  String homesDeleteConfirm(String name) {
    return 'Delete $name?';
  }

  @override
  String get homesDeleteSoftDeleteMessage =>
      'This can be restored later (soft delete).';

  @override
  String get homesDetailDeleteSubject => 'home';

  @override
  String get homesEditHome => 'Edit home';

  @override
  String get homesNameLabel => 'Name *';

  @override
  String get homesNameRequired => 'Name is required';

  @override
  String get homesDescriptionLabel => 'Description';

  @override
  String get homesAddressLabel => 'Address';

  @override
  String get homesIconLabel => 'Icon (emoji or name, optional)';

  @override
  String get homesSaveChanges => 'Save changes';

  @override
  String get homesCreateHome => 'Create home';

  @override
  String get itemsDetailTitle => 'Item';

  @override
  String get itemsNewTitle => 'New item';

  @override
  String get itemsEditTitle => 'Edit item';

  @override
  String get itemsNotFound => 'Item not found';

  @override
  String get itemsItemTarget => 'item';

  @override
  String get itemsPhotoTarget => 'photo';

  @override
  String get itemsAttachmentTarget => 'attachment';

  @override
  String itemsDeleteTargetTitle(String target) {
    return 'Delete $target?';
  }

  @override
  String get itemsDeleteSoftDeleteMessage =>
      'This can be restored later (soft delete).';

  @override
  String get itemsQrTitle => 'Item QR';

  @override
  String get itemsFieldsTitle => 'Item fields';

  @override
  String get itemsQuantityLabel => 'Quantity';

  @override
  String get itemsConditionLabel => 'Condition';

  @override
  String get itemsBrandLabel => 'Brand';

  @override
  String get itemsModelLabel => 'Model';

  @override
  String get itemsSerialNumberLabel => 'Serial number';

  @override
  String get itemsBarcodeLabel => 'Barcode';

  @override
  String get itemsPurchaseDateLabel => 'Purchase date';

  @override
  String get itemsPurchasePriceLabel => 'Purchase price';

  @override
  String get itemsEstimatedValueLabel => 'Estimated value';

  @override
  String get itemsTotalEstimatedLabel => 'Total estimated';

  @override
  String get itemsWarrantyUntilLabel => 'Warranty until';

  @override
  String get itemsNotesLabel => 'Notes';

  @override
  String get itemsQrValueLabel => 'QR value';

  @override
  String get itemsCustomFieldsTitle => 'Custom fields';

  @override
  String get itemsHomeAndRoomRequired => 'Home and room are required.';

  @override
  String get itemsNameRequiredLabel => 'Name *';

  @override
  String get itemsNameRequiredError => 'Name is required';

  @override
  String get itemsHomeRequiredLabel => 'Home *';

  @override
  String get itemsRoomRequiredLabel => 'Room *';

  @override
  String get itemsCategoryLabel => 'Category';

  @override
  String get itemsSubcategoryLabel => 'Subcategory';

  @override
  String get itemsDescriptionLabel => 'Description';

  @override
  String get itemsMoreDetailsTitle => 'More details';

  @override
  String get itemsScanBarcodeTooltip => 'Scan barcode';

  @override
  String get itemsUnspecified => 'Unspecified';

  @override
  String get itemsSaveChanges => 'Save changes';

  @override
  String get itemsCreateItem => 'Create item';

  @override
  String get itemsPickDate => 'Pick';

  @override
  String get itemsAttachmentTitle => 'Attachment';

  @override
  String get itemsReplaceAttachment => 'Replace';

  @override
  String get itemsNoAttachment => 'No attachment';

  @override
  String itemsCouldNotSaveAttachment(Object error) {
    return 'Could not save attachment: $error';
  }

  @override
  String get itemsFileNoLongerExists => 'File no longer exists.';

  @override
  String itemsCouldNotOpenFile(Object error) {
    return 'Could not open file: $error';
  }

  @override
  String itemsCouldNotRemove(Object error) {
    return 'Could not remove: $error';
  }

  @override
  String itemsPhotosCount(int count, int max) {
    return 'Photos ($count/$max)';
  }

  @override
  String get itemsAddPhoto => 'Add photo';

  @override
  String get itemsTakePhoto => 'Take photo';

  @override
  String get itemsChooseFromGallery => 'Choose from gallery';

  @override
  String itemsCouldNotAddPhoto(Object error) {
    return 'Could not add photo: $error';
  }

  @override
  String get itemsNoPhotosYet => 'No photos yet';

  @override
  String get materialFieldLabel => 'Material';

  @override
  String get materialMetal => 'Metal';

  @override
  String get materialWood => 'Wood';

  @override
  String get materialPlastic => 'Plastic';

  @override
  String get materialRubber => 'Rubber';

  @override
  String get materialGlass => 'Glass';

  @override
  String get materialCeramic => 'Ceramic';

  @override
  String get materialFabric => 'Fabric';

  @override
  String get materialLeather => 'Leather';

  @override
  String get materialPaper => 'Paper';

  @override
  String get materialStone => 'Stone';

  @override
  String get materialConcrete => 'Concrete';

  @override
  String get materialComposite => 'Composite';

  @override
  String get materialOther => 'Other';

  @override
  String get exportTitle => 'Export to Excel';

  @override
  String get exportNoHomesTitle => 'No homes to export';

  @override
  String get exportNoHomesMessage => 'Create a home first.';

  @override
  String get exportChooseHomeDescription =>
      'Choose a home to export. One .xlsx file is generated with a Summary sheet and one sheet per room.';

  @override
  String get exportConfirmReason => 'Confirm to export your data';

  @override
  String exportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get exportComplete => 'Export complete';

  @override
  String get exportOpenFile => 'Open file';

  @override
  String exportOpenFailed(String message) {
    return 'Could not open file: $message';
  }

  @override
  String get exportShareFile => 'Share file';

  @override
  String get onboardingWelcomeTitle => 'Welcome to HomeVault';

  @override
  String get onboardingWelcomeBody =>
      'A private, offline-first inventory for your home and family belongings. Your data stays on your device.';

  @override
  String get onboardingOrganiseTitle => 'Organise your belongings';

  @override
  String get onboardingOrganiseBody =>
      'Create homes and rooms, then add items with photos, values and custom details.';

  @override
  String get onboardingLockTitle => 'Lock it down';

  @override
  String get onboardingLockBody =>
      'Optionally protect the app with a PIN and biometric unlock. Set this up later in Settings → Security.';

  @override
  String get onboardingBackupsTitle => 'Encrypted backups';

  @override
  String get onboardingBackupsBody =>
      'Create password-protected backups. HomeVault encrypts them on-device — your password is never stored.';

  @override
  String get onboardingDriveTitle => 'Optional Google Drive sync';

  @override
  String get onboardingDriveBody =>
      'Keep encrypted backups in your own Google Drive. Entirely optional — connect it from Settings whenever you like.';

  @override
  String get onboardingGetStarted => 'Get started';

  @override
  String get scannerBarcodeTitle => 'Scan barcode';

  @override
  String get scannerQrTitle => 'Scan QR code';

  @override
  String get scannerToggleTorch => 'Toggle torch';

  @override
  String get scannerSwitchCamera => 'Switch camera';

  @override
  String get scannerPointAtBarcode => 'Point the camera at a barcode';

  @override
  String get scannerPointAtHomeVaultQr =>
      'Point the camera at a HomeVault QR code';

  @override
  String get scannerUnsupportedQr => 'Unsupported QR code.';

  @override
  String get scannerItemNotFound => 'Item not found in this local database.';

  @override
  String get scannerRoomNotFound => 'Room not found in this local database.';

  @override
  String get scannerCameraPermissionRequired =>
      'Camera permission is required to scan codes. Enable it in system settings.';

  @override
  String get scannerCameraCouldNotStart => 'Camera could not be started.';

  @override
  String qrShareFailed(String error) {
    return 'Could not share QR: $error';
  }

  @override
  String get searchScanQr => 'Scan QR';

  @override
  String get searchByBarcode => 'Search by barcode';

  @override
  String get searchHint => 'Search name, brand, serial, notes…';

  @override
  String get searchHomeFilter => 'Home';

  @override
  String get searchAllHomes => 'All homes';

  @override
  String get searchCategoryFilter => 'Category';

  @override
  String get searchAllCategories => 'All categories';

  @override
  String get searchConditionFilter => 'Condition';

  @override
  String get searchAnyCondition => 'Any condition';

  @override
  String get searchConditionNew => 'New';

  @override
  String get searchConditionGood => 'Good';

  @override
  String get searchConditionUsed => 'Used';

  @override
  String get searchConditionNeedsRepair => 'Needs repair';

  @override
  String get searchConditionDamaged => 'Damaged';

  @override
  String get searchConditionUnknown => 'Unknown';

  @override
  String get searchSortFilter => 'Sort';

  @override
  String get searchSortRecentlyUpdated => 'Recently updated';

  @override
  String get searchSortNameAz => 'Name A-Z';

  @override
  String get searchSortCategory => 'Category';

  @override
  String get searchSortEstimatedValue => 'Estimated value';

  @override
  String get searchNoItemsFound => 'No items found';

  @override
  String get searchTryChangingSearchFilters =>
      'Try changing the search or filters.';

  @override
  String get aboutTitle => 'About HomeVault';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutSummary =>
      'HomeVault helps you keep track of everything you own. Catalogue your belongings room by room — with photos, values, documents and custom details — so you always know what you have, what it is worth and where it is. It is ideal for home inventories, insurance records, moving house, or simply staying organised. HomeVault works completely offline: there is no account to create and no server, so your information stays private on your device.';

  @override
  String get aboutAuthorTitle => 'About the author';

  @override
  String get aboutAuthorText =>
      'HomeVault was created by Rui Casaca, who designed and built the app to make personal and family inventory management simple, private and secure.';

  @override
  String get aboutPrivacyTitle => 'Your privacy';

  @override
  String get aboutPrivacyLocalStorage =>
      'All inventory, photos and attachments are stored locally in an on-device database.';

  @override
  String get aboutPrivacyNoTracking =>
      'No analytics, no ads, no tracking, no third-party servers.';

  @override
  String get aboutPrivacyEncryptedBackups =>
      'Backups are encrypted (AES-GCM) on your device before they are ever written or uploaded.';

  @override
  String get aboutPrivacyDriveSync =>
      'Optional Google Drive sync stores only ENCRYPTED backup files in your own Google Drive. They cannot be read without your backup password.';

  @override
  String get aboutPrivacyPasswordNeverStored =>
      'Your backup password is never stored. Only an encrypted key, protected by the Android Keystore, is kept so automatic backups can run.';

  @override
  String get aboutPrivacyUninstall =>
      'Uninstalling the app removes its local data and the stored key. Your existing backup files are not deleted.';

  @override
  String get aboutSecurityTitle => 'Security';

  @override
  String get aboutSecurityAppLock =>
      'Optional app lock with PIN and biometric unlock.';

  @override
  String get aboutSecurityEncryptedBackups =>
      'Encrypted backups with a password only you know.';

  @override
  String get aboutSecurityNoPasswordLogs =>
      'HomeVault never logs passwords or encryption keys.';

  @override
  String get aboutTechnicalDetails => 'Technical details';

  @override
  String get aboutAppVersionLabel => 'App version';

  @override
  String get aboutDatabaseLabel => 'Database';

  @override
  String get aboutDatabaseValue => 'Local SQLite (Drift)';

  @override
  String get aboutSchemaVersionLabel => 'Schema version';

  @override
  String get aboutBackupFormatLabel => 'Backup format';

  @override
  String aboutBackupFormatVersion(int version) {
    return 'v$version';
  }

  @override
  String get aboutDocsNote =>
      'Have a question or feedback? HomeVault is designed to be simple and self-explanatory, and your data always stays with you.';

  @override
  String sharedConfirmDeleteTitle(String label) {
    return 'Delete $label?';
  }

  @override
  String get sharedSoftDeleteBody =>
      'This can be restored later (soft delete).';

  @override
  String get sharedColor => 'Color';

  @override
  String get roomsTitle => 'Room';

  @override
  String get roomsQrTooltip => 'Room QR';

  @override
  String get roomsNewItem => 'New item';

  @override
  String get roomsNotFound => 'Room not found';

  @override
  String get roomsItemsTitle => 'Items';

  @override
  String get roomsNoItemsYet => 'No items yet';

  @override
  String get roomsNoItemsMessage => 'Add items stored in this room.';

  @override
  String get roomsDeleteRoomTitle => 'Delete room?';

  @override
  String get roomsSoftDeleteMessage =>
      'This can be restored later (soft delete).';

  @override
  String get roomsEditTitle => 'Edit room';

  @override
  String get roomsNewTitle => 'New room';

  @override
  String get roomsNameLabel => 'Name *';

  @override
  String get roomsNameRequired => 'Name is required';

  @override
  String get roomsDescriptionLabel => 'Description';

  @override
  String get roomsFloorLabel => 'Floor';

  @override
  String get roomsIconLabel => 'Icon (emoji or name, optional)';

  @override
  String get roomsCreateRoom => 'Create room';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoriesNewCategory => 'New category';

  @override
  String get categoriesEmpty => 'No categories';

  @override
  String get categoriesDefault => 'Default';

  @override
  String get categoriesDetailTitle => 'Category';

  @override
  String get categoriesNewSubcategory => 'New subcategory';

  @override
  String get categoriesNotFound => 'Category not found';

  @override
  String get categoriesCustomFieldsTitle => 'Custom fields';

  @override
  String get categoriesCustomFieldsSubtitle =>
      'Fields applied to items in this category';

  @override
  String get categoriesCategoryFieldsTitle => 'Category fields';

  @override
  String get categoriesSubcategoriesTitle => 'Subcategories';

  @override
  String get categoriesEmptySubcategories => 'No subcategories';

  @override
  String get categoriesSubcategoryFieldsTitle => 'Subcategory fields';

  @override
  String get categoriesDeleteCategoryTitle => 'Delete category?';

  @override
  String get categoriesDeleteSubcategoryTitle => 'Delete subcategory?';

  @override
  String get categoriesSoftDeleteMessage =>
      'This can be restored later (soft delete).';

  @override
  String get categoriesEditCategoryTitle => 'Edit category';

  @override
  String get categoriesNewCategoryTitle => 'New category';

  @override
  String get categoriesNameLabel => 'Name *';

  @override
  String get categoriesNameRequired => 'Name is required';

  @override
  String get categoriesIconLabel => 'Icon (emoji or name, optional)';

  @override
  String get categoriesCreateCategory => 'Create category';

  @override
  String get categoriesEditSubcategoryTitle => 'Edit subcategory';

  @override
  String get categoriesNewSubcategoryTitle => 'New subcategory';

  @override
  String get categoriesCreateSubcategory => 'Create subcategory';

  @override
  String get customFieldsNewField => 'New field';

  @override
  String get customFieldsEmptyTitle => 'No custom fields';

  @override
  String get customFieldsEmptyMessage => 'Add fields specific to this scope.';

  @override
  String get customFieldsDeleteFieldTitle => 'Delete field?';

  @override
  String get customFieldsSoftDeleteMessage =>
      'This can be restored later (soft delete).';

  @override
  String get customFieldsEditFieldTitle => 'Edit field';

  @override
  String get customFieldsNewFieldTitle => 'New field';

  @override
  String get customFieldsNameLabel => 'Name *';

  @override
  String get customFieldsNameRequired => 'Name is required';

  @override
  String get customFieldsTypeLabel => 'Field type';

  @override
  String get customFieldsOptionsLabel => 'Options (comma separated)';

  @override
  String get customFieldsOptionsHint => 'e.g. Small, Medium, Large';

  @override
  String get customFieldsDefaultValueLabel => 'Default value';

  @override
  String get customFieldsSortOrderLabel => 'Sort order';

  @override
  String get customFieldsRequiredSwitch => 'Required';

  @override
  String get customFieldsCreateField => 'Create field';

  @override
  String get customFieldsPickDate => 'Pick';

  @override
  String customFieldsRequiredTypeSubtitle(String fieldType) {
    return '$fieldType · required';
  }

  @override
  String customFieldsRequiredFieldLabel(String fieldName) {
    return '$fieldName *';
  }

  @override
  String customFieldsRequiredError(String fieldName) {
    return '$fieldName is required';
  }

  @override
  String get securityUnlock => 'Unlock';

  @override
  String securityTooManyAttempts(int seconds) {
    return 'Too many attempts. Try again in ${seconds}s.';
  }

  @override
  String securityIncorrectPin(String remaining) {
    return 'Incorrect PIN. $remaining';
  }

  @override
  String securityAttemptsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attempts left.',
      one: '1 attempt left.',
    );
    return '$_temp0';
  }

  @override
  String get securityBiometricUnlockUnavailable =>
      'Biometric unlock is unavailable. Use your PIN.';

  @override
  String get securityBiometricLockedOut =>
      'Biometric locked out. Please use your PIN instead.';

  @override
  String get securityEnterPinToUnlock => 'Enter your PIN to unlock';

  @override
  String get securityForgotPin => 'Forgot PIN?';

  @override
  String get securityConfirmBackupRestore =>
      'Confirm to continue with backup & restore';

  @override
  String get securityConfirmExportData => 'Confirm to export your data';

  @override
  String get securityConfirmChangeSecuritySettings =>
      'Confirm to change security settings';

  @override
  String get securityEnterPin => 'Enter PIN';

  @override
  String get securityConfirmIdentity => 'Confirm your identity';

  @override
  String get securityResetAppLockQuestion => 'Reset app lock?';

  @override
  String get securityResetAppLockBody =>
      'This turns off the app lock and removes your PIN and biometric unlock. Your homes, items, photos and backups are NOT deleted.\n\nYour backup password is separate and is not affected.\n\nHomeVault security is meant for personal/family privacy, so this recovery option is intentionally available.';

  @override
  String get securityResetAppLock => 'Reset app lock';

  @override
  String get securityAppLockReset => 'App lock has been reset.';

  @override
  String get securityConfirmOpenSecuritySettings =>
      'Confirm to open Security settings';

  @override
  String get securitySetPin => 'Set PIN';

  @override
  String securityChooseDigitPin(int min, int max) {
    return 'Choose a $min-$max digit PIN';
  }

  @override
  String securityPinFormatError(int min, int max) {
    return 'PIN must be $min-$max digits.';
  }

  @override
  String get securityConfirmPin => 'Confirm PIN';

  @override
  String get securityReenterPin => 'Re-enter your PIN';

  @override
  String get securityPinsDoNotMatch => 'PINs do not match. Try again.';

  @override
  String get securityPinUpdated => 'PIN updated.';

  @override
  String get securityConfirmTurnOffAppLock => 'Confirm to turn off app lock';

  @override
  String get securityConfirmCurrentPinChange =>
      'Confirm your current PIN to change it';

  @override
  String get securityBiometricsUnavailableDevice =>
      'Biometrics are not available on this device.';

  @override
  String get securityConfirmEnableBiometricUnlock =>
      'Confirm to enable biometric unlock';

  @override
  String get securityBiometricVerificationFailed =>
      'Biometric verification failed.';

  @override
  String get securityTitle => 'Security';

  @override
  String get securityAppLock => 'App lock';

  @override
  String get securityEnableAppLock => 'Enable app lock';

  @override
  String get securityEnableAppLockDescription =>
      'Require a PIN (and optional biometric) to open HomeVault.';

  @override
  String get securityChangePin => 'Change PIN';

  @override
  String get securityRemovePinAppLock => 'Remove PIN & app lock';

  @override
  String get securityBiometricUnlock => 'Biometric unlock';

  @override
  String get securityAutoLock => 'Auto-lock';

  @override
  String get securityLockOnAppStart => 'Lock on app start';

  @override
  String get securityLockWhenSentBackground => 'Lock when sent to background';

  @override
  String get securityLockWhenSentBackgroundDescription =>
      'Locks after the auto-lock time while in the background.';

  @override
  String get securityRequireUnlockFor => 'Require unlock for';

  @override
  String get securityBackupRestore => 'Backup & restore';

  @override
  String get securityExport => 'Export';

  @override
  String get securityOpeningSecuritySettings => 'Opening Security settings';

  @override
  String get securityBackupPassword => 'Backup password';

  @override
  String get securityBackupPasswordInfo =>
      'Your app PIN and your backup password are different things.\n\n• The PIN unlocks the app on this device.\n• The backup password encrypts your .hvbackup files.\n\nHomeVault does not store your backup password. Automatic encrypted backups can only run while the backup password is available during the current app session. A future secure-key option may allow background backups using Android secure storage.';

  @override
  String get securityPrivacyInfo =>
      'HomeVault security is meant for personal and family privacy, not high-security enterprise use. If you forget your PIN you can reset the app lock from the lock screen — your inventory data is never deleted. Keep your backup passwords somewhere safe.';

  @override
  String get securityBiometricNotSupported => 'Not supported on this device.';

  @override
  String get securityNoBiometricsEnrolled =>
      'No biometrics enrolled. Add a fingerprint/face in device settings.';

  @override
  String get securityBiometricUnlockDescription =>
      'Use your fingerprint or face to unlock, with PIN as fallback.';

  @override
  String get securityStatus => 'Security status';

  @override
  String get securityPinConfigured => 'PIN configured';

  @override
  String get securityBiometrics => 'Biometrics';

  @override
  String get securityUnavailable => 'Unavailable';

  @override
  String get securityEnabled => 'Enabled';

  @override
  String get securityAvailable => 'Available';

  @override
  String get securityAutoLockTimeout => 'Auto-lock timeout';

  @override
  String get securityImmediately => 'Immediately';

  @override
  String securitySeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String securityMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String driveConnectedAs(Object email) {
    return 'Connected as $email';
  }

  @override
  String get driveDisconnectTitle => 'Disconnect Google Drive?';

  @override
  String get driveDisconnectMessage =>
      'HomeVault will sign out of this Google account. Your local data and the encrypted files already on Drive are not affected.';

  @override
  String get driveDisconnect => 'Disconnect';

  @override
  String get driveDisconnected => 'Disconnected';

  @override
  String get driveFolderIdNotFound =>
      'Could not find a folder ID in that text. Paste the folder link or just the ID.';

  @override
  String get driveConfigureFolderFirst => 'Configure a folder first.';

  @override
  String get driveFolderAccessVerified => 'Folder access verified';

  @override
  String get driveMakePublisherTitle => 'Make this device the publisher?';

  @override
  String get driveMakePublisherMessage =>
      'Only one device should publish the official backup at a time. Other devices can still download and import the latest backup.';

  @override
  String get driveMakePublisher => 'Make publisher';

  @override
  String get driveConfirmUploadBackup => 'Confirm to upload a backup to Drive';

  @override
  String get driveBackupPasswordTitle => 'Backup password';

  @override
  String get driveBackupPasswordUploadMessage =>
      'This password encrypts the backup before it is uploaded. HomeVault does not store it.';

  @override
  String driveUploadedFile(Object fileName) {
    return 'Uploaded $fileName';
  }

  @override
  String get driveFileIdCopied => 'File ID copied';

  @override
  String get driveDiagnosticsCopied => 'Diagnostics copied';

  @override
  String get driveDiagnosticsShareSubject => 'HomeVault Drive diagnostics';

  @override
  String driveShareFailed(Object error) {
    return 'Share failed: $error';
  }

  @override
  String get driveDeleteRemoteFileTitle => 'Delete remote file?';

  @override
  String driveDeleteOfficialBackupMessage(Object fileName) {
    return 'This is the latest official backup. Deleting it from Drive cannot be undone. Other devices will no longer be able to download it.\n\n$fileName';
  }

  @override
  String driveDeleteRemoteBackupMessage(Object fileName) {
    return 'This permanently deletes the file from Google Drive.\n\n$fileName';
  }

  @override
  String get driveDeletedFromDrive => 'Deleted from Drive';

  @override
  String get driveGoogleDriveFolderTitle => 'Google Drive folder';

  @override
  String get driveFolderPromptMessage =>
      'Paste a Drive folder link or its ID. From the folder URL, you can copy the whole address — HomeVault will extract the ID for you.';

  @override
  String get driveFolderLinkOrIdLabel => 'Folder link or ID';

  @override
  String get driveConfirmRebuildManifest =>
      'Confirm to rebuild the remote manifest';

  @override
  String get driveRebuildRemoteManifestTitle => 'Rebuild remote manifest?';

  @override
  String driveRebuildRemoteManifestMessage(Object fileName) {
    return 'This writes a new manifest that points to:\n\n$fileName\n\nNo backup is decrypted. The latest-backup time will be approximate. Use this only if the manifest is missing or corrupted.';
  }

  @override
  String get driveRebuild => 'Rebuild';

  @override
  String get driveRemoteManifestRebuilt => 'Remote manifest rebuilt';

  @override
  String get driveClearedDriveError => 'Cleared Drive error';

  @override
  String get driveClearedCachedManifest => 'Cleared cached manifest';

  @override
  String get driveOperationRunningTryAgain =>
      'A Drive operation is running. Try again shortly.';

  @override
  String get driveResetConfigurationTitle => 'Reset Drive configuration?';

  @override
  String get driveResetConfigurationMessage =>
      'This signs out of Google Drive and clears the local Drive settings (account, folder, cached state) on THIS device.\n\nIt does NOT delete any files on Google Drive and does NOT delete your local inventory data.';

  @override
  String get driveReset => 'Reset';

  @override
  String get driveConfigurationReset => 'Drive configuration reset';

  @override
  String get driveDiagnosticsTitle => 'Drive diagnostics';

  @override
  String get driveStatusSection => 'Status';

  @override
  String get driveCopy => 'Copy';

  @override
  String get driveMaintenanceSection => 'Maintenance';

  @override
  String get driveClearDriveErrorTitle => 'Clear Drive error';

  @override
  String get driveClearDriveErrorSubtitle =>
      'Dismiss the last stored error message';

  @override
  String get driveClearCachedManifestTitle => 'Clear cached manifest';

  @override
  String get driveClearCachedManifestSubtitle =>
      'Forces a fresh read from Drive';

  @override
  String get driveResetConfigurationTileTitle => 'Reset Drive configuration';

  @override
  String get driveResetConfigurationTileSubtitle =>
      'Sign out and clear local Drive settings. Keeps remote files and local data.';

  @override
  String get driveReadinessChecklistSection => 'Readiness checklist';

  @override
  String get driveChecklistLocalInventory =>
      'Local inventory: homes, rooms and items created';

  @override
  String get driveChecklistPhotosAttachments =>
      'Photos and attachments added to a few items';

  @override
  String get driveChecklistEncryptedBackup =>
      'Encrypted backup created and inspected';

  @override
  String get driveChecklistBackupRestore =>
      'Backup restore (replace and merge) tested';

  @override
  String get driveChecklistAppLock =>
      'App lock with PIN and biometric verified';

  @override
  String get driveChecklistDriveConnected =>
      'Google Drive connected and folder verified';

  @override
  String get driveChecklistPublishedDownloaded =>
      'Backup published, then downloaded/restored on another device';

  @override
  String get driveChecklistConflictRetention =>
      'Two-device conflict and snapshot retention checked';

  @override
  String get driveChecklistOfflineCases =>
      'Offline, wrong-password and invalid-folder cases handled';

  @override
  String get driveBeforeSharingWithFamily => 'Before sharing with family';

  @override
  String get driveSeeDocsFolder =>
      'See the docs/ folder for full setup and test guides.';

  @override
  String get driveGoogleDriveTitle => 'Google Drive';

  @override
  String get driveDiagnosticsTooltip => 'Diagnostics';

  @override
  String get driveAccountSection => 'Account';

  @override
  String get driveConnected => 'Connected';

  @override
  String get driveNotConnected => 'Not connected';

  @override
  String get driveSignInToUseSync => 'Sign in to use Google Drive sync';

  @override
  String get driveConnectGoogleDrive => 'Connect Google Drive';

  @override
  String driveFolderVerifiedAt(Object date) {
    return 'Verified · $date';
  }

  @override
  String get driveFolderConfiguredNotVerified => 'Configured (not verified)';

  @override
  String get driveFolderSection => 'Drive folder';

  @override
  String get driveHomeVaultFolder => 'HomeVault folder';

  @override
  String driveFolderSubtitleWithId(Object status, Object folderId) {
    return '$status\nID: $folderId';
  }

  @override
  String get driveEnterFolderId => 'Enter folder ID';

  @override
  String get driveUseHomeVaultFolder => 'Use HomeVault folder';

  @override
  String get driveVerifyAccess => 'Verify access';

  @override
  String get drivePublisherDeviceSection => 'Publisher device';

  @override
  String get driveThisDeviceCanPublish => 'This device can publish to Drive';

  @override
  String get driveOnlyOnePublisher =>
      'Only one device should publish the official backup at a time.';

  @override
  String get driveSyncSection => 'Sync';

  @override
  String get driveCouldNotReadRemoteState => 'Could not read remote state';

  @override
  String driveLastError(Object error) {
    return 'Last error: $error';
  }

  @override
  String get driveFolderNotConfigured => 'Folder not configured';

  @override
  String get driveFolderNotVerified => 'Folder not verified';

  @override
  String get driveStatusUpToDate => 'Up to date';

  @override
  String get drivePendingLocalChanges => 'Pending local changes';

  @override
  String get driveRemoteBackupNewer => 'Remote backup is newer';

  @override
  String get driveLocalDataNewer => 'Local data is newer';

  @override
  String get driveRemoteManifestInvalidTitle => 'Remote manifest is invalid';

  @override
  String driveInvalidManifestMessage(Object reason) {
    return '$reason You can rebuild it from one of the backup files below.';
  }

  @override
  String get driveNoManifestTitle => 'No manifest in this folder';

  @override
  String get driveNoManifestMessage =>
      'This folder contains HomeVault backups but no manifest. You can rebuild one from a backup file below.';

  @override
  String get driveNoOfficialBackupYet => 'No official backup on Drive yet';

  @override
  String driveLatestBackupAt(Object date) {
    return 'Latest backup $date';
  }

  @override
  String driveLatestBackupWithPublisher(Object date, Object publisher) {
    return 'Latest backup $date\nPublisher: $publisher';
  }

  @override
  String get driveRemoteNewerHint =>
      'The remote backup is newer than your last upload. Restore it, or publish anyway to take over as the publisher.';

  @override
  String get driveUploadBackup => 'Upload backup';

  @override
  String get driveRestoreLatest => 'Restore latest';

  @override
  String get driveNoBackupsFound =>
      'No HomeVault backups found in this folder.';

  @override
  String get driveOfficialBackupsGroup => 'Official backups';

  @override
  String get driveSnapshotsGroup => 'Snapshots';

  @override
  String get driveManualBackupsGroup => 'Manual backups';

  @override
  String get driveOtherHomeVaultFilesGroup => 'Other HomeVault files';

  @override
  String get driveManifestReasonInvalidJson =>
      'The manifest file is not valid JSON.';

  @override
  String get driveManifestReasonWrongAppName =>
      'The manifest does not belong to HomeVault.';

  @override
  String get driveManifestReasonMissingWorkspaceId =>
      'The manifest is missing its workspace identifier.';

  @override
  String get driveRebuildManifest => 'Rebuild manifest';

  @override
  String get driveChooseLatestOfficialBackup =>
      'Choose the latest official backup';

  @override
  String get driveInManifestSuffix => ' · in manifest';

  @override
  String get driveLatestBadge => 'Latest';

  @override
  String get driveInspect => 'Inspect';

  @override
  String get driveRestore => 'Restore';

  @override
  String get driveCopyFileId => 'Copy file ID';

  @override
  String get driveDeleteFromDrive => 'Delete from Drive';

  @override
  String get driveAboutSyncTitle => 'About Drive sync';

  @override
  String get driveAboutSyncMessage =>
      'Google Drive stores encrypted HomeVault backup files. Your backup password is required to read or restore them, and is separate from your app PIN.\n\nHomeVault does not store your backup password by default. Anyone with access to the Drive folder can see the encrypted files, but cannot read them without the password.';

  @override
  String get syncStatusUnavailable => 'Sync status unavailable';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncStatusUpToDate => 'Up to date';

  @override
  String get syncStatusPendingChanges => 'Pending changes';

  @override
  String get syncStatusSyncing => 'Syncing…';

  @override
  String get syncStatusSyncError => 'Sync error';

  @override
  String get syncStatusManualMode => 'Manual mode';

  @override
  String syncLastBackupAt(Object date) {
    return 'Last backup $date';
  }

  @override
  String get syncChangesSinceLastBackup => 'Changes since last backup';

  @override
  String get syncLocalOnlyManualSync => 'Local-only · manual sync';

  @override
  String get syncBackupPasswordTitle => 'Backup password';

  @override
  String get syncBackupPasswordMessage =>
      'Sync creates an encrypted backup artifact.';

  @override
  String get syncArtifactCreated => 'Sync artifact created';

  @override
  String syncFailedWithError(Object error) {
    return 'Sync failed: $error';
  }

  @override
  String homesRoomItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'No items',
    );
    return '$_temp0';
  }

  @override
  String get homesExportToPdf => 'Export to PDF';

  @override
  String get roomsExportToPdf => 'Export to PDF';

  @override
  String get exportPrintFile => 'Print';

  @override
  String get pdfDocTitle => 'Inventory Report';

  @override
  String pdfGeneratedOn(String date) {
    return 'Generated on $date';
  }

  @override
  String get pdfHomeLabel => 'Home';

  @override
  String get pdfRoomLabel => 'Room';

  @override
  String get pdfFloorLabel => 'Floor';

  @override
  String get pdfSummaryRooms => 'Rooms';

  @override
  String get pdfSummaryItems => 'Items';

  @override
  String get pdfSummaryValue => 'Estimated value';

  @override
  String get pdfColItem => 'Item';

  @override
  String get pdfColCategory => 'Category';

  @override
  String get pdfColQty => 'Qty';

  @override
  String get pdfColCondition => 'Condition';

  @override
  String get pdfColBrandModel => 'Brand / Model';

  @override
  String get pdfColValue => 'Value';

  @override
  String pdfRoomItemsValue(int count, String value) {
    return '$count item(s) · $value';
  }

  @override
  String get pdfNoItemsInRoom => 'No items in this room.';

  @override
  String pdfPageOf(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String pdfConfidentialFooter(String app) {
    return '$app · Personal inventory · Keep confidential';
  }

  @override
  String get sharedIcon => 'Icon';

  @override
  String dashboardVehicleReminders(int count) {
    return 'Vehicle reminders ($count)';
  }

  @override
  String get dashboardNoVehicleReminders => 'No vehicle reminders due soon';

  @override
  String get vehicleReminderInsurance => 'Insurance expiry';

  @override
  String get vehicleReminderInspection => 'Inspection (IPO) due';

  @override
  String get vehicleReminderMaintenance => 'Next maintenance';

  @override
  String reminderOverdue(int count) {
    return 'Overdue ${count}d';
  }

  @override
  String get reminderDueToday => 'Due today';

  @override
  String reminderDueInDays(int count) {
    return 'In ${count}d';
  }

  @override
  String get vehicleCategoryName => 'Vehicles';

  @override
  String get vehicleFieldPlate => 'License plate';

  @override
  String get vehicleFieldVin => 'VIN / Chassis';

  @override
  String get vehicleFieldMileage => 'Mileage (km)';

  @override
  String get vehicleFieldFuel => 'Fuel';

  @override
  String get vehicleFieldRegistrationDate => 'Registration date';

  @override
  String get vehicleFieldInsuranceExpiry => 'Insurance expiry';

  @override
  String get vehicleFieldInspection => 'Inspection (IPO) due';

  @override
  String get vehicleFieldMaintenance => 'Next maintenance';

  @override
  String get vehicleFuelPetrol => 'Petrol';

  @override
  String get vehicleFuelDiesel => 'Diesel';

  @override
  String get vehicleFuelElectric => 'Electric';

  @override
  String get vehicleFuelHybrid => 'Hybrid';

  @override
  String get vehicleFuelHydrogen => 'Hydrogen';

  @override
  String get vehicleFuelMixture => 'Mixture';

  @override
  String get vehicleFuelLpg => 'LPG';

  @override
  String get vehicleFuelOther => 'Other';

  @override
  String get seedCatFurniture => 'Furniture';

  @override
  String get seedCatAppliances => 'Appliances';

  @override
  String get seedCatElectronics => 'Electronics';

  @override
  String get seedCatTools => 'Tools';

  @override
  String get seedCatDecoration => 'Decoration';

  @override
  String get seedCatKitchen => 'Kitchen';

  @override
  String get seedCatClothing => 'Clothing and Textiles';

  @override
  String get seedCatDocuments => 'Documents';

  @override
  String get seedCatGarden => 'Garden';

  @override
  String get seedCatSports => 'Sports Equipment';

  @override
  String get seedCatToys => 'Toys';

  @override
  String get seedCatOther => 'Other';

  @override
  String get seedSubSofa => 'Sofa';

  @override
  String get seedSubTable => 'Table';

  @override
  String get seedSubChair => 'Chair';

  @override
  String get seedSubBed => 'Bed';

  @override
  String get seedSubWardrobe => 'Wardrobe';

  @override
  String get seedSubRefrigerator => 'Refrigerator';

  @override
  String get seedSubWashingMachine => 'Washing Machine';

  @override
  String get seedSubDishwasher => 'Dishwasher';

  @override
  String get seedSubMicrowave => 'Microwave';

  @override
  String get seedSubCoffeeMachine => 'Coffee Machine';

  @override
  String get seedSubTelevision => 'Television';

  @override
  String get seedSubComputer => 'Computer';

  @override
  String get seedSubRouter => 'Router';

  @override
  String get seedSubConsole => 'Console';

  @override
  String get seedSubSpeaker => 'Speaker';

  @override
  String get seedSubDrill => 'Drill';

  @override
  String get seedSubScrewdriver => 'Screwdriver';

  @override
  String get seedSubHammer => 'Hammer';

  @override
  String get seedSubSaw => 'Saw';

  @override
  String get seedSubMeasuringTool => 'Measuring Tool';

  @override
  String get seedSubVehLightPassenger => 'Light passenger vehicle';

  @override
  String get seedSubVehLightGoods => 'Light goods vehicle';

  @override
  String get seedSubVehLightMixed => 'Light mixed-use vehicle';

  @override
  String get seedSubVehMotorcycle => 'Motorcycle';

  @override
  String get seedSubVehBicycle => 'Bicycle';

  @override
  String get seedSubVehHeavyGoods => 'Heavy goods vehicle';

  @override
  String get seedSubVehHeavyPassenger => 'Heavy passenger vehicle';

  @override
  String get seedSubVehTrailer => 'Trailer';

  @override
  String get seedSubVehCaravan => 'Caravan';

  @override
  String get seedSubVehUtilityTrailer => 'Utility trailer';

  @override
  String get seedSubVehScooter => 'Scooter';

  @override
  String get seedSubVehQuadricycle => 'Quadricycle';

  @override
  String get seedSubVehTricycle => 'Tricycle';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsVehicleNotif => 'Vehicle reminder notifications';

  @override
  String get settingsVehicleNotifSubtitle =>
      'Notify me about inspection (IPO), insurance and maintenance even when the app is closed';

  @override
  String get vehicleNotifChannelName => 'Vehicle reminders';

  @override
  String get vehicleNotifChannelDescription =>
      'Reminders for vehicle inspection (IPO), insurance and maintenance';

  @override
  String vehicleNotifBodyToday(String date) {
    return 'Due today ($date)';
  }

  @override
  String vehicleNotifBodyTomorrow(String date) {
    return 'Due tomorrow ($date)';
  }

  @override
  String vehicleNotifBodyInDays(int days, String date) {
    return 'Due in $days days ($date)';
  }
}
