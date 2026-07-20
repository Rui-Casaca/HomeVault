/// Application-wide constant values.
class AppConstants {
  AppConstants._();

  static const String appName = 'HomeVault';

  /// Human-readable app version, kept in sync with `pubspec.yaml` `version:`
  /// (semantic version only — the `+build` suffix is intentionally omitted from
  /// the user-facing string). Used by the About and Drive diagnostics screens.
  static const String appVersion = '1.0.0';

  static const double spacingXs = 4;
  static const double spacingS = 8;
  static const double spacingM = 16;
  static const double spacingL = 24;
  static const double spacingXl = 32;

  static const double radius = 16;
  static const double radiusSmall = 12;

  /// QR placeholder schemes (rendering/scanning added in a later phase).
  static String itemQrValue(String itemId) => 'homevault://item/$itemId';
  static String roomQrValue(String roomId) => 'homevault://room/$roomId';

  /// Private storage layout (relative to the HomeVault storage root).
  static const String storageRootDir = 'homevault';
  static const String photosDir = 'photos';
  static const String attachmentsDir = 'attachments';
  static const String exportsDir = 'exports';
  static const String excelExportsDir = 'exports/excel';
  static const String pdfExportsDir = 'exports/pdf';
  static const String tempDir = 'temp';

  /// Backup storage layout (relative to the HomeVault storage root).
  static const String backupsDir = 'backups';
  static const String backupsLocalDir = 'backups/local';
  static const String backupsSnapshotsDir = 'backups/snapshots';
  static const String backupsSafetyDir = 'backups/safety';
  static const String backupsTempDir = 'backups/temp';

  /// Maximum number of photos allowed per item.
  static const int maxPhotosPerItem = 5;

  /// Backup container format.
  static const String backupFileExtension = 'hvbackup';
  static const int backupFormatVersion = 1;

  /// File name of the SQLite database (drift_flutter: `<name>.sqlite`).
  static const String databaseName = 'homevault';
  static const String databaseFileName = 'homevault.sqlite';

  /// Default number of automatic snapshot backups to retain.
  static const int defaultSnapshotRetention = 3;
}
