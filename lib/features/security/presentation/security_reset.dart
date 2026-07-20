import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../../shared/widgets/dialogs.dart';
import '../application/auth_controller.dart';
import '../data/pin_service.dart';
import '../data/security_events.dart';
import '../data/security_settings.dart';

/// Recovery path for a forgotten PIN. Disables app lock and clears the PIN
/// **without ever deleting inventory data**. Requires explicit confirmation.
Future<void> resetAppLockFlow(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.securityResetAppLockQuestion),
      content: Text(l10n.securityResetAppLockBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.securityResetAppLock),
        ),
      ],
    ),
  );
  if (confirmed != true) return;

  await ref.read(pinServiceProvider).clearPin();
  await ref.read(securitySettingsProvider.notifier).mutate((s) => s.copyWith(
        appLockEnabled: false,
        pinEnabled: false,
        biometricEnabled: false,
      ));
  await ref.read(securityEventLogProvider).record(SecurityEventType.securityReset);
  await ref.read(authControllerProvider.notifier).refreshConfig();

  if (context.mounted) {
    showInfo(context, l10n.securityAppLockReset);
  }
}
