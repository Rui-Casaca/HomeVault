import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../../app/constants/app_constants.dart';
import '../../../shared/widgets/dialogs.dart';
import '../application/auth_controller.dart';
import '../data/biometric_service.dart';
import '../data/pin_service.dart';
import '../data/security_events.dart';
import '../data/security_settings.dart';
import 'pin_prompt.dart';
import 'require_unlock.dart';

class SecurityScreen extends ConsumerStatefulWidget {
  const SecurityScreen({super.key});

  @override
  ConsumerState<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends ConsumerState<SecurityScreen> {
  bool _guardChecked = false;
  bool _guardPassed = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _guard());
  }

  Future<void> _guard() async {
    // If the global app lock is currently engaged (or still initializing), the
    // lock overlay already protects this screen. Don't launch a second auth
    // flow underneath it — just allow, since the user must pass the lock first.
    final status = ref.read(authControllerProvider).status;
    if (status != AuthStatus.unlocked) {
      if (!mounted) return;
      setState(() {
        _guardChecked = true;
        _guardPassed = true;
      });
      return;
    }
    final l10n = AppLocalizations.of(context);
    final ok = await ensureUnlockedFor(
      context,
      ref,
      SensitiveAction.securitySettings,
      reason: l10n.securityConfirmOpenSecuritySettings,
    );
    if (!mounted) return;
    if (!ok) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _guardChecked = true;
      _guardPassed = true;
    });
  }

  PinService get _pin => ref.read(pinServiceProvider);
  AuthController get _auth => ref.read(authControllerProvider.notifier);
  SecurityEventLog get _events => ref.read(securityEventLogProvider);

  Future<void> _log(SecurityEventType type) => _events.record(type);

  Future<void> _updateSettings(
      SecuritySettingsData Function(SecuritySettingsData) change) async {
    await ref.read(securitySettingsProvider.notifier).mutate(change);
    await _auth.refreshConfig();
  }

  // --- PIN flows -----------------------------------------------------------

  /// Prompts for a new PIN + confirmation. Returns true if a PIN was saved.
  Future<bool> _setupPin() async {
    final l10n = AppLocalizations.of(context);
    final pin = await promptForPin(context,
        title: l10n.securitySetPin,
        subtitle: l10n.securityChooseDigitPin(
          PinPolicy.minLength,
          PinPolicy.maxLength,
        ),
        submitLabel: l10n.commonNext);
    if (pin == null) return false;
    if (!_pin.isValidFormat(pin)) {
      if (mounted) {
        showError(
          context,
          l10n.securityPinFormatError(
            PinPolicy.minLength,
            PinPolicy.maxLength,
          ),
        );
      }
      return false;
    }
    if (!mounted) return false;
    final confirm = await promptForPin(context,
        title: l10n.securityConfirmPin,
        subtitle: l10n.securityReenterPin,
        submitLabel: l10n.commonSave);
    if (confirm == null) return false;
    if (confirm != pin) {
      if (mounted) showError(context, l10n.securityPinsDoNotMatch);
      return false;
    }
    await _pin.setPin(pin);
    return true;
  }

  Future<void> _enableAppLock(bool enable) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (enable) {
        if (!await _pin.hasPin()) {
          final ok = await _setupPin();
          if (!ok) return;
        }
        await _updateSettings(
            (s) => s.copyWith(appLockEnabled: true, pinEnabled: true));
        await _log(SecurityEventType.appLockEnabled);
      } else {
        final l10n = AppLocalizations.of(context);
        final ok = await verifyIdentity(context, ref,
            reason: l10n.securityConfirmTurnOffAppLock);
        if (!ok) return;
        await _pin.clearPin();
        await _updateSettings((s) => s.copyWith(
              appLockEnabled: false,
              pinEnabled: false,
              biometricEnabled: false,
            ));
        await _log(SecurityEventType.appLockDisabled);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _changePin() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final l10n = AppLocalizations.of(context);
      final ok = await verifyIdentity(context, ref,
          reason: l10n.securityConfirmCurrentPinChange);
      if (!ok) return;
      final changed = await _setupPin();
      if (changed) {
        await _log(SecurityEventType.pinChanged);
        if (mounted) showInfo(context, l10n.securityPinUpdated);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleBiometric(bool enable, BiometricAvailability avail) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final l10n = AppLocalizations.of(context);
      if (enable) {
        if (!avail.usable) {
          if (mounted) {
            showError(context, l10n.securityBiometricsUnavailableDevice);
          }
          return;
        }
        final result = await ref
            .read(biometricServiceProvider)
            .authenticate(reason: l10n.securityConfirmEnableBiometricUnlock);
        if (result != BiometricResult.success) {
          if (mounted) showError(context, l10n.securityBiometricVerificationFailed);
          return;
        }
        await _updateSettings((s) => s.copyWith(biometricEnabled: true));
        await _log(SecurityEventType.biometricEnabled);
      } else {
        await _updateSettings((s) => s.copyWith(biometricEnabled: false));
        await _log(SecurityEventType.biometricDisabled);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // --- UI ------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (!_guardChecked || !_guardPassed) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final l10n = AppLocalizations.of(context);
    final settingsAsync = ref.watch(securitySettingsProvider);
    final availAsync = ref.watch(biometricAvailabilityProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.securityTitle)),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('${l10n.commonError}: $e')),
        data: (settings) {
          final avail = availAsync.value ?? BiometricAvailability.none;
          return ListView(
            padding: const EdgeInsets.all(AppConstants.spacingM),
            children: [
              _StatusCard(settings: settings, avail: avail),
              const SizedBox(height: AppConstants.spacingM),
              _Header(l10n.securityAppLock),
              SwitchListTile(
                title: Text(l10n.securityEnableAppLock),
                subtitle: Text(l10n.securityEnableAppLockDescription),
                value: settings.appLockEnabled,
                onChanged: _busy ? null : _enableAppLock,
              ),
              if (settings.appLockEnabled) ...[
                ListTile(
                  leading: const Icon(Icons.pin_outlined),
                  title: Text(l10n.securityChangePin),
                  onTap: _busy ? null : _changePin,
                ),
                ListTile(
                  leading: const Icon(Icons.lock_open_outlined),
                  title: Text(l10n.securityRemovePinAppLock),
                  onTap: _busy ? null : () => _enableAppLock(false),
                ),
                SwitchListTile(
                  title: Text(l10n.securityBiometricUnlock),
                  subtitle: Text(_biometricSubtitle(avail, settings, l10n)),
                  value: settings.biometricEnabled && avail.usable,
                  onChanged: (avail.usable && !_busy)
                      ? (v) => _toggleBiometric(v, avail)
                      : null,
                ),
                const SizedBox(height: AppConstants.spacingS),
                _Header(l10n.securityAutoLock),
                _TimeoutTile(
                  value: settings.autoLockTimeoutSeconds,
                  onChanged: (v) => _updateSettings(
                      (s) => s.copyWith(autoLockTimeoutSeconds: v)),
                ),
                SwitchListTile(
                  title: Text(l10n.securityLockOnAppStart),
                  value: settings.lockOnAppStart,
                  onChanged: (v) =>
                      _updateSettings((s) => s.copyWith(lockOnAppStart: v)),
                ),
                SwitchListTile(
                  title: Text(l10n.securityLockWhenSentBackground),
                  subtitle: Text(l10n.securityLockWhenSentBackgroundDescription),
                  value: settings.lockOnBackground,
                  onChanged: (v) =>
                      _updateSettings((s) => s.copyWith(lockOnBackground: v)),
                ),
                const SizedBox(height: AppConstants.spacingS),
                _Header(l10n.securityRequireUnlockFor),
                SwitchListTile(
                  title: Text(l10n.securityBackupRestore),
                  value: settings.requireUnlockForBackupRestore,
                  onChanged: (v) => _updateSettings(
                      (s) => s.copyWith(requireUnlockForBackupRestore: v)),
                ),
                SwitchListTile(
                  title: Text(l10n.securityExport),
                  value: settings.requireUnlockForExport,
                  onChanged: (v) => _updateSettings(
                      (s) => s.copyWith(requireUnlockForExport: v)),
                ),
                SwitchListTile(
                  title: Text(l10n.securityOpeningSecuritySettings),
                  value: settings.requireUnlockForSecuritySettings,
                  onChanged: (v) => _updateSettings(
                      (s) => s.copyWith(requireUnlockForSecuritySettings: v)),
                ),
              ],
              const SizedBox(height: AppConstants.spacingM),
              _Header(l10n.securityBackupPassword),
              _InfoCard(text: l10n.securityBackupPasswordInfo),
              const SizedBox(height: AppConstants.spacingM),
              _InfoCard(
                icon: Icons.info_outline,
                text: l10n.securityPrivacyInfo,
              ),
              const SizedBox(height: AppConstants.spacingXl),
            ],
          );
        },
      ),
    );
  }

  String _biometricSubtitle(
    BiometricAvailability avail,
    SecuritySettingsData settings,
    AppLocalizations l10n,
  ) {
    if (!avail.isSupported) return l10n.securityBiometricNotSupported;
    if (!avail.enrolled) {
      return l10n.securityNoBiometricsEnrolled;
    }
    return l10n.securityBiometricUnlockDescription;
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.settings, required this.avail});

  final SecuritySettingsData settings;
  final BiometricAvailability avail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    String timeoutLabel = _timeoutLabel(settings.autoLockTimeoutSeconds, l10n);
    Widget row(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingXs),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: theme.textTheme.bodyMedium),
              Text(value,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
        );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  settings.appLockEnabled
                      ? Icons.lock_outline
                      : Icons.lock_open_outlined,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: AppConstants.spacingS),
                Text(l10n.securityStatus, style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: AppConstants.spacingS),
            row(l10n.securityAppLock,
                settings.appLockEnabled ? l10n.commonOn : l10n.commonOff),
            row(l10n.securityPinConfigured,
                settings.pinEnabled ? l10n.commonYes : l10n.commonNo),
            row(
                l10n.securityBiometrics,
                !avail.usable
                    ? l10n.securityUnavailable
                    : (settings.biometricEnabled
                        ? l10n.securityEnabled
                        : l10n.securityAvailable)),
            row(l10n.securityAutoLock, timeoutLabel),
          ],
        ),
      ),
    );
  }
}

