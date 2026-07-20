import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:googleapis/drive/v3.dart' as drive;

import 'drive_auth_service.dart';
import 'drive_exceptions.dart';
import 'remote_models.dart';
import 'remote_storage_provider.dart';

/// Google Drive implementation of [RemoteStorageProvider] using `googleapis`.
///
/// All Drive REST calls live here; nothing else in the app imports `googleapis`
/// drive types. Low-level failures are mapped to [DriveException].
class GoogleDriveStorageProvider implements RemoteStorageProvider {
  GoogleDriveStorageProvider(this._auth);

  final DriveAuthService _auth;

  static const String manifestFileName = 'homevault_remote_manifest.json';
  static const String _folderMime = 'application/vnd.google-apps.folder';

  /// Safe, non-sensitive debug logging. Never logs tokens or file contents.
  void _log(String message) {
    if (kDebugMode) debugPrint('[DriveStorage] $message');
  }

  /// Runs [body] with a short-lived authorized [drive.DriveApi], closing the
  /// underlying HTTP client afterwards and mapping errors to [DriveException].
  Future<T> _withApi<T>(Future<T> Function(drive.DriveApi api) body) async {
    final client = await _auth.authorizedClient();
    try {
      return await body(drive.DriveApi(client));
    } on DriveException {
      rethrow;
    } on drive.DetailedApiRequestError catch (e) {
      throw _mapApiError(e);
    } on SocketException {
      throw const DriveException(
        DriveErrorCode.noInternet,
        'No internet connection. Check your network and try again.',
      );
    } on HttpException catch (e) {
      throw DriveException(
          DriveErrorCode.driveApiUnavailable, 'Drive request failed: $e');
    } catch (e) {
      throw DriveException(DriveErrorCode.unknown, 'Drive error: $e');
    } finally {
      client.close();
    }
  }

  DriveException _mapApiError(drive.DetailedApiRequestError e) {
    switch (e.status) {
      case 401:
        return const DriveException(DriveErrorCode.insufficientScope,
            'Google Drive authorization expired. Reconnect your account.');
      case 403:
        final msg = (e.message ?? '').toLowerCase();
        if (msg.contains('has not been used in project') ||
            msg.contains('accessnotconfigured') ||
            msg.contains('drive.googleapis.com')) {
          return DriveException(
            DriveErrorCode.driveApiUnavailable,
            'The Google Drive API is not enabled for this app\'s Google Cloud '
            'project. Enable "Google Drive API" in the Google Cloud Console, '
            'then retry. (${e.message})',
          );
        }
        if (msg.contains('quota') || msg.contains('limit')) {
          return const DriveException(
              DriveErrorCode.quotaExceeded, 'Google Drive quota exceeded.');
        }
        return const DriveException(DriveErrorCode.folderAccessDenied,
            'Access denied. Make sure the account can access this folder.');
      case 404:
        return const DriveException(DriveErrorCode.folderNotFound,
            'The requested Drive item was not found.');
      case 429:
        return const DriveException(
            DriveErrorCode.quotaExceeded, 'Too many requests. Try again soon.');
      default:
        return DriveException(DriveErrorCode.driveApiUnavailable,
            'Drive request failed (${e.status}): ${e.message}');
    }
  }

  RemoteFileMetadata _toMeta(drive.File f) => RemoteFileMetadata(
        id: f.id ?? '',
        name: f.name ?? '',
        modifiedAt: f.modifiedTime,
        sizeBytes: f.size == null ? null : int.tryParse(f.size!),
        mimeType: f.mimeType,
        md5Checksum: f.md5Checksum,
      );

  String get _fileFields => 'id, name, modifiedTime, size, mimeType, md5Checksum';

  @override
  Future<void> verifyFolder(String folderId) async {
    _log('verifyFolder: account=${_auth.currentAccount?.email ?? '-'} '
        'folderId=$folderId');
    await _withApi((api) async {
      // 1. Fetch folder metadata. Succeeding here proves the AUTHENTICATED
      //    account has at least read access to the folder, regardless of who
      //    owns it. `supportsAllDrives: true` makes this work for personal,
      //    "shared with me", and shared-drive (Team Drive) folders alike. No
      //    ownership/creator check is performed — the app is folder-agnostic.
      final drive.File f;
      try {
        f = await api.files.get(
          folderId,
          $fields: 'id, name, mimeType, trashed, driveId, capabilities',
          supportsAllDrives: true,
        ) as drive.File;
      } on drive.DetailedApiRequestError catch (e) {
        _log('verifyFolder: files.get failed '
            'status=${e.status} message=${e.message}');
        throw _detailedAccessError(e);
      }
      _log('verifyFolder: got folder name="${f.name}" mime=${f.mimeType} '
          'trashed=${f.trashed} driveId=${f.driveId ?? '-'} '
          'canList=${f.capabilities?.canListChildren} '
          'canAddChildren=${f.capabilities?.canAddChildren}');

      // 2. Structural checks only — these are about the item being a usable
      //    folder, NOT about who owns it.
      if (f.mimeType != _folderMime) {
        throw DriveException(
          DriveErrorCode.folderInvalid,
          'That ID is not a folder (type: ${f.mimeType ?? 'unknown'}). '
          'Paste the ID of a Google Drive folder.',
        );
      }
      if (f.trashed == true) {
        throw const DriveException(
          DriveErrorCode.folderNotFound,
          'That folder is in the trash. Restore it or choose another folder.',
        );
      }

      // 3. Confirm we can actually list the folder's contents — the capability
      //    the app needs to sync. An EMPTY folder is perfectly valid; only a
      //    hard Drive API error is a failure, and we surface the exact error.
      try {
        final res = await api.files.list(
          q: "'$folderId' in parents and trashed = false",
          pageSize: 1,
          $fields: 'files(id)',
          supportsAllDrives: true,
          includeItemsFromAllDrives: true,
        );
        _log('verifyFolder: list ok — '
            '${res.files?.length ?? 0} item(s) sampled; folder accessible');
      } on drive.DetailedApiRequestError catch (e) {
        _log('verifyFolder: files.list failed '
            'status=${e.status} message=${e.message}');
        throw _detailedAccessError(e);
      }
    });
  }

