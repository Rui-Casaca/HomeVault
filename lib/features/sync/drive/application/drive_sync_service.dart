import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/services/providers.dart';
import '../../../backup/data/backup_manifest.dart';
import '../../../backup/data/backup_providers.dart';
import '../../../backup/data/backup_service.dart';
import '../../data/sync_repository.dart';
import '../data/drive_auth_service.dart';
import '../data/drive_config.dart';
import '../data/drive_exceptions.dart';
import '../data/drive_providers.dart';
import '../data/remote_models.dart';
import '../data/remote_storage_provider.dart';

final _fileStamp = DateFormat('yyyyMMdd_HHmm');

/// Coarse status of the remote workspace relative to local state.
enum DriveSyncStatus {
  notConnected,
  folderNotConfigured,
  folderNotVerified,
  upToDate,
  pendingLocalChanges,
  remoteNewer,
  localNewer,
  error,
}

/// Steps reported during a sync operation, for progress UI.
enum DriveSyncStep {
  verifyingFolder,
  creatingBackup,
  uploadingBackup,
  readingManifest,
  updatingManifest,
  applyingRetention,
  downloadingBackup,
  validatingDownload,
  rebuildingManifest,
  done,
}

/// Snapshot of the remote workspace state for the UI.
class DriveRemoteState {
  const DriveRemoteState({
    required this.status,
    this.manifestStatus = ManifestStatus.missing,
    this.manifestReason = ManifestInvalidReason.none,
    this.manifest,
    this.backups = const [],
  });

  final DriveSyncStatus status;
  final ManifestStatus manifestStatus;
  final ManifestInvalidReason manifestReason;
  final RemoteManifest? manifest;
  final List<RemoteFileMetadata> backups;

  bool get hasInvalidManifest => manifestStatus == ManifestStatus.invalid;
}

typedef DriveProgress = void Function(DriveSyncStep step);

/// Orchestrates manual, foreground Google Drive sync.
///
/// Reuses the existing backup/restore services for all encryption work and
/// keeps raw Drive calls inside [RemoteStorageProvider]. Never persists the
/// backup password or any derived key.
class DriveSyncService {
  DriveSyncService(this._ref);

  final Ref _ref;

  RemoteStorageProvider get _remote =>
      _ref.read(remoteStorageProviderProvider);
  DriveConfigController get _config => _ref.read(driveConfigProvider.notifier);
  DriveConfig get _configState => _ref.read(driveConfigProvider);
  SyncRepository get _syncRepo => _ref.read(syncRepositoryProvider);
  BackupService get _backup => _ref.read(backupServiceProvider);
  DriveAuthService get _auth => _ref.read(driveAuthServiceProvider);

  /// Guards mutating / local-file-producing operations (publish, download,
  /// delete, rebuild) so a double-tap can't launch two at once. Read-only
  /// [refreshRemoteState] is intentionally NOT guarded.
  bool _busy = false;

  bool get isBusy => _busy;

  Future<T> _runExclusive<T>(Future<T> Function() body) async {
    if (_busy) {
      throw const DriveException(
        DriveErrorCode.operationInProgress,
        'Another Drive operation is already running. Please wait for it to '
        'finish.',
      );
    }
    _busy = true;
    try {
      return await body();
    } finally {
      _busy = false;
    }
  }

  /// Ensures the SDK session is restored (after an app restart the in-memory
  /// account is lost even though the config still says we are connected).
  Future<void> _ensureSession() async {
    if (_auth.currentAccount != null) return;
    if (!_configState.isConnected) {
      throw const DriveException(
          DriveErrorCode.notConnected, 'Connect a Google account first.');
    }
    final restored = await _auth.restoreSession();
    if (restored == null) {
      throw const DriveException(
        DriveErrorCode.notConnected,
        'Your Google session expired. Reconnect your account.',
      );
    }
    final expected = _configState.connectedEmail;
    if (expected != null && restored.email != expected) {
      throw const DriveException(
        DriveErrorCode.notConnected,
        'A different Google account is signed in. Reconnect your account.',
      );
    }
  }

