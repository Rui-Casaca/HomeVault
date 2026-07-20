import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../data/security_settings.dart';
import 'pin_prompt.dart';

/// Sensitive actions whose re-authentication is controlled by a setting.
enum SensitiveAction {
  backupRestore,
  export,
  securitySettings,
}

/// Returns true if the action may proceed. When app lock is configured and the
/// relevant `require_unlock_for_*` setting is on, the user must re-authenticate
/// (biometric or PIN) even though the session is unlocked. When app lock is not
/// configured, actions always proceed unchanged.
Future<bool> ensureUnlockedFor(
  BuildContext context,
  WidgetRef ref,
  SensitiveAction action, {
  String? reason,
}) async {
  final settings = await ref.read(securitySettingsProvider.future);

  // App lock not in effect → never gate sensitive actions.
  if (!settings.appLockEnabled || !settings.pinEnabled) return true;

  final required = switch (action) {
    SensitiveAction.backupRestore => settings.requireUnlockForBackupRestore,
    SensitiveAction.export => settings.requireUnlockForExport,
    SensitiveAction.securitySettings =>
      settings.requireUnlockForSecuritySettings,
  };
  if (!required) return true;

  if (!context.mounted) return false;
  final l10n = AppLocalizations.of(context);
  return verifyIdentity(
    context,
    ref,
    reason: reason ?? _defaultReason(action, l10n),
  );
}

String _defaultReason(SensitiveAction action, AppLocalizations l10n) {
  switch (action) {
    case SensitiveAction.backupRestore:
      return l10n.securityConfirmBackupRestore;
    case SensitiveAction.export:
      return l10n.securityConfirmExportData;
    case SensitiveAction.securitySettings:
      return l10n.securityConfirmChangeSecuritySettings;
  }
}
