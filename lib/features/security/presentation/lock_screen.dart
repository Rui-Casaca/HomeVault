import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../../app/constants/app_constants.dart';
import '../application/auth_controller.dart';
import '../data/biometric_service.dart';
import '../data/pin_service.dart';
import 'security_reset.dart';
import 'widgets/pin_keypad.dart';

/// Full-screen lock gate. Shown by the security gate overlay whenever the
/// session is locked. Offers PIN entry, optional biometric, and a recovery path.
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  String? _error;
  int _clearSignal = 0;
  Timer? _cooldownTimer;
  bool _biometricTried = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeAutoBiometric());
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    super.dispose();
  }

  Future<void> _maybeAutoBiometric() async {
    final auth = ref.read(authControllerProvider);
    if (_biometricTried || !auth.biometricEnabled) return;
    _biometricTried = true;
    await _biometric();
  }

  void _ensureCooldownTimer() {
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (_) async {
      await ref.read(authControllerProvider.notifier).refreshAttemptState();
      if (!ref.read(authControllerProvider).inCooldown) {
        _cooldownTimer?.cancel();
        if (mounted) setState(() => _error = null);
      } else if (mounted) {
        setState(() {});
      }
    });
  }

  Future<void> _submit(String pin) async {
    final l10n = AppLocalizations.of(context);
    final ok = await ref.read(authControllerProvider.notifier).unlockWithPin(pin);
    if (!mounted) return;
    if (!ok) {
      final auth = ref.read(authControllerProvider);
      setState(() {
        _clearSignal++;
        _error = auth.inCooldown
            ? l10n.securityTooManyAttempts(
                auth.cooldownRemaining.inSeconds,
              )
            : l10n.securityIncorrectPin(
                _remainingText(auth.failedCount, l10n),
              );
      });
      if (auth.inCooldown) _ensureCooldownTimer();
    }
  }

  String _remainingText(int failedCount, AppLocalizations l10n) {
    final left = PinPolicy.maxAttemptsBeforeCooldown - failedCount;
    if (left <= 0) return '';
    return l10n.securityAttemptsLeft(left);
  }

  Future<void> _biometric() async {
    final l10n = AppLocalizations.of(context);
    final result =
        await ref.read(authControllerProvider.notifier).unlockWithBiometric();
    if (!mounted) return;
    switch (result) {
      case BiometricResult.success:
        break; // gate dismisses automatically
      case BiometricResult.unavailable:
        setState(() => _error = l10n.securityBiometricUnlockUnavailable);
      case BiometricResult.lockedOut:
        setState(() => _error = l10n.securityBiometricLockedOut);
      case BiometricResult.failed:
      case BiometricResult.canceled:
        // Stay on PIN entry silently.
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.spacingL),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_outline,
                    size: 56, color: theme.colorScheme.primary),
                const SizedBox(height: AppConstants.spacingM),
                PinKeypad(
                  title: AppConstants.appName,
                  subtitle: l10n.securityEnterPinToUnlock,
                  errorText: _error,
                  enabled: !auth.inCooldown,
                  showBiometric: auth.biometricEnabled,
                  onBiometric: _biometric,
                  clearSignal: _clearSignal,
                  onSubmit: _submit,
                ),
                const SizedBox(height: AppConstants.spacingL),
                TextButton(
                  onPressed: () => resetAppLockFlow(context, ref),
                  child: Text(l10n.securityForgotPin),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
