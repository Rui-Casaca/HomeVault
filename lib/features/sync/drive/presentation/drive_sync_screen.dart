import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../data/sync_repository.dart';
import '../application/drive_sync_service.dart';
import '../data/drive_config.dart';
import '../data/remote_models.dart';
import 'drive_actions.dart';

final _dateFmt = DateFormat('yyyy-MM-dd HH:mm');

/// Settings → Sync / Google Drive.
class DriveSyncScreen extends ConsumerWidget {
  const DriveSyncScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final cfg = ref.watch(driveConfigProvider);
    final syncSnap = ref.watch(syncSnapshotProvider);
    final canPublish = syncSnap.value?.canPublish ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.driveGoogleDriveTitle),
        actions: [
          IconButton(
            tooltip: l10n.driveDiagnosticsTooltip,
            icon: const Icon(Icons.troubleshoot_outlined),
            onPressed: () => context.push('/drive-sync/diagnostics'),
          ),
          IconButton(
            tooltip: l10n.commonRefresh,
            icon: const Icon(Icons.refresh),
            onPressed: cfg.isConnected && cfg.isFolderConfigured
                ? () => ref.invalidate(driveRemoteStateProvider)
                : null,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _ConnectionCard(cfg: cfg),
          if (cfg.isConnected) _FolderCard(cfg: cfg),
          if (cfg.isConnected && cfg.isFolderConfigured)
            _PublisherCard(canPublish: canPublish),
          if (cfg.isConnected && cfg.isFolderConfigured)
            _RemoteStateSection(canPublish: canPublish),
          const _HelpCard(),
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

class _ConnectionCard extends ConsumerWidget {
  const _ConnectionCard({required this.cfg});
  final DriveConfig cfg;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(l10n.driveAccountSection),
        ListTile(
          leading: Icon(
            cfg.isConnected ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
          ),
          title: Text(cfg.isConnected ? l10n.driveConnected : l10n.driveNotConnected),
          subtitle: Text(cfg.isConnected
              ? (cfg.connectedName == null
                  ? cfg.connectedEmail!
                  : '${cfg.connectedName} · ${cfg.connectedEmail}')
              : l10n.driveSignInToUseSync),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: cfg.isConnected
              ? OutlinedButton.icon(
                  icon: const Icon(Icons.logout),
                  label: Text(l10n.driveDisconnect),
                  onPressed: () => disconnectDrive(context, ref),
                )
              : FilledButton.icon(
                  icon: const Icon(Icons.login),
                  label: Text(l10n.driveConnectGoogleDrive),
                  onPressed: () => connectDrive(context, ref),
                ),
        ),
      ],
    );
  }
}

class _FolderCard extends ConsumerWidget {
  const _FolderCard({required this.cfg});
  final DriveConfig cfg;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final String status;
    final IconData icon;
    if (!cfg.isFolderConfigured) {
      status = l10n.commonNotConfigured;
      icon = Icons.folder_off_outlined;
    } else if (cfg.isFolderVerified) {
      status = l10n.driveFolderVerifiedAt(_dateFmt.format(cfg.folderVerifiedAt!));
      icon = Icons.folder_special_outlined;
    } else {
      status = l10n.driveFolderConfiguredNotVerified;
      icon = Icons.folder_outlined;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(l10n.driveFolderSection),
        ListTile(
          leading: Icon(icon),
          title: Text(cfg.folderName ?? l10n.driveHomeVaultFolder),
          subtitle: Text(cfg.isFolderConfigured
              ? l10n.driveFolderSubtitleWithId(status, cfg.folderId!)
              : status),
          isThreeLine: cfg.isFolderConfigured,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.edit_outlined),
                label: Text(l10n.driveEnterFolderId),
                onPressed: () => configureFolderManually(context, ref),
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.create_new_folder_outlined),
                label: Text(l10n.driveUseHomeVaultFolder),
                onPressed: () => useHomeVaultFolder(context, ref),
              ),
              if (cfg.isFolderConfigured)
                OutlinedButton.icon(
                  icon: const Icon(Icons.verified_outlined),
                  label: Text(l10n.driveVerifyAccess),
                  onPressed: () => verifyFolder(context, ref),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PublisherCard extends ConsumerWidget {
  const _PublisherCard({required this.canPublish});
  final bool canPublish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(l10n.drivePublisherDeviceSection),
        SwitchListTile(
          secondary: const Icon(Icons.cloud_upload_outlined),
          title: Text(l10n.driveThisDeviceCanPublish),
          subtitle: Text(l10n.driveOnlyOnePublisher),
          value: canPublish,
          onChanged: (v) => setPublisher(context, ref, v),
        ),
      ],
    );
  }
}

