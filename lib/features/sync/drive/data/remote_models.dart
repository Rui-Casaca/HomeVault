import 'dart:convert';

/// Lightweight metadata for a file stored in the remote Drive folder.
///
/// This is a provider-agnostic view so the rest of the app never touches the
/// raw `googleapis` types directly.
class RemoteFileMetadata {
  const RemoteFileMetadata({
    required this.id,
    required this.name,
    this.modifiedAt,
    this.sizeBytes,
    this.mimeType,
    this.md5Checksum,
  });

  final String id;
  final String name;
  final DateTime? modifiedAt;
  final int? sizeBytes;
  final String? mimeType;
  final String? md5Checksum;

  bool get isOfficialBackup => name.startsWith('HomeVault_Official_');
  bool get isSnapshot => name.startsWith('HomeVault_Snapshot_');
  bool get isManualBackup =>
      isBackup && !isOfficialBackup && !isSnapshot && name.startsWith('HomeVault_');
  bool get isBackup => name.endsWith('.hvbackup');

  /// Whether this looks like an unrecognised HomeVault backup file (a
  /// `.hvbackup` whose name doesn't follow any known naming convention).
  bool get isUnknownBackup =>
      isBackup && !isOfficialBackup && !isSnapshot && !isManualBackup;

  static const String _folderMime = 'application/vnd.google-apps.folder';

  /// A real, restorable binary backup file (not a folder/shortcut/Google Doc).
  bool get isRestorableBackup =>
      isBackup &&
      id.isNotEmpty &&
      mimeType != _folderMime &&
      !(mimeType?.startsWith('application/vnd.google-apps') ?? false);
}

/// Whether a manifest file could be read and, if so, whether it is usable.
enum ManifestStatus { missing, valid, invalid }

/// Specific reason a manifest was rejected, for diagnostics/recovery hints.
enum ManifestInvalidReason {
  none,
  invalidJson,
  wrongAppName,
  missingWorkspaceId,
}

/// Outcome of reading the remote manifest, distinguishing "no manifest yet"
/// from "manifest present but corrupt/incompatible". Transport/auth failures
/// are surfaced as thrown [DriveException]s, not via this result.
class RemoteManifestResult {
  const RemoteManifestResult({
    required this.status,
    this.manifest,
    this.reason = ManifestInvalidReason.none,
  });

  const RemoteManifestResult.missing()
      : status = ManifestStatus.missing,
        manifest = null,
        reason = ManifestInvalidReason.none;

  const RemoteManifestResult.valid(RemoteManifest this.manifest)
      : status = ManifestStatus.valid,
        reason = ManifestInvalidReason.none;

  const RemoteManifestResult.invalid(this.reason)
      : status = ManifestStatus.invalid,
        manifest = null;

  final ManifestStatus status;
  final RemoteManifest? manifest;
  final ManifestInvalidReason reason;

  String get reasonLabel {
    switch (reason) {
      case ManifestInvalidReason.invalidJson:
        return 'The manifest file is not valid JSON.';
      case ManifestInvalidReason.wrongAppName:
        return 'The manifest does not belong to HomeVault.';
      case ManifestInvalidReason.missingWorkspaceId:
        return 'The manifest is missing its workspace identifier.';
      case ManifestInvalidReason.none:
        return '';
    }
  }
}

/// Operational metadata for one remote snapshot, embedded in the manifest.
///
/// Deliberately contains NO inventory content — only file-level metadata.
class RemoteSnapshotMeta {
  const RemoteSnapshotMeta({
    required this.fileId,
    required this.fileName,
    this.createdAt,
    this.sizeBytes,
  });

  factory RemoteSnapshotMeta.fromJson(Map<String, dynamic> json) {
    return RemoteSnapshotMeta(
      fileId: json['file_id'] as String? ?? '',
      fileName: json['file_name'] as String? ?? '',
      createdAt: _parseDate(json['created_at']),
      sizeBytes: (json['size'] as num?)?.toInt(),
    );
  }

  final String fileId;
  final String fileName;
  final DateTime? createdAt;
  final int? sizeBytes;

  Map<String, dynamic> toJson() => {
        'file_id': fileId,
        'file_name': fileName,
        'created_at': createdAt?.toIso8601String(),
        'size': sizeBytes,
      };
}

