import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/utils/id_generator.dart';

/// Provides the app-wide [SharedPreferences] instance.
///
/// Overridden with the loaded instance in `main()` so reads/writes are
/// synchronous throughout the app.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider not overridden'),
);

/// Immutable, non-sensitive Google Drive configuration.
///
/// Persisted in [SharedPreferences]. Contains NO secrets: no Google password,
/// no backup password, no derived key, no decrypted inventory data.
class DriveConfig {
  const DriveConfig({
    this.connectedEmail,
    this.connectedName,
    this.folderId,
    this.folderName,
    this.folderVerifiedAt,
    this.syncEnabled = false,
    this.remoteWorkspaceId,
    this.deviceName,
    this.lastManifestJson,
    this.lastRemoteCheckAt,
    this.lastError,
  });

  final String? connectedEmail;
  final String? connectedName;
  final String? folderId;
  final String? folderName;
  final DateTime? folderVerifiedAt;
  final bool syncEnabled;
  final String? remoteWorkspaceId;
  final String? deviceName;
  final String? lastManifestJson;
  final DateTime? lastRemoteCheckAt;
  final String? lastError;

  bool get isConnected => connectedEmail != null;
  bool get isFolderConfigured => folderId != null && folderId!.isNotEmpty;
  bool get isFolderVerified => folderVerifiedAt != null;

  DriveConfig copyWith({
    String? connectedEmail,
    String? connectedName,
    String? folderId,
    String? folderName,
    DateTime? folderVerifiedAt,
    bool? syncEnabled,
    String? remoteWorkspaceId,
    String? deviceName,
    String? lastManifestJson,
    DateTime? lastRemoteCheckAt,
    String? lastError,
  }) {
    return DriveConfig(
      connectedEmail: connectedEmail ?? this.connectedEmail,
      connectedName: connectedName ?? this.connectedName,
      folderId: folderId ?? this.folderId,
      folderName: folderName ?? this.folderName,
      folderVerifiedAt: folderVerifiedAt ?? this.folderVerifiedAt,
      syncEnabled: syncEnabled ?? this.syncEnabled,
      remoteWorkspaceId: remoteWorkspaceId ?? this.remoteWorkspaceId,
      deviceName: deviceName ?? this.deviceName,
      lastManifestJson: lastManifestJson ?? this.lastManifestJson,
      lastRemoteCheckAt: lastRemoteCheckAt ?? this.lastRemoteCheckAt,
      lastError: lastError ?? this.lastError,
    );
  }
}

/// Keys used in [SharedPreferences].
class _Keys {
  static const email = 'drive_connected_account_email';
  static const name = 'drive_connected_account_name';
  static const folderId = 'drive_folder_id';
  static const folderName = 'drive_folder_name';
  static const folderVerifiedAt = 'drive_folder_verified_at';
  static const syncEnabled = 'drive_sync_enabled';
  static const workspaceId = 'drive_remote_workspace_id';
  static const deviceName = 'drive_device_name';
  static const lastManifest = 'drive_last_manifest_json';
  static const lastRemoteCheck = 'drive_last_remote_check_at';
  static const lastError = 'drive_last_error';
}

/// Reads/writes [DriveConfig] in [SharedPreferences] and exposes it reactively.
class DriveConfigController extends Notifier<DriveConfig> {
  late SharedPreferences _prefs;