class _RemoteStateSection extends ConsumerWidget {
  const _RemoteStateSection({required this.canPublish});
  final bool canPublish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final cfg = ref.watch(driveConfigProvider);
    final remote = ref.watch(driveRemoteStateProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(l10n.driveSyncSection),
        remote.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(16),
            child: LinearProgressIndicator(),
          ),
          error: (e, _) => ListTile(
            leading: const Icon(Icons.sync_problem),
            title: Text(l10n.driveCouldNotReadRemoteState),
            subtitle: Text('$e'),
          ),
          data: (state) => _RemoteStateBody(state: state, canPublish: canPublish),
        ),
        if (cfg.lastError != null && cfg.lastError!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Text(
              l10n.driveLastError(cfg.lastError!),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }
}

class _RemoteStateBody extends ConsumerWidget {
  const _RemoteStateBody({required this.state, required this.canPublish});
  final DriveRemoteState state;
  final bool canPublish;

  String _statusLabel(AppLocalizations l10n) {
    switch (state.status) {
      case DriveSyncStatus.notConnected:
        return l10n.driveNotConnected;
      case DriveSyncStatus.folderNotConfigured:
        return l10n.driveFolderNotConfigured;
      case DriveSyncStatus.folderNotVerified:
        return l10n.driveFolderNotVerified;
      case DriveSyncStatus.upToDate:
        return l10n.driveStatusUpToDate;
      case DriveSyncStatus.pendingLocalChanges:
        return l10n.drivePendingLocalChanges;
      case DriveSyncStatus.remoteNewer:
        return l10n.driveRemoteBackupNewer;
      case DriveSyncStatus.localNewer:
        return l10n.driveLocalDataNewer;
      case DriveSyncStatus.error:
        return l10n.commonError;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final manifest = state.manifest;
    final children = <Widget>[];

    // Invalid-manifest warning + rebuild option.
    if (state.hasInvalidManifest) {
      children.add(_ManifestWarning(
        title: l10n.driveRemoteManifestInvalidTitle,
        message: l10n.driveInvalidManifestMessage(
          state.manifestReason == ManifestInvalidReason.none
              ? ''
              : _manifestReasonLabel(l10n, state.manifestReason),
        ),
        backups: state.backups,
      ));
    } else if (manifest == null && state.backups.isNotEmpty) {
      // Backups exist but no manifest at all.
      children.add(_ManifestWarning(
        title: l10n.driveNoManifestTitle,
        message: l10n.driveNoManifestMessage,
        backups: state.backups,
      ));
    }

    children.add(
      ListTile(
        leading: const Icon(Icons.sync),
        title: Text(_statusLabel(l10n)),
        subtitle: manifest?.latestOfficialBackupCreatedAt == null
            ? Text(l10n.driveNoOfficialBackupYet)
            : Text(
                manifest!.publisherDeviceName == null
                    ? l10n.driveLatestBackupAt(
                        _dateFmt.format(manifest.latestOfficialBackupCreatedAt!),
                      )
                    : l10n.driveLatestBackupWithPublisher(
                        _dateFmt.format(manifest.latestOfficialBackupCreatedAt!),
                        manifest.publisherDeviceName!,
                      ),
              ),
        isThreeLine: manifest?.publisherDeviceName != null,
      ),
    );

    // Conflict / take-over hint.
    if (state.status == DriveSyncStatus.remoteNewer && canPublish) {
      children.add(_InlineHint(
        icon: Icons.info_outline,
        text: l10n.driveRemoteNewerHint,
      ));
    }

    children.add(
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            if (canPublish)
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.cloud_upload),
                  label: Text(l10n.driveUploadBackup),
                  onPressed: () async {
                    await publishToDrive(context, ref);
                    ref.invalidate(driveRemoteStateProvider);
                  },
                ),
              ),
            if (canPublish) const SizedBox(width: 8),
            if (manifest?.latestOfficialBackupFileId != null)
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.cloud_download),
                  label: Text(l10n.driveRestoreLatest),
                  onPressed: () => _restoreLatest(context, ref, manifest!),
                ),
              ),
          ],
        ),
      ),
    );

    // Categorised remote backups.
    if (state.backups.isEmpty) {
      children.add(Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Text(l10n.driveNoBackupsFound),
      ));
    } else {
      final official = state.backups.where((b) => b.isOfficialBackup).toList();
      final snapshots = state.backups.where((b) => b.isSnapshot).toList();
      final manual = state.backups.where((b) => b.isManualBackup).toList();
      final unknown = state.backups.where((b) => b.isUnknownBackup).toList();
      final latestId = manifest?.latestOfficialBackupFileId;

      void addGroup(String title, List<RemoteFileMetadata> files) {
        if (files.isEmpty) return;
        children.add(_SectionTitle(title));
        children.addAll(files.map((b) => _RemoteBackupTile(
              file: b,
              isLatestOfficial: b.id == latestId,
              referencedByManifest: b.id == latestId ||
                  (manifest?.snapshots.any((s) => s.fileId == b.id) ?? false),
            )));
      }

      addGroup(l10n.driveOfficialBackupsGroup, official);
      addGroup(l10n.driveSnapshotsGroup, snapshots);
      addGroup(l10n.driveManualBackupsGroup, manual);
      addGroup(l10n.driveOtherHomeVaultFilesGroup, unknown);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }

  static String _manifestReasonLabel(
      AppLocalizations l10n, ManifestInvalidReason reason) {
    switch (reason) {
      case ManifestInvalidReason.invalidJson:
        return l10n.driveManifestReasonInvalidJson;
      case ManifestInvalidReason.wrongAppName:
        return l10n.driveManifestReasonWrongAppName;
      case ManifestInvalidReason.missingWorkspaceId:
        return l10n.driveManifestReasonMissingWorkspaceId;
      case ManifestInvalidReason.none:
        return '';
    }
  }

  Future<void> _restoreLatest(
      BuildContext context, WidgetRef ref, RemoteManifest manifest) async {
    final id = manifest.latestOfficialBackupFileId;
    if (id == null) return;
    final remote = RemoteFileMetadata(
      id: id,
      name: manifest.latestOfficialBackupFileName ?? 'latest.hvbackup',
      modifiedAt: manifest.latestOfficialBackupCreatedAt,
      sizeBytes: manifest.latestOfficialBackupSize,
      md5Checksum: manifest.latestOfficialBackupChecksum,
    );
    await downloadAndRestore(context, ref, remote);
  }
}