/// The remote manifest describing the latest official backup and snapshots.
///
/// Stored as `homevault_remote_manifest.json` in the configured Drive folder.
/// Contains ONLY operational metadata — never inventory data, item names, or
/// the backup password.
class RemoteManifest {
  const RemoteManifest({
    this.manifestVersion = 1,
    this.appName = 'HomeVault',
    required this.remoteWorkspaceId,
    this.updatedAt,
    this.updatedByDeviceId,
    this.updatedByDeviceName,
    this.updatedByUserEmail,
    this.latestOfficialBackupFileId,
    this.latestOfficialBackupFileName,
    this.latestOfficialBackupCreatedAt,
    this.latestOfficialBackupType,
    this.latestOfficialBackupSize,
    this.latestOfficialBackupChecksum,
    this.latestLocalChangeAtPublishTime,
    this.databaseSchemaVersion,
    this.backupFormatVersion,
    this.publisherDeviceId,
    this.publisherDeviceName,
    this.syncPolicy = 'last_write_wins',
    this.snapshotRetentionCount = 3,
    this.snapshots = const [],
    this.notes,
  });

  factory RemoteManifest.fromJson(Map<String, dynamic> json) {
    final snaps = (json['snapshots'] as List<dynamic>?)
            ?.whereType<Map<String, dynamic>>()
            .map(RemoteSnapshotMeta.fromJson)
            .toList() ??
        const <RemoteSnapshotMeta>[];
    return RemoteManifest(
      manifestVersion: (json['manifest_version'] as num?)?.toInt() ?? 1,
      appName: json['app_name'] as String? ?? 'HomeVault',
      remoteWorkspaceId: json['remote_workspace_id'] as String? ?? '',
      updatedAt: _parseDate(json['updated_at']),
      updatedByDeviceId: json['updated_by_device_id'] as String?,
      updatedByDeviceName: json['updated_by_device_name'] as String?,
      updatedByUserEmail: json['updated_by_user_email'] as String?,
      latestOfficialBackupFileId:
          json['latest_official_backup_file_id'] as String?,
      latestOfficialBackupFileName:
          json['latest_official_backup_file_name'] as String?,
      latestOfficialBackupCreatedAt:
          _parseDate(json['latest_official_backup_created_at']),
      latestOfficialBackupType: json['latest_official_backup_type'] as String?,
      latestOfficialBackupSize:
          (json['latest_official_backup_size'] as num?)?.toInt(),
      latestOfficialBackupChecksum:
          json['latest_official_backup_checksum'] as String?,
      latestLocalChangeAtPublishTime:
          _parseDate(json['latest_local_change_at_publish_time']),
      databaseSchemaVersion: (json['database_schema_version'] as num?)?.toInt(),
      backupFormatVersion: (json['backup_format_version'] as num?)?.toInt(),
      publisherDeviceId: json['publisher_device_id'] as String?,
      publisherDeviceName: json['publisher_device_name'] as String?,
      syncPolicy: json['sync_policy'] as String? ?? 'last_write_wins',
      snapshotRetentionCount:
          (json['snapshot_retention_count'] as num?)?.toInt() ?? 3,
      snapshots: snaps,
      notes: json['notes'] as String?,
    );
  }

  /// Parses a manifest from raw text, returning null on any corruption so the
  /// caller can recover gracefully instead of crashing.
  static RemoteManifest? tryParse(String raw) {
    final result = parseResult(raw);
    return result.status == ManifestStatus.valid ? result.manifest : null;
  }