  String _requireFolderId() {
    final id = _configState.folderId;
    if (id == null || id.isEmpty) {
      throw const DriveException(DriveErrorCode.folderNotConfigured,
          'Configure a Google Drive folder first.');
    }
    return id;
  }

  /// Reads the remote manifest + backup list and updates local cache/state.
  Future<DriveRemoteState> refreshRemoteState() async {
    final cfg = _configState;
    if (!cfg.isConnected) {
      return const DriveRemoteState(status: DriveSyncStatus.notConnected);
    }
    if (!cfg.isFolderConfigured) {
      return const DriveRemoteState(
          status: DriveSyncStatus.folderNotConfigured);
    }
    final folderId = cfg.folderId!;
    try {
      await _ensureSession();
      final manifestResult = await _remote.readManifestResult(folderId);
      final manifest = manifestResult.manifest;
      final backups = await _remote.listBackups(folderId);
      await _config.cacheManifest(manifest?.encode());
      await _config.setLastError(null);
      // A successful read clears any sticky local sync error.
      await _syncRepo.clearSyncError();
      if (manifest != null && manifest.remoteWorkspaceId.isNotEmpty) {
        await _config.setRemoteWorkspaceId(manifest.remoteWorkspaceId);
      }
      final status = manifestResult.status == ManifestStatus.invalid
          ? DriveSyncStatus.error
          : await _deriveStatus(manifest);
      return DriveRemoteState(
        status: status,
        manifestStatus: manifestResult.status,
        manifestReason: manifestResult.reason,
        manifest: manifest,
        backups: backups,
      );
    } on DriveException catch (e) {
      await _config.setLastError(e.message);
      await _syncRepo.recordSyncResult(error: e.message);
      return const DriveRemoteState(status: DriveSyncStatus.error);
    }
  }

  Future<DriveSyncStatus> _deriveStatus(RemoteManifest? manifest) async {
    final local = await _syncRepo.current();
    if (manifest?.latestOfficialBackupCreatedAt == null) {
      return local.pendingChanges
          ? DriveSyncStatus.pendingLocalChanges
          : DriveSyncStatus.upToDate;
    }
    final remoteAt = manifest!.latestOfficialBackupCreatedAt!;
    final localBackupAt = local.lastBackupCreatedAt;
    if (localBackupAt == null) return DriveSyncStatus.remoteNewer;
    if (remoteAt.isAfter(localBackupAt)) return DriveSyncStatus.remoteNewer;
    if (local.pendingChanges) return DriveSyncStatus.pendingLocalChanges;
    if (localBackupAt.isAfter(remoteAt)) return DriveSyncStatus.localNewer;
    return DriveSyncStatus.upToDate;
  }

  /// Publisher path: create an encrypted backup and upload it as the official
  /// remote backup, then update the manifest and apply snapshot retention.
  Future<RemoteFileMetadata> publishOfficialBackup({
    required String password,
    BackupType type = BackupType.full,
    DriveProgress? onProgress,
  }) {
    return _runExclusive(() => _publishOfficialBackup(
          password: password,
          type: type,
          onProgress: onProgress,
        ));
  }

  /// Publisher path using the securely stored backup key (no password prompt).
  /// Used by automatic/foreground auto-sync. The uploaded backup remains
  /// decryptable with the original backup password (the salt is embedded).
  Future<RemoteFileMetadata> publishOfficialBackupWithKey({
    required List<int> keyBytes,
    required List<int> keySalt,
    BackupType type = BackupType.full,
    DriveProgress? onProgress,
  }) {
    return _runExclusive(() => _publishOfficialBackup(
          keyBytes: keyBytes,
          keySalt: keySalt,
          type: type,
          onProgress: onProgress,
        ));
  }

