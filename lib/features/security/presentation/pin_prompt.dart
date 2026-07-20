import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../../app/constants/app_constants.dart';
import '../application/auth_controller.dart';
import '../data/biometric_service.dart';
import '../data/pin_service.dart';
import 'widgets/pin_keypad.dart';

/// Pushes a full-screen PIN entry and returns the entered digits, or null if
/// the user cancels. No verification happens here — the caller decides what to
/// do with the value (set it, or verify it).
Future<String?> promptForPin(
  BuildContext context, {
  required String title,
  String? subtitle,
  String? submitLabel,
}) {
  return Navigator.of(context, rootNavigator: true).push<String>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => _PinEntryScreen(
        title: title,
        subtitle: subtitle,
        submitLabel: submitLabel,
      ),
    ),
  );
}

class _PinEntryScreen extends StatelessWidget {
  const _PinEntryScreen({
    required this.title,
    required this.subtitle,
    required this.submitLabel,
  });

  final String title;
  final String? subtitle;
  final String? submitLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.spacingL),
            child: PinKeypad(
              subtitle: subtitle,
              submitLabel: submitLabel ?? l10n.commonContinue,
              onSubmit: (pin) => Navigator.of(context).pop(pin),
            ),
          ),
        ),
      ),
    );
  }
}

/// Re-authenticates the user for a sensitive action while the session is
/// already unlocked. Offers biometric (if enabled) with PIN fallback. Returns
/// true only on a verified PIN or successful biometric. Honors the PIN cooldown.
Future<bool> verifyIdentity(
  BuildContext context,
  WidgetRef ref, {
  String? reason,
}) async {
  final l10n = AppLocalizations.of(context);
  final authReason = reason ?? l10n.securityConfirmIdentity;
  final auth = ref.read(authControllerProvider);
  if (!await ref.read(pinServiceProvider).hasPin()) {
    // No PIN configured — nothing to verify against; allow.
    return true;
  }

  if (auth.biometricEnabled) {
    final result = await ref
        .read(biometricServiceProvider)
        .authenticate(reason: authReason);
    if (result == BiometricResult.success) return true;
  }

  if (!context.mounted) return false;
  final pin = await promptForPin(
    context,
    title: l10n.securityEnterPin,
    subtitle: authReason,
    submitLabel: l10n.commonConfirm,
  );
  if (pin == null) return false;

  final attempt = await ref.read(pinServiceProvider).attemptState();
  if (attempt.inCooldown) return false;
  return ref.read(pinServiceProvider).verifyPin(pin);
}