  /// Parses + validates [raw], distinguishing corrupt JSON, wrong app, and a
  /// missing workspace id from a fully valid manifest.
  static RemoteManifestResult parseResult(String raw) {
    Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } catch (_) {
      return const RemoteManifestResult.invalid(
          ManifestInvalidReason.invalidJson);
    }
    if (decoded is! Map<String, dynamic>) {
      return const RemoteManifestResult.invalid(
          ManifestInvalidReason.invalidJson);
    }
    final RemoteManifest manifest;
    try {
      manifest = RemoteManifest.fromJson(decoded);
    } catch (_) {
      return const RemoteManifestResult.invalid(
          ManifestInvalidReason.invalidJson);
    }
    if (manifest.appName != 'HomeVault') {
      return const RemoteManifestResult.invalid(
          ManifestInvalidReason.wrongAppName);
    }
    if (manifest.remoteWorkspaceId.isEmpty) {
      return const RemoteManifestResult.invalid(
          ManifestInvalidReason.missingWorkspaceId);
    }
    return RemoteManifestResult.valid(manifest);
  }

  final int manifestVersion;
  final String appName;
  final String remoteWorkspaceId;
  final DateTime? updatedAt;
  final String? updatedByDeviceId;
  final String? updatedByDeviceName;
  final String? updatedByUserEmail;
  final String? latestOfficialBackupFileId;
  final String? latestOfficialBackupFileName;
  final DateTime? latestOfficialBackupCreatedAt;
  final String? latestOfficialBackupType;
  final int? latestOfficialBackupSize;
  final String? latestOfficialBackupChecksum;
  final DateTime? latestLocalChangeAtPublishTime;
  final int? databaseSchemaVersion;
  final int? backupFormatVersion;
  final String? publisherDeviceId;
  final String? publisherDeviceName;
  final String syncPolicy;
  final int snapshotRetentionCount;
  final List<RemoteSnapshotMeta> snapshots;
  final String? notes;

  Map<String, dynamic> toJson() => {
        'manifest_version': manifestVersion,
        'app_name': appName,
        'remote_workspace_id': remoteWorkspaceId,
        'updated_at': updatedAt?.toIso8601String(),
        'updated_by_device_id': updatedByDeviceId,
        'updated_by_device_name': updatedByDeviceName,
        'updated_by_user_email': updatedByUserEmail,
        'latest_official_backup_file_id': latestOfficialBackupFileId,
        'latest_official_backup_file_name': latestOfficialBackupFileName,
        'latest_official_backup_created_at':
            latestOfficialBackupCreatedAt?.toIso8601String(),
        'latest_official_backup_type': latestOfficialBackupType,
        'latest_official_backup_size': latestOfficialBackupSize,
        'latest_official_backup_checksum': latestOfficialBackupChecksum,
        'latest_local_change_at_publish_time':
            latestLocalChangeAtPublishTime?.toIso8601String(),
        'database_schema_version': databaseSchemaVersion,
        'backup_format_version': backupFormatVersion,
        'publisher_device_id': publisherDeviceId,
        'publisher_device_name': publisherDeviceName,
        'sync_policy': syncPolicy,
        'snapshot_retention_count': snapshotRetentionCount,
        'snapshots': snapshots.map((s) => s.toJson()).toList(),
        'notes': notes,
      };

  String encode() => const JsonEncoder.withIndent('  ').convert(toJson());

  RemoteManifest copyWith({
    DateTime? updatedAt,
    String? updatedByDeviceId,
    String? updatedByDeviceName,
    String? updatedByUserEmail,
    String? latestOfficialBackupFileId,
    String? latestOfficialBackupFileName,
    DateTime? latestOfficialBackupCreatedAt,
    String? latestOfficialBackupType,
    int? latestOfficialBackupSize,
    String? latestOfficialBackupChecksum,
    DateTime? latestLocalChangeAtPublishTime,
    int? databaseSchemaVersion,
    int? backupFormatVersion,
    String? publisherDeviceId,
    String? publisherDeviceName,
    int? snapshotRetentionCount,
    List<RemoteSnapshotMeta>? snapshots,
    String? notes,
  }) {
    return RemoteManifest(
      manifestVersion: manifestVersion,
      appName: appName,
      remoteWorkspaceId: remoteWorkspaceId,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedByDeviceId: updatedByDeviceId ?? this.updatedByDeviceId,
      updatedByDeviceName: updatedByDeviceName ?? this.updatedByDeviceName,
      updatedByUserEmail: updatedByUserEmail ?? this.updatedByUserEmail,
      latestOfficialBackupFileId:
          latestOfficialBackupFileId ?? this.latestOfficialBackupFileId,
      latestOfficialBackupFileName:
          latestOfficialBackupFileName ?? this.latestOfficialBackupFileName,
      latestOfficialBackupCreatedAt:
          latestOfficialBackupCreatedAt ?? this.latestOfficialBackupCreatedAt,
      latestOfficialBackupType:
          latestOfficialBackupType ?? this.latestOfficialBackupType,
      latestOfficialBackupSize:
          latestOfficialBackupSize ?? this.latestOfficialBackupSize,
      latestOfficialBackupChecksum:
          latestOfficialBackupChecksum ?? this.latestOfficialBackupChecksum,
      latestLocalChangeAtPublishTime:
          latestLocalChangeAtPublishTime ?? this.latestLocalChangeAtPublishTime,
      databaseSchemaVersion:
          databaseSchemaVersion ?? this.databaseSchemaVersion,
      backupFormatVersion: backupFormatVersion ?? this.backupFormatVersion,
      publisherDeviceId: publisherDeviceId ?? this.publisherDeviceId,
      publisherDeviceName: publisherDeviceName ?? this.publisherDeviceName,
      syncPolicy: syncPolicy,
      snapshotRetentionCount:
          snapshotRetentionCount ?? this.snapshotRetentionCount,
      snapshots: snapshots ?? this.snapshots,
      notes: notes ?? this.notes,
    );
  }
}

DateTime? _parseDate(Object? value) {
  if (value == null) return null;
  if (value is String) return DateTime.tryParse(value);
  return null;
}