  /// Maps a Drive API error during folder access to a [DriveException] whose
  /// message includes the EXACT HTTP status and Drive reason, so the user sees
  /// what actually went wrong instead of a generic "folder inaccessible".
  DriveException _detailedAccessError(drive.DetailedApiRequestError e) {
    final account = _auth.currentAccount?.email ?? 'the connected account';
    final detail = (e.message ?? '').trim().isEmpty
        ? 'no additional detail from Drive'
        : e.message!.trim();
    switch (e.status) {
      case 401:
        return const DriveException(
          DriveErrorCode.insufficientScope,
          'Google Drive authorization expired. Reconnect your account.',
        );
      case 403:
        final lower = detail.toLowerCase();
        // A 403 can mean two very different things. Distinguish "the Drive API
        // itself is not enabled for this Cloud project" (a one-time setup step)
        // from a genuine per-folder permission denial.
        if (lower.contains('has not been used in project') ||
            lower.contains('accessnotconfigured') ||
            lower.contains('it is disabled') ||
            lower.contains("it's disabled") ||
            lower.contains('drive.googleapis.com')) {
          return DriveException(
            DriveErrorCode.driveApiUnavailable,
            'The Google Drive API is not enabled for this app\'s Google Cloud '
            'project. Open the Google Cloud Console, select the project, and '
            'enable "Google Drive API", then wait a minute and retry. '
            '(Drive 403: $detail)',
          );
        }
        return DriveException(
          DriveErrorCode.folderAccessDenied,
          '$account does not have permission to access that folder. Share the '
          'folder with this account (Viewer to read, Editor to upload). '
          '(Drive 403: $detail)',
        );
      case 404:
        return DriveException(
          DriveErrorCode.folderNotFound,
          'Folder not found or not visible to $account. Check the folder ID '
          'and that this account can open it. (Drive 404: $detail)',
        );
      default:
        return DriveException(
          DriveErrorCode.driveApiUnavailable,
          'Drive request failed (HTTP ${e.status}): $detail',
        );
    }
  }

  @override
  Future<String> createOrFindHomeVaultFolder() async {
    return _withApi((api) async {
      final existing = await api.files.list(
        q: "name = 'HomeVault' and mimeType = '$_folderMime' "
            "and trashed = false and 'root' in parents",
        spaces: 'drive',
        $fields: 'files(id, name)',
        pageSize: 1,
        supportsAllDrives: true,
        includeItemsFromAllDrives: true,
      );
      final found = existing.files;
      if (found != null && found.isNotEmpty && found.first.id != null) {
        return found.first.id!;
      }
      final created = await api.files.create(
        drive.File()
          ..name = 'HomeVault'
          ..mimeType = _folderMime
          ..parents = ['root'],
        $fields: 'id',
        supportsAllDrives: true,
      );
      final id = created.id;
      if (id == null) {
        throw const DriveException(
            DriveErrorCode.unknown, 'Could not create HomeVault folder.');
      }
      return id;
    });
  }

  @override
  Future<List<RemoteFileMetadata>> listFiles(String folderId) async {
    return _withApi((api) => _listIn(api, folderId));
  }

  Future<List<RemoteFileMetadata>> _listIn(
      drive.DriveApi api, String folderId) async {
    final out = <RemoteFileMetadata>[];
    String? pageToken;
    do {
      final res = await api.files.list(
        q: "'$folderId' in parents and trashed = false",
        spaces: 'drive',
        orderBy: 'modifiedTime desc',
        pageSize: 100,
        pageToken: pageToken,
        $fields: 'nextPageToken, files($_fileFields)',
        supportsAllDrives: true,
        includeItemsFromAllDrives: true,
      );
      for (final f in res.files ?? const <drive.File>[]) {
        out.add(_toMeta(f));
      }
      pageToken = res.nextPageToken;
    } while (pageToken != null);
    return out;
  }