  @override
  DriveConfig build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    return _load();
  }

  DriveConfig _load() {
    DateTime? readDate(String key) {
      final raw = _prefs.getString(key);
      return raw == null ? null : DateTime.tryParse(raw);
    }

    return DriveConfig(
      connectedEmail: _prefs.getString(_Keys.email),
      connectedName: _prefs.getString(_Keys.name),
      folderId: _prefs.getString(_Keys.folderId),
      folderName: _prefs.getString(_Keys.folderName),
      folderVerifiedAt: readDate(_Keys.folderVerifiedAt),
      syncEnabled: _prefs.getBool(_Keys.syncEnabled) ?? false,
      remoteWorkspaceId: _prefs.getString(_Keys.workspaceId),
      deviceName: _prefs.getString(_Keys.deviceName),
      lastManifestJson: _prefs.getString(_Keys.lastManifest),
      lastRemoteCheckAt: readDate(_Keys.lastRemoteCheck),
      lastError: _prefs.getString(_Keys.lastError),
    );
  }

  Future<void> _setString(String key, String? value) async {
    if (value == null) {
      await _prefs.remove(key);
    } else {
      await _prefs.setString(key, value);
    }
  }

  Future<void> setConnectedAccount({String? email, String? name}) async {
    await _setString(_Keys.email, email);
    await _setString(_Keys.name, name);
    state = DriveConfig(
      connectedEmail: email,
      connectedName: name,
      folderId: state.folderId,
      folderName: state.folderName,
      folderVerifiedAt: state.folderVerifiedAt,
      syncEnabled: state.syncEnabled,
      remoteWorkspaceId: state.remoteWorkspaceId,
      deviceName: state.deviceName,
      lastManifestJson: state.lastManifestJson,
      lastRemoteCheckAt: state.lastRemoteCheckAt,
      lastError: state.lastError,
    );
  }

  Future<void> clearConnectedAccount() async {
    await _prefs.remove(_Keys.email);
    await _prefs.remove(_Keys.name);
    // Verification and cached remote state belonged to the previous account.
    await _prefs.remove(_Keys.folderVerifiedAt);
    await _prefs.remove(_Keys.lastError);
    await _prefs.remove(_Keys.lastManifest);
    state = DriveConfig(
      // Preserve folder config and workspace id across sign-out; only the
      // account identity and account-scoped state are cleared.
      folderId: state.folderId,
      folderName: state.folderName,
      remoteWorkspaceId: state.remoteWorkspaceId,
      deviceName: state.deviceName,
    );
  }

  Future<void> setFolder({required String id, String? name}) async {
    await _setString(_Keys.folderId, id);
    await _setString(_Keys.folderName, name);
    // Configuring a new folder invalidates any previous verification.
    await _prefs.remove(_Keys.folderVerifiedAt);
    state = DriveConfig(
      connectedEmail: state.connectedEmail,
      connectedName: state.connectedName,
      folderId: id,
      folderName: name,
      folderVerifiedAt: null,
      syncEnabled: state.syncEnabled,
      remoteWorkspaceId: state.remoteWorkspaceId,
      deviceName: state.deviceName,
      lastManifestJson: state.lastManifestJson,
      lastRemoteCheckAt: state.lastRemoteCheckAt,
      lastError: state.lastError,
    );
  }

  Future<void> markFolderVerified() async {
    final now = DateTime.now();
    await _prefs.setString(_Keys.folderVerifiedAt, now.toIso8601String());
    state = state.copyWith(folderVerifiedAt: now);
  }

  Future<void> clearFolder() async {
    await _prefs.remove(_Keys.folderId);
    await _prefs.remove(_Keys.folderName);
    await _prefs.remove(_Keys.folderVerifiedAt);
    state = DriveConfig(
      connectedEmail: state.connectedEmail,
      connectedName: state.connectedName,
      syncEnabled: state.syncEnabled,
      remoteWorkspaceId: state.remoteWorkspaceId,
      deviceName: state.deviceName,
    );
  }

  Future<void> setSyncEnabled(bool value) async {
    await _prefs.setBool(_Keys.syncEnabled, value);
    state = state.copyWith(syncEnabled: value);
  }

  /// Returns the workspace id, generating and persisting one if absent.
  Future<String> ensureWorkspaceId() async {
    final existing = state.remoteWorkspaceId;
    if (existing != null && existing.isNotEmpty) return existing;
    final id = generateId();
    await _prefs.setString(_Keys.workspaceId, id);
    state = state.copyWith(remoteWorkspaceId: id);
    return id;
  }

  Future<void> setRemoteWorkspaceId(String id) async {
    await _prefs.setString(_Keys.workspaceId, id);
    state = state.copyWith(remoteWorkspaceId: id);
  }

  Future<void> setDeviceName(String name) async {
    await _prefs.setString(_Keys.deviceName, name);
    state = state.copyWith(deviceName: name);
  }

  Future<void> cacheManifest(String? json) async {
    await _setString(_Keys.lastManifest, json);
    final now = DateTime.now();
    await _prefs.setString(_Keys.lastRemoteCheck, now.toIso8601String());
    state = DriveConfig(
      connectedEmail: state.connectedEmail,
      connectedName: state.connectedName,
      folderId: state.folderId,
      folderName: state.folderName,
      folderVerifiedAt: state.folderVerifiedAt,
      syncEnabled: state.syncEnabled,
      remoteWorkspaceId: state.remoteWorkspaceId,
      deviceName: state.deviceName,
      lastManifestJson: json,
      lastRemoteCheckAt: now,
      lastError: state.lastError,
    );
  }

  Future<void> setLastError(String? error) async {
    await _setString(_Keys.lastError, error);
    state = DriveConfig(
      connectedEmail: state.connectedEmail,
      connectedName: state.connectedName,
      folderId: state.folderId,
      folderName: state.folderName,
      folderVerifiedAt: state.folderVerifiedAt,
      syncEnabled: state.syncEnabled,
      remoteWorkspaceId: state.remoteWorkspaceId,
      deviceName: state.deviceName,
      lastManifestJson: state.lastManifestJson,
      lastRemoteCheckAt: state.lastRemoteCheckAt,
      lastError: error,
    );
  }

  /// Clears the cached remote manifest without touching anything else.
  Future<void> clearCachedManifest() async {
    await _prefs.remove(_Keys.lastManifest);
    await _prefs.remove(_Keys.lastRemoteCheck);
    state = DriveConfig(
      connectedEmail: state.connectedEmail,
      connectedName: state.connectedName,
      folderId: state.folderId,
      folderName: state.folderName,
      folderVerifiedAt: state.folderVerifiedAt,
      syncEnabled: state.syncEnabled,
      remoteWorkspaceId: state.remoteWorkspaceId,
      deviceName: state.deviceName,
      lastError: state.lastError,
    );
  }

  /// Clears ALL local Drive configuration (account, folder, workspace, cache).
  ///
  /// Does NOT delete any remote Drive files and does NOT touch local inventory
  /// data. The device name is preserved as a harmless convenience.
  Future<void> resetAll() async {
    final deviceName = state.deviceName;
    for (final key in [
      _Keys.email,
      _Keys.name,
      _Keys.folderId,
      _Keys.folderName,
      _Keys.folderVerifiedAt,
      _Keys.syncEnabled,
      _Keys.workspaceId,
      _Keys.lastManifest,
      _Keys.lastRemoteCheck,
      _Keys.lastError,
    ]) {
      await _prefs.remove(key);
    }
    state = DriveConfig(deviceName: deviceName);
  }
}

final driveConfigProvider =
    NotifierProvider<DriveConfigController, DriveConfig>(
        DriveConfigController.new);