/// Warning card shown when the remote manifest is missing or invalid, with a
/// button to rebuild it from a chosen backup file.
class _ManifestWarning extends ConsumerWidget {
  const _ManifestWarning({
    required this.title,
    required this.message,
    required this.backups,
  });

  final String title;
  final String message;
  final List<RemoteFileMetadata> backups;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final candidates = backups.where((b) => b.isRestorableBackup).toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Card(
        color: scheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.warning_amber_outlined,
                      color: scheme.onErrorContainer),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(title,
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(color: scheme.onErrorContainer)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(message,
                  style: TextStyle(color: scheme.onErrorContainer)),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  icon: const Icon(Icons.build_outlined),
                  label: Text(l10n.driveRebuildManifest),
                  onPressed: candidates.isEmpty
                      ? null
                      : () => _pickAndRebuild(context, ref, candidates),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickAndRebuild(BuildContext context, WidgetRef ref,
      List<RemoteFileMetadata> candidates) async {
    final chosen = await showModalBottomSheet<RemoteFileMetadata>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
                title: Text(AppLocalizations.of(ctx).driveChooseLatestOfficialBackup)),
            ...candidates.map((b) => ListTile(
                  leading: const Icon(Icons.archive_outlined),
                  title: Text(b.name, overflow: TextOverflow.ellipsis),
                  subtitle: b.modifiedAt == null
                      ? null
                      : Text(_dateFmt.format(b.modifiedAt!)),
                  onTap: () => Navigator.pop(ctx, b),
                )),
          ],
        ),
      ),
    );
    if (chosen == null || !context.mounted) return;
    await rebuildManifest(context, ref, chosen);
  }
}