class _TimeoutTile extends StatelessWidget {
  const _TimeoutTile({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  static const _optionValues = [0, 30, 60, 300, 900];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final normalized = _optionValues.contains(value) ? value : 300;
    return ListTile(
      leading: const Icon(Icons.timer_outlined),
      title: Text(l10n.securityAutoLockTimeout),
      trailing: DropdownButton<int>(
        value: normalized,
        underline: const SizedBox.shrink(),
        items: _optionValues
            .map((value) => DropdownMenuItem(
                  value: value,
                  child: Text(_timeoutLabel(value, l10n)),
                ))
            .toList(),
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }
}

String _timeoutLabel(int seconds, AppLocalizations l10n) {
  switch (seconds) {
    case 0:
      return l10n.securityImmediately;
    case 30:
      return l10n.securitySeconds(30);
    case 60:
      return l10n.securityMinutes(1);
    case 300:
      return l10n.securityMinutes(5);
    case 900:
      return l10n.securityMinutes(15);
    default:
      return l10n.securitySeconds(seconds);
  }
}

class _Header extends StatelessWidget {
  const _Header(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppConstants.spacingS,
          AppConstants.spacingM, AppConstants.spacingS, AppConstants.spacingXs),
      child: Text(
        label.toUpperCase(),
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.primary,
          letterSpacing: 0.8,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.text, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[
              Icon(icon, color: theme.colorScheme.primary),
              const SizedBox(width: AppConstants.spacingS),
            ],
            Expanded(
              child: Text(text, style: theme.textTheme.bodySmall),
            ),
          ],
        ),
      ),
    );
  }
}
