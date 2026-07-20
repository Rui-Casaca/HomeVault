import 'dart:convert';

import '../../../../app/constants/app_constants.dart';
import '../../data/sync_models.dart';
import 'drive_config.dart';
import 'remote_models.dart';

/// Android application id / package name. Kept as a constant so diagnostics and
/// docs stay in sync with `android/app/build.gradle.kts`.
const String kAndroidApplicationId = 'com.homevault.homevault';

/// A read-only, NON-SENSITIVE snapshot of Drive sync state for troubleshooting.
///
/// Deliberately excludes the backup password, app PIN, OAuth tokens, encryption
/// keys, and any decrypted inventory content.
class DriveDiagnostics {
  const DriveDiagnostics(this.entries);

  /// Ordered label → value pairs, safe to display/copy/share.
  final List<MapEntry<String, String>> entries;

  /// Builds diagnostics purely from local state (no network calls).
  factory DriveDiagnostics.build({
    required DriveConfig config,
    required SyncSnapshot sync,
    required int databaseSchemaVersion,
  }) {
    final manifest = config.lastManifestJson == null
        ? null
        : RemoteManifest.tryParse(config.lastManifestJson!);

    String yesNo(bool v) => v ? 'Yes' : 'No';
    String orDash(Object? v) {
      final s = v?.toString();
      return (s == null || s.isEmpty) ? '—' : s;
    }

    final snapshotCount = manifest?.snapshots.length ?? 0;
    final hasOfficial = manifest?.latestOfficialBackupFileId != null;

    return DriveDiagnostics([
      MapEntry('App version', AppConstants.appVersion),
      MapEntry('Package id', kAndroidApplicationId),
      MapEntry('Database schema version', '$databaseSchemaVersion'),
      MapEntry('Backup format version', '${AppConstants.backupFormatVersion}'),
      MapEntry('Connected account', orDash(config.connectedEmail)),
      MapEntry('Drive folder id', orDash(config.folderId)),
      MapEntry('Drive folder name', orDash(config.folderName)),
      MapEntry('Folder verified', yesNo(config.isFolderVerified)),
      MapEntry(
          'Folder verified at', orDash(config.folderVerifiedAt?.toIso8601String())),
      MapEntry('Local device id', orDash(sync.deviceId)),
      MapEntry('Local device name', orDash(config.deviceName)),
      MapEntry('Sync status', sync.status.label),
      MapEntry('Pending local changes', yesNo(sync.pendingChanges)),
      MapEntry('This device can publish', yesNo(sync.canPublish)),
      MapEntry('Last sync attempt',
          orDash(sync.lastSyncAttemptAt?.toIso8601String())),
      MapEntry('Last successful sync',
          orDash(sync.lastSuccessfulSyncAt?.toIso8601String())),
      MapEntry('Last sync error', orDash(sync.lastSyncError)),
      MapEntry('Last Drive error', orDash(config.lastError)),
      MapEntry('Remote workspace id', orDash(config.remoteWorkspaceId)),
      MapEntry('Remote manifest updated',
          orDash(manifest?.updatedAt?.toIso8601String())),
      MapEntry('Remote publisher device', orDash(manifest?.publisherDeviceName)),
      MapEntry('Latest remote backup', orDash(manifest?.latestOfficialBackupFileName)),
      MapEntry('Latest remote backup time',
          orDash(manifest?.latestOfficialBackupCreatedAt?.toIso8601String())),
      MapEntry('Official backup present', yesNo(hasOfficial)),
      MapEntry('Remote snapshots (cached)', '$snapshotCount'),
      MapEntry('Last remote check',
          orDash(config.lastRemoteCheckAt?.toIso8601String())),
    ]);
  }

  /// Plain-text representation for the share/copy actions.
  String toPlainText() {
    final buffer = StringBuffer('HomeVault Drive diagnostics\n');
    for (final e in entries) {
      buffer.writeln('${e.key}: ${e.value}');
    }
    return buffer.toString();
  }

  /// JSON representation for the share action.
  String toJsonString() =>
      const JsonEncoder.withIndent('  ').convert({
        for (final e in entries) e.key: e.value,
      });
}
