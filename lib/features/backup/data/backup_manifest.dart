import '../../../app/constants/app_constants.dart';

/// Whether a backup carries media (photos/attachments) or just the database.
enum BackupType {
  light,
  full;

  String get value => name;

  static BackupType fromValue(String? value) {
    return BackupType.values.firstWhere(
      (t) => t.value == value,
      orElse: () => BackupType.full,
    );
  }
}

/// Logical origin of a backup file.
enum BackupScope {
  manual,
  snapshot,
  safety;

  String get value => name;

  static BackupScope fromValue(String? value) {
    return BackupScope.values.firstWhere(
      (s) => s.value == value,
      orElse: () => BackupScope.manual,
    );
  }
}

/// One entry in `metadata/file_inventory.json`.
class FileInventoryEntry {
  const FileInventoryEntry({
    required this.relativePath,
    required this.fileSize,
    required this.type,
    this.checksum,
  });

  final String relativePath;
  final int fileSize;

  /// One of: database / photo / attachment / metadata.
  final String type;
  final String? checksum;

  Map<String, dynamic> toJson() => {
        'relative_path': relativePath,
        'file_size': fileSize,
        'type': type,
        if (checksum != null) 'checksum': checksum,
      };

  factory FileInventoryEntry.fromJson(Map<String, dynamic> json) {
    return FileInventoryEntry(
      relativePath: json['relative_path'] as String,
      fileSize: (json['file_size'] as num?)?.toInt() ?? 0,
      type: json['type'] as String? ?? 'unknown',
      checksum: json['checksum'] as String?,
    );
  }
}

/// Describes the contents of a HomeVault backup (`manifest.json`).
class BackupManifest {
  const BackupManifest({
    required this.backupId,
    required this.backupType,
    required this.createdAt,
    required this.databaseSchemaVersion,
    required this.includesPhotos,
    required this.includesAttachments,
    required this.photoCount,
    required this.attachmentCount,
    required this.homesCount,
    required this.roomsCount,
    required this.itemsCount,
    required this.estimatedTotalValue,
    this.appName = AppConstants.appName,
    this.backupFormatVersion = AppConstants.backupFormatVersion,
    this.createdByUserName,
    this.deviceId,
    this.databaseFileName = AppConstants.databaseFileName,
    this.sourceAppVersion,
    this.databaseChecksum,
    this.encryptionAlgorithm = 'AES-GCM-256/PBKDF2-HMAC-SHA256',
    this.notes,
  });

  final String appName;
  final int backupFormatVersion;
  final String backupId;
  final BackupType backupType;
  final DateTime createdAt;
  final String? createdByUserName;
  final String? deviceId;
  final int databaseSchemaVersion;
  final String databaseFileName;
  final bool includesPhotos;
  final bool includesAttachments;
  final int photoCount;
  final int attachmentCount;
  final int homesCount;
  final int roomsCount;
  final int itemsCount;
  final double estimatedTotalValue;
  final String? sourceAppVersion;
  final String? databaseChecksum;
  final String encryptionAlgorithm;
  final String? notes;

  Map<String, dynamic> toJson() => {
        'app_name': appName,
        'backup_format_version': backupFormatVersion,
        'backup_id': backupId,
        'backup_type': backupType.value,
        'created_at': createdAt.toIso8601String(),
        'created_by_user_name': createdByUserName,
        'device_id': deviceId,
        'database_schema_version': databaseSchemaVersion,
        'database_file_name': databaseFileName,
        'includes_photos': includesPhotos,
        'includes_attachments': includesAttachments,
        'photo_count': photoCount,
        'attachment_count': attachmentCount,
        'homes_count': homesCount,
        'rooms_count': roomsCount,
        'items_count': itemsCount,
        'estimated_total_value': estimatedTotalValue,
        'source_app_version': sourceAppVersion,
        'database_checksum': databaseChecksum,
        'encryption_algorithm': encryptionAlgorithm,
        'notes': notes,
      };

  factory BackupManifest.fromJson(Map<String, dynamic> json) {
    return BackupManifest(
      appName: json['app_name'] as String? ?? AppConstants.appName,
      backupFormatVersion:
          (json['backup_format_version'] as num?)?.toInt() ?? 1,
      backupId: json['backup_id'] as String? ?? '',
      backupType: BackupType.fromValue(json['backup_type'] as String?),
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      createdByUserName: json['created_by_user_name'] as String?,
      deviceId: json['device_id'] as String?,
      databaseSchemaVersion:
          (json['database_schema_version'] as num?)?.toInt() ?? 0,
      databaseFileName: json['database_file_name'] as String? ??
          AppConstants.databaseFileName,
      includesPhotos: json['includes_photos'] as bool? ?? false,
      includesAttachments: json['includes_attachments'] as bool? ?? false,
      photoCount: (json['photo_count'] as num?)?.toInt() ?? 0,
      attachmentCount: (json['attachment_count'] as num?)?.toInt() ?? 0,
      homesCount: (json['homes_count'] as num?)?.toInt() ?? 0,
      roomsCount: (json['rooms_count'] as num?)?.toInt() ?? 0,
      itemsCount: (json['items_count'] as num?)?.toInt() ?? 0,
      estimatedTotalValue:
          (json['estimated_total_value'] as num?)?.toDouble() ?? 0,
      sourceAppVersion: json['source_app_version'] as String?,
      databaseChecksum: json['database_checksum'] as String?,
      encryptionAlgorithm: json['encryption_algorithm'] as String? ??
          'AES-GCM-256/PBKDF2-HMAC-SHA256',
      notes: json['notes'] as String?,
    );
  }
}
