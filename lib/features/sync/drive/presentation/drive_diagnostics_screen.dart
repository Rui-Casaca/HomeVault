import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../../../core/services/providers.dart';
import '../../data/sync_repository.dart';
import '../data/drive_config.dart';
import '../data/drive_diagnostics.dart';
import 'drive_actions.dart';

/// Settings → Google Drive → Diagnostics.
///
/// Read-only troubleshooting info plus safe maintenance actions. Shows NO
/// secrets (no password, PIN, tokens, keys, or inventory content).
class DriveDiagnosticsScreen extends ConsumerWidget {
  const DriveDiagnosticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final cfg = ref.watch(driveConfigProvider);
    final syncAsync = ref.watch(syncSnapshotProvider);
    final db = ref.watch(databaseProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.driveDiagnosticsTitle)),
      body: syncAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (sync) {
          final diag = DriveDiagnostics.build(
            config: cfg,
            sync: sync,
            databaseSchemaVersion: db.schemaVersion,
          );
          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              _SectionTitle(l10n.driveStatusSection),
              ...diag.entries.map((e) => _DiagRow(label: e.key, value: e.value)),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(Icons.copy_outlined),
                      label: Text(l10n.driveCopy),
                      onPressed: () => copyDiagnostics(context, diag),
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.share_outlined),
                      label: Text(l10n.commonShare),
                      onPressed: () => shareDiagnostics(context, diag),
                    ),
                  ],
                ),
              ),
              _SectionTitle(l10n.driveMaintenanceSection),
              ListTile(
                leading: const Icon(Icons.error_outline),
                title: Text(l10n.driveClearDriveErrorTitle),
                subtitle: Text(l10n.driveClearDriveErrorSubtitle),
                onTap: () => clearDriveError(context, ref),
              ),
              ListTile(
                leading: const Icon(Icons.cached_outlined),
                title: Text(l10n.driveClearCachedManifestTitle),
                subtitle: Text(l10n.driveClearCachedManifestSubtitle),
                onTap: () => clearCachedManifest(context, ref),
              ),
              ListTile(
                leading: Icon(Icons.restart_alt,
                    color: Theme.of(context).colorScheme.error),
                title: Text(l10n.driveResetConfigurationTileTitle),
                subtitle: Text(l10n.driveResetConfigurationTileSubtitle),
                onTap: () => resetDriveConfiguration(context, ref),
              ),
              _SectionTitle(l10n.driveReadinessChecklistSection),
              const _ChecklistCard(),
            ],
          );
        },
      ),
    );
  }
}

class _DiagRow extends StatelessWidget {
  const _DiagRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 170,
            child: Text(label,
                style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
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

/// Informational (non-interactive) readiness checklist.
class _ChecklistCard extends StatelessWidget {
  const _ChecklistCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = <String>[
      l10n.driveChecklistLocalInventory,
      l10n.driveChecklistPhotosAttachments,
      l10n.driveChecklistEncryptedBackup,
      l10n.driveChecklistBackupRestore,
      l10n.driveChecklistAppLock,
      l10n.driveChecklistDriveConnected,
      l10n.driveChecklistPublishedDownloaded,
      l10n.driveChecklistConflictRetention,
      l10n.driveChecklistOfflineCases,
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.driveBeforeSharingWithFamily,
                  style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              ...items.map((t) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_box_outline_blank, size: 18),
                        const SizedBox(width: 8),
                        Expanded(child: Text(t)),
                      ],
                    ),
                  )),
              const SizedBox(height: 8),
              Text(
                l10n.driveSeeDocsFolder,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
