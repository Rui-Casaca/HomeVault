import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'drive_auth_service.dart';
import 'google_drive_storage_provider.dart';
import 'remote_storage_provider.dart';

/// The active remote storage backend. Google Drive today; swappable later.
final remoteStorageProviderProvider = Provider<RemoteStorageProvider>(
  (ref) => GoogleDriveStorageProvider(ref.watch(driveAuthServiceProvider)),
);
