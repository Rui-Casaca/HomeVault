import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/app_constants.dart';
import '../../../app/currency/currency_controller.dart';
import '../../../app/locale/locale_controller.dart';
import '../../../core/services/providers.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../backup/data/automation_status.dart';
import '../../backup/data/backup_settings.dart';
import '../../backup/presentation/automatic_backup_actions.dart';
import '../../vehicles/vehicle_notification_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeControllerProvider);
    final currencyCode = ref.watch(currencyCodeProvider);
    final vehicleNotif = ref.watch(vehicleNotifEnabledProvider);
    final db = ref.watch(databaseProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        children: [
          _Header(l10n.settingsAppearance),
          RadioGroup<ThemeMode>(
            groupValue: themeMode,
            onChanged: (mode) {
              if (mode != null) {
                ref.read(themeModeProvider.notifier).state = mode;
              }
            },
            child: Column(
              children: [
                RadioListTile<ThemeMode>(
                    value: ThemeMode.system,
                    title: Text(l10n.settingsThemeSystem)),
                RadioListTile<ThemeMode>(
                    value: ThemeMode.light,
                    title: Text(l10n.settingsThemeLight)),
                RadioListTile<ThemeMode>(
                    value: ThemeMode.dark, title: Text(l10n.settingsThemeDark)),
              ],
            ),
          ),
          _Header(l10n.settingsLanguage),
          RadioGroup<String>(
            groupValue: locale?.languageCode ?? 'system',
            onChanged: (value) {
              final controller = ref.read(localeControllerProvider.notifier);
              if (value == null || value == 'system') {
                controller.useSystem();
              } else {
                controller.setLocale(Locale(value));
              }
            },
            child: Column(
              children: [
                RadioListTile<String>(
                    value: 'system',
                    title: Text(l10n.settingsLanguageSystem)),
                RadioListTile<String>(
                    value: 'en', title: Text(l10n.settingsLanguageEnglish)),
                RadioListTile<String>(
                    value: 'pt',
                    title: Text(l10n.settingsLanguagePortuguese)),
              ],
            ),
          ),
          _Header(l10n.settingsCurrency),
          ListTile(
            leading: const Icon(Icons.payments_outlined),
            title: Text(l10n.settingsCurrency),
            subtitle: Text(
              '${_currencyLabel(currencyCode)}\n${l10n.settingsCurrencySubtitle}',
            ),
            isThreeLine: true,
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _pickCurrency(context, ref, l10n, currencyCode),
          ),
          _Header(l10n.settingsNotifications),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_active_outlined),
            value: vehicleNotif,
            title: Text(l10n.settingsVehicleNotif),
            subtitle: Text(l10n.settingsVehicleNotifSubtitle),
            isThreeLine: true,
            onChanged: (value) =>
                ref.read(vehicleNotifEnabledProvider.notifier).set(value),
          ),
          _Header(l10n.settingsSectionData),
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: Text(l10n.settingsManageCategories),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/settings/categories'),
          ),
          FutureBuilder<int>(
            future: db.tableCount(),
            builder: (context, snapshot) => ListTile(
              leading: const Icon(Icons.storage_outlined),
              title: Text(l10n.settingsDatabase),
              subtitle: Text(snapshot.hasData
                  ? l10n.settingsDatabaseTables(snapshot.data!)
                  : l10n.settingsDatabaseLocal),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.file_download_outlined),
            title: Text(l10n.settingsExportExcel),
            subtitle: Text(l10n.settingsExportExcelSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/export'),
          ),
          ListTile(
            leading: const Icon(Icons.qr_code_scanner),
            title: Text(l10n.settingsScanQr),
            subtitle: Text(l10n.settingsScanQrSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/scanner'),
          ),
          _Header(l10n.settingsSectionBackupSync),
          ListTile(
            leading: const Icon(Icons.backup_outlined),
            title: Text(l10n.settingsBackupRestore),
            subtitle: Text(l10n.settingsBackupRestoreSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/backup'),
          ),
          ListTile(
            leading: const Icon(Icons.cloud_sync_outlined),
            title: Text(l10n.settingsAutomaticBackups),
            subtitle: Text(l10n.settingsAutomaticBackupsSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/backup/automatic'),
          ),
          ListTile(
            leading: const Icon(Icons.cloud_outlined),
            title: Text(l10n.settingsDriveSync),
            subtitle: Text(l10n.settingsDriveSyncSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/drive-sync'),
          ),
          const _BackupSyncStatus(),
          _Header(l10n.settingsSectionSecurity),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: Text(l10n.settingsSecurity),
            subtitle: Text(l10n.settingsSecuritySubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/security'),
          ),
          _Header(l10n.settingsSectionAppStatus),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.settingsAppVersion),
            subtitle: Text(AppConstants.appVersion),
          ),
          ListTile(
            leading: const Icon(Icons.schema_outlined),
            title: Text(l10n.settingsDatabaseSchema),
            subtitle: Text(l10n.settingsSchemaVersion(db.schemaVersion)),
          ),
          ListTile(
            leading: const Icon(Icons.inventory_2_outlined),
            title: Text(l10n.settingsBackupFormat),
            subtitle: Text(l10n
                .settingsBackupFormatVersion(AppConstants.backupFormatVersion)),
          ),
          _Header(l10n.settingsSectionHelpAbout),
          ListTile(
            leading: const Icon(Icons.shield_outlined),
            title: Text(l10n.settingsAbout),
            subtitle: Text(l10n.settingsAboutSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/about'),
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: Text(l10n.settingsHelpSupport),
            subtitle: Text(l10n.settingsHelpSupportSubtitle),
            onTap: () => _showHelp(context, l10n),
          ),
          const SizedBox(height: AppConstants.spacingL),
        ],
      ),
    );
  }

  void _showHelp(BuildContext context, AppLocalizations l10n) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.settingsHelpSupport),
        content: Text(l10n.settingsHelpDialogContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.commonClose),
          ),
        ],
      ),
    );
  }

  static String _currencyLabel(String code) {
    final option = kSupportedCurrencies.firstWhere(
      (c) => c.code == code,
      orElse: () => CurrencyOption(code, code),
    );
    return '${option.code} (${option.symbol})';
  }

  Future<void> _pickCurrency(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    String current,
  ) async {
    final selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.settingsCurrencySelectTitle),
        content: SizedBox(
          width: double.maxFinite,
          child: RadioGroup<String>(
            groupValue: current,
            onChanged: (value) {
              if (value != null) Navigator.of(dialogContext).pop(value);
            },
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final option in kSupportedCurrencies)
                    RadioListTile<String>(
                      value: option.code,
                      title: Text('${option.code} (${option.symbol})'),
                    ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.commonCancel),
          ),
        ],
      ),
    );
    if (selected != null && selected != current) {
      await ref.read(currencyCodeProvider.notifier).setCurrency(selected);
    }
  }
}

