import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/constants/app_constants.dart';
import 'backup_manifest.dart';

/// Persisted backup/automation preferences (lightweight, non-sensitive).
class BackupSettingsData {
  const BackupSettingsData({
    required this.autoBackupEnabled,
    required this.autoBackupType,
    required this.snapshotRetention,
    required this.publisherEnabled,
    required this.autoSyncEnabled,
    required this.backgroundEnabled,
    required this.unmeteredOnly,
    required this.chargingOnly,
  });

  final bool autoBackupEnabled;
  final BackupType autoBackupType;
  final int snapshotRetention;
  final bool publisherEnabled;

  /// Automatically upload the official backup to Google Drive (publisher only).
  final bool autoSyncEnabled;

  /// Allow OS-scheduled (WorkManager) background backups/sync. Requires a stored
  /// backup key whose background use is allowed.
  final bool backgroundEnabled;

  /// Only run background jobs on unmetered (e.g. Wi-Fi) networks.
  final bool unmeteredOnly;

  /// Only run background jobs while charging.
  final bool chargingOnly;

  BackupSettingsData copyWith({
    bool? autoBackupEnabled,
    BackupType? autoBackupType,
    int? snapshotRetention,
    bool? publisherEnabled,
    bool? autoSyncEnabled,
    bool? backgroundEnabled,
    bool? unmeteredOnly,
    bool? chargingOnly,
  }) {
    return BackupSettingsData(
      autoBackupEnabled: autoBackupEnabled ?? this.autoBackupEnabled,
      autoBackupType: autoBackupType ?? this.autoBackupType,
      snapshotRetention: snapshotRetention ?? this.snapshotRetention,
      publisherEnabled: publisherEnabled ?? this.publisherEnabled,
      autoSyncEnabled: autoSyncEnabled ?? this.autoSyncEnabled,
      backgroundEnabled: backgroundEnabled ?? this.backgroundEnabled,
      unmeteredOnly: unmeteredOnly ?? this.unmeteredOnly,
      chargingOnly: chargingOnly ?? this.chargingOnly,
    );
  }
}

class BackupSettingsController extends AsyncNotifier<BackupSettingsData> {
  static const _kAuto = 'backup.auto_enabled';
  static const _kType = 'backup.auto_type';
  static const _kRetention = 'backup.snapshot_retention';
  static const _kPublisher = 'backup.publisher_enabled';
  static const _kAutoSync = 'backup.auto_sync_enabled';
  static const _kBackground = 'backup.background_enabled';
  static const _kUnmetered = 'backup.unmetered_only';
  static const _kCharging = 'backup.charging_only';

  @override
  Future<BackupSettingsData> build() async {
    final prefs = await SharedPreferences.getInstance();
    return BackupSettingsData(
      autoBackupEnabled: prefs.getBool(_kAuto) ?? false,
      autoBackupType: BackupType.fromValue(prefs.getString(_kType)),
      snapshotRetention:
          prefs.getInt(_kRetention) ?? AppConstants.defaultSnapshotRetention,
      publisherEnabled: prefs.getBool(_kPublisher) ?? false,
      autoSyncEnabled: prefs.getBool(_kAutoSync) ?? false,
      backgroundEnabled: prefs.getBool(_kBackground) ?? false,
      unmeteredOnly: prefs.getBool(_kUnmetered) ?? true,
      chargingOnly: prefs.getBool(_kCharging) ?? false,
    );
  }

  Future<void> _save(BackupSettingsData data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kAuto, data.autoBackupEnabled);
    await prefs.setString(_kType, data.autoBackupType.value);
    await prefs.setInt(_kRetention, data.snapshotRetention);
    await prefs.setBool(_kPublisher, data.publisherEnabled);
    await prefs.setBool(_kAutoSync, data.autoSyncEnabled);
    await prefs.setBool(_kBackground, data.backgroundEnabled);
    await prefs.setBool(_kUnmetered, data.unmeteredOnly);
    await prefs.setBool(_kCharging, data.chargingOnly);
    state = AsyncData(data);
  }

  Future<void> setAutoBackupEnabled(bool value) async {
    final current = state.value ?? await build();
    await _save(current.copyWith(autoBackupEnabled: value));
  }

  Future<void> setAutoBackupType(BackupType type) async {
    final current = state.value ?? await build();
    await _save(current.copyWith(autoBackupType: type));
  }

  Future<void> setSnapshotRetention(int count) async {
    final current = state.value ?? await build();
    await _save(current.copyWith(snapshotRetention: count < 1 ? 1 : count));
  }

  Future<void> setPublisherEnabled(bool value) async {
    final current = state.value ?? await build();
    await _save(current.copyWith(publisherEnabled: value));
  }

  Future<void> setAutoSyncEnabled(bool value) async {
    final current = state.value ?? await build();
    await _save(current.copyWith(autoSyncEnabled: value));
  }

  Future<void> setBackgroundEnabled(bool value) async {
    final current = state.value ?? await build();
    await _save(current.copyWith(backgroundEnabled: value));
  }

  Future<void> setUnmeteredOnly(bool value) async {
    final current = state.value ?? await build();
    await _save(current.copyWith(unmeteredOnly: value));
  }

  Future<void> setChargingOnly(bool value) async {
    final current = state.value ?? await build();
    await _save(current.copyWith(chargingOnly: value));
  }
}

final backupSettingsProvider =
    AsyncNotifierProvider<BackupSettingsController, BackupSettingsData>(
        BackupSettingsController.new);

