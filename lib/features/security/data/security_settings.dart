import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Non-sensitive security preferences. Secrets (PIN hash/salt) live in
/// [SecureStorageService], never here.
class SecuritySettingsData {
  const SecuritySettingsData({
    required this.appLockEnabled,
    required this.pinEnabled,
    required this.biometricEnabled,
    required this.autoLockTimeoutSeconds,
    required this.lockOnAppStart,
    required this.lockOnBackground,
    required this.requireUnlockForBackupRestore,
    required this.requireUnlockForExport,
    required this.requireUnlockForSecuritySettings,
  });

  final bool appLockEnabled;
  final bool pinEnabled;
  final bool biometricEnabled;
  final int autoLockTimeoutSeconds;
  final bool lockOnAppStart;
  final bool lockOnBackground;
  final bool requireUnlockForBackupRestore;
  final bool requireUnlockForExport;
  final bool requireUnlockForSecuritySettings;

  static const SecuritySettingsData defaults = SecuritySettingsData(
    appLockEnabled: false,
    pinEnabled: false,
    biometricEnabled: false,
    autoLockTimeoutSeconds: 300,
    lockOnAppStart: true,
    lockOnBackground: true,
    requireUnlockForBackupRestore: true,
    requireUnlockForExport: false,
    requireUnlockForSecuritySettings: true,
  );

  SecuritySettingsData copyWith({
    bool? appLockEnabled,
    bool? pinEnabled,
    bool? biometricEnabled,
    int? autoLockTimeoutSeconds,
    bool? lockOnAppStart,
    bool? lockOnBackground,
    bool? requireUnlockForBackupRestore,
    bool? requireUnlockForExport,
    bool? requireUnlockForSecuritySettings,
  }) {
    return SecuritySettingsData(
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
      pinEnabled: pinEnabled ?? this.pinEnabled,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      autoLockTimeoutSeconds:
          autoLockTimeoutSeconds ?? this.autoLockTimeoutSeconds,
      lockOnAppStart: lockOnAppStart ?? this.lockOnAppStart,
      lockOnBackground: lockOnBackground ?? this.lockOnBackground,
      requireUnlockForBackupRestore:
          requireUnlockForBackupRestore ?? this.requireUnlockForBackupRestore,
      requireUnlockForExport:
          requireUnlockForExport ?? this.requireUnlockForExport,
      requireUnlockForSecuritySettings: requireUnlockForSecuritySettings ??
          this.requireUnlockForSecuritySettings,
    );
  }
}

class SecuritySettingsController extends AsyncNotifier<SecuritySettingsData> {
  static const _kAppLock = 'security.app_lock_enabled';
  static const _kPin = 'security.pin_enabled';
  static const _kBiometric = 'security.biometric_enabled';
  static const _kTimeout = 'security.auto_lock_timeout_seconds';
  static const _kLockStart = 'security.lock_on_app_start';
  static const _kLockBackground = 'security.lock_on_background';
  static const _kReqBackup = 'security.require_unlock_backup_restore';
  static const _kReqExport = 'security.require_unlock_export';
  static const _kReqSecurity = 'security.require_unlock_security_settings';

  @override
  Future<SecuritySettingsData> build() async {
    final prefs = await SharedPreferences.getInstance();
    const d = SecuritySettingsData.defaults;
    return SecuritySettingsData(
      appLockEnabled: prefs.getBool(_kAppLock) ?? d.appLockEnabled,
      pinEnabled: prefs.getBool(_kPin) ?? d.pinEnabled,
      biometricEnabled: prefs.getBool(_kBiometric) ?? d.biometricEnabled,
      autoLockTimeoutSeconds:
          prefs.getInt(_kTimeout) ?? d.autoLockTimeoutSeconds,
      lockOnAppStart: prefs.getBool(_kLockStart) ?? d.lockOnAppStart,
      lockOnBackground: prefs.getBool(_kLockBackground) ?? d.lockOnBackground,
      requireUnlockForBackupRestore:
          prefs.getBool(_kReqBackup) ?? d.requireUnlockForBackupRestore,
      requireUnlockForExport:
          prefs.getBool(_kReqExport) ?? d.requireUnlockForExport,
      requireUnlockForSecuritySettings:
          prefs.getBool(_kReqSecurity) ?? d.requireUnlockForSecuritySettings,
    );
  }

  Future<void> _save(SecuritySettingsData data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kAppLock, data.appLockEnabled);
    await prefs.setBool(_kPin, data.pinEnabled);
    await prefs.setBool(_kBiometric, data.biometricEnabled);
    await prefs.setInt(_kTimeout, data.autoLockTimeoutSeconds);
    await prefs.setBool(_kLockStart, data.lockOnAppStart);
    await prefs.setBool(_kLockBackground, data.lockOnBackground);
    await prefs.setBool(_kReqBackup, data.requireUnlockForBackupRestore);
    await prefs.setBool(_kReqExport, data.requireUnlockForExport);
    await prefs.setBool(_kReqSecurity, data.requireUnlockForSecuritySettings);
    state = AsyncData(data);
  }

  Future<SecuritySettingsData> _current() async =>
      state.value ?? await build();

  Future<void> mutate(
      SecuritySettingsData Function(SecuritySettingsData) change) async {
    await _save(change(await _current()));
  }
}

final securitySettingsProvider =
    AsyncNotifierProvider<SecuritySettingsController, SecuritySettingsData>(
        SecuritySettingsController.new);
