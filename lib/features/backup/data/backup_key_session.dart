import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../security/data/secure_backup_key_service.dart';

/// In-memory holder for the unwrapped backup key during the current app
/// session. Avoids re-reading secure storage for every operation while the app
/// is open. Never persisted; cleared when the app process dies (and may be
/// cleared on lock via [clear]).
class BackupKeySession extends Notifier<BackupKeyMaterial?> {
  @override
  BackupKeyMaterial? build() => null;

  /// Returns cached material if present, otherwise loads it from secure
  /// storage. Returns null if no usable key is stored.
  Future<BackupKeyMaterial?> ensureLoaded() async {
    if (state != null) return state;
    final result = await ref.read(secureBackupKeyServiceProvider).load();
    if (result.status == BackupKeyLoadStatus.ok) {
      state = result.material;
      return state;
    }
    return null;
  }

  void clear() => state = null;
}

final backupKeySessionProvider =
    NotifierProvider<BackupKeySession, BackupKeyMaterial?>(
        BackupKeySession.new);
