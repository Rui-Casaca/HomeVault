import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../../app/constants/app_constants.dart';
import '../../../core/services/providers.dart';

/// Lightweight, read-only "About HomeVault" + privacy summary screen. No logic,
/// no data access beyond reading the local schema version for display.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final db = ref.watch(databaseProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.aboutTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        children: [
          Center(
            child: Column(
              children: [
                const SizedBox(height: AppConstants.spacingM),
                Icon(Icons.shield_outlined,
                    size: 64, color: theme.colorScheme.primary),
                const SizedBox(height: AppConstants.spacingS),
                Text(AppConstants.appName,
                    style: theme.textTheme.headlineSmall),
                Text(l10n.aboutVersion(AppConstants.appVersion),
                    style: theme.textTheme.bodySmall),
                const SizedBox(height: AppConstants.spacingM),
              ],
            ),
          ),
          Text(
            l10n.aboutSummary,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppConstants.spacingL),
          _Section(
            title: l10n.aboutAuthorTitle,
            icon: Icons.person_outline,
            children: [
              _Point(l10n.aboutAuthorText),
            ],
          ),
          const SizedBox(height: AppConstants.spacingL),
          _Section(
            title: l10n.aboutPrivacyTitle,
            icon: Icons.lock_outline,
            children: [
              _Point(l10n.aboutPrivacyLocalStorage),
              _Point(l10n.aboutPrivacyNoTracking),
              _Point(l10n.aboutPrivacyEncryptedBackups),
              _Point(l10n.aboutPrivacyDriveSync),
              _Point(l10n.aboutPrivacyPasswordNeverStored),
              _Point(l10n.aboutPrivacyUninstall),
            ],
          ),
          const SizedBox(height: AppConstants.spacingL),
          _Section(
            title: l10n.aboutSecurityTitle,
            icon: Icons.verified_user_outlined,
            children: [
              _Point(l10n.aboutSecurityAppLock),
              _Point(l10n.aboutSecurityEncryptedBackups),
              _Point(l10n.aboutSecurityNoPasswordLogs),
            ],
          ),
          const SizedBox(height: AppConstants.spacingL),
          FutureBuilder<int>(
            future: db.tableCount(),
            builder: (context, snapshot) => Card(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.spacingM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.aboutTechnicalDetails,
                        style: theme.textTheme.titleSmall),
                    const SizedBox(height: AppConstants.spacingS),
                    _kv(l10n.aboutAppVersionLabel, AppConstants.appVersion),
                    _kv(l10n.aboutDatabaseLabel, l10n.aboutDatabaseValue),
                    _kv(l10n.aboutSchemaVersionLabel, '${db.schemaVersion}'),
                    _kv(l10n.aboutBackupFormatLabel,
                        l10n.aboutBackupFormatVersion(AppConstants.backupFormatVersion)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppConstants.spacingL),
          Text(
            l10n.aboutDocsNote,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  static Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(k),
            Text(v, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      );
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: theme.colorScheme.primary),
            const SizedBox(width: AppConstants.spacingS),
            Text(title, style: theme.textTheme.titleMedium),
          ],
        ),
        const SizedBox(height: AppConstants.spacingS),
        ...children,
      ],
    );
  }
}

class _Point extends StatelessWidget {
  const _Point(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6, right: 8),
            child: Icon(Icons.circle, size: 6),
          ),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