  Future<RemoteFileMetadata> _publishOfficialBackup({
    String? password,
    List<int>? keyBytes,
    List<int>? keySalt,
    BackupType type = BackupType.full,
    DriveProgress? onProgress,
  }) async {
    final folderId = _requireFolderId();
    void step(DriveSyncStep s) => onProgress?.call(s);

    try {
      step(DriveSyncStep.verifyingFolder);
      await _ensureSession();
      await _remote.verifyFolder(folderId);
      await _config.markFolderVerified();

      step(DriveSyncStep.creatingBackup);
      final BackupResult backup;
      try {
        backup = await _backup.createBackup(
          type: type,
          scope: BackupScope.manual,
          password: password,
          keyBytes: keyBytes,
          keySalt: keySalt,
        );
      } on BackupInProgressException catch (e) {
        throw DriveException(DriveErrorCode.unknown, e.toString());
      }

      final name = 'HomeVault_Official_${type.value}_'
          '${_fileStamp.format(backup.manifest.createdAt)}.hvbackup';

      step(DriveSyncStep.uploadingBackup);
      final uploaded = await _remote.uploadFile(
        folderId: folderId,
        name: name,
        file: backup.file,
      );

      step(DriveSyncStep.readingManifest);
      final existing = await _remote.readManifest(folderId);
      final local = await _syncRepo.current();
      // Best-effort last-write-wins guard: if another device published a newer
      // official backup since we created ours, don't clobber its manifest.
      final remoteLatest = existing?.latestOfficialBackupCreatedAt;
      if (remoteLatest != null &&
          remoteLatest.isAfter(backup.manifest.createdAt) &&
          existing?.publisherDeviceId != local.deviceId) {
        throw const DriveException(
          DriveErrorCode.remoteNewerConflict,
          'A newer backup was published from another device. Your file was '
          'uploaded, but the shared manifest was not changed. Refresh and '
          'restore the latest, or publish again to take over.',
        );
      }
      final workspaceId =
          (existing != null && existing.remoteWorkspaceId.isNotEmpty)
              ? existing.remoteWorkspaceId
              : await _config.ensureWorkspaceId();

      final deviceName = _configState.deviceName ?? 'This device';

      step(DriveSyncStep.applyingRetention);
      final retention = existing?.snapshotRetentionCount ?? 3;
      final remainingSnapshots =
          await _applySnapshotRetention(folderId, retention);

      final manifest = (existing ??
              RemoteManifest(remoteWorkspaceId: workspaceId))
          .copyWith(
        updatedAt: DateTime.now(),
        updatedByDeviceId: local.deviceId,
        updatedByDeviceName: deviceName,
        updatedByUserEmail: _configState.connectedEmail,
        latestOfficialBackupFileId: uploaded.id,
        latestOfficialBackupFileName: uploaded.name,
        latestOfficialBackupCreatedAt: backup.manifest.createdAt,
        latestOfficialBackupType: type.value,
        latestOfficialBackupSize: uploaded.sizeBytes,
        latestOfficialBackupChecksum: uploaded.md5Checksum,
        latestLocalChangeAtPublishTime: local.lastBackupCreatedAt,
        databaseSchemaVersion: backup.manifest.databaseSchemaVersion,
        backupFormatVersion: backup.manifest.backupFormatVersion,
        publisherDeviceId: local.deviceId,
        publisherDeviceName: deviceName,
        snapshots: remainingSnapshots,
      );

      step(DriveSyncStep.updatingManifest);
      await _remote.writeManifest(folderId, manifest);
      await _config.cacheManifest(manifest.encode());
      await _config.setRemoteWorkspaceId(workspaceId);
      await _config.setLastError(null);
      await _syncRepo.recordSyncResult();

      step(DriveSyncStep.done);
      return uploaded;
    } on DriveException catch (e) {
      await _config.setLastError(e.message);
      await _syncRepo.recordSyncResult(error: e.message);
      rethrow;
    }
  }

