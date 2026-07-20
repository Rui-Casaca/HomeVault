import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
  ];

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get commonRemove;

  /// No description provided for @commonYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get commonNo;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get commonError;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get commonLoading;

  /// No description provided for @commonNever.
  ///
  /// In en, this message translates to:
  /// **'never'**
  String get commonNever;

  /// No description provided for @commonOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get commonOn;

  /// No description provided for @commonOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get commonOff;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get commonSkip;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get commonShare;

  /// No description provided for @commonOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get commonOpen;

  /// No description provided for @commonRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get commonRename;

  /// No description provided for @commonRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get commonRefresh;

  /// No description provided for @commonNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Not configured'**
  String get commonNotConfigured;

  /// No description provided for @commonStored.
  ///
  /// In en, this message translates to:
  /// **'Stored'**
  String get commonStored;

  /// No description provided for @commonNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get commonNone;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navHomes.
  ///
  /// In en, this message translates to:
  /// **'Homes'**
  String get navHomes;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguagePortuguese.
  ///
  /// In en, this message translates to:
  /// **'Português (Portugal)'**
  String get settingsLanguagePortuguese;

  /// No description provided for @settingsCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get settingsCurrency;

  /// No description provided for @settingsCurrencySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Used for item values, dashboard totals and exports'**
  String get settingsCurrencySubtitle;

  /// No description provided for @settingsCurrencySelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Select currency'**
  String get settingsCurrencySelectTitle;

  /// No description provided for @settingsSectionData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsSectionData;

  /// No description provided for @settingsManageCategories.
  ///
  /// In en, this message translates to:
  /// **'Manage categories'**
  String get settingsManageCategories;

  /// No description provided for @settingsDatabase.
  ///
  /// In en, this message translates to:
  /// **'Database'**
  String get settingsDatabase;

  /// No description provided for @settingsDatabaseLocal.
  ///
  /// In en, this message translates to:
  /// **'Local SQLite (Drift)'**
  String get settingsDatabaseLocal;

  /// No description provided for @settingsDatabaseTables.
  ///
  /// In en, this message translates to:
  /// **'Local SQLite · {count} tables'**
  String settingsDatabaseTables(int count);

  /// No description provided for @settingsExportExcel.
  ///
  /// In en, this message translates to:
  /// **'Export to Excel'**
  String get settingsExportExcel;

  /// No description provided for @settingsExportExcelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Export a home to a formatted .xlsx file'**
  String get settingsExportExcelSubtitle;

  /// No description provided for @settingsScanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get settingsScanQr;

  /// No description provided for @settingsScanQrSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open an item or room from its QR code'**
  String get settingsScanQrSubtitle;

  /// No description provided for @settingsSectionBackupSync.
  ///
  /// In en, this message translates to:
  /// **'Backup & sync'**
  String get settingsSectionBackupSync;

  /// No description provided for @settingsBackupRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup and restore'**
  String get settingsBackupRestore;

  /// No description provided for @settingsBackupRestoreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backups, restore and sync'**
  String get settingsBackupRestoreSubtitle;

  /// No description provided for @settingsAutomaticBackups.
  ///
  /// In en, this message translates to:
  /// **'Automatic backups'**
  String get settingsAutomaticBackups;

  /// No description provided for @settingsAutomaticBackupsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Background encrypted backups and key storage'**
  String get settingsAutomaticBackupsSubtitle;

  /// No description provided for @settingsDriveSync.
  ///
  /// In en, this message translates to:
  /// **'Google Drive sync'**
  String get settingsDriveSync;

  /// No description provided for @settingsDriveSyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Connect Drive to upload/restore backups'**
  String get settingsDriveSyncSubtitle;

  /// No description provided for @settingsSectionSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSectionSecurity;

  /// No description provided for @settingsSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSecurity;

  /// No description provided for @settingsSecuritySubtitle.
  ///
  /// In en, this message translates to:
  /// **'App lock, PIN and biometric unlock'**
  String get settingsSecuritySubtitle;

  /// No description provided for @settingsSectionAppStatus.
  ///
  /// In en, this message translates to:
  /// **'App status'**
  String get settingsSectionAppStatus;

  /// No description provided for @settingsAppVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get settingsAppVersion;

  /// No description provided for @settingsDatabaseSchema.
  ///
  /// In en, this message translates to:
  /// **'Database schema'**
  String get settingsDatabaseSchema;

  /// No description provided for @settingsSchemaVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsSchemaVersion(Object version);

  /// No description provided for @settingsBackupFormat.
  ///
  /// In en, this message translates to:
  /// **'Backup format'**
  String get settingsBackupFormat;

  /// No description provided for @settingsBackupFormatVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsBackupFormatVersion(Object version);

  /// No description provided for @settingsSectionHelpAbout.
  ///
  /// In en, this message translates to:
  /// **'Help & about'**
  String get settingsSectionHelpAbout;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About HomeVault'**
  String get settingsAbout;

  /// No description provided for @settingsAboutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy summary and what HomeVault does'**
  String get settingsAboutSubtitle;

  /// No description provided for @settingsHelpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get settingsHelpSupport;

  /// No description provided for @settingsHelpSupportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Setup, security and troubleshooting guides'**
  String get settingsHelpSupportSubtitle;

  /// No description provided for @settingsHelpDialogContent.
  ///
  /// In en, this message translates to:
  /// **'HomeVault ships with step-by-step guides in the project\'s docs/ folder:\n\n• Google Drive setup and OAuth\n• Privacy and security notes\n• Secure backup key and automation\n• Troubleshooting Drive sync\n• Release build, signing and device testing\n\nFor live Drive status, open Google Drive sync → Diagnostics.'**
  String get settingsHelpDialogContent;

  /// No description provided for @settingsBackupSyncStatus.
  ///
  /// In en, this message translates to:
  /// **'Backup & sync status'**
  String get settingsBackupSyncStatus;

  /// No description provided for @settingsStatusAutomaticBackups.
  ///
  /// In en, this message translates to:
  /// **'Automatic backups'**
  String get settingsStatusAutomaticBackups;

  /// No description provided for @settingsStatusBackupKey.
  ///
  /// In en, this message translates to:
  /// **'Backup key'**
  String get settingsStatusBackupKey;

  /// No description provided for @settingsStatusLastBackup.
  ///
  /// In en, this message translates to:
  /// **'Last automatic backup'**
  String get settingsStatusLastBackup;

  /// No description provided for @settingsStatusLastSync.
  ///
  /// In en, this message translates to:
  /// **'Last automatic sync'**
  String get settingsStatusLastSync;

  /// No description provided for @conditionNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get conditionNew;

  /// No description provided for @conditionGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get conditionGood;

  /// No description provided for @conditionUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get conditionUsed;

  /// No description provided for @conditionNeedsRepair.
  ///
  /// In en, this message translates to:
  /// **'Needs repair'**
  String get conditionNeedsRepair;

  /// No description provided for @conditionDamaged.
  ///
  /// In en, this message translates to:
  /// **'Damaged'**
  String get conditionDamaged;

  /// No description provided for @conditionUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get conditionUnknown;

  /// No description provided for @fieldTypeText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get fieldTypeText;

  /// No description provided for @fieldTypeLongText.
  ///
  /// In en, this message translates to:
  /// **'Long text'**
  String get fieldTypeLongText;

  /// No description provided for @fieldTypeInteger.
  ///
  /// In en, this message translates to:
  /// **'Integer'**
  String get fieldTypeInteger;

  /// No description provided for @fieldTypeDecimal.
  ///
  /// In en, this message translates to:
  /// **'Decimal'**
  String get fieldTypeDecimal;

  /// No description provided for @fieldTypeCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get fieldTypeCurrency;

  /// No description provided for @fieldTypeDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get fieldTypeDate;

  /// No description provided for @fieldTypeBoolean.
  ///
  /// In en, this message translates to:
  /// **'Yes / No'**
  String get fieldTypeBoolean;

  /// No description provided for @fieldTypeSingleSelect.
  ///
  /// In en, this message translates to:
  /// **'Single select'**
  String get fieldTypeSingleSelect;

  /// No description provided for @fieldTypeMultiSelect.
  ///
  /// In en, this message translates to:
  /// **'Multi select'**
  String get fieldTypeMultiSelect;

  /// No description provided for @fieldTypeBarcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get fieldTypeBarcode;

  /// No description provided for @fieldTypeUrl.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get fieldTypeUrl;

  /// No description provided for @fieldTypeDimensions.
  ///
  /// In en, this message translates to:
  /// **'Dimensions'**
  String get fieldTypeDimensions;

  /// No description provided for @fieldTypeWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get fieldTypeWeight;

  /// No description provided for @backupConfirmStoreKeyReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm to store a backup key'**
  String get backupConfirmStoreKeyReason;

  /// No description provided for @backupPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get backupPasswordTitle;

  /// No description provided for @backupStoreKeyMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter the password used to encrypt your backups. HomeVault will store only an encrypted KEY (never the password) so automatic backups can run. Use the same password you use for manual backups and Drive sync.'**
  String get backupStoreKeyMessage;

  /// No description provided for @backupKeyStoredSecurely.
  ///
  /// In en, this message translates to:
  /// **'Backup key stored securely.'**
  String get backupKeyStoredSecurely;

  /// No description provided for @backupCouldNotStoreKey.
  ///
  /// In en, this message translates to:
  /// **'Could not store the backup key.'**
  String get backupCouldNotStoreKey;

  /// No description provided for @backupConfirmRemoveStoredKeyReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm to remove the stored backup key'**
  String get backupConfirmRemoveStoredKeyReason;

  /// No description provided for @backupRemoveStoredKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove stored backup key?'**
  String get backupRemoveStoredKeyTitle;

  /// No description provided for @backupRemoveStoredKeyMessage.
  ///
  /// In en, this message translates to:
  /// **'Automatic and background backups will stop until you store a key again. Your existing backups and inventory are NOT deleted.'**
  String get backupRemoveStoredKeyMessage;

  /// No description provided for @backupStoredKeyRemoved.
  ///
  /// In en, this message translates to:
  /// **'Stored backup key removed.'**
  String get backupStoredKeyRemoved;

  /// No description provided for @backupAutoSyncDriveFailedStatus.
  ///
  /// In en, this message translates to:
  /// **'Automatic Drive sync did not complete. Open Google Drive to sync manually.'**
  String get backupAutoSyncDriveFailedStatus;

  /// No description provided for @backupRunningTestBackup.
  ///
  /// In en, this message translates to:
  /// **'Running test backup…'**
  String get backupRunningTestBackup;

  /// No description provided for @backupTestNotCreated.
  ///
  /// In en, this message translates to:
  /// **'Test backup not created: no usable key, or a backup is already running. Try again in a moment.'**
  String get backupTestNotCreated;

  /// No description provided for @backupTestSkippedStatus.
  ///
  /// In en, this message translates to:
  /// **'Test backup skipped: no usable key or backup already running.'**
  String get backupTestSkippedStatus;

  /// No description provided for @backupTestCreated.
  ///
  /// In en, this message translates to:
  /// **'Test backup created successfully.'**
  String get backupTestCreated;

  /// No description provided for @backupTestFailed.
  ///
  /// In en, this message translates to:
  /// **'Test backup failed.'**
  String get backupTestFailed;

  /// No description provided for @backupTestFailedStatus.
  ///
  /// In en, this message translates to:
  /// **'Test backup failed.'**
  String get backupTestFailedStatus;

  /// No description provided for @backupConfirmCreateReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm to create a backup'**
  String get backupConfirmCreateReason;

  /// No description provided for @backupSetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Set backup password'**
  String get backupSetPasswordTitle;

  /// No description provided for @backupCreatePasswordMessage.
  ///
  /// In en, this message translates to:
  /// **'This password encrypts your backup. If you lose it, the backup cannot be recovered.'**
  String get backupCreatePasswordMessage;

  /// No description provided for @backupCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup failed: {error}'**
  String backupCreateFailed(String error);

  /// No description provided for @backupCreated.
  ///
  /// In en, this message translates to:
  /// **'Backup created: {itemsCount} items'**
  String backupCreated(int itemsCount);

  /// No description provided for @backupShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Share failed: {error}'**
  String backupShareFailed(String error);

  /// No description provided for @backupDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete backup?'**
  String get backupDeleteTitle;

  /// No description provided for @backupDeleted.
  ///
  /// In en, this message translates to:
  /// **'Backup deleted'**
  String get backupDeleted;

  /// No description provided for @backupDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Delete failed: {error}'**
  String backupDeleteFailed(String error);

  /// No description provided for @backupConfirmInspectReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm to inspect this backup'**
  String get backupConfirmInspectReason;

  /// No description provided for @backupReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read backup: {error}'**
  String backupReadFailed(String error);

  /// No description provided for @backupConfirmRestoreReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm to restore a backup'**
  String get backupConfirmRestoreReason;

  /// No description provided for @backupReplaceAllDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace all data?'**
  String get backupReplaceAllDataTitle;

  /// No description provided for @backupReplaceAllDataMessage.
  ///
  /// In en, this message translates to:
  /// **'This replaces ALL current data with the backup. A safety backup of your current data is created first. The app will apply the restore on the next launch.'**
  String get backupReplaceAllDataMessage;

  /// No description provided for @backupReplaceAction.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get backupReplaceAction;

  /// No description provided for @backupRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed: {error}'**
  String backupRestoreFailed(String error);

  /// No description provided for @backupRestartRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Restart required'**
  String get backupRestartRequiredTitle;

  /// No description provided for @backupRestartRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'The backup will be applied next time you open HomeVault. Please close and reopen the app.'**
  String get backupRestartRequiredMessage;

  /// No description provided for @backupMergeFailed.
  ///
  /// In en, this message translates to:
  /// **'Merge failed: {error}'**
  String backupMergeFailed(String error);

  /// No description provided for @backupImportCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Import complete'**
  String get backupImportCompleteTitle;

  /// No description provided for @backupImportCompleteSummary.
  ///
  /// In en, this message translates to:
  /// **'Items imported: {itemsImported}\nHomes: {homesImported}  Rooms: {roomsImported}\nDuplicates skipped: {duplicatesSkipped}\nDuplicates replaced: {duplicatesReplaced}\nPhotos: {photosRestored}  Attachments: {attachmentsRestored}{warningsCount, plural, =0{} one{\n\n1 warning.} other{\n\n{warningsCount} warnings.}}'**
  String backupImportCompleteSummary(
    int itemsImported,
    int homesImported,
    int roomsImported,
    int duplicatesSkipped,
    int duplicatesReplaced,
    int photosRestored,
    int attachmentsRestored,
    int warningsCount,
  );

  /// No description provided for @backupEnterPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter backup password'**
  String get backupEnterPasswordTitle;

  /// No description provided for @backupEnterPasswordMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter the password used to create this backup.'**
  String get backupEnterPasswordMessage;

  /// No description provided for @backupChooseImportModeTitle.
  ///
  /// In en, this message translates to:
  /// **'How should this backup be applied?'**
  String get backupChooseImportModeTitle;

  /// No description provided for @backupReplaceAllData.
  ///
  /// In en, this message translates to:
  /// **'Replace all data'**
  String get backupReplaceAllData;

  /// No description provided for @backupReplaceAllDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Wipe current data and restore the backup'**
  String get backupReplaceAllDataSubtitle;

  /// No description provided for @backupMergeIntoCurrentData.
  ///
  /// In en, this message translates to:
  /// **'Merge into current data'**
  String get backupMergeIntoCurrentData;

  /// No description provided for @backupMergeIntoCurrentDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add new records, handle duplicates'**
  String get backupMergeIntoCurrentDataSubtitle;

  /// No description provided for @backupChooseDuplicateStrategyTitle.
  ///
  /// In en, this message translates to:
  /// **'When an item already exists…'**
  String get backupChooseDuplicateStrategyTitle;

  /// No description provided for @backupSkipDuplicatesSafest.
  ///
  /// In en, this message translates to:
  /// **'Skip duplicates (safest)'**
  String get backupSkipDuplicatesSafest;

  /// No description provided for @backupKeepBoth.
  ///
  /// In en, this message translates to:
  /// **'Keep both'**
  String get backupKeepBoth;

  /// No description provided for @backupReplaceWithImported.
  ///
  /// In en, this message translates to:
  /// **'Replace with imported'**
  String get backupReplaceWithImported;

  /// No description provided for @backupReplaceWithImportedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Overwrites existing items'**
  String get backupReplaceWithImportedSubtitle;

  /// No description provided for @backupKeepMostRecentlyUpdated.
  ///
  /// In en, this message translates to:
  /// **'Keep most recently updated'**
  String get backupKeepMostRecentlyUpdated;

  /// No description provided for @backupDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup details'**
  String get backupDetailsTitle;

  /// No description provided for @backupTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get backupTypeLabel;

  /// No description provided for @backupCreatedLabel.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get backupCreatedLabel;

  /// No description provided for @backupSchemaVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Schema version'**
  String get backupSchemaVersionLabel;

  /// No description provided for @backupHomesLabel.
  ///
  /// In en, this message translates to:
  /// **'Homes'**
  String get backupHomesLabel;

  /// No description provided for @backupRoomsLabel.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get backupRoomsLabel;

  /// No description provided for @backupItemsLabel.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get backupItemsLabel;

  /// No description provided for @backupPhotosLabel.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get backupPhotosLabel;

  /// No description provided for @backupAttachmentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get backupAttachmentsLabel;

  /// No description provided for @backupEncryptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Encryption'**
  String get backupEncryptionLabel;

  /// No description provided for @backupAutomaticBackupsTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic backups'**
  String get backupAutomaticBackupsTitle;

  /// No description provided for @backupStatusSection.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get backupStatusSection;

  /// No description provided for @backupStatusError.
  ///
  /// In en, this message translates to:
  /// **'Status error: {error}'**
  String backupStatusError(String error);

  /// No description provided for @backupKeyError.
  ///
  /// In en, this message translates to:
  /// **'Key error: {error}'**
  String backupKeyError(String error);

  /// No description provided for @backupSecureBackupKeySection.
  ///
  /// In en, this message translates to:
  /// **'Secure backup key'**
  String get backupSecureBackupKeySection;

  /// No description provided for @backupBackgroundBackupsSection.
  ///
  /// In en, this message translates to:
  /// **'Background backups'**
  String get backupBackgroundBackupsSection;

  /// No description provided for @backupSettingsError.
  ///
  /// In en, this message translates to:
  /// **'Settings error: {error}'**
  String backupSettingsError(String error);

  /// No description provided for @backupTestSection.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get backupTestSection;

  /// No description provided for @backupRunTestNow.
  ///
  /// In en, this message translates to:
  /// **'Run test backup now'**
  String get backupRunTestNow;

  /// No description provided for @backupTestNowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Creates an encrypted snapshot using the stored key'**
  String get backupTestNowSubtitle;

  /// No description provided for @backupHowThisWorks.
  ///
  /// In en, this message translates to:
  /// **'How this works'**
  String get backupHowThisWorks;

  /// No description provided for @backupAutomaticIntro.
  ///
  /// In en, this message translates to:
  /// **'HomeVault never stores your backup password. To run backups automatically, it stores an encrypted KEY derived from your password, protected by the Android Keystore. You can remove it at any time. This is for personal/family convenience, not high-security use.'**
  String get backupAutomaticIntro;

  /// No description provided for @backupLastAutomaticBackup.
  ///
  /// In en, this message translates to:
  /// **'Last automatic backup'**
  String get backupLastAutomaticBackup;

  /// No description provided for @backupLastAutomaticSync.
  ///
  /// In en, this message translates to:
  /// **'Last automatic sync'**
  String get backupLastAutomaticSync;

  /// No description provided for @backupLastAttempt.
  ///
  /// In en, this message translates to:
  /// **'Last attempt'**
  String get backupLastAttempt;

  /// No description provided for @backupOutcomeSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get backupOutcomeSuccess;

  /// No description provided for @backupOutcomeSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get backupOutcomeSkipped;

  /// No description provided for @backupOutcomeFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get backupOutcomeFailed;

  /// No description provided for @backupLastAttemptValue.
  ///
  /// In en, this message translates to:
  /// **'{when} · {outcome}'**
  String backupLastAttemptValue(String when, String outcome);

  /// No description provided for @backupKeyStoredBackgroundEnabled.
  ///
  /// In en, this message translates to:
  /// **'Secure key stored · background enabled'**
  String get backupKeyStoredBackgroundEnabled;

  /// No description provided for @backupKeyStoredForegroundOnly.
  ///
  /// In en, this message translates to:
  /// **'Secure key stored · foreground only'**
  String get backupKeyStoredForegroundOnly;

  /// No description provided for @backupKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup key'**
  String get backupKeyTitle;

  /// No description provided for @backupSinceDate.
  ///
  /// In en, this message translates to:
  /// **'since\n{date}'**
  String backupSinceDate(String date);

  /// No description provided for @backupReplaceStoredKey.
  ///
  /// In en, this message translates to:
  /// **'Replace stored backup key'**
  String get backupReplaceStoredKey;

  /// No description provided for @backupStoreKey.
  ///
  /// In en, this message translates to:
  /// **'Store backup key'**
  String get backupStoreKey;

  /// No description provided for @backupKeyRequiresPin.
  ///
  /// In en, this message translates to:
  /// **'Requires PIN/biometric · password not stored'**
  String get backupKeyRequiresPin;

  /// No description provided for @backupRemoveStoredKey.
  ///
  /// In en, this message translates to:
  /// **'Remove stored backup key'**
  String get backupRemoveStoredKey;

  /// No description provided for @backupRemoveStoredKeySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stops automatic backups; keeps your data'**
  String get backupRemoveStoredKeySubtitle;

  /// No description provided for @backupAllowBackgroundKeyUse.
  ///
  /// In en, this message translates to:
  /// **'Allow background use of the key'**
  String get backupAllowBackgroundKeyUse;

  /// No description provided for @backupAllowBackgroundKeyUseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Let scheduled backups use the stored key while the app is closed'**
  String get backupAllowBackgroundKeyUseSubtitle;

  /// No description provided for @backupScheduledBackground.
  ///
  /// In en, this message translates to:
  /// **'Scheduled background backups'**
  String get backupScheduledBackground;

  /// No description provided for @backupScheduledBackgroundInterval.
  ///
  /// In en, this message translates to:
  /// **'About every {hours}h when conditions allow'**
  String backupScheduledBackgroundInterval(int hours);

  /// No description provided for @backupRequiresBackgroundEnabledKey.
  ///
  /// In en, this message translates to:
  /// **'Requires a background-enabled key above'**
  String get backupRequiresBackgroundEnabledKey;

  /// No description provided for @backupWifiOnly.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi (unmetered) only'**
  String get backupWifiOnly;

  /// No description provided for @backupOnlyWhileCharging.
  ///
  /// In en, this message translates to:
  /// **'Only while charging'**
  String get backupOnlyWhileCharging;

  /// No description provided for @backupAutoUploadDrivePublisher.
  ///
  /// In en, this message translates to:
  /// **'Auto-upload to Google Drive (publisher)'**
  String get backupAutoUploadDrivePublisher;

  /// No description provided for @backupAutoUploadDrivePublisherSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Uploads on the next foreground sync; background upload is best-effort'**
  String get backupAutoUploadDrivePublisherSubtitle;

  /// No description provided for @backupPasswordExplainer.
  ///
  /// In en, this message translates to:
  /// **'App PIN vs backup password: the app PIN unlocks HomeVault on this device. The backup password encrypts your .hvbackup files and is required to restore them. They are different secrets. HomeVault stores only a salted hash of your PIN and an encrypted key derived from your backup password — never the password itself.'**
  String get backupPasswordExplainer;

  /// No description provided for @backupRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup & restore'**
  String get backupRestoreTitle;

  /// No description provided for @backupCreateSection.
  ///
  /// In en, this message translates to:
  /// **'Create backup'**
  String get backupCreateSection;

  /// No description provided for @backupCreateIntro.
  ///
  /// In en, this message translates to:
  /// **'Backups are encrypted with a password you choose. Keep it safe — it cannot be recovered.'**
  String get backupCreateIntro;

  /// No description provided for @backupFullBackup.
  ///
  /// In en, this message translates to:
  /// **'Full backup'**
  String get backupFullBackup;

  /// No description provided for @backupLightDataOnly.
  ///
  /// In en, this message translates to:
  /// **'Light (data only)'**
  String get backupLightDataOnly;

  /// No description provided for @backupRestoreFromFile.
  ///
  /// In en, this message translates to:
  /// **'Restore from file'**
  String get backupRestoreFromFile;

  /// No description provided for @backupRestoreFromFileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import a .hvbackup file from your device'**
  String get backupRestoreFromFileSubtitle;

  /// No description provided for @backupAutomaticBackupsInSessionSection.
  ///
  /// In en, this message translates to:
  /// **'Automatic backups (in-session)'**
  String get backupAutomaticBackupsInSessionSection;

  /// No description provided for @backupSyncSection.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get backupSyncSection;

  /// No description provided for @backupHistorySection.
  ///
  /// In en, this message translates to:
  /// **'Backup history'**
  String get backupHistorySection;

  /// No description provided for @backupHistoryError.
  ///
  /// In en, this message translates to:
  /// **'History error: {error}'**
  String backupHistoryError(String error);

  /// No description provided for @backupNoBackupsYet.
  ///
  /// In en, this message translates to:
  /// **'No backups yet.'**
  String get backupNoBackupsYet;

  /// No description provided for @backupAutomaticSnapshots.
  ///
  /// In en, this message translates to:
  /// **'Automatic snapshots'**
  String get backupAutomaticSnapshots;

  /// No description provided for @backupAutomaticSnapshotsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Runs while the app is open and a password is set this session'**
  String get backupAutomaticSnapshotsSubtitle;

  /// No description provided for @backupSnapshotsToKeep.
  ///
  /// In en, this message translates to:
  /// **'Snapshots to keep'**
  String get backupSnapshotsToKeep;

  /// No description provided for @backupSnapshotsMostRecent.
  ///
  /// In en, this message translates to:
  /// **'{count} most recent'**
  String backupSnapshotsMostRecent(int count);

  /// No description provided for @backupInSessionSnapshotsNote.
  ///
  /// In en, this message translates to:
  /// **'In-session snapshots run only while the app is open and a password is set this session. For backups that run while the app is closed, store a backup key under \"Automatic backups\".'**
  String get backupInSessionSnapshotsNote;

  /// No description provided for @backupAutomaticBackupsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Secure key, background scheduling and status'**
  String get backupAutomaticBackupsSubtitle;

  /// No description provided for @backupRecordSizeSuffix.
  ///
  /// In en, this message translates to:
  /// **' · {size} MB'**
  String backupRecordSizeSuffix(String size);

  /// No description provided for @backupRecordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{type} · {date}{sizeSuffix}'**
  String backupRecordSubtitle(String type, String date, String sizeSuffix);

  /// No description provided for @backupRestoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get backupRestoreAction;

  /// No description provided for @backupInspectAction.
  ///
  /// In en, this message translates to:
  /// **'Inspect'**
  String get backupInspectAction;

  /// No description provided for @backupPasswordMinLengthError.
  ///
  /// In en, this message translates to:
  /// **'Use at least 6 characters.'**
  String get backupPasswordMinLengthError;

  /// No description provided for @backupPasswordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get backupPasswordsDoNotMatch;

  /// No description provided for @backupPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get backupPasswordLabel;

  /// No description provided for @backupRepeatPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat password'**
  String get backupRepeatPasswordLabel;

  /// No description provided for @backupTypeFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get backupTypeFull;

  /// No description provided for @backupTypeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get backupTypeLight;

  /// No description provided for @dashboardMetricHomes.
  ///
  /// In en, this message translates to:
  /// **'Homes'**
  String get dashboardMetricHomes;

  /// No description provided for @dashboardMetricRooms.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get dashboardMetricRooms;

  /// No description provided for @dashboardMetricItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get dashboardMetricItems;

  /// No description provided for @dashboardMetricEstimatedValue.
  ///
  /// In en, this message translates to:
  /// **'Est. value'**
  String get dashboardMetricEstimatedValue;

  /// No description provided for @dashboardMetricPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get dashboardMetricPhotos;

  /// No description provided for @dashboardMetricWithAttachment.
  ///
  /// In en, this message translates to:
  /// **'With attachment'**
  String get dashboardMetricWithAttachment;

  /// No description provided for @dashboardMetricNoPhotos.
  ///
  /// In en, this message translates to:
  /// **'No photos'**
  String get dashboardMetricNoPhotos;

  /// No description provided for @dashboardMetricNoAttachment.
  ///
  /// In en, this message translates to:
  /// **'No attachment'**
  String get dashboardMetricNoAttachment;

  /// No description provided for @dashboardWarrantyExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Warranty expiring soon ({count})'**
  String dashboardWarrantyExpiringSoon(int count);

  /// No description provided for @dashboardNoWarrantiesExpiring.
  ///
  /// In en, this message translates to:
  /// **'No warranties expiring in 30 days'**
  String get dashboardNoWarrantiesExpiring;

  /// No description provided for @dashboardValueByHome.
  ///
  /// In en, this message translates to:
  /// **'Value by home'**
  String get dashboardValueByHome;

  /// No description provided for @dashboardNoItemsYet.
  ///
  /// In en, this message translates to:
  /// **'No items yet'**
  String get dashboardNoItemsYet;

  /// No description provided for @dashboardTopRoomsByValue.
  ///
  /// In en, this message translates to:
  /// **'Top rooms by value'**
  String get dashboardTopRoomsByValue;

  /// No description provided for @dashboardTopCategories.
  ///
  /// In en, this message translates to:
  /// **'Top categories'**
  String get dashboardTopCategories;

  /// No description provided for @dashboardItemsByCondition.
  ///
  /// In en, this message translates to:
  /// **'Items by condition'**
  String get dashboardItemsByCondition;

  /// No description provided for @dashboardRecentlyAdded.
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get dashboardRecentlyAdded;

  /// No description provided for @dashboardNothingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet'**
  String get dashboardNothingYet;

  /// No description provided for @dashboardRecentlyUpdated.
  ///
  /// In en, this message translates to:
  /// **'Recently updated'**
  String get dashboardRecentlyUpdated;

  /// No description provided for @dashboardItemsWithoutBarcode.
  ///
  /// In en, this message translates to:
  /// **'Items without barcode ({count})'**
  String dashboardItemsWithoutBarcode(int count);

  /// No description provided for @dashboardAllItemsHaveBarcode.
  ///
  /// In en, this message translates to:
  /// **'All items have a barcode'**
  String get dashboardAllItemsHaveBarcode;

  /// No description provided for @dashboardOpenSearchReviewBarcode.
  ///
  /// In en, this message translates to:
  /// **'Open Search to review items by barcode'**
  String get dashboardOpenSearchReviewBarcode;

  /// No description provided for @homesTitle.
  ///
  /// In en, this message translates to:
  /// **'Homes'**
  String get homesTitle;

  /// No description provided for @homesNewHome.
  ///
  /// In en, this message translates to:
  /// **'New home'**
  String get homesNewHome;

  /// No description provided for @homesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No homes yet'**
  String get homesEmptyTitle;

  /// No description provided for @homesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Create your first home or inventory to get started.'**
  String get homesEmptyMessage;

  /// No description provided for @homesDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homesDetailTitle;

  /// No description provided for @homesExportToExcel.
  ///
  /// In en, this message translates to:
  /// **'Export to Excel'**
  String get homesExportToExcel;

  /// No description provided for @homesNewRoom.
  ///
  /// In en, this message translates to:
  /// **'New room'**
  String get homesNewRoom;

  /// No description provided for @homesNotFound.
  ///
  /// In en, this message translates to:
  /// **'Home not found'**
  String get homesNotFound;

  /// No description provided for @homesRooms.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get homesRooms;

  /// No description provided for @homesNoRoomsYet.
  ///
  /// In en, this message translates to:
  /// **'No rooms yet'**
  String get homesNoRoomsYet;

  /// No description provided for @homesNoRoomsMessage.
  ///
  /// In en, this message translates to:
  /// **'Add rooms such as Kitchen, Bedroom, Garage.'**
  String get homesNoRoomsMessage;

  /// No description provided for @homesFloorLabel.
  ///
  /// In en, this message translates to:
  /// **'Floor: {floor}'**
  String homesFloorLabel(String floor);

  /// No description provided for @homesDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String homesDeleteConfirm(String name);

  /// No description provided for @homesDeleteSoftDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This can be restored later (soft delete).'**
  String get homesDeleteSoftDeleteMessage;

  /// No description provided for @homesDetailDeleteSubject.
  ///
  /// In en, this message translates to:
  /// **'home'**
  String get homesDetailDeleteSubject;

  /// No description provided for @homesEditHome.
  ///
  /// In en, this message translates to:
  /// **'Edit home'**
  String get homesEditHome;

  /// No description provided for @homesNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name *'**
  String get homesNameLabel;

  /// No description provided for @homesNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get homesNameRequired;

  /// No description provided for @homesDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get homesDescriptionLabel;

  /// No description provided for @homesAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get homesAddressLabel;

  /// No description provided for @homesIconLabel.
  ///
  /// In en, this message translates to:
  /// **'Icon (emoji or name, optional)'**
  String get homesIconLabel;

  /// No description provided for @homesSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get homesSaveChanges;

  /// No description provided for @homesCreateHome.
  ///
  /// In en, this message translates to:
  /// **'Create home'**
  String get homesCreateHome;

  /// No description provided for @itemsDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get itemsDetailTitle;

  /// No description provided for @itemsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New item'**
  String get itemsNewTitle;

  /// No description provided for @itemsEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get itemsEditTitle;

  /// No description provided for @itemsNotFound.
  ///
  /// In en, this message translates to:
  /// **'Item not found'**
  String get itemsNotFound;

  /// No description provided for @itemsItemTarget.
  ///
  /// In en, this message translates to:
  /// **'item'**
  String get itemsItemTarget;

  /// No description provided for @itemsPhotoTarget.
  ///
  /// In en, this message translates to:
  /// **'photo'**
  String get itemsPhotoTarget;

  /// No description provided for @itemsAttachmentTarget.
  ///
  /// In en, this message translates to:
  /// **'attachment'**
  String get itemsAttachmentTarget;

  /// No description provided for @itemsDeleteTargetTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {target}?'**
  String itemsDeleteTargetTitle(String target);

  /// No description provided for @itemsDeleteSoftDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This can be restored later (soft delete).'**
  String get itemsDeleteSoftDeleteMessage;

  /// No description provided for @itemsQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Item QR'**
  String get itemsQrTitle;

  /// No description provided for @itemsFieldsTitle.
  ///
  /// In en, this message translates to:
  /// **'Item fields'**
  String get itemsFieldsTitle;

  /// No description provided for @itemsQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get itemsQuantityLabel;

  /// No description provided for @itemsConditionLabel.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get itemsConditionLabel;

  /// No description provided for @itemsBrandLabel.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get itemsBrandLabel;

  /// No description provided for @itemsModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get itemsModelLabel;

  /// No description provided for @itemsSerialNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Serial number'**
  String get itemsSerialNumberLabel;

  /// No description provided for @itemsBarcodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get itemsBarcodeLabel;

  /// No description provided for @itemsPurchaseDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Purchase date'**
  String get itemsPurchaseDateLabel;

  /// No description provided for @itemsPurchasePriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Purchase price'**
  String get itemsPurchasePriceLabel;

  /// No description provided for @itemsEstimatedValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Estimated value'**
  String get itemsEstimatedValueLabel;

  /// No description provided for @itemsTotalEstimatedLabel.
  ///
  /// In en, this message translates to:
  /// **'Total estimated'**
  String get itemsTotalEstimatedLabel;

  /// No description provided for @itemsWarrantyUntilLabel.
  ///
  /// In en, this message translates to:
  /// **'Warranty until'**
  String get itemsWarrantyUntilLabel;

  /// No description provided for @itemsNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get itemsNotesLabel;

  /// No description provided for @itemsQrValueLabel.
  ///
  /// In en, this message translates to:
  /// **'QR value'**
  String get itemsQrValueLabel;

  /// No description provided for @itemsCustomFieldsTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom fields'**
  String get itemsCustomFieldsTitle;

  /// No description provided for @itemsHomeAndRoomRequired.
  ///
  /// In en, this message translates to:
  /// **'Home and room are required.'**
  String get itemsHomeAndRoomRequired;

  /// No description provided for @itemsNameRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Name *'**
  String get itemsNameRequiredLabel;

  /// No description provided for @itemsNameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get itemsNameRequiredError;

  /// No description provided for @itemsHomeRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Home *'**
  String get itemsHomeRequiredLabel;

  /// No description provided for @itemsRoomRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Room *'**
  String get itemsRoomRequiredLabel;

  /// No description provided for @itemsCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get itemsCategoryLabel;

  /// No description provided for @itemsSubcategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Subcategory'**
  String get itemsSubcategoryLabel;

  /// No description provided for @itemsDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get itemsDescriptionLabel;

  /// No description provided for @itemsMoreDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'More details'**
  String get itemsMoreDetailsTitle;

  /// No description provided for @itemsScanBarcodeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode'**
  String get itemsScanBarcodeTooltip;

  /// No description provided for @itemsUnspecified.
  ///
  /// In en, this message translates to:
  /// **'Unspecified'**
  String get itemsUnspecified;

  /// No description provided for @itemsSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get itemsSaveChanges;

  /// No description provided for @itemsCreateItem.
  ///
  /// In en, this message translates to:
  /// **'Create item'**
  String get itemsCreateItem;

  /// No description provided for @itemsPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick'**
  String get itemsPickDate;

  /// No description provided for @itemsAttachmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Attachment'**
  String get itemsAttachmentTitle;

  /// No description provided for @itemsReplaceAttachment.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get itemsReplaceAttachment;

  /// No description provided for @itemsNoAttachment.
  ///
  /// In en, this message translates to:
  /// **'No attachment'**
  String get itemsNoAttachment;

  /// No description provided for @itemsCouldNotSaveAttachment.
  ///
  /// In en, this message translates to:
  /// **'Could not save attachment: {error}'**
  String itemsCouldNotSaveAttachment(Object error);

  /// No description provided for @itemsFileNoLongerExists.
  ///
  /// In en, this message translates to:
  /// **'File no longer exists.'**
  String get itemsFileNoLongerExists;

  /// No description provided for @itemsCouldNotOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Could not open file: {error}'**
  String itemsCouldNotOpenFile(Object error);

  /// No description provided for @itemsCouldNotRemove.
  ///
  /// In en, this message translates to:
  /// **'Could not remove: {error}'**
  String itemsCouldNotRemove(Object error);

  /// No description provided for @itemsPhotosCount.
  ///
  /// In en, this message translates to:
  /// **'Photos ({count}/{max})'**
  String itemsPhotosCount(int count, int max);

  /// No description provided for @itemsAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get itemsAddPhoto;

  /// No description provided for @itemsTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get itemsTakePhoto;

  /// No description provided for @itemsChooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get itemsChooseFromGallery;

  /// No description provided for @itemsCouldNotAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Could not add photo: {error}'**
  String itemsCouldNotAddPhoto(Object error);

  /// No description provided for @itemsNoPhotosYet.
  ///
  /// In en, this message translates to:
  /// **'No photos yet'**
  String get itemsNoPhotosYet;

  /// No description provided for @materialFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Material'**
  String get materialFieldLabel;

  /// No description provided for @materialMetal.
  ///
  /// In en, this message translates to:
  /// **'Metal'**
  String get materialMetal;

  /// No description provided for @materialWood.
  ///
  /// In en, this message translates to:
  /// **'Wood'**
  String get materialWood;

  /// No description provided for @materialPlastic.
  ///
  /// In en, this message translates to:
  /// **'Plastic'**
  String get materialPlastic;

  /// No description provided for @materialRubber.
  ///
  /// In en, this message translates to:
  /// **'Rubber'**
  String get materialRubber;

  /// No description provided for @materialGlass.
  ///
  /// In en, this message translates to:
  /// **'Glass'**
  String get materialGlass;

  /// No description provided for @materialCeramic.
  ///
  /// In en, this message translates to:
  /// **'Ceramic'**
  String get materialCeramic;

  /// No description provided for @materialFabric.
  ///
  /// In en, this message translates to:
  /// **'Fabric'**
  String get materialFabric;

  /// No description provided for @materialLeather.
  ///
  /// In en, this message translates to:
  /// **'Leather'**
  String get materialLeather;

  /// No description provided for @materialPaper.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get materialPaper;

  /// No description provided for @materialStone.
  ///
  /// In en, this message translates to:
  /// **'Stone'**
  String get materialStone;

  /// No description provided for @materialConcrete.
  ///
  /// In en, this message translates to:
  /// **'Concrete'**
  String get materialConcrete;

  /// No description provided for @materialComposite.
  ///
  /// In en, this message translates to:
  /// **'Composite'**
  String get materialComposite;

  /// No description provided for @materialOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get materialOther;

  /// No description provided for @exportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export to Excel'**
  String get exportTitle;

  /// No description provided for @exportNoHomesTitle.
  ///
  /// In en, this message translates to:
  /// **'No homes to export'**
  String get exportNoHomesTitle;

  /// No description provided for @exportNoHomesMessage.
  ///
  /// In en, this message translates to:
  /// **'Create a home first.'**
  String get exportNoHomesMessage;

  /// No description provided for @exportChooseHomeDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose a home to export. One .xlsx file is generated with a Summary sheet and one sheet per room.'**
  String get exportChooseHomeDescription;

  /// No description provided for @exportConfirmReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm to export your data'**
  String get exportConfirmReason;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String exportFailed(String error);

  /// No description provided for @exportComplete.
  ///
  /// In en, this message translates to:
  /// **'Export complete'**
  String get exportComplete;

  /// No description provided for @exportOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Open file'**
  String get exportOpenFile;

  /// No description provided for @exportOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open file: {message}'**
  String exportOpenFailed(String message);

  /// No description provided for @exportShareFile.
  ///
  /// In en, this message translates to:
  /// **'Share file'**
  String get exportShareFile;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to HomeVault'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'A private, offline-first inventory for your home and family belongings. Your data stays on your device.'**
  String get onboardingWelcomeBody;

  /// No description provided for @onboardingOrganiseTitle.
  ///
  /// In en, this message translates to:
  /// **'Organise your belongings'**
  String get onboardingOrganiseTitle;

  /// No description provided for @onboardingOrganiseBody.
  ///
  /// In en, this message translates to:
  /// **'Create homes and rooms, then add items with photos, values and custom details.'**
  String get onboardingOrganiseBody;

  /// No description provided for @onboardingLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Lock it down'**
  String get onboardingLockTitle;

  /// No description provided for @onboardingLockBody.
  ///
  /// In en, this message translates to:
  /// **'Optionally protect the app with a PIN and biometric unlock. Set this up later in Settings → Security.'**
  String get onboardingLockBody;

  /// No description provided for @onboardingBackupsTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backups'**
  String get onboardingBackupsTitle;

  /// No description provided for @onboardingBackupsBody.
  ///
  /// In en, this message translates to:
  /// **'Create password-protected backups. HomeVault encrypts them on-device — your password is never stored.'**
  String get onboardingBackupsBody;

  /// No description provided for @onboardingDriveTitle.
  ///
  /// In en, this message translates to:
  /// **'Optional Google Drive sync'**
  String get onboardingDriveTitle;

  /// No description provided for @onboardingDriveBody.
  ///
  /// In en, this message translates to:
  /// **'Keep encrypted backups in your own Google Drive. Entirely optional — connect it from Settings whenever you like.'**
  String get onboardingDriveBody;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingGetStarted;

  /// No description provided for @scannerBarcodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode'**
  String get scannerBarcodeTitle;

  /// No description provided for @scannerQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get scannerQrTitle;

  /// No description provided for @scannerToggleTorch.
  ///
  /// In en, this message translates to:
  /// **'Toggle torch'**
  String get scannerToggleTorch;

  /// No description provided for @scannerSwitchCamera.
  ///
  /// In en, this message translates to:
  /// **'Switch camera'**
  String get scannerSwitchCamera;

  /// No description provided for @scannerPointAtBarcode.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a barcode'**
  String get scannerPointAtBarcode;

  /// No description provided for @scannerPointAtHomeVaultQr.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a HomeVault QR code'**
  String get scannerPointAtHomeVaultQr;

  /// No description provided for @scannerUnsupportedQr.
  ///
  /// In en, this message translates to:
  /// **'Unsupported QR code.'**
  String get scannerUnsupportedQr;

  /// No description provided for @scannerItemNotFound.
  ///
  /// In en, this message translates to:
  /// **'Item not found in this local database.'**
  String get scannerItemNotFound;

  /// No description provided for @scannerRoomNotFound.
  ///
  /// In en, this message translates to:
  /// **'Room not found in this local database.'**
  String get scannerRoomNotFound;

  /// No description provided for @scannerCameraPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is required to scan codes. Enable it in system settings.'**
  String get scannerCameraPermissionRequired;

  /// No description provided for @scannerCameraCouldNotStart.
  ///
  /// In en, this message translates to:
  /// **'Camera could not be started.'**
  String get scannerCameraCouldNotStart;

  /// No description provided for @qrShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not share QR: {error}'**
  String qrShareFailed(String error);

  /// No description provided for @searchScanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get searchScanQr;

  /// No description provided for @searchByBarcode.
  ///
  /// In en, this message translates to:
  /// **'Search by barcode'**
  String get searchByBarcode;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search name, brand, serial, notes…'**
  String get searchHint;

  /// No description provided for @searchHomeFilter.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get searchHomeFilter;

  /// No description provided for @searchAllHomes.
  ///
  /// In en, this message translates to:
  /// **'All homes'**
  String get searchAllHomes;

  /// No description provided for @searchCategoryFilter.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get searchCategoryFilter;

  /// No description provided for @searchAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get searchAllCategories;

  /// No description provided for @searchConditionFilter.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get searchConditionFilter;

  /// No description provided for @searchAnyCondition.
  ///
  /// In en, this message translates to:
  /// **'Any condition'**
  String get searchAnyCondition;

  /// No description provided for @searchConditionNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get searchConditionNew;

  /// No description provided for @searchConditionGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get searchConditionGood;

  /// No description provided for @searchConditionUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get searchConditionUsed;

  /// No description provided for @searchConditionNeedsRepair.
  ///
  /// In en, this message translates to:
  /// **'Needs repair'**
  String get searchConditionNeedsRepair;

  /// No description provided for @searchConditionDamaged.
  ///
  /// In en, this message translates to:
  /// **'Damaged'**
  String get searchConditionDamaged;

  /// No description provided for @searchConditionUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get searchConditionUnknown;

  /// No description provided for @searchSortFilter.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get searchSortFilter;

  /// No description provided for @searchSortRecentlyUpdated.
  ///
  /// In en, this message translates to:
  /// **'Recently updated'**
  String get searchSortRecentlyUpdated;

  /// No description provided for @searchSortNameAz.
  ///
  /// In en, this message translates to:
  /// **'Name A-Z'**
  String get searchSortNameAz;

  /// No description provided for @searchSortCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get searchSortCategory;

  /// No description provided for @searchSortEstimatedValue.
  ///
  /// In en, this message translates to:
  /// **'Estimated value'**
  String get searchSortEstimatedValue;

  /// No description provided for @searchNoItemsFound.
  ///
  /// In en, this message translates to:
  /// **'No items found'**
  String get searchNoItemsFound;

  /// No description provided for @searchTryChangingSearchFilters.
  ///
  /// In en, this message translates to:
  /// **'Try changing the search or filters.'**
  String get searchTryChangingSearchFilters;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About HomeVault'**
  String get aboutTitle;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutSummary.
  ///
  /// In en, this message translates to:
  /// **'HomeVault helps you keep track of everything you own. Catalogue your belongings room by room — with photos, values, documents and custom details — so you always know what you have, what it is worth and where it is. It is ideal for home inventories, insurance records, moving house, or simply staying organised. HomeVault works completely offline: there is no account to create and no server, so your information stays private on your device.'**
  String get aboutSummary;

  /// No description provided for @aboutAuthorTitle.
  ///
  /// In en, this message translates to:
  /// **'About the author'**
  String get aboutAuthorTitle;

  /// No description provided for @aboutAuthorText.
  ///
  /// In en, this message translates to:
  /// **'HomeVault was created by Rui Casaca, who designed and built the app to make personal and family inventory management simple, private and secure.'**
  String get aboutAuthorText;

  /// No description provided for @aboutPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your privacy'**
  String get aboutPrivacyTitle;

  /// No description provided for @aboutPrivacyLocalStorage.
  ///
  /// In en, this message translates to:
  /// **'All inventory, photos and attachments are stored locally in an on-device database.'**
  String get aboutPrivacyLocalStorage;

  /// No description provided for @aboutPrivacyNoTracking.
  ///
  /// In en, this message translates to:
  /// **'No analytics, no ads, no tracking, no third-party servers.'**
  String get aboutPrivacyNoTracking;

  /// No description provided for @aboutPrivacyEncryptedBackups.
  ///
  /// In en, this message translates to:
  /// **'Backups are encrypted (AES-GCM) on your device before they are ever written or uploaded.'**
  String get aboutPrivacyEncryptedBackups;

  /// No description provided for @aboutPrivacyDriveSync.
  ///
  /// In en, this message translates to:
  /// **'Optional Google Drive sync stores only ENCRYPTED backup files in your own Google Drive. They cannot be read without your backup password.'**
  String get aboutPrivacyDriveSync;

  /// No description provided for @aboutPrivacyPasswordNeverStored.
  ///
  /// In en, this message translates to:
  /// **'Your backup password is never stored. Only an encrypted key, protected by the Android Keystore, is kept so automatic backups can run.'**
  String get aboutPrivacyPasswordNeverStored;

  /// No description provided for @aboutPrivacyUninstall.
  ///
  /// In en, this message translates to:
  /// **'Uninstalling the app removes its local data and the stored key. Your existing backup files are not deleted.'**
  String get aboutPrivacyUninstall;

  /// No description provided for @aboutSecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get aboutSecurityTitle;

  /// No description provided for @aboutSecurityAppLock.
  ///
  /// In en, this message translates to:
  /// **'Optional app lock with PIN and biometric unlock.'**
  String get aboutSecurityAppLock;

  /// No description provided for @aboutSecurityEncryptedBackups.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backups with a password only you know.'**
  String get aboutSecurityEncryptedBackups;

  /// No description provided for @aboutSecurityNoPasswordLogs.
  ///
  /// In en, this message translates to:
  /// **'HomeVault never logs passwords or encryption keys.'**
  String get aboutSecurityNoPasswordLogs;

  /// No description provided for @aboutTechnicalDetails.
  ///
  /// In en, this message translates to:
  /// **'Technical details'**
  String get aboutTechnicalDetails;

  /// No description provided for @aboutAppVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get aboutAppVersionLabel;

  /// No description provided for @aboutDatabaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Database'**
  String get aboutDatabaseLabel;

  /// No description provided for @aboutDatabaseValue.
  ///
  /// In en, this message translates to:
  /// **'Local SQLite (Drift)'**
  String get aboutDatabaseValue;

  /// No description provided for @aboutSchemaVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Schema version'**
  String get aboutSchemaVersionLabel;

  /// No description provided for @aboutBackupFormatLabel.
  ///
  /// In en, this message translates to:
  /// **'Backup format'**
  String get aboutBackupFormatLabel;

  /// No description provided for @aboutBackupFormatVersion.
  ///
  /// In en, this message translates to:
  /// **'v{version}'**
  String aboutBackupFormatVersion(int version);

  /// No description provided for @aboutDocsNote.
  ///
  /// In en, this message translates to:
  /// **'Have a question or feedback? HomeVault is designed to be simple and self-explanatory, and your data always stays with you.'**
  String get aboutDocsNote;

  /// No description provided for @sharedConfirmDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {label}?'**
  String sharedConfirmDeleteTitle(String label);

  /// No description provided for @sharedSoftDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This can be restored later (soft delete).'**
  String get sharedSoftDeleteBody;

  /// No description provided for @sharedColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get sharedColor;

  /// No description provided for @roomsTitle.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get roomsTitle;

  /// No description provided for @roomsQrTooltip.
  ///
  /// In en, this message translates to:
  /// **'Room QR'**
  String get roomsQrTooltip;

  /// No description provided for @roomsNewItem.
  ///
  /// In en, this message translates to:
  /// **'New item'**
  String get roomsNewItem;

  /// No description provided for @roomsNotFound.
  ///
  /// In en, this message translates to:
  /// **'Room not found'**
  String get roomsNotFound;

  /// No description provided for @roomsItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get roomsItemsTitle;

  /// No description provided for @roomsNoItemsYet.
  ///
  /// In en, this message translates to:
  /// **'No items yet'**
  String get roomsNoItemsYet;

  /// No description provided for @roomsNoItemsMessage.
  ///
  /// In en, this message translates to:
  /// **'Add items stored in this room.'**
  String get roomsNoItemsMessage;

  /// No description provided for @roomsDeleteRoomTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete room?'**
  String get roomsDeleteRoomTitle;

  /// No description provided for @roomsSoftDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This can be restored later (soft delete).'**
  String get roomsSoftDeleteMessage;

  /// No description provided for @roomsEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit room'**
  String get roomsEditTitle;

  /// No description provided for @roomsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New room'**
  String get roomsNewTitle;

  /// No description provided for @roomsNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name *'**
  String get roomsNameLabel;

  /// No description provided for @roomsNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get roomsNameRequired;

  /// No description provided for @roomsDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get roomsDescriptionLabel;

  /// No description provided for @roomsFloorLabel.
  ///
  /// In en, this message translates to:
  /// **'Floor'**
  String get roomsFloorLabel;

  /// No description provided for @roomsIconLabel.
  ///
  /// In en, this message translates to:
  /// **'Icon (emoji or name, optional)'**
  String get roomsIconLabel;

  /// No description provided for @roomsCreateRoom.
  ///
  /// In en, this message translates to:
  /// **'Create room'**
  String get roomsCreateRoom;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @categoriesNewCategory.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get categoriesNewCategory;

  /// No description provided for @categoriesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No categories'**
  String get categoriesEmpty;

  /// No description provided for @categoriesDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get categoriesDefault;

  /// No description provided for @categoriesDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoriesDetailTitle;

  /// No description provided for @categoriesNewSubcategory.
  ///
  /// In en, this message translates to:
  /// **'New subcategory'**
  String get categoriesNewSubcategory;

  /// No description provided for @categoriesNotFound.
  ///
  /// In en, this message translates to:
  /// **'Category not found'**
  String get categoriesNotFound;

  /// No description provided for @categoriesCustomFieldsTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom fields'**
  String get categoriesCustomFieldsTitle;

  /// No description provided for @categoriesCustomFieldsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fields applied to items in this category'**
  String get categoriesCustomFieldsSubtitle;

  /// No description provided for @categoriesCategoryFieldsTitle.
  ///
  /// In en, this message translates to:
  /// **'Category fields'**
  String get categoriesCategoryFieldsTitle;

  /// No description provided for @categoriesSubcategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Subcategories'**
  String get categoriesSubcategoriesTitle;

  /// No description provided for @categoriesEmptySubcategories.
  ///
  /// In en, this message translates to:
  /// **'No subcategories'**
  String get categoriesEmptySubcategories;

  /// No description provided for @categoriesSubcategoryFieldsTitle.
  ///
  /// In en, this message translates to:
  /// **'Subcategory fields'**
  String get categoriesSubcategoryFieldsTitle;

  /// No description provided for @categoriesDeleteCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete category?'**
  String get categoriesDeleteCategoryTitle;

  /// No description provided for @categoriesDeleteSubcategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete subcategory?'**
  String get categoriesDeleteSubcategoryTitle;

  /// No description provided for @categoriesSoftDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This can be restored later (soft delete).'**
  String get categoriesSoftDeleteMessage;

  /// No description provided for @categoriesEditCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get categoriesEditCategoryTitle;

  /// No description provided for @categoriesNewCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get categoriesNewCategoryTitle;

  /// No description provided for @categoriesNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name *'**
  String get categoriesNameLabel;

  /// No description provided for @categoriesNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get categoriesNameRequired;

  /// No description provided for @categoriesIconLabel.
  ///
  /// In en, this message translates to:
  /// **'Icon (emoji or name, optional)'**
  String get categoriesIconLabel;

  /// No description provided for @categoriesCreateCategory.
  ///
  /// In en, this message translates to:
  /// **'Create category'**
  String get categoriesCreateCategory;

  /// No description provided for @categoriesEditSubcategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit subcategory'**
  String get categoriesEditSubcategoryTitle;

  /// No description provided for @categoriesNewSubcategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'New subcategory'**
  String get categoriesNewSubcategoryTitle;

  /// No description provided for @categoriesCreateSubcategory.
  ///
  /// In en, this message translates to:
  /// **'Create subcategory'**
  String get categoriesCreateSubcategory;

  /// No description provided for @customFieldsNewField.
  ///
  /// In en, this message translates to:
  /// **'New field'**
  String get customFieldsNewField;

  /// No description provided for @customFieldsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No custom fields'**
  String get customFieldsEmptyTitle;

  /// No description provided for @customFieldsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add fields specific to this scope.'**
  String get customFieldsEmptyMessage;

  /// No description provided for @customFieldsDeleteFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete field?'**
  String get customFieldsDeleteFieldTitle;

  /// No description provided for @customFieldsSoftDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This can be restored later (soft delete).'**
  String get customFieldsSoftDeleteMessage;

  /// No description provided for @customFieldsEditFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit field'**
  String get customFieldsEditFieldTitle;

  /// No description provided for @customFieldsNewFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'New field'**
  String get customFieldsNewFieldTitle;

  /// No description provided for @customFieldsNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name *'**
  String get customFieldsNameLabel;

  /// No description provided for @customFieldsNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get customFieldsNameRequired;

  /// No description provided for @customFieldsTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Field type'**
  String get customFieldsTypeLabel;

  /// No description provided for @customFieldsOptionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Options (comma separated)'**
  String get customFieldsOptionsLabel;

  /// No description provided for @customFieldsOptionsHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Small, Medium, Large'**
  String get customFieldsOptionsHint;

  /// No description provided for @customFieldsDefaultValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Default value'**
  String get customFieldsDefaultValueLabel;

  /// No description provided for @customFieldsSortOrderLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort order'**
  String get customFieldsSortOrderLabel;

  /// No description provided for @customFieldsRequiredSwitch.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get customFieldsRequiredSwitch;

  /// No description provided for @customFieldsCreateField.
  ///
  /// In en, this message translates to:
  /// **'Create field'**
  String get customFieldsCreateField;

  /// No description provided for @customFieldsPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick'**
  String get customFieldsPickDate;

  /// No description provided for @customFieldsRequiredTypeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{fieldType} · required'**
  String customFieldsRequiredTypeSubtitle(String fieldType);

  /// No description provided for @customFieldsRequiredFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'{fieldName} *'**
  String customFieldsRequiredFieldLabel(String fieldName);

  /// No description provided for @customFieldsRequiredError.
  ///
  /// In en, this message translates to:
  /// **'{fieldName} is required'**
  String customFieldsRequiredError(String fieldName);

  /// No description provided for @securityUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get securityUnlock;

  /// No description provided for @securityTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {seconds}s.'**
  String securityTooManyAttempts(int seconds);

  /// No description provided for @securityIncorrectPin.
  ///
  /// In en, this message translates to:
  /// **'Incorrect PIN. {remaining}'**
  String securityIncorrectPin(String remaining);

  /// No description provided for @securityAttemptsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 attempt left.} other{{count} attempts left.}}'**
  String securityAttemptsLeft(int count);

  /// No description provided for @securityBiometricUnlockUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock is unavailable. Use your PIN.'**
  String get securityBiometricUnlockUnavailable;

  /// No description provided for @securityBiometricLockedOut.
  ///
  /// In en, this message translates to:
  /// **'Biometric locked out. Please use your PIN instead.'**
  String get securityBiometricLockedOut;

  /// No description provided for @securityEnterPinToUnlock.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN to unlock'**
  String get securityEnterPinToUnlock;

  /// No description provided for @securityForgotPin.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN?'**
  String get securityForgotPin;

  /// No description provided for @securityConfirmBackupRestore.
  ///
  /// In en, this message translates to:
  /// **'Confirm to continue with backup & restore'**
  String get securityConfirmBackupRestore;

  /// No description provided for @securityConfirmExportData.
  ///
  /// In en, this message translates to:
  /// **'Confirm to export your data'**
  String get securityConfirmExportData;

  /// No description provided for @securityConfirmChangeSecuritySettings.
  ///
  /// In en, this message translates to:
  /// **'Confirm to change security settings'**
  String get securityConfirmChangeSecuritySettings;

  /// No description provided for @securityEnterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN'**
  String get securityEnterPin;

  /// No description provided for @securityConfirmIdentity.
  ///
  /// In en, this message translates to:
  /// **'Confirm your identity'**
  String get securityConfirmIdentity;

  /// No description provided for @securityResetAppLockQuestion.
  ///
  /// In en, this message translates to:
  /// **'Reset app lock?'**
  String get securityResetAppLockQuestion;

  /// No description provided for @securityResetAppLockBody.
  ///
  /// In en, this message translates to:
  /// **'This turns off the app lock and removes your PIN and biometric unlock. Your homes, items, photos and backups are NOT deleted.\n\nYour backup password is separate and is not affected.\n\nHomeVault security is meant for personal/family privacy, so this recovery option is intentionally available.'**
  String get securityResetAppLockBody;

  /// No description provided for @securityResetAppLock.
  ///
  /// In en, this message translates to:
  /// **'Reset app lock'**
  String get securityResetAppLock;

  /// No description provided for @securityAppLockReset.
  ///
  /// In en, this message translates to:
  /// **'App lock has been reset.'**
  String get securityAppLockReset;

  /// No description provided for @securityConfirmOpenSecuritySettings.
  ///
  /// In en, this message translates to:
  /// **'Confirm to open Security settings'**
  String get securityConfirmOpenSecuritySettings;

  /// No description provided for @securitySetPin.
  ///
  /// In en, this message translates to:
  /// **'Set PIN'**
  String get securitySetPin;

  /// No description provided for @securityChooseDigitPin.
  ///
  /// In en, this message translates to:
  /// **'Choose a {min}-{max} digit PIN'**
  String securityChooseDigitPin(int min, int max);

  /// No description provided for @securityPinFormatError.
  ///
  /// In en, this message translates to:
  /// **'PIN must be {min}-{max} digits.'**
  String securityPinFormatError(int min, int max);

  /// No description provided for @securityConfirmPin.
  ///
  /// In en, this message translates to:
  /// **'Confirm PIN'**
  String get securityConfirmPin;

  /// No description provided for @securityReenterPin.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your PIN'**
  String get securityReenterPin;

  /// No description provided for @securityPinsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'PINs do not match. Try again.'**
  String get securityPinsDoNotMatch;

  /// No description provided for @securityPinUpdated.
  ///
  /// In en, this message translates to:
  /// **'PIN updated.'**
  String get securityPinUpdated;

  /// No description provided for @securityConfirmTurnOffAppLock.
  ///
  /// In en, this message translates to:
  /// **'Confirm to turn off app lock'**
  String get securityConfirmTurnOffAppLock;

  /// No description provided for @securityConfirmCurrentPinChange.
  ///
  /// In en, this message translates to:
  /// **'Confirm your current PIN to change it'**
  String get securityConfirmCurrentPinChange;

  /// No description provided for @securityBiometricsUnavailableDevice.
  ///
  /// In en, this message translates to:
  /// **'Biometrics are not available on this device.'**
  String get securityBiometricsUnavailableDevice;

  /// No description provided for @securityConfirmEnableBiometricUnlock.
  ///
  /// In en, this message translates to:
  /// **'Confirm to enable biometric unlock'**
  String get securityConfirmEnableBiometricUnlock;

  /// No description provided for @securityBiometricVerificationFailed.
  ///
  /// In en, this message translates to:
  /// **'Biometric verification failed.'**
  String get securityBiometricVerificationFailed;

  /// No description provided for @securityTitle.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get securityTitle;

  /// No description provided for @securityAppLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get securityAppLock;

  /// No description provided for @securityEnableAppLock.
  ///
  /// In en, this message translates to:
  /// **'Enable app lock'**
  String get securityEnableAppLock;

  /// No description provided for @securityEnableAppLockDescription.
  ///
  /// In en, this message translates to:
  /// **'Require a PIN (and optional biometric) to open HomeVault.'**
  String get securityEnableAppLockDescription;

  /// No description provided for @securityChangePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get securityChangePin;

  /// No description provided for @securityRemovePinAppLock.
  ///
  /// In en, this message translates to:
  /// **'Remove PIN & app lock'**
  String get securityRemovePinAppLock;

  /// No description provided for @securityBiometricUnlock.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock'**
  String get securityBiometricUnlock;

  /// No description provided for @securityAutoLock.
  ///
  /// In en, this message translates to:
  /// **'Auto-lock'**
  String get securityAutoLock;

  /// No description provided for @securityLockOnAppStart.
  ///
  /// In en, this message translates to:
  /// **'Lock on app start'**
  String get securityLockOnAppStart;

  /// No description provided for @securityLockWhenSentBackground.
  ///
  /// In en, this message translates to:
  /// **'Lock when sent to background'**
  String get securityLockWhenSentBackground;

  /// No description provided for @securityLockWhenSentBackgroundDescription.
  ///
  /// In en, this message translates to:
  /// **'Locks after the auto-lock time while in the background.'**
  String get securityLockWhenSentBackgroundDescription;

  /// No description provided for @securityRequireUnlockFor.
  ///
  /// In en, this message translates to:
  /// **'Require unlock for'**
  String get securityRequireUnlockFor;

  /// No description provided for @securityBackupRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup & restore'**
  String get securityBackupRestore;

  /// No description provided for @securityExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get securityExport;

  /// No description provided for @securityOpeningSecuritySettings.
  ///
  /// In en, this message translates to:
  /// **'Opening Security settings'**
  String get securityOpeningSecuritySettings;

  /// No description provided for @securityBackupPassword.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get securityBackupPassword;

  /// No description provided for @securityBackupPasswordInfo.
  ///
  /// In en, this message translates to:
  /// **'Your app PIN and your backup password are different things.\n\n• The PIN unlocks the app on this device.\n• The backup password encrypts your .hvbackup files.\n\nHomeVault does not store your backup password. Automatic encrypted backups can only run while the backup password is available during the current app session. A future secure-key option may allow background backups using Android secure storage.'**
  String get securityBackupPasswordInfo;

  /// No description provided for @securityPrivacyInfo.
  ///
  /// In en, this message translates to:
  /// **'HomeVault security is meant for personal and family privacy, not high-security enterprise use. If you forget your PIN you can reset the app lock from the lock screen — your inventory data is never deleted. Keep your backup passwords somewhere safe.'**
  String get securityPrivacyInfo;

  /// No description provided for @securityBiometricNotSupported.
  ///
  /// In en, this message translates to:
  /// **'Not supported on this device.'**
  String get securityBiometricNotSupported;

  /// No description provided for @securityNoBiometricsEnrolled.
  ///
  /// In en, this message translates to:
  /// **'No biometrics enrolled. Add a fingerprint/face in device settings.'**
  String get securityNoBiometricsEnrolled;

  /// No description provided for @securityBiometricUnlockDescription.
  ///
  /// In en, this message translates to:
  /// **'Use your fingerprint or face to unlock, with PIN as fallback.'**
  String get securityBiometricUnlockDescription;

  /// No description provided for @securityStatus.
  ///
  /// In en, this message translates to:
  /// **'Security status'**
  String get securityStatus;

  /// No description provided for @securityPinConfigured.
  ///
  /// In en, this message translates to:
  /// **'PIN configured'**
  String get securityPinConfigured;

  /// No description provided for @securityBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Biometrics'**
  String get securityBiometrics;

  /// No description provided for @securityUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get securityUnavailable;

  /// No description provided for @securityEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get securityEnabled;

  /// No description provided for @securityAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get securityAvailable;

  /// No description provided for @securityAutoLockTimeout.
  ///
  /// In en, this message translates to:
  /// **'Auto-lock timeout'**
  String get securityAutoLockTimeout;

  /// No description provided for @securityImmediately.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get securityImmediately;

  /// No description provided for @securitySeconds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 second} other{{count} seconds}}'**
  String securitySeconds(int count);

  /// No description provided for @securityMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String securityMinutes(int count);

  /// No description provided for @driveConnectedAs.
  ///
  /// In en, this message translates to:
  /// **'Connected as {email}'**
  String driveConnectedAs(Object email);

  /// No description provided for @driveDisconnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect Google Drive?'**
  String get driveDisconnectTitle;

  /// No description provided for @driveDisconnectMessage.
  ///
  /// In en, this message translates to:
  /// **'HomeVault will sign out of this Google account. Your local data and the encrypted files already on Drive are not affected.'**
  String get driveDisconnectMessage;

  /// No description provided for @driveDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get driveDisconnect;

  /// No description provided for @driveDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get driveDisconnected;

  /// No description provided for @driveFolderIdNotFound.
  ///
  /// In en, this message translates to:
  /// **'Could not find a folder ID in that text. Paste the folder link or just the ID.'**
  String get driveFolderIdNotFound;

  /// No description provided for @driveConfigureFolderFirst.
  ///
  /// In en, this message translates to:
  /// **'Configure a folder first.'**
  String get driveConfigureFolderFirst;

  /// No description provided for @driveFolderAccessVerified.
  ///
  /// In en, this message translates to:
  /// **'Folder access verified'**
  String get driveFolderAccessVerified;

  /// No description provided for @driveMakePublisherTitle.
  ///
  /// In en, this message translates to:
  /// **'Make this device the publisher?'**
  String get driveMakePublisherTitle;

  /// No description provided for @driveMakePublisherMessage.
  ///
  /// In en, this message translates to:
  /// **'Only one device should publish the official backup at a time. Other devices can still download and import the latest backup.'**
  String get driveMakePublisherMessage;

  /// No description provided for @driveMakePublisher.
  ///
  /// In en, this message translates to:
  /// **'Make publisher'**
  String get driveMakePublisher;

  /// No description provided for @driveConfirmUploadBackup.
  ///
  /// In en, this message translates to:
  /// **'Confirm to upload a backup to Drive'**
  String get driveConfirmUploadBackup;

  /// No description provided for @driveBackupPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get driveBackupPasswordTitle;

  /// No description provided for @driveBackupPasswordUploadMessage.
  ///
  /// In en, this message translates to:
  /// **'This password encrypts the backup before it is uploaded. HomeVault does not store it.'**
  String get driveBackupPasswordUploadMessage;

  /// No description provided for @driveUploadedFile.
  ///
  /// In en, this message translates to:
  /// **'Uploaded {fileName}'**
  String driveUploadedFile(Object fileName);

  /// No description provided for @driveFileIdCopied.
  ///
  /// In en, this message translates to:
  /// **'File ID copied'**
  String get driveFileIdCopied;

  /// No description provided for @driveDiagnosticsCopied.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics copied'**
  String get driveDiagnosticsCopied;

  /// No description provided for @driveDiagnosticsShareSubject.
  ///
  /// In en, this message translates to:
  /// **'HomeVault Drive diagnostics'**
  String get driveDiagnosticsShareSubject;

  /// No description provided for @driveShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Share failed: {error}'**
  String driveShareFailed(Object error);

  /// No description provided for @driveDeleteRemoteFileTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete remote file?'**
  String get driveDeleteRemoteFileTitle;

  /// No description provided for @driveDeleteOfficialBackupMessage.
  ///
  /// In en, this message translates to:
  /// **'This is the latest official backup. Deleting it from Drive cannot be undone. Other devices will no longer be able to download it.\n\n{fileName}'**
  String driveDeleteOfficialBackupMessage(Object fileName);

  /// No description provided for @driveDeleteRemoteBackupMessage.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes the file from Google Drive.\n\n{fileName}'**
  String driveDeleteRemoteBackupMessage(Object fileName);

  /// No description provided for @driveDeletedFromDrive.
  ///
  /// In en, this message translates to:
  /// **'Deleted from Drive'**
  String get driveDeletedFromDrive;

  /// No description provided for @driveGoogleDriveFolderTitle.
  ///
  /// In en, this message translates to:
  /// **'Google Drive folder'**
  String get driveGoogleDriveFolderTitle;

  /// No description provided for @driveFolderPromptMessage.
  ///
  /// In en, this message translates to:
  /// **'Paste a Drive folder link or its ID. From the folder URL, you can copy the whole address — HomeVault will extract the ID for you.'**
  String get driveFolderPromptMessage;

  /// No description provided for @driveFolderLinkOrIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Folder link or ID'**
  String get driveFolderLinkOrIdLabel;

  /// No description provided for @driveConfirmRebuildManifest.
  ///
  /// In en, this message translates to:
  /// **'Confirm to rebuild the remote manifest'**
  String get driveConfirmRebuildManifest;

  /// No description provided for @driveRebuildRemoteManifestTitle.
  ///
  /// In en, this message translates to:
  /// **'Rebuild remote manifest?'**
  String get driveRebuildRemoteManifestTitle;

  /// No description provided for @driveRebuildRemoteManifestMessage.
  ///
  /// In en, this message translates to:
  /// **'This writes a new manifest that points to:\n\n{fileName}\n\nNo backup is decrypted. The latest-backup time will be approximate. Use this only if the manifest is missing or corrupted.'**
  String driveRebuildRemoteManifestMessage(Object fileName);

  /// No description provided for @driveRebuild.
  ///
  /// In en, this message translates to:
  /// **'Rebuild'**
  String get driveRebuild;

  /// No description provided for @driveRemoteManifestRebuilt.
  ///
  /// In en, this message translates to:
  /// **'Remote manifest rebuilt'**
  String get driveRemoteManifestRebuilt;

  /// No description provided for @driveClearedDriveError.
  ///
  /// In en, this message translates to:
  /// **'Cleared Drive error'**
  String get driveClearedDriveError;

  /// No description provided for @driveClearedCachedManifest.
  ///
  /// In en, this message translates to:
  /// **'Cleared cached manifest'**
  String get driveClearedCachedManifest;

  /// No description provided for @driveOperationRunningTryAgain.
  ///
  /// In en, this message translates to:
  /// **'A Drive operation is running. Try again shortly.'**
  String get driveOperationRunningTryAgain;

  /// No description provided for @driveResetConfigurationTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Drive configuration?'**
  String get driveResetConfigurationTitle;

  /// No description provided for @driveResetConfigurationMessage.
  ///
  /// In en, this message translates to:
  /// **'This signs out of Google Drive and clears the local Drive settings (account, folder, cached state) on THIS device.\n\nIt does NOT delete any files on Google Drive and does NOT delete your local inventory data.'**
  String get driveResetConfigurationMessage;

  /// No description provided for @driveReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get driveReset;

  /// No description provided for @driveConfigurationReset.
  ///
  /// In en, this message translates to:
  /// **'Drive configuration reset'**
  String get driveConfigurationReset;

  /// No description provided for @driveDiagnosticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Drive diagnostics'**
  String get driveDiagnosticsTitle;

  /// No description provided for @driveStatusSection.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get driveStatusSection;

  /// No description provided for @driveCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get driveCopy;

  /// No description provided for @driveMaintenanceSection.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get driveMaintenanceSection;

  /// No description provided for @driveClearDriveErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear Drive error'**
  String get driveClearDriveErrorTitle;

  /// No description provided for @driveClearDriveErrorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Dismiss the last stored error message'**
  String get driveClearDriveErrorSubtitle;

  /// No description provided for @driveClearCachedManifestTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear cached manifest'**
  String get driveClearCachedManifestTitle;

  /// No description provided for @driveClearCachedManifestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Forces a fresh read from Drive'**
  String get driveClearCachedManifestSubtitle;

  /// No description provided for @driveResetConfigurationTileTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Drive configuration'**
  String get driveResetConfigurationTileTitle;

  /// No description provided for @driveResetConfigurationTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out and clear local Drive settings. Keeps remote files and local data.'**
  String get driveResetConfigurationTileSubtitle;

  /// No description provided for @driveReadinessChecklistSection.
  ///
  /// In en, this message translates to:
  /// **'Readiness checklist'**
  String get driveReadinessChecklistSection;

  /// No description provided for @driveChecklistLocalInventory.
  ///
  /// In en, this message translates to:
  /// **'Local inventory: homes, rooms and items created'**
  String get driveChecklistLocalInventory;

  /// No description provided for @driveChecklistPhotosAttachments.
  ///
  /// In en, this message translates to:
  /// **'Photos and attachments added to a few items'**
  String get driveChecklistPhotosAttachments;

  /// No description provided for @driveChecklistEncryptedBackup.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backup created and inspected'**
  String get driveChecklistEncryptedBackup;

  /// No description provided for @driveChecklistBackupRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup restore (replace and merge) tested'**
  String get driveChecklistBackupRestore;

  /// No description provided for @driveChecklistAppLock.
  ///
  /// In en, this message translates to:
  /// **'App lock with PIN and biometric verified'**
  String get driveChecklistAppLock;

  /// No description provided for @driveChecklistDriveConnected.
  ///
  /// In en, this message translates to:
  /// **'Google Drive connected and folder verified'**
  String get driveChecklistDriveConnected;

  /// No description provided for @driveChecklistPublishedDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Backup published, then downloaded/restored on another device'**
  String get driveChecklistPublishedDownloaded;

  /// No description provided for @driveChecklistConflictRetention.
  ///
  /// In en, this message translates to:
  /// **'Two-device conflict and snapshot retention checked'**
  String get driveChecklistConflictRetention;

  /// No description provided for @driveChecklistOfflineCases.
  ///
  /// In en, this message translates to:
  /// **'Offline, wrong-password and invalid-folder cases handled'**
  String get driveChecklistOfflineCases;

  /// No description provided for @driveBeforeSharingWithFamily.
  ///
  /// In en, this message translates to:
  /// **'Before sharing with family'**
  String get driveBeforeSharingWithFamily;

  /// No description provided for @driveSeeDocsFolder.
  ///
  /// In en, this message translates to:
  /// **'See the docs/ folder for full setup and test guides.'**
  String get driveSeeDocsFolder;

  /// No description provided for @driveGoogleDriveTitle.
  ///
  /// In en, this message translates to:
  /// **'Google Drive'**
  String get driveGoogleDriveTitle;

  /// No description provided for @driveDiagnosticsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get driveDiagnosticsTooltip;

  /// No description provided for @driveAccountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get driveAccountSection;

  /// No description provided for @driveConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get driveConnected;

  /// No description provided for @driveNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get driveNotConnected;

  /// No description provided for @driveSignInToUseSync.
  ///
  /// In en, this message translates to:
  /// **'Sign in to use Google Drive sync'**
  String get driveSignInToUseSync;

  /// No description provided for @driveConnectGoogleDrive.
  ///
  /// In en, this message translates to:
  /// **'Connect Google Drive'**
  String get driveConnectGoogleDrive;

  /// No description provided for @driveFolderVerifiedAt.
  ///
  /// In en, this message translates to:
  /// **'Verified · {date}'**
  String driveFolderVerifiedAt(Object date);

  /// No description provided for @driveFolderConfiguredNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Configured (not verified)'**
  String get driveFolderConfiguredNotVerified;

  /// No description provided for @driveFolderSection.
  ///
  /// In en, this message translates to:
  /// **'Drive folder'**
  String get driveFolderSection;

  /// No description provided for @driveHomeVaultFolder.
  ///
  /// In en, this message translates to:
  /// **'HomeVault folder'**
  String get driveHomeVaultFolder;

  /// No description provided for @driveFolderSubtitleWithId.
  ///
  /// In en, this message translates to:
  /// **'{status}\nID: {folderId}'**
  String driveFolderSubtitleWithId(Object status, Object folderId);

  /// No description provided for @driveEnterFolderId.
  ///
  /// In en, this message translates to:
  /// **'Enter folder ID'**
  String get driveEnterFolderId;

  /// No description provided for @driveUseHomeVaultFolder.
  ///
  /// In en, this message translates to:
  /// **'Use HomeVault folder'**
  String get driveUseHomeVaultFolder;

  /// No description provided for @driveVerifyAccess.
  ///
  /// In en, this message translates to:
  /// **'Verify access'**
  String get driveVerifyAccess;

  /// No description provided for @drivePublisherDeviceSection.
  ///
  /// In en, this message translates to:
  /// **'Publisher device'**
  String get drivePublisherDeviceSection;

  /// No description provided for @driveThisDeviceCanPublish.
  ///
  /// In en, this message translates to:
  /// **'This device can publish to Drive'**
  String get driveThisDeviceCanPublish;

  /// No description provided for @driveOnlyOnePublisher.
  ///
  /// In en, this message translates to:
  /// **'Only one device should publish the official backup at a time.'**
  String get driveOnlyOnePublisher;

  /// No description provided for @driveSyncSection.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get driveSyncSection;

  /// No description provided for @driveCouldNotReadRemoteState.
  ///
  /// In en, this message translates to:
  /// **'Could not read remote state'**
  String get driveCouldNotReadRemoteState;

  /// No description provided for @driveLastError.
  ///
  /// In en, this message translates to:
  /// **'Last error: {error}'**
  String driveLastError(Object error);

  /// No description provided for @driveFolderNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Folder not configured'**
  String get driveFolderNotConfigured;

  /// No description provided for @driveFolderNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Folder not verified'**
  String get driveFolderNotVerified;

  /// No description provided for @driveStatusUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get driveStatusUpToDate;

  /// No description provided for @drivePendingLocalChanges.
  ///
  /// In en, this message translates to:
  /// **'Pending local changes'**
  String get drivePendingLocalChanges;

  /// No description provided for @driveRemoteBackupNewer.
  ///
  /// In en, this message translates to:
  /// **'Remote backup is newer'**
  String get driveRemoteBackupNewer;

  /// No description provided for @driveLocalDataNewer.
  ///
  /// In en, this message translates to:
  /// **'Local data is newer'**
  String get driveLocalDataNewer;

  /// No description provided for @driveRemoteManifestInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'Remote manifest is invalid'**
  String get driveRemoteManifestInvalidTitle;

  /// No description provided for @driveInvalidManifestMessage.
  ///
  /// In en, this message translates to:
  /// **'{reason} You can rebuild it from one of the backup files below.'**
  String driveInvalidManifestMessage(Object reason);

  /// No description provided for @driveNoManifestTitle.
  ///
  /// In en, this message translates to:
  /// **'No manifest in this folder'**
  String get driveNoManifestTitle;

  /// No description provided for @driveNoManifestMessage.
  ///
  /// In en, this message translates to:
  /// **'This folder contains HomeVault backups but no manifest. You can rebuild one from a backup file below.'**
  String get driveNoManifestMessage;

  /// No description provided for @driveNoOfficialBackupYet.
  ///
  /// In en, this message translates to:
  /// **'No official backup on Drive yet'**
  String get driveNoOfficialBackupYet;

  /// No description provided for @driveLatestBackupAt.
  ///
  /// In en, this message translates to:
  /// **'Latest backup {date}'**
  String driveLatestBackupAt(Object date);

  /// No description provided for @driveLatestBackupWithPublisher.
  ///
  /// In en, this message translates to:
  /// **'Latest backup {date}\nPublisher: {publisher}'**
  String driveLatestBackupWithPublisher(Object date, Object publisher);

  /// No description provided for @driveRemoteNewerHint.
  ///
  /// In en, this message translates to:
  /// **'The remote backup is newer than your last upload. Restore it, or publish anyway to take over as the publisher.'**
  String get driveRemoteNewerHint;

  /// No description provided for @driveUploadBackup.
  ///
  /// In en, this message translates to:
  /// **'Upload backup'**
  String get driveUploadBackup;

  /// No description provided for @driveRestoreLatest.
  ///
  /// In en, this message translates to:
  /// **'Restore latest'**
  String get driveRestoreLatest;

  /// No description provided for @driveNoBackupsFound.
  ///
  /// In en, this message translates to:
  /// **'No HomeVault backups found in this folder.'**
  String get driveNoBackupsFound;

  /// No description provided for @driveOfficialBackupsGroup.
  ///
  /// In en, this message translates to:
  /// **'Official backups'**
  String get driveOfficialBackupsGroup;

  /// No description provided for @driveSnapshotsGroup.
  ///
  /// In en, this message translates to:
  /// **'Snapshots'**
  String get driveSnapshotsGroup;

  /// No description provided for @driveManualBackupsGroup.
  ///
  /// In en, this message translates to:
  /// **'Manual backups'**
  String get driveManualBackupsGroup;

  /// No description provided for @driveOtherHomeVaultFilesGroup.
  ///
  /// In en, this message translates to:
  /// **'Other HomeVault files'**
  String get driveOtherHomeVaultFilesGroup;

  /// No description provided for @driveManifestReasonInvalidJson.
  ///
  /// In en, this message translates to:
  /// **'The manifest file is not valid JSON.'**
  String get driveManifestReasonInvalidJson;

  /// No description provided for @driveManifestReasonWrongAppName.
  ///
  /// In en, this message translates to:
  /// **'The manifest does not belong to HomeVault.'**
  String get driveManifestReasonWrongAppName;

  /// No description provided for @driveManifestReasonMissingWorkspaceId.
  ///
  /// In en, this message translates to:
  /// **'The manifest is missing its workspace identifier.'**
  String get driveManifestReasonMissingWorkspaceId;

  /// No description provided for @driveRebuildManifest.
  ///
  /// In en, this message translates to:
  /// **'Rebuild manifest'**
  String get driveRebuildManifest;

  /// No description provided for @driveChooseLatestOfficialBackup.
  ///
  /// In en, this message translates to:
  /// **'Choose the latest official backup'**
  String get driveChooseLatestOfficialBackup;

  /// No description provided for @driveInManifestSuffix.
  ///
  /// In en, this message translates to:
  /// **' · in manifest'**
  String get driveInManifestSuffix;

  /// No description provided for @driveLatestBadge.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get driveLatestBadge;

  /// No description provided for @driveInspect.
  ///
  /// In en, this message translates to:
  /// **'Inspect'**
  String get driveInspect;

  /// No description provided for @driveRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get driveRestore;

  /// No description provided for @driveCopyFileId.
  ///
  /// In en, this message translates to:
  /// **'Copy file ID'**
  String get driveCopyFileId;

  /// No description provided for @driveDeleteFromDrive.
  ///
  /// In en, this message translates to:
  /// **'Delete from Drive'**
  String get driveDeleteFromDrive;

  /// No description provided for @driveAboutSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'About Drive sync'**
  String get driveAboutSyncTitle;

  /// No description provided for @driveAboutSyncMessage.
  ///
  /// In en, this message translates to:
  /// **'Google Drive stores encrypted HomeVault backup files. Your backup password is required to read or restore them, and is separate from your app PIN.\n\nHomeVault does not store your backup password by default. Anyone with access to the Drive folder can see the encrypted files, but cannot read them without the password.'**
  String get driveAboutSyncMessage;

  /// No description provided for @syncStatusUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Sync status unavailable'**
  String get syncStatusUnavailable;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncStatusUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get syncStatusUpToDate;

  /// No description provided for @syncStatusPendingChanges.
  ///
  /// In en, this message translates to:
  /// **'Pending changes'**
  String get syncStatusPendingChanges;

  /// No description provided for @syncStatusSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncStatusSyncing;

  /// No description provided for @syncStatusSyncError.
  ///
  /// In en, this message translates to:
  /// **'Sync error'**
  String get syncStatusSyncError;

  /// No description provided for @syncStatusManualMode.
  ///
  /// In en, this message translates to:
  /// **'Manual mode'**
  String get syncStatusManualMode;

  /// No description provided for @syncLastBackupAt.
  ///
  /// In en, this message translates to:
  /// **'Last backup {date}'**
  String syncLastBackupAt(Object date);

  /// No description provided for @syncChangesSinceLastBackup.
  ///
  /// In en, this message translates to:
  /// **'Changes since last backup'**
  String get syncChangesSinceLastBackup;

  /// No description provided for @syncLocalOnlyManualSync.
  ///
  /// In en, this message translates to:
  /// **'Local-only · manual sync'**
  String get syncLocalOnlyManualSync;

  /// No description provided for @syncBackupPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get syncBackupPasswordTitle;

  /// No description provided for @syncBackupPasswordMessage.
  ///
  /// In en, this message translates to:
  /// **'Sync creates an encrypted backup artifact.'**
  String get syncBackupPasswordMessage;

  /// No description provided for @syncArtifactCreated.
  ///
  /// In en, this message translates to:
  /// **'Sync artifact created'**
  String get syncArtifactCreated;

  /// No description provided for @syncFailedWithError.
  ///
  /// In en, this message translates to:
  /// **'Sync failed: {error}'**
  String syncFailedWithError(Object error);

  /// No description provided for @homesRoomItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No items} =1{1 item} other{{count} items}}'**
  String homesRoomItemCount(int count);

  /// No description provided for @homesExportToPdf.
  ///
  /// In en, this message translates to:
  /// **'Export to PDF'**
  String get homesExportToPdf;

  /// No description provided for @roomsExportToPdf.
  ///
  /// In en, this message translates to:
  /// **'Export to PDF'**
  String get roomsExportToPdf;

  /// No description provided for @exportPrintFile.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get exportPrintFile;

  /// No description provided for @pdfDocTitle.
  ///
  /// In en, this message translates to:
  /// **'Inventory Report'**
  String get pdfDocTitle;

  /// No description provided for @pdfGeneratedOn.
  ///
  /// In en, this message translates to:
  /// **'Generated on {date}'**
  String pdfGeneratedOn(String date);

  /// No description provided for @pdfHomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get pdfHomeLabel;

  /// No description provided for @pdfRoomLabel.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get pdfRoomLabel;

  /// No description provided for @pdfFloorLabel.
  ///
  /// In en, this message translates to:
  /// **'Floor'**
  String get pdfFloorLabel;

  /// No description provided for @pdfSummaryRooms.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get pdfSummaryRooms;

  /// No description provided for @pdfSummaryItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get pdfSummaryItems;

  /// No description provided for @pdfSummaryValue.
  ///
  /// In en, this message translates to:
  /// **'Estimated value'**
  String get pdfSummaryValue;

  /// No description provided for @pdfColItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get pdfColItem;

  /// No description provided for @pdfColCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get pdfColCategory;

  /// No description provided for @pdfColQty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get pdfColQty;

  /// No description provided for @pdfColCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get pdfColCondition;

  /// No description provided for @pdfColBrandModel.
  ///
  /// In en, this message translates to:
  /// **'Brand / Model'**
  String get pdfColBrandModel;

  /// No description provided for @pdfColValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get pdfColValue;

  /// No description provided for @pdfRoomItemsValue.
  ///
  /// In en, this message translates to:
  /// **'{count} item(s) · {value}'**
  String pdfRoomItemsValue(int count, String value);

  /// No description provided for @pdfNoItemsInRoom.
  ///
  /// In en, this message translates to:
  /// **'No items in this room.'**
  String get pdfNoItemsInRoom;

  /// No description provided for @pdfPageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String pdfPageOf(int current, int total);

  /// No description provided for @pdfConfidentialFooter.
  ///
  /// In en, this message translates to:
  /// **'{app} · Personal inventory · Keep confidential'**
  String pdfConfidentialFooter(String app);

  /// No description provided for @sharedIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get sharedIcon;

  /// No description provided for @dashboardVehicleReminders.
  ///
  /// In en, this message translates to:
  /// **'Vehicle reminders ({count})'**
  String dashboardVehicleReminders(int count);

  /// No description provided for @dashboardNoVehicleReminders.
  ///
  /// In en, this message translates to:
  /// **'No vehicle reminders due soon'**
  String get dashboardNoVehicleReminders;

  /// No description provided for @vehicleReminderInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance expiry'**
  String get vehicleReminderInsurance;

  /// No description provided for @vehicleReminderInspection.
  ///
  /// In en, this message translates to:
  /// **'Inspection (IPO) due'**
  String get vehicleReminderInspection;

  /// No description provided for @vehicleReminderMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Next maintenance'**
  String get vehicleReminderMaintenance;

  /// No description provided for @reminderOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue {count}d'**
  String reminderOverdue(int count);

  /// No description provided for @reminderDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get reminderDueToday;

  /// No description provided for @reminderDueInDays.
  ///
  /// In en, this message translates to:
  /// **'In {count}d'**
  String reminderDueInDays(int count);

  /// No description provided for @vehicleCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get vehicleCategoryName;

  /// No description provided for @vehicleFieldPlate.
  ///
  /// In en, this message translates to:
  /// **'License plate'**
  String get vehicleFieldPlate;

  /// No description provided for @vehicleFieldVin.
  ///
  /// In en, this message translates to:
  /// **'VIN / Chassis'**
  String get vehicleFieldVin;

  /// No description provided for @vehicleFieldMileage.
  ///
  /// In en, this message translates to:
  /// **'Mileage (km)'**
  String get vehicleFieldMileage;

  /// No description provided for @vehicleFieldFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get vehicleFieldFuel;

  /// No description provided for @vehicleFieldRegistrationDate.
  ///
  /// In en, this message translates to:
  /// **'Registration date'**
  String get vehicleFieldRegistrationDate;

  /// No description provided for @vehicleFieldInsuranceExpiry.
  ///
  /// In en, this message translates to:
  /// **'Insurance expiry'**
  String get vehicleFieldInsuranceExpiry;

  /// No description provided for @vehicleFieldInspection.
  ///
  /// In en, this message translates to:
  /// **'Inspection (IPO) due'**
  String get vehicleFieldInspection;

  /// No description provided for @vehicleFieldMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Next maintenance'**
  String get vehicleFieldMaintenance;

  /// No description provided for @vehicleFuelPetrol.
  ///
  /// In en, this message translates to:
  /// **'Petrol'**
  String get vehicleFuelPetrol;

  /// No description provided for @vehicleFuelDiesel.
  ///
  /// In en, this message translates to:
  /// **'Diesel'**
  String get vehicleFuelDiesel;

  /// No description provided for @vehicleFuelElectric.
  ///
  /// In en, this message translates to:
  /// **'Electric'**
  String get vehicleFuelElectric;

  /// No description provided for @vehicleFuelHybrid.
  ///
  /// In en, this message translates to:
  /// **'Hybrid'**
  String get vehicleFuelHybrid;

  /// No description provided for @vehicleFuelHydrogen.
  ///
  /// In en, this message translates to:
  /// **'Hydrogen'**
  String get vehicleFuelHydrogen;

  /// No description provided for @vehicleFuelMixture.
  ///
  /// In en, this message translates to:
  /// **'Mixture'**
  String get vehicleFuelMixture;

  /// No description provided for @vehicleFuelLpg.
  ///
  /// In en, this message translates to:
  /// **'LPG'**
  String get vehicleFuelLpg;

  /// No description provided for @vehicleFuelOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get vehicleFuelOther;

  /// No description provided for @seedCatFurniture.
  ///
  /// In en, this message translates to:
  /// **'Furniture'**
  String get seedCatFurniture;

  /// No description provided for @seedCatAppliances.
  ///
  /// In en, this message translates to:
  /// **'Appliances'**
  String get seedCatAppliances;

  /// No description provided for @seedCatElectronics.
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get seedCatElectronics;

  /// No description provided for @seedCatTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get seedCatTools;

  /// No description provided for @seedCatDecoration.
  ///
  /// In en, this message translates to:
  /// **'Decoration'**
  String get seedCatDecoration;

  /// No description provided for @seedCatKitchen.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get seedCatKitchen;

  /// No description provided for @seedCatClothing.
  ///
  /// In en, this message translates to:
  /// **'Clothing and Textiles'**
  String get seedCatClothing;

  /// No description provided for @seedCatDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get seedCatDocuments;

  /// No description provided for @seedCatGarden.
  ///
  /// In en, this message translates to:
  /// **'Garden'**
  String get seedCatGarden;

  /// No description provided for @seedCatSports.
  ///
  /// In en, this message translates to:
  /// **'Sports Equipment'**
  String get seedCatSports;

  /// No description provided for @seedCatToys.
  ///
  /// In en, this message translates to:
  /// **'Toys'**
  String get seedCatToys;

  /// No description provided for @seedCatOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get seedCatOther;

  /// No description provided for @seedSubSofa.
  ///
  /// In en, this message translates to:
  /// **'Sofa'**
  String get seedSubSofa;

  /// No description provided for @seedSubTable.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get seedSubTable;

  /// No description provided for @seedSubChair.
  ///
  /// In en, this message translates to:
  /// **'Chair'**
  String get seedSubChair;

  /// No description provided for @seedSubBed.
  ///
  /// In en, this message translates to:
  /// **'Bed'**
  String get seedSubBed;

  /// No description provided for @seedSubWardrobe.
  ///
  /// In en, this message translates to:
  /// **'Wardrobe'**
  String get seedSubWardrobe;

  /// No description provided for @seedSubRefrigerator.
  ///
  /// In en, this message translates to:
  /// **'Refrigerator'**
  String get seedSubRefrigerator;

  /// No description provided for @seedSubWashingMachine.
  ///
  /// In en, this message translates to:
  /// **'Washing Machine'**
  String get seedSubWashingMachine;

  /// No description provided for @seedSubDishwasher.
  ///
  /// In en, this message translates to:
  /// **'Dishwasher'**
  String get seedSubDishwasher;

  /// No description provided for @seedSubMicrowave.
  ///
  /// In en, this message translates to:
  /// **'Microwave'**
  String get seedSubMicrowave;

  /// No description provided for @seedSubCoffeeMachine.
  ///
  /// In en, this message translates to:
  /// **'Coffee Machine'**
  String get seedSubCoffeeMachine;

  /// No description provided for @seedSubTelevision.
  ///
  /// In en, this message translates to:
  /// **'Television'**
  String get seedSubTelevision;

  /// No description provided for @seedSubComputer.
  ///
  /// In en, this message translates to:
  /// **'Computer'**
  String get seedSubComputer;

  /// No description provided for @seedSubRouter.
  ///
  /// In en, this message translates to:
  /// **'Router'**
  String get seedSubRouter;

  /// No description provided for @seedSubConsole.
  ///
  /// In en, this message translates to:
  /// **'Console'**
  String get seedSubConsole;

  /// No description provided for @seedSubSpeaker.
  ///
  /// In en, this message translates to:
  /// **'Speaker'**
  String get seedSubSpeaker;

  /// No description provided for @seedSubDrill.
  ///
  /// In en, this message translates to:
  /// **'Drill'**
  String get seedSubDrill;

  /// No description provided for @seedSubScrewdriver.
  ///
  /// In en, this message translates to:
  /// **'Screwdriver'**
  String get seedSubScrewdriver;

  /// No description provided for @seedSubHammer.
  ///
  /// In en, this message translates to:
  /// **'Hammer'**
  String get seedSubHammer;

  /// No description provided for @seedSubSaw.
  ///
  /// In en, this message translates to:
  /// **'Saw'**
  String get seedSubSaw;

  /// No description provided for @seedSubMeasuringTool.
  ///
  /// In en, this message translates to:
  /// **'Measuring Tool'**
  String get seedSubMeasuringTool;

  /// No description provided for @seedSubVehLightPassenger.
  ///
  /// In en, this message translates to:
  /// **'Light passenger vehicle'**
  String get seedSubVehLightPassenger;

  /// No description provided for @seedSubVehLightGoods.
  ///
  /// In en, this message translates to:
  /// **'Light goods vehicle'**
  String get seedSubVehLightGoods;

  /// No description provided for @seedSubVehLightMixed.
  ///
  /// In en, this message translates to:
  /// **'Light mixed-use vehicle'**
  String get seedSubVehLightMixed;

  /// No description provided for @seedSubVehMotorcycle.
  ///
  /// In en, this message translates to:
  /// **'Motorcycle'**
  String get seedSubVehMotorcycle;

  /// No description provided for @seedSubVehBicycle.
  ///
  /// In en, this message translates to:
  /// **'Bicycle'**
  String get seedSubVehBicycle;

  /// No description provided for @seedSubVehHeavyGoods.
  ///
  /// In en, this message translates to:
  /// **'Heavy goods vehicle'**
  String get seedSubVehHeavyGoods;

  /// No description provided for @seedSubVehHeavyPassenger.
  ///
  /// In en, this message translates to:
  /// **'Heavy passenger vehicle'**
  String get seedSubVehHeavyPassenger;

  /// No description provided for @seedSubVehTrailer.
  ///
  /// In en, this message translates to:
  /// **'Trailer'**
  String get seedSubVehTrailer;

  /// No description provided for @seedSubVehCaravan.
  ///
  /// In en, this message translates to:
  /// **'Caravan'**
  String get seedSubVehCaravan;

  /// No description provided for @seedSubVehUtilityTrailer.
  ///
  /// In en, this message translates to:
  /// **'Utility trailer'**
  String get seedSubVehUtilityTrailer;

  /// No description provided for @seedSubVehScooter.
  ///
  /// In en, this message translates to:
  /// **'Scooter'**
  String get seedSubVehScooter;

  /// No description provided for @seedSubVehQuadricycle.
  ///
  /// In en, this message translates to:
  /// **'Quadricycle'**
  String get seedSubVehQuadricycle;

  /// No description provided for @seedSubVehTricycle.
  ///
  /// In en, this message translates to:
  /// **'Tricycle'**
  String get seedSubVehTricycle;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsVehicleNotif.
  ///
  /// In en, this message translates to:
  /// **'Vehicle reminder notifications'**
  String get settingsVehicleNotif;

  /// No description provided for @settingsVehicleNotifSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notify me about inspection (IPO), insurance and maintenance even when the app is closed'**
  String get settingsVehicleNotifSubtitle;

  /// No description provided for @vehicleNotifChannelName.
  ///
  /// In en, this message translates to:
  /// **'Vehicle reminders'**
  String get vehicleNotifChannelName;

  /// No description provided for @vehicleNotifChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Reminders for vehicle inspection (IPO), insurance and maintenance'**
  String get vehicleNotifChannelDescription;

  /// No description provided for @vehicleNotifBodyToday.
  ///
  /// In en, this message translates to:
  /// **'Due today ({date})'**
  String vehicleNotifBodyToday(String date);

  /// No description provided for @vehicleNotifBodyTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Due tomorrow ({date})'**
  String vehicleNotifBodyTomorrow(String date);

  /// No description provided for @vehicleNotifBodyInDays.
  ///
  /// In en, this message translates to:
  /// **'Due in {days} days ({date})'**
  String vehicleNotifBodyInDays(int days, String date);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
