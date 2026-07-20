import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';
import 'package:intl/intl.dart';

import '../../../app/constants/app_constants.dart';
import '../data/automation_status.dart';
import '../data/background_backup.dart';
import '../data/backup_settings.dart';
import 'automatic_backup_actions.dart';

final _fmt = DateFormat('yyyy-MM-dd HH:mm');

/// Settings → Backup & Sync → Automatic backups.
///
/// Lets the user securely store a backup KEY (so automatic/background backups
/// can run without typing the password each time), control background
/// scheduling and constraints, and see automation status. The backup password
/// itself is never stored.
class AutomaticBackupScreen extends ConsumerWidget {
  const AutomaticBackupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(backupSettingsProvider);
    final keyStatus = ref.watch(backupKeyStatusProvider);
    final status = ref.watch(automationStatusProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.backupAutomaticBackupsTitle)),
      body: ListView(
        children: [
          const _IntroCard(),
          _SectionHeader(l10n.backupStatusSection),
          status.when(
            loading: () => const _LoadingTile(),
            error: (e, _) => ListTile(title: Text(l10n.backupStatusError(e.toString()))),
            data: (s) => _StatusCard(status: s),
          ),
          keyStatus.when(
            loading: () => const _LoadingTile(),
            error: (e, _) => ListTile(title: Text(l10n.backupKeyError(e.toString()))),
            data: (k) => _KeyStatusTile(status: k),
          ),
          _SectionHeader(l10n.backupSecureBackupKeySection),
          keyStatus.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (k) => _KeyControls(hasKey: k.hasKey),
          ),
          _SectionHeader(l10n.backupBackgroundBackupsSection),
          settings.when(
            loading: () => const _LoadingTile(),
            error: (e, _) => ListTile(title: Text(l10n.backupSettingsError(e.toString()))),
            data: (data) => _BackgroundControls(
              data: data,
              keyReady: keyStatus.value?.backgroundAllowed ?? false,
            ),
          ),
          _SectionHeader(l10n.backupTestSection),
          ListTile(
            leading: const Icon(Icons.play_circle_outline),
            title: Text(l10n.backupRunTestNow),
            subtitle: Text(l10n.backupTestNowSubtitle),
            onTap: () => runTestBackup(context, ref),
          ),
          const _PasswordExplainer(),
          const SizedBox(height: AppConstants.spacingL),
        ],
      ),
    );
  }
}

class _IntroCard extends StatelessWidget {
  const _IntroCard();
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.lock_outline,
                      color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(l10n.backupHowThisWorks,
                      style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                l10n.backupAutomaticIntro,
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.status});
  final AutomationStatusData status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String when(DateTime? d) => d == null ? l10n.commonNever : _fmt.format(d);
    final outcome = switch (status.lastOutcome) {
      AutomationOutcome.success => l10n.backupOutcomeSuccess,
      AutomationOutcome.skipped => l10n.backupOutcomeSkipped,
      AutomationOutcome.failed => l10n.backupOutcomeFailed,
      AutomationOutcome.none => '—',
    };
    return Column(
      children: [
        _row(context, Icons.backup_outlined, l10n.backupLastAutomaticBackup,
            when(status.lastBackupAt)),
        _row(context, Icons.cloud_done_outlined, l10n.backupLastAutomaticSync,
            when(status.lastSyncAt)),
        _row(context, Icons.event_repeat, l10n.backupLastAttempt,
            l10n.backupLastAttemptValue(when(status.lastAttemptAt), outcome)),
        if (status.lastError != null)
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spacingM, vertical: 4),
            child: Text(
              status.lastError!,
              style: TextStyle(
                  fontSize: 12, color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }

  Widget _row(BuildContext c, IconData icon, String title, String value) {
    return ListTile(
      dense: true,
      leading: Icon(icon),
      title: Text(title),
      trailing: Text(value, style: Theme.of(c).textTheme.bodySmall),
    );
  }
}

class _KeyStatusTile extends StatelessWidget {
  const _KeyStatusTile({required this.status});
  final ({bool hasKey, bool backgroundAllowed, DateTime? createdAt}) status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final String label;
    final IconData icon;
    final Color color;
    if (!status.hasKey) {
      label = l10n.commonNotConfigured;
      icon = Icons.key_off_outlined;
      color = Theme.of(context).colorScheme.outline;
    } else if (status.backgroundAllowed) {
      label = l10n.backupKeyStoredBackgroundEnabled;
      icon = Icons.verified_user_outlined;
      color = Theme.of(context).colorScheme.primary;
    } else {
      label = l10n.backupKeyStoredForegroundOnly;
      icon = Icons.shield_outlined;
      color = Theme.of(context).colorScheme.primary;
    }
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(l10n.backupKeyTitle),
      subtitle: Text(label),
      trailing: status.createdAt == null
          ? null
          : Text(l10n.backupSinceDate(_fmt.format(status.createdAt!)),
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.labelSmall),
    );
  }
}

