import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../backup/data/backup_key_session.dart';
import '../data/biometric_service.dart';
import '../data/pin_service.dart';
import '../data/security_events.dart';
import '../data/security_settings.dart';

enum AuthStatus { initializing, unlocked, locked }

class AuthState {
  const AuthState({
    required this.status,
    required this.pinConfigured,
    required this.appLockEnabled,
    required this.biometricEnabled,
    required this.biometricUsable,
    required this.failedCount,
    required this.cooldownRemaining,
  });

  final AuthStatus status;
  final bool pinConfigured;
  final bool appLockEnabled;
  final bool biometricEnabled;
  final bool biometricUsable;
  final int failedCount;
  final Duration cooldownRemaining;

  bool get isLocked => status == AuthStatus.locked;
  bool get isInitializing => status == AuthStatus.initializing;
  bool get inCooldown => cooldownRemaining > Duration.zero;

  /// App lock is effective only when enabled AND a PIN exists (fail-open to
  /// avoid locking the user out of personal data if config is inconsistent).
  bool get lockEffective => appLockEnabled && pinConfigured;

  static const AuthState initial = AuthState(
    status: AuthStatus.initializing,
    pinConfigured: false,
    appLockEnabled: false,
    biometricEnabled: false,
    biometricUsable: false,
    failedCount: 0,
    cooldownRemaining: Duration.zero,
  );

  AuthState copyWith({
    AuthStatus? status,
    bool? pinConfigured,
    bool? appLockEnabled,
    bool? biometricEnabled,
    bool? biometricUsable,
    int? failedCount,
    Duration? cooldownRemaining,
  }) {
    return AuthState(
      status: status ?? this.status,
      pinConfigured: pinConfigured ?? this.pinConfigured,
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      biometricUsable: biometricUsable ?? this.biometricUsable,
      failedCount: failedCount ?? this.failedCount,
      cooldownRemaining: cooldownRemaining ?? this.cooldownRemaining,
    );
  }
}

/// Owns the locked/unlocked session state and the rules that move between them.
/// Lifecycle hooks ([handlePause]/[handleResume]) are driven by the app root.
class AuthController extends Notifier<AuthState> {
  DateTime? _lastPausedAt;

  /// True while a biometric prompt is being shown. The system biometric dialog
  /// briefly backgrounds the app (pause/resume), which must NOT be treated as a
  /// real backgrounding — otherwise a successful biometric unlock is immediately
  /// followed by an auto-lock, re-showing the lock screen and re-triggering the
  /// prompt in an endless loop.
  bool _biometricInProgress = false;

  /// Covers the race where the resume lifecycle event arrives just after
  /// [unlockWithBiometric] completes and clears [_biometricInProgress].
  DateTime? _suppressResumeUntil;

  PinService get _pin => ref.read(pinServiceProvider);
  BiometricService get _biometric => ref.read(biometricServiceProvider);
  SecurityEventLog get _events => ref.read(securityEventLogProvider);

  @override
  AuthState build() {
    // Resolve real state asynchronously; start fail-closed (initializing shows
    // a neutral splash, never the protected content).
    Future.microtask(initialize);
    return AuthState.initial;
  }

  Future<SecuritySettingsData> _settings() =>
      ref.read(securitySettingsProvider.future);

  /// Loads settings + secrets and decides the initial lock state.
  Future<void> initialize() async {
    final settings = await _settings();
    final pinConfigured = await _pin.hasPin();
    final availability = await _biometric.availability();
    final attempt = await _pin.attemptState();

    final lockEffective = settings.appLockEnabled && pinConfigured;
    final startLocked = lockEffective && settings.lockOnAppStart;

    state = AuthState(
      status: startLocked ? AuthStatus.locked : AuthStatus.unlocked,
      pinConfigured: pinConfigured,
      appLockEnabled: settings.appLockEnabled,
      biometricEnabled: settings.biometricEnabled && availability.usable,
      biometricUsable: availability.usable,
      failedCount: attempt.failedCount,
      cooldownRemaining: attempt.cooldownRemaining,
    );
  }

  /// Re-reads settings/secrets after a Security settings change. Never forces an
  /// immediate lock — newly enabled locks take effect on next start/resume.
  Future<void> refreshConfig() async {
    final settings = await _settings();
    final pinConfigured = await _pin.hasPin();
    final availability = await _biometric.availability();
    final wasLocked = state.isLocked;
    final lockEffective = settings.appLockEnabled && pinConfigured;
    state = state.copyWith(
      // If lock is no longer effective, ensure the user is not stuck locked.
      status: !lockEffective && wasLocked ? AuthStatus.unlocked : state.status,
      pinConfigured: pinConfigured,
      appLockEnabled: settings.appLockEnabled,
      biometricEnabled: settings.biometricEnabled && availability.usable,
      biometricUsable: availability.usable,
    );
  }

