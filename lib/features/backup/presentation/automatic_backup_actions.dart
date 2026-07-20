import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../security/data/secure_backup_key_service.dart';
import '../../security/presentation/pin_prompt.dart';
import '../../sync/data/sync_repository.dart';
import '../../sync/drive/application/drive_sync_service.dart';
import '../data/automation_status.dart';
import '../data/backup_key_session.dart';
import '../data/backup_scheduler.dart';
import '../data/backup_settings.dart';
import '../data/background_scheduler_service.dart';
import 'widgets/password_dialog.dart';

/// Current stored-key status for the UI. Invalidated after key mutations.
final backupKeyStatusProvider = FutureProvider.autoDispose<
    ({bool hasKey, bool backgroundAllowed, DateTime? createdAt})>((ref) async {
  final svc = ref.watch(secureBackupKeyServiceProvider);
  final hasKey = await svc.hasKey();
  return (
    hasKey: hasKey,
    backgroundAllowed: hasKey && await svc.isBackgroundAllowed(),
    createdAt: hasKey ? await svc.createdAt() : null,
  );
});

/// Re-reconciles the OS background task with current settings + key readiness.
Future<void> _reconcileBackground(WidgetRef ref) async {
  final settings = await ref.read(backupSettingsProvider.future);
  final keyService = ref.read(secureBackupKeyServiceProvider);
  final ready = await keyService.hasKey() && await keyService.isBackgroundAllowed();
  await ref
      .read(backgroundSchedulerProvider)
      .reconcile(settings, keyBackgroundReady: ready);
}

void _toast(BuildContext context, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(message)));
}

/// Securely stores a backup key derived from a password the user types now.
/// Gated by PIN/biometric. The password itself is never stored.
Future<void> storeBackupKey(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  if (!await verifyIdentity(context, ref,
      reason: l10n.backupConfirmStoreKeyReason)) {
    return;
  }
  if (!context.mounted) return;
  final password = await promptBackupPassword(
    context,
    title: l10n.backupPasswordTitle,
    message: l10n.backupStoreKeyMessage,
    confirm: true,
  );
  if (password == null || password.isEmpty) return;
  try {
    await ref
        .read(secureBackupKeyServiceProvider)
        .storeFromPassword(password, allowBackground: false);
    ref.read(backupKeySessionProvider.notifier).clear();
    ref.invalidate(backupKeyStatusProvider);
    await _reconcileBackground(ref);
    if (!context.mounted) return;
    _toast(context, AppLocalizations.of(context).backupKeyStoredSecurely);
  } catch (_) {
    if (!context.mounted) return;
    _toast(context, AppLocalizations.of(context).backupCouldNotStoreKey);
  }
}

/// Removes the stored backup key. Gated by PIN/biometric + confirmation.
Future<void> removeBackupKey(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  if (!await verifyIdentity(context, ref,
      reason: l10n.backupConfirmRemoveStoredKeyReason)) {
    return;
  }
  if (!context.mounted) return;
  final dialogL10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(dialogL10n.backupRemoveStoredKeyTitle),
      content: Text(dialogL10n.backupRemoveStoredKeyMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(dialogL10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(dialogL10n.commonRemove),
        ),
      ],
    ),
  );
  if (confirmed != true) return;
  await ref.read(secureBackupKeyServiceProvider).clear();
  ref.read(backupKeySessionProvider.notifier).clear();
  ref.invalidate(backupKeyStatusProvider);
  await _reconcileBackground(ref);
  if (!context.mounted) return;
  _toast(context, AppLocalizations.of(context).backupStoredKeyRemoved);
}

/// Toggles whether the stored key may be used by background jobs.
Future<void> setBackgroundKeyAllowed(WidgetRef ref, bool value) async {
  await ref.read(secureBackupKeyServiceProvider).setBackgroundAllowed(value);
  ref.invalidate(backupKeyStatusProvider);
  await _reconcileBackground(ref);
}

/// Enables/disables OS-scheduled background backups.
Future<void> setBackgroundEnabled(WidgetRef ref, bool value) async {
  await ref.read(backupSettingsProvider.notifier).setBackgroundEnabled(value);
  await _reconcileBackground(ref);
}

Future<void> setUnmeteredOnly(WidgetRef ref, bool value) async {
  await ref.read(backupSettingsProvider.notifier).setUnmeteredOnly(value);
  await _reconcileBackground(ref);
}

Future<void> setChargingOnly(WidgetRef ref, bool value) async {
  await ref.read(backupSettingsProvider.notifier).setChargingOnly(value);
  await _reconcileBackground(ref);
}

Future<void> setAutoSyncEnabled(WidgetRef ref, bool value) async {
  await ref.read(backupSettingsProvider.notifier).setAutoSyncEnabled(value);
}

/// Foreground/opportunistic auto-sync for publishers, using the stored key (no
/// password prompt). Safe to call fire-and-forget from the app-resume lifecycle:
/// it never throws and records a non-sensitive status. No-op unless this device
/// is the publisher, auto-sync is on, and a usable key is stored.
Future<void> runAutoSyncNow(WidgetRef ref, [AppLocalizations? l10n]) async {
  try {
    final settings = await ref.read(backupSettingsProvider.future);
    if (!settings.autoSyncEnabled || !settings.publisherEnabled) return;
    // Only upload when there is something new to publish.
    final sync = await ref.read(syncRepositoryProvider).current();
    if (!sync.pendingChanges) return;
    final material =
        await ref.read(backupKeySessionProvider.notifier).ensureLoaded();
    if (material == null) return;
    await ref.read(driveSyncServiceProvider).publishOfficialBackupWithKey(
          keyBytes: material.keyBytes,
          keySalt: material.salt,
          type: settings.autoBackupType,
        );
    await AutomationStatus.record(
      outcome: AutomationOutcome.success,
      syncAt: DateTime.now(),
    );
  } catch (_) {
    // Drive/network/auth issues are expected to be transient; surface a
    // non-sensitive status and let the user retry from the Drive screen.
    await AutomationStatus.record(
      outcome: AutomationOutcome.failed,
      error: l10n?.backupAutoSyncDriveFailedStatus,
    );
  }
}

/// Runs a one-off test backup using the stored key (foreground). Verifies the
/// whole keyed-encryption path without waiting for the OS scheduler.
Future<void> runTestBackup(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  _toast(context, l10n.backupRunningTestBackup);
  try {
    final recordId = await runStoredKeyBackupNow(ref);
    await ref.read(automationStatusProvider.notifier).refresh();
    if (!context.mounted) return;
    final currentL10n = AppLocalizations.of(context);
    if (recordId == null) {
      _toast(context, currentL10n.backupTestNotCreated);
      await AutomationStatus.record(
        outcome: AutomationOutcome.skipped,
        error: currentL10n.backupTestSkippedStatus,
      );
    } else {
      _toast(context, currentL10n.backupTestCreated);
      await AutomationStatus.record(
        outcome: AutomationOutcome.success,
        backupAt: DateTime.now(),
      );
    }
    await ref.read(automationStatusProvider.notifier).refresh();
  } catch (_) {
    if (!context.mounted) return;
    final currentL10n = AppLocalizations.of(context);
    _toast(context, currentL10n.backupTestFailed);
    await AutomationStatus.record(
      outcome: AutomationOutcome.failed,
      error: currentL10n.backupTestFailedStatus,
    );
    await ref.read(automationStatusProvider.notifier).refresh();
  }
}