  /// Deletes remote snapshot files beyond [retentionCount], keeping the most
  /// recent. Never touches official or manual backups. Retention failures are
  /// swallowed (logged via lastError) so they don't fail an otherwise good
  /// publish.
  Future<List<RemoteSnapshotMeta>> _applySnapshotRetention(
      String folderId, int retentionCount) async {
    try {
      final files = await _remote.listFiles(folderId);
      final snapshots = files
          .where((f) => f.isSnapshot && f.name.endsWith('.hvbackup'))
          .toList()
        ..sort((a, b) => (b.modifiedAt ?? DateTime(0))
            .compareTo(a.modifiedAt ?? DateTime(0)));
      final keep = snapshots.take(retentionCount).toList();
      final remove = snapshots.skip(retentionCount).toList();
      for (final f in remove) {
        try {
          await _remote.deleteFile(f.id);
        } catch (_) {
          // Ignore individual deletion failures.
        }
      }
      return keep
          .map((f) => RemoteSnapshotMeta(
                fileId: f.id,
                fileName: f.name,
                createdAt: f.modifiedAt,
                sizeBytes: f.sizeBytes,
              ))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// Downloads a remote backup to a local temp file for inspection/restore.
  ///
  /// Writes to a unique `<id>_<name>.part` path first, verifies size and (when
  /// available) the MD5 checksum against the remote metadata, then renames to
  /// the final path only on success. Guards against concurrent downloads.
  Future<File> downloadToTemp(
    RemoteFileMetadata remote, {
    DriveProgress? onProgress,
  }) {
    return _runExclusive(() => _downloadToTemp(remote, onProgress: onProgress));
  }

  Future<File> _downloadToTemp(
    RemoteFileMetadata remote, {
    DriveProgress? onProgress,
  }) async {
    onProgress?.call(DriveSyncStep.downloadingBackup);
    await _ensureSession();
    final dir = await _ref.read(fileStorageServiceProvider).backupsTempDir();
    final sep = Platform.pathSeparator;
    final safeName = _safeFileName(remote);
    // Prefix with the Drive file id so duplicate backup names never collide.
    final base = '${remote.id}_$safeName';
    final partFile = File('${dir.path}$sep$base.part');
    final dest = File('${dir.path}$sep$base');

    if (await partFile.exists()) {
      await partFile.delete();
    }
    await _remote.downloadFile(fileId: remote.id, destination: partFile);

    onProgress?.call(DriveSyncStep.validatingDownload);
    await _verifyDownload(partFile, remote);

    if (await dest.exists()) {
      await dest.delete();
    }
    await partFile.rename(dest.path);
    onProgress?.call(DriveSyncStep.done);
    return dest;
  }

  String _safeFileName(RemoteFileMetadata remote) {
    if (remote.name.isEmpty) return 'drive_backup.hvbackup';
    return remote.name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
  }

  /// Verifies a freshly downloaded [file] against [remote] metadata. Throws a
  /// [DriveException] (after deleting the bad file) on mismatch.
  Future<void> _verifyDownload(File file, RemoteFileMetadata remote) async {
    final length = await file.length();
    if (length == 0) {
      await _safeDelete(file);
      throw const DriveException(DriveErrorCode.downloadFailed,
          'The downloaded file was empty. Try again.');
    }
    final expectedSize = remote.sizeBytes;
    if (expectedSize != null && expectedSize > 0 && length != expectedSize) {
      await _safeDelete(file);
      throw const DriveException(
        DriveErrorCode.checksumMismatch,
        'The download was incomplete (size mismatch). Please try again.',
      );
    }
    final expectedMd5 = remote.md5Checksum;
    if (expectedMd5 != null && expectedMd5.isNotEmpty) {
      final digest = await md5.bind(file.openRead()).first;
      if (digest.toString() != expectedMd5.toLowerCase()) {
        await _safeDelete(file);
        throw const DriveException(
          DriveErrorCode.checksumMismatch,
          'The downloaded backup is corrupted (checksum mismatch). It was not '
          'restored. Please try again.',
        );
      }
    }
  }

  Future<void> _safeDelete(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Best effort.
    }
  }

  /// Deletes a remote file (used by the remote backups list).
  Future<void> deleteRemote(String fileId) =>
      _runExclusive(() => _remote.deleteFile(fileId));

  /// Rebuilds the remote manifest from a user-selected backup file, WITHOUT
  /// decrypting anything. Used to recover from a missing or corrupt manifest.
  ///
  /// The backup's internal creation time is unknown without the password, so
  /// the Drive `modifiedTime` is used as an approximation (recorded in notes).
  /// The workspace id is preserved (existing manifest → local config → new).
  Future<RemoteManifest> rebuildManifest(
    RemoteFileMetadata chosen, {
    DriveProgress? onProgress,
  }) {
    return _runExclusive(() => _rebuildManifest(chosen, onProgress: onProgress));
  }

  Future<RemoteManifest> _rebuildManifest(
    RemoteFileMetadata chosen, {
    DriveProgress? onProgress,
  }) async {
    final folderId = _requireFolderId();
    onProgress?.call(DriveSyncStep.rebuildingManifest);
    await _ensureSession();

    // Preserve workspace identity where possible (rubber-duck #6).
    final existing = await _remote.readManifestResult(folderId);
    final preservedWorkspaceId = existing.manifest?.remoteWorkspaceId;
    final workspaceId =
        (preservedWorkspaceId != null && preservedWorkspaceId.isNotEmpty)
            ? preservedWorkspaceId
            : await _config.ensureWorkspaceId();

    final local = await _syncRepo.current();
    final deviceName = _configState.deviceName ?? 'This device';
    final now = DateTime.now();
    final approxCreatedAt = chosen.modifiedAt ?? now;

    // Re-list snapshots so the rebuilt manifest references real files.
    final files = await _remote.listFiles(folderId);
    final snapshots = files
        .where((f) => f.isSnapshot && f.isRestorableBackup)
        .toList()
      ..sort((a, b) =>
          (b.modifiedAt ?? DateTime(0)).compareTo(a.modifiedAt ?? DateTime(0)));

    final manifest = RemoteManifest(
      remoteWorkspaceId: workspaceId,
      updatedAt: now,
      updatedByDeviceId: local.deviceId,
      updatedByDeviceName: deviceName,
      updatedByUserEmail: _configState.connectedEmail,
      latestOfficialBackupFileId: chosen.id,
      latestOfficialBackupFileName: chosen.name,
      latestOfficialBackupCreatedAt: approxCreatedAt,
      latestOfficialBackupSize: chosen.sizeBytes,
      latestOfficialBackupChecksum: chosen.md5Checksum,
      publisherDeviceId: existing.manifest?.publisherDeviceId,
      publisherDeviceName: existing.manifest?.publisherDeviceName,
      snapshots: snapshots
          .map((f) => RemoteSnapshotMeta(
                fileId: f.id,
                fileName: f.name,
                createdAt: f.modifiedAt,
                sizeBytes: f.sizeBytes,
              ))
          .toList(),
      notes: 'Manifest rebuilt on ${now.toIso8601String()} from '
          '${chosen.name}. The latest-backup time is approximate (Drive '
          'modified time), since the backup was not decrypted.',
    );

    onProgress?.call(DriveSyncStep.updatingManifest);
    await _remote.writeManifest(folderId, manifest);
    await _config.cacheManifest(manifest.encode());
    await _config.setRemoteWorkspaceId(workspaceId);
    await _config.setLastError(null);
    onProgress?.call(DriveSyncStep.done);
    return manifest;
  }

  /// Marks/unmarks this device as the publisher in local sync state.
  Future<void> setPublisher(bool enabled) =>
      _syncRepo.setPublisher(enabled);
}

final driveSyncServiceProvider =
    Provider<DriveSyncService>((ref) => DriveSyncService(ref));
