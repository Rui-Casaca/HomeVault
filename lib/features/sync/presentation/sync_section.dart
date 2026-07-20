import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';
import 'package:intl/intl.dart';

import '../../../shared/widgets/dialogs.dart';
import '../../backup/data/session_password.dart';
import '../../backup/presentation/widgets/password_dialog.dart';
import '../data/sync_models.dart';
import '../data/sync_repository.dart';
import '../data/sync_service.dart';

final _dateFmt = DateFormat('yyyy-MM-dd HH:mm');

/// Local sync foundation UI. No Google Drive yet — "Sync now" produces the
/// encrypted artifact a future remote provider would upload, and surfaces
/// pending-change status.
class SyncSection extends ConsumerWidget {
  const SyncSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final snapshot = ref.watch(syncSnapshotProvider);
    return snapshot.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(16),
        child: LinearProgressIndicator(),
      ),
      error: (e, _) => ListTile(
        leading: const Icon(Icons.sync_problem),
        title: Text(l10n.syncStatusUnavailable),
        subtitle: Text('$e'),
      ),
      data: (s) => Column(
        children: [
          ListTile(
            leading: Icon(_statusIcon(s.status)),
            title: Text(_statusLabel(l10n, s.status)),
            subtitle: Text(_subtitle(l10n, s)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.sync),
                    label: Text(l10n.syncNow),
                    onPressed: () => _syncNow(context, ref),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  IconData _statusIcon(SyncStatus status) {
    switch (status) {
      case SyncStatus.updated:
        return Icons.cloud_done_outlined;
      case SyncStatus.pending:
        return Icons.cloud_upload_outlined;
      case SyncStatus.syncing:
        return Icons.sync;
      case SyncStatus.error:
        return Icons.sync_problem;
      case SyncStatus.notConfigured:
      case SyncStatus.manual:
        return Icons.cloud_off_outlined;
    }
  }

  String _statusLabel(AppLocalizations l10n, SyncStatus status) {
    switch (status) {
      case SyncStatus.updated:
        return l10n.syncStatusUpToDate;
      case SyncStatus.pending:
        return l10n.syncStatusPendingChanges;
      case SyncStatus.syncing:
        return l10n.syncStatusSyncing;
      case SyncStatus.error:
        return l10n.syncStatusSyncError;
      case SyncStatus.notConfigured:
        return l10n.commonNotConfigured;
      case SyncStatus.manual:
        return l10n.syncStatusManualMode;
    }
  }

  String _subtitle(AppLocalizations l10n, SyncSnapshot s) {
    final parts = <String>[];
    if (s.lastBackupCreatedAt != null) {
      parts.add(l10n.syncLastBackupAt(_dateFmt.format(s.lastBackupCreatedAt!)));
    }
    if (s.pendingChanges) parts.add(l10n.syncChangesSinceLastBackup);
    if (s.lastSyncError != null && s.lastSyncError!.isNotEmpty) {
      parts.add(s.lastSyncError!);
    }
    return parts.isEmpty ? l10n.syncLocalOnlyManualSync : parts.join(' · ');
  }

  Future<void> _syncNow(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final existing = ref.read(sessionPasswordProvider);
    final password = existing ??
        await promptBackupPassword(
          context,
          title: l10n.syncBackupPasswordTitle,
          message: l10n.syncBackupPasswordMessage,
        );
    if (password == null) return;
    ref.read(sessionPasswordProvider.notifier).set(password);
    if (!context.mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    final result =
        await ref.read(syncServiceProvider).syncNow(password: password);
    if (!context.mounted) return;
    Navigator.of(context).pop();
    if (result.success) {
      showInfo(context, l10n.syncArtifactCreated);
    } else {
      showError(context, l10n.syncFailedWithError(result.error ?? ''));
    }
  }
}
