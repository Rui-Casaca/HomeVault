import 'dart:io';

import 'remote_models.dart';

/// Provider-agnostic remote storage abstraction.
///
/// Keeps all cloud-API specifics (Google Drive today, others later) behind a
/// single interface so sync orchestration and UI never touch raw API types.
abstract class RemoteStorageProvider {
  /// Verifies that the configured [folderId] exists and is accessible,
  /// throwing a [DriveException] otherwise.
  Future<void> verifyFolder(String folderId);

  /// Finds an existing "HomeVault" folder in My Drive or creates one, returning
  /// its id.
  Future<String> createOrFindHomeVaultFolder();

  /// Lists files directly inside [folderId] (non-trashed).
  Future<List<RemoteFileMetadata>> listFiles(String folderId);

  /// Lists only HomeVault `.hvbackup` files inside [folderId].
  Future<List<RemoteFileMetadata>> listBackups(String folderId);

  /// Uploads [file] into [folderId] under [name], returning its metadata.
  Future<RemoteFileMetadata> uploadFile({
    required String folderId,
    required String name,
    required File file,
  });

  /// Downloads the remote file [fileId] to [destination].
  Future<File> downloadFile({
    required String fileId,
    required File destination,
  });

  /// Permanently deletes the remote file [fileId].
  Future<void> deleteFile(String fileId);

  /// Returns metadata for a single remote file, or null if not found.
  Future<RemoteFileMetadata?> getMetadata(String fileId);

  /// Reads and parses the remote manifest in [folderId], or null if missing or
  /// corrupted.
  Future<RemoteManifest?> readManifest(String folderId);

  /// Reads the remote manifest, distinguishing missing vs present-but-invalid
  /// from a fully valid manifest. Transport/auth failures are thrown as
  /// [DriveException]s.
  Future<RemoteManifestResult> readManifestResult(String folderId);

  /// Writes [manifest] to [folderId] (create or update), returning the file id.
  Future<String> writeManifest(String folderId, RemoteManifest manifest);
}