  @override
  Future<List<RemoteFileMetadata>> listBackups(String folderId) async {
    final all = await listFiles(folderId);
    return all.where((f) => f.isBackup).toList();
  }

  @override
  Future<RemoteFileMetadata> uploadFile({
    required String folderId,
    required String name,
    required File file,
  }) async {
    return _withApi((api) async {
      final length = await file.length();
      final media = drive.Media(file.openRead(), length);
      try {
        final created = await api.files.create(
          drive.File()
            ..name = name
            ..parents = [folderId],
          uploadMedia: media,
          $fields: _fileFields,
          supportsAllDrives: true,
        );
        return _toMeta(created);
      } on drive.DetailedApiRequestError catch (e) {
        if (e.status == 403 || e.status == 404) {
          throw _mapApiError(e);
        }
        throw DriveException(
            DriveErrorCode.uploadFailed, 'Upload failed: ${e.message}');
      }
    });
  }

  @override
  Future<File> downloadFile({
    required String fileId,
    required File destination,
  }) async {
    return _withApi((api) async {
      final drive.Media media;
      try {
        media = await api.files.get(
          fileId,
          downloadOptions: drive.DownloadOptions.fullMedia,
          supportsAllDrives: true,
        ) as drive.Media;
      } on drive.DetailedApiRequestError catch (e) {
        if (e.status == 404) {
          throw const DriveException(DriveErrorCode.remoteFileMissing,
              'The remote backup file no longer exists.');
        }
        throw DriveException(
            DriveErrorCode.downloadFailed, 'Download failed: ${e.message}');
      }
      final sink = destination.openWrite();
      try {
        await media.stream.pipe(sink);
      } catch (e) {
        throw DriveException(
            DriveErrorCode.downloadFailed, 'Download failed: $e');
      } finally {
        await sink.close();
      }
      return destination;
    });
  }

  @override
  Future<void> deleteFile(String fileId) async {
    await _withApi((api) async {
      try {
        await api.files.delete(fileId, supportsAllDrives: true);
      } on drive.DetailedApiRequestError catch (e) {
        if (e.status == 403) {
          throw const DriveException(DriveErrorCode.deleteFailed,
              'You do not have permission to delete this file.');
        }
        if (e.status == 404) {
          return; // Already gone — treat as success.
        }
        throw DriveException(
            DriveErrorCode.deleteFailed, 'Delete failed: ${e.message}');
      }
    });
  }

  @override
  Future<RemoteFileMetadata?> getMetadata(String fileId) async {
    return _withApi((api) async {
      try {
        final f = await api.files.get(
          fileId,
          $fields: _fileFields,
          supportsAllDrives: true,
        ) as drive.File;
        return _toMeta(f);
      } on drive.DetailedApiRequestError catch (e) {
        if (e.status == 404) return null;
        rethrow;
      }
    });
  }

  Future<drive.File?> _findManifestFile(
      drive.DriveApi api, String folderId) async {
    final res = await api.files.list(
      q: "'$folderId' in parents and name = '$manifestFileName' "
          "and trashed = false",
      spaces: 'drive',
      pageSize: 1,
      $fields: 'files(id, name)',
      supportsAllDrives: true,
      includeItemsFromAllDrives: true,
    );
    final files = res.files;
    if (files == null || files.isEmpty) return null;
    return files.first;
  }

  @override
  Future<RemoteManifest?> readManifest(String folderId) async {
    final result = await readManifestResult(folderId);
    return result.status == ManifestStatus.valid ? result.manifest : null;
  }

  @override
  Future<RemoteManifestResult> readManifestResult(String folderId) async {
    return _withApi((api) async {
      final manifestFile = await _findManifestFile(api, folderId);
      if (manifestFile?.id == null) {
        return const RemoteManifestResult.missing();
      }
      final media = await api.files.get(
        manifestFile!.id!,
        downloadOptions: drive.DownloadOptions.fullMedia,
        supportsAllDrives: true,
      ) as drive.Media;
      final chunks = <int>[];
      await for (final c in media.stream) {
        chunks.addAll(c);
      }
      final raw = utf8.decode(chunks, allowMalformed: true);
      return RemoteManifest.parseResult(raw);
    });
  }

  @override
  Future<String> writeManifest(
      String folderId, RemoteManifest manifest) async {
    return _withApi((api) async {
      final bytes = manifest.encode().codeUnits;
      final media = drive.Media(
        Stream.value(bytes),
        bytes.length,
        contentType: 'application/json',
      );
      final existing = await _findManifestFile(api, folderId);
      if (existing?.id != null) {
        final updated = await api.files.update(
          drive.File()..name = manifestFileName,
          existing!.id!,
          uploadMedia: media,
          $fields: 'id',
          supportsAllDrives: true,
        );
        return updated.id ?? existing.id!;
      }
      final created = await api.files.create(
        drive.File()
          ..name = manifestFileName
          ..parents = [folderId]
          ..mimeType = 'application/json',
        uploadMedia: media,
        $fields: 'id',
        supportsAllDrives: true,
      );
      return created.id ?? '';
    });
  }
}