/// Compact, read-only automatic backup/sync status surfaced directly in
/// Settings. Reuses the same providers as the Automatic backups screen.
class _BackupSyncStatus extends ConsumerWidget {
  const _BackupSyncStatus();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(backupSettingsProvider).asData?.value;
    final status = ref.watch(automationStatusProvider).asData?.value;
    final keyStatus = ref.watch(backupKeyStatusProvider).asData?.value;

    final autoOn = settings?.autoBackupEnabled ?? false;
    final keyStored = keyStatus?.hasKey ?? false;

    String fmt(DateTime? d) {
      if (d == null) return l10n.commonNever;
      final local = d.toLocal();
      String two(int n) => n.toString().padLeft(2, '0');
      return '${local.year}-${two(local.month)}-${two(local.day)} '
          '${two(local.hour)}:${two(local.minute)}';
    }

    final lastBackup = status == null ? '—' : fmt(status.lastBackupAt);
    final lastSync = status == null ? '—' : fmt(status.lastSyncAt);

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppConstants.spacingM, 0,
          AppConstants.spacingM, AppConstants.spacingS),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.settingsBackupSyncStatus,
                  style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: AppConstants.spacingS),
              _row(l10n.settingsStatusAutomaticBackups,
                  autoOn ? l10n.commonOn : l10n.commonOff),
              _row(l10n.settingsStatusBackupKey,
                  keyStored ? l10n.commonStored : l10n.commonNotConfigured),
              _row(l10n.settingsStatusLastBackup, lastBackup),
              _row(l10n.settingsStatusLastSync, lastSync),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(k),
            Flexible(
              child: Text(v,
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );
}

class _Header extends StatelessWidget {
  const _Header(this.text);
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