/// Small inline informational row.
class _InlineHint extends StatelessWidget {
  const _InlineHint({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
              child: Text(text,
                  style: Theme.of(context).textTheme.bodySmall)),
        ],
      ),
    );
  }
}

class _RemoteBackupTile extends ConsumerWidget {
  const _RemoteBackupTile({
    required this.file,
    required this.isLatestOfficial,
    required this.referencedByManifest,
  });
  final RemoteFileMetadata file;
  final bool isLatestOfficial;
  final bool referencedByManifest;

  String _sizeLabel(int? bytes) {
    if (bytes == null) return '';
    final mb = bytes / (1024 * 1024);
    return mb >= 0.1 ? ' · ${mb.toStringAsFixed(1)} MB' : ' · ${bytes ~/ 1024} KB';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subtitleParts = <String>[];
    if (file.modifiedAt != null) {
      subtitleParts.add(_dateFmt.format(file.modifiedAt!));
    }
    final size = _sizeLabel(file.sizeBytes);
    final l10n = AppLocalizations.of(context);
    final referenced = referencedByManifest ? l10n.driveInManifestSuffix : '';
    return ListTile(
      leading: Icon(
        file.isSnapshot ? Icons.history : Icons.archive_outlined,
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(file.name, overflow: TextOverflow.ellipsis),
          ),
          if (isLatestOfficial)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(l10n.driveLatestBadge,
                  style: Theme.of(context).textTheme.labelSmall),
            ),
        ],
      ),
      subtitle: Text('${subtitleParts.join()}$size$referenced'),
      trailing: PopupMenuButton<String>(
        onSelected: (value) async {
          switch (value) {
            case 'inspect':
              await downloadAndInspect(context, ref, file);
            case 'restore':
              await downloadAndRestore(context, ref, file);
            case 'copyId':
              await copyFileId(context, file);
            case 'delete':
              await deleteRemoteBackup(context, ref, file,
                  isOfficial: isLatestOfficial);
              if (context.mounted) ref.invalidate(driveRemoteStateProvider);
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem(value: 'inspect', child: Text(l10n.driveInspect)),
          PopupMenuItem(value: 'restore', child: Text(l10n.driveRestore)),
          PopupMenuItem(value: 'copyId', child: Text(l10n.driveCopyFileId)),
          PopupMenuItem(value: 'delete', child: Text(l10n.driveDeleteFromDrive)),
        ],
      ),
    );
  }
}

class _HelpCard extends StatelessWidget {
  const _HelpCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.info_outline,
                      color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(l10n.driveAboutSyncTitle,
                      style: Theme.of(context).textTheme.titleSmall),
                ],
              ),
              const SizedBox(height: 8),
              Text(l10n.driveAboutSyncMessage),
            ],
          ),
        ),
      ),
    );
  }
}