  void handlePause() {
    // Ignore the pause caused by the biometric prompt itself; otherwise the
    // following resume would re-lock a session the user just unlocked.
    if (_biometricInProgress) return;
    // A genuine user-initiated background invalidates any biometric suppression
    // window, so the next resume is evaluated against the lock policy normally.
    _suppressResumeUntil = null;
    _lastPausedAt = DateTime.now();
  }

  /// True while the current resume must NOT trigger a re-lock because it was
  /// produced by the system biometric dialog. The window remains active (and is
  /// not consumed by a single resume) until it expires, so duplicate resume
  /// events emitted by the platform are all suppressed.
  bool _isSuppressedResume() {
    if (_biometricInProgress) return true;
    final until = _suppressResumeUntil;
    if (until != null) {
      if (DateTime.now().isBefore(until)) return true;
      _suppressResumeUntil = null; // expired
    }
    return false;
  }

  /// Called on resume; locks if the background duration exceeded the timeout.
  Future<void> handleResume() async {
    if (_isSuppressedResume()) return;
    if (state.isInitializing) return;
    final settings = await _settings();
    final pinConfigured = await _pin.hasPin();
    // Re-check after the awaits: a biometric prompt may have started meanwhile.
    if (_isSuppressedResume()) return;
    if (!settings.appLockEnabled || !pinConfigured) return;
    if (state.isLocked) {
      await _refreshAttempt();
      return;
    }
    if (!settings.lockOnBackground) return;
    final pausedAt = _lastPausedAt;
    final elapsed =
        pausedAt == null ? Duration.zero : DateTime.now().difference(pausedAt);
    final timeout = Duration(seconds: settings.autoLockTimeoutSeconds);
    if (timeout == Duration.zero || elapsed >= timeout) {
      await lockNow();
    }
  }

  Future<void> lockNow() async {
    if (!state.lockEffective) return;
    state = state.copyWith(status: AuthStatus.locked);
    // Drop any in-memory backup key cached during the unlocked session so a
    // locked app cannot encrypt/sync using it. The persisted (wrapped) key is
    // untouched; it is re-derived on next unlock.
    ref.invalidate(backupKeySessionProvider);
    await _refreshAttempt();
  }

  /// Verifies a PIN and unlocks on success. Returns false (and records the
  /// failure / cooldown) otherwise.
  Future<bool> unlockWithPin(String pin) async {
    final attempt = await _pin.attemptState();
    if (attempt.inCooldown) {
      state = state.copyWith(
        failedCount: attempt.failedCount,
        cooldownRemaining: attempt.cooldownRemaining,
      );
      return false;
    }
    final ok = await _pin.verifyPin(pin);
    if (ok) {
      await _events.record(SecurityEventType.unlocked);
      state = state.copyWith(
        status: AuthStatus.unlocked,
        failedCount: 0,
        cooldownRemaining: Duration.zero,
      );
      return true;
    }
    await _events.record(SecurityEventType.failedUnlock);
    final after = await _pin.attemptState();
    state = state.copyWith(
      failedCount: after.failedCount,
      cooldownRemaining: after.cooldownRemaining,
    );
    return false;
  }

  Future<BiometricResult> unlockWithBiometric() async {
    if (!state.biometricEnabled || !state.biometricUsable) {
      return BiometricResult.unavailable;
    }
    _biometricInProgress = true;
    try {
      final result = await _biometric.authenticate();
      if (result == BiometricResult.success) {
        await _events.record(SecurityEventType.unlocked);
        state = state.copyWith(status: AuthStatus.unlocked);
      }
      return result;
    } finally {
      _biometricInProgress = false;
      // Suppress the imminent resume event the prompt produced so it cannot
      // re-lock the just-unlocked session.
      _suppressResumeUntil = DateTime.now().add(const Duration(seconds: 2));
    }
  }

  /// Re-reads the cooldown/attempt state (used by the lock screen timer).
  Future<void> refreshAttemptState() => _refreshAttempt();

  Future<void> _refreshAttempt() async {
    final attempt = await _pin.attemptState();
    state = state.copyWith(
      failedCount: attempt.failedCount,
      cooldownRemaining: attempt.cooldownRemaining,
    );
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