class _KeyControls extends ConsumerWidget {
  const _KeyControls({required this.hasKey});
  final bool hasKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.vpn_key_outlined),
          title: Text(hasKey ? l10n.backupReplaceStoredKey : l10n.backupStoreKey),
          subtitle: Text(l10n.backupKeyRequiresPin),
          onTap: () => storeBackupKey(context, ref),
        ),
        if (hasKey)
          ListTile(
            leading: Icon(Icons.delete_outline,
                color: Theme.of(context).colorScheme.error),
            title: Text(l10n.backupRemoveStoredKey),
            subtitle: Text(l10n.backupRemoveStoredKeySubtitle),
            onTap: () => removeBackupKey(context, ref),
          ),
      ],
    );
  }
}

class _BackgroundControls extends ConsumerWidget {
  const _BackgroundControls({required this.data, required this.keyReady});
  final BackupSettingsData data;
  final bool keyReady;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final keyStatus = ref.watch(backupKeyStatusProvider).value;
    final hasKey = keyStatus?.hasKey ?? false;
    return Column(
      children: [
        SwitchListTile(
          secondary: const Icon(Icons.bedtime_outlined),
          title: Text(l10n.backupAllowBackgroundKeyUse),
          subtitle: Text(l10n.backupAllowBackgroundKeyUseSubtitle),
          value: keyStatus?.backgroundAllowed ?? false,
          onChanged: hasKey
              ? (v) => setBackgroundKeyAllowed(ref, v)
              : null,
        ),
        SwitchListTile(
          secondary: const Icon(Icons.schedule_send_outlined),
          title: Text(l10n.backupScheduledBackground),
          subtitle: Text(keyReady
              ? l10n.backupScheduledBackgroundInterval(kAutoBackupInterval.inHours)
              : l10n.backupRequiresBackgroundEnabledKey),
          value: data.backgroundEnabled,
          onChanged: keyReady ? (v) => setBackgroundEnabled(ref, v) : null,
        ),
        SwitchListTile(
          secondary: const Icon(Icons.wifi),
          title: Text(l10n.backupWifiOnly),
          value: data.unmeteredOnly,
          onChanged: (v) => setUnmeteredOnly(ref, v),
        ),
        SwitchListTile(
          secondary: const Icon(Icons.battery_charging_full),
          title: Text(l10n.backupOnlyWhileCharging),
          value: data.chargingOnly,
          onChanged: (v) => setChargingOnly(ref, v),
        ),
        SwitchListTile(
          secondary: const Icon(Icons.cloud_sync_outlined),
          title: Text(l10n.backupAutoUploadDrivePublisher),
          subtitle: Text(l10n.backupAutoUploadDrivePublisherSubtitle),
          value: data.autoSyncEnabled,
          onChanged: (v) => setAutoSyncEnabled(ref, v),
        ),
      ],
    );
  }
}

class _PasswordExplainer extends StatelessWidget {
  const _PasswordExplainer();
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      child: Text(
        l10n.backupPasswordExplainer,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppConstants.spacingM,
          AppConstants.spacingL, AppConstants.spacingM, AppConstants.spacingS),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              letterSpacing: 1,
            ),
      ),
    );
  }
}

class _LoadingTile extends StatelessWidget {
  const _LoadingTile();
  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.all(16),
        child: LinearProgressIndicator(),
      );
}
