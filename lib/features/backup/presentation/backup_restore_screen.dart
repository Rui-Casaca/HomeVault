import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';
import 'package:intl/intl.dart';

import '../../../app/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../sync/presentation/sync_section.dart';
import '../data/backup_manifest.dart';
import '../data/backup_providers.dart';
import '../data/backup_settings.dart';
import 'backup_actions.dart';

final _dateFmt = DateFormat('yyyy-MM-dd HH:mm');

class BackupRestoreScreen extends ConsumerWidget {
  const BackupRestoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final history = ref.watch(backupHistoryProvider);
    final settings = ref.watch(backupSettingsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.backupRestoreTitle)),
      body: ListView(
        children: [
          _Header(l10n.backupCreateSection),
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spacingM,
                vertical: AppConstants.spacingS),
            child: Text(
              l10n.backupCreateIntro,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: AppConstants.spacingM),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    icon: const Icon(Icons.backup_outlined),
                    label: Text(l10n.backupFullBackup),
                    onPressed: () =>
                        createBackup(context, ref, BackupType.full),
                  ),
                ),
                const SizedBox(width: AppConstants.spacingS),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.description_outlined),
                    label: Text(l10n.backupLightDataOnly),
                    onPressed: () =>
                        createBackup(context, ref, BackupType.light),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spacingS),
          ListTile(
            leading: const Icon(Icons.file_open_outlined),
            title: Text(l10n.backupRestoreFromFile),
            subtitle: Text(l10n.backupRestoreFromFileSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _restoreFromFile(context, ref),
          ),

          _Header(l10n.backupAutomaticBackupsInSessionSection),
          settings.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(16),
              child: LinearProgressIndicator(),
            ),
            error: (e, _) => ListTile(title: Text(l10n.backupSettingsError(e.toString()))),
            data: (data) => _AutoBackupControls(data: data),
          ),

          _Header(l10n.backupSyncSection),
          const SyncSection(),

          _Header(l10n.backupHistorySection),
          history.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(16),
              child: LinearProgressIndicator(),
            ),
            error: (e, _) => ListTile(title: Text(l10n.backupHistoryError(e.toString()))),
            data: (records) {
              if (records.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(AppConstants.spacingM),
                  child: Text(l10n.backupNoBackupsYet),
                );
              }
              return Column(
                children: [
                  for (final r in records) _BackupTile(record: r),
                ],
              );
            },
          ),
          const SizedBox(height: AppConstants.spacingL),
        ],
      ),
    );
  }

  Future<void> _restoreFromFile(BuildContext context, WidgetRef ref) async {
    final picked = await FilePicker.platform.pickFiles(type: FileType.any);
    final path = picked?.files.single.path;
    if (path == null) return;
    if (!context.mounted) return;
    // Wrap the picked file in a transient record so the shared restore flow can
    // be reused (file path is the only field it needs).
    final now = DateTime.now();
    final record = BackupRecord(
      id: 'picked',
      backupType: BackupType.full.value,
      backupScope: BackupScope.manual.value,
      filePath: path,
      fileName: File(path).uri.pathSegments.last,
      createdAt: now,
      status: 'external',
      isSnapshot: false,
    );
    await restoreBackup(context, ref, record);
  }
}

class _AutoBackupControls extends ConsumerWidget {
  const _AutoBackupControls({required this.data});
  final BackupSettingsData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(backupSettingsProvider.notifier);
    return Column(
      children: [
        SwitchListTile(
          secondary: const Icon(Icons.schedule),
          title: Text(l10n.backupAutomaticSnapshots),
          subtitle: Text(l10n.backupAutomaticSnapshotsSubtitle),
          value: data.autoBackupEnabled,
          onChanged: controller.setAutoBackupEnabled,
        ),
        ListTile(
          leading: const Icon(Icons.history_toggle_off),
          title: Text(l10n.backupSnapshotsToKeep),
          subtitle: Text(l10n.backupSnapshotsMostRecent(data.snapshotRetention)),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.remove),
                onPressed: data.snapshotRetention > 1
                    ? () => controller
                        .setSnapshotRetention(data.snapshotRetention - 1)
                    : null,
              ),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () =>
                    controller.setSnapshotRetention(data.snapshotRetention + 1),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spacingM, vertical: 4),
          child: Text(
            l10n.backupInSessionSnapshotsNote,
            style: const TextStyle(fontSize: 12),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.security_update_good_outlined),
          title: Text(l10n.backupAutomaticBackupsTitle),
          subtitle: Text(l10n.backupAutomaticBackupsSubtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => GoRouter.of(context).push('/backup/automatic'),
        ),
      ],
    );
  }
}

class _BackupTile extends ConsumerWidget {
  const _BackupTile({required this.record});
  final BackupRecord record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sizeSuffix = record.fileSize != null
        ? l10n.backupRecordSizeSuffix(
            (record.fileSize! / 1024 / 1024).toStringAsFixed(1))
        : '';
    final type = switch (record.backupType) {
      'full' => l10n.backupTypeFull,
      'light' => l10n.backupTypeLight,
      _ => record.backupType,
    };
    return ListTile(
      leading: Icon(record.isSnapshot
          ? Icons.schedule
          : record.backupScope == BackupScope.safety.value
              ? Icons.shield_outlined
              : Icons.backup_outlined),
      title: Text(record.fileName),
      subtitle: Text(
          l10n.backupRecordSubtitle(type, _dateFmt.format(record.createdAt), sizeSuffix)),
      trailing: PopupMenuButton<String>(
        onSelected: (value) {
          switch (value) {
            case 'restore':
              restoreBackup(context, ref, record);
            case 'inspect':
              inspectBackup(context, ref, record);
            case 'share':
              shareBackup(context, record);
            case 'delete':
              deleteBackup(context, ref, record);
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem(value: 'restore', child: Text(l10n.backupRestoreAction)),
          PopupMenuItem(value: 'inspect', child: Text(l10n.backupInspectAction)),
          PopupMenuItem(value: 'share', child: Text(l10n.commonShare)),
          PopupMenuItem(value: 'delete', child: Text(l10n.commonDelete)),
        ],
      ),
    );
  }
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
