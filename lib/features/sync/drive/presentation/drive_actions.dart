import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../../../shared/widgets/dialogs.dart';
import '../../../backup/data/backup_manifest.dart';
import '../../../backup/data/session_password.dart';
import '../../../backup/presentation/backup_actions.dart';
import '../../../backup/presentation/widgets/password_dialog.dart';
import '../../../security/presentation/require_unlock.dart';
import '../application/drive_sync_service.dart';
import '../data/drive_auth_service.dart';
import '../data/drive_config.dart';
import '../data/drive_diagnostics.dart';
import '../data/drive_exceptions.dart';
import '../data/drive_providers.dart';
import '../data/drive_url_parser.dart';
import '../data/remote_models.dart';

/// Resolves the current remote workspace state (manifest + backup list).
///
/// Defined here (presentation actions) so both the Drive screen and the action
/// helpers can invalidate it without a circular import.
final driveRemoteStateProvider =
    FutureProvider.autoDispose<DriveRemoteState>((ref) async {
  // Restore any prior Google session silently before talking to Drive.
  await ref.read(driveAuthServiceProvider).restoreSession();
  return ref.read(driveSyncServiceProvider).refreshRemoteState();
});

/// Shows a Drive error using a friendly message, treating user cancellation as
/// a quiet no-op.
void _showDriveError(BuildContext context, Object error) {
  if (error is DriveException) {
    if (error.code == DriveErrorCode.signInCanceled) return;
    showError(context, error.message);
  } else {
    showError(context, '$error');
  }
}

Future<void> _withLoading(
    BuildContext context, Future<void> Function() body) async {
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator()),
  );
  try {
    await body();
  } finally {
    if (context.mounted) Navigator.of(context).pop();
  }
}

/// Connects a Google account for Drive access.
Future<void> connectDrive(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  DriveAccount? account;
  Object? error;
  await _withLoading(context, () async {
    try {
      account = await ref.read(driveAuthServiceProvider).connect();
    } catch (e) {
      error = e;
    }
  });
  if (!context.mounted) return;
  if (error != null) {
    _showDriveError(context, error!);
    return;
  }
  if (account == null) return;
  await ref.read(driveConfigProvider.notifier).setConnectedAccount(
        email: account!.email,
        name: account!.displayName,
      );
  if (context.mounted) showInfo(context, l10n.driveConnectedAs(account!.email));
}

/// Signs out of the connected Google account.
Future<void> disconnectDrive(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.driveDisconnectTitle),
      content: Text(l10n.driveDisconnectMessage),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel)),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.driveDisconnect)),
      ],
    ),
  );
  if (ok != true) return;
  await ref.read(driveAuthServiceProvider).signOut();
  await ref.read(driveConfigProvider.notifier).clearConnectedAccount();
  if (context.mounted) showInfo(context, l10n.driveDisconnected);
}

/// Prompts for a folder link/ID, extracts the ID, stores it, then verifies.
Future<void> configureFolderManually(
    BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final current = ref.read(driveConfigProvider).folderId;
  final raw = await _promptFolderId(context, initial: current);
  if (raw == null || raw.isEmpty) return;
  final id = DriveFolderUrlParser.extractFolderId(raw);
  if (id == null) {
    if (context.mounted) {
      showError(context, l10n.driveFolderIdNotFound);
    }
    return;
  }
  await ref.read(driveConfigProvider.notifier).setFolder(id: id);
  if (!context.mounted) return;
  await verifyFolder(context, ref);
}

/// Finds or creates a "HomeVault" folder in the connected account's My Drive.
Future<void> useHomeVaultFolder(BuildContext context, WidgetRef ref) async {
  String? folderId;
  Object? error;
  await _withLoading(context, () async {
    try {
      await ref.read(driveAuthServiceProvider).restoreSession();
      folderId =
          await ref.read(remoteStorageProviderProvider).createOrFindHomeVaultFolder();
    } catch (e) {
      error = e;
    }
  });
  if (!context.mounted) return;
  if (error != null) {
    _showDriveError(context, error!);
    return;
  }
  if (folderId == null) return;
  await ref
      .read(driveConfigProvider.notifier)
      .setFolder(id: folderId!, name: 'HomeVault');
  if (!context.mounted) return;
  await verifyFolder(context, ref);
}

/// Verifies that the configured folder exists and is accessible.
Future<void> verifyFolder(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final cfg = ref.read(driveConfigProvider);
  if (!cfg.isFolderConfigured) {
    showError(context, l10n.driveConfigureFolderFirst);
    return;
  }
  Object? error;
  await _withLoading(context, () async {
    try {
      await ref.read(driveAuthServiceProvider).restoreSession();
      await ref.read(remoteStorageProviderProvider).verifyFolder(cfg.folderId!);
      await ref.read(driveConfigProvider.notifier).markFolderVerified();
      await ref.read(driveConfigProvider.notifier).setLastError(null);
    } catch (e) {
      error = e;
    }
  });
  if (!context.mounted) return;
  if (error != null) {
    if (error is DriveException) {
      await ref.read(driveConfigProvider.notifier).setLastError(error.toString());
    }
    if (context.mounted) _showDriveError(context, error!);
    return;
  }
  showInfo(context, l10n.driveFolderAccessVerified);
}

/// Marks/unmarks this device as the Drive publisher (with confirmation).
Future<void> setPublisher(
    BuildContext context, WidgetRef ref, bool enabled) async {
  final l10n = AppLocalizations.of(context);
  if (enabled) {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.driveMakePublisherTitle),
        content: Text(l10n.driveMakePublisherMessage),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.driveMakePublisher)),
        ],
      ),
    );
    if (ok != true) return;
  }
  await ref.read(driveSyncServiceProvider).setPublisher(enabled);
}

/// Publisher action: create an encrypted backup and upload it to Drive.
Future<void> publishToDrive(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  if (!await ensureUnlockedFor(context, ref, SensitiveAction.backupRestore,
      reason: l10n.driveConfirmUploadBackup)) {
    return;
  }
  if (!context.mounted) return;

  final existing = ref.read(sessionPasswordProvider);
  final password = existing ??
      await promptBackupPassword(
        context,
        title: l10n.driveBackupPasswordTitle,
        message: l10n.driveBackupPasswordUploadMessage,
        confirm: existing == null,
      );
  if (password == null) return;
  ref.read(sessionPasswordProvider.notifier).set(password);
  if (!context.mounted) return;

  RemoteFileMetadata? uploaded;
  Object? error;
  await _withLoading(context, () async {
    try {
      uploaded = await ref.read(driveSyncServiceProvider).publishOfficialBackup(
            password: password,
            type: BackupType.full,
          );
    } catch (e) {
      error = e;
    }
  });
  if (!context.mounted) return;
  if (error != null) {
    _showDriveError(context, error!);
    return;
  }
  if (uploaded != null) {
    showInfo(context, l10n.driveUploadedFile(uploaded!.name));
  }
}

/// Copies a remote file's Drive file ID to the clipboard.
Future<void> copyFileId(BuildContext context, RemoteFileMetadata remote) async {
  final l10n = AppLocalizations.of(context);
  await Clipboard.setData(ClipboardData(text: remote.id));
  if (context.mounted) showInfo(context, l10n.driveFileIdCopied);
}

/// Copies the given diagnostics text to the clipboard.
Future<void> copyDiagnostics(
    BuildContext context, DriveDiagnostics diag) async {
  final l10n = AppLocalizations.of(context);
  await Clipboard.setData(ClipboardData(text: diag.toPlainText()));
  if (context.mounted) showInfo(context, l10n.driveDiagnosticsCopied);
}

/// Shares the diagnostics as plain text via the OS share sheet.
Future<void> shareDiagnostics(
    BuildContext context, DriveDiagnostics diag) async {
  final l10n = AppLocalizations.of(context);
  try {
    await Share.share(diag.toPlainText(), subject: l10n.driveDiagnosticsShareSubject);
  } catch (e) {
    if (context.mounted) showError(context, l10n.driveShareFailed(e.toString()));
  }
}

/// Refreshes the remote state (manifest + backups list).
Future<DriveRemoteState> refreshRemote(WidgetRef ref) {
  return ref.read(driveSyncServiceProvider).refreshRemoteState();
}

/// Downloads a remote backup then inspects it (password required).
Future<void> downloadAndInspect(
    BuildContext context, WidgetRef ref, RemoteFileMetadata remote) async {
  final file = await _download(context, ref, remote);
  if (file == null || !context.mounted) return;
  await inspectBackupFile(context, ref, file);
}

/// Downloads a remote backup then restores it (replace/merge chooser).
Future<void> downloadAndRestore(
    BuildContext context, WidgetRef ref, RemoteFileMetadata remote) async {
  final file = await _download(context, ref, remote);
  if (file == null || !context.mounted) return;
  await restoreBackupFile(context, ref, file);
}

/// Deletes a remote backup file after strong confirmation.
Future<void> deleteRemoteBackup(BuildContext context, WidgetRef ref,
    RemoteFileMetadata remote, {bool isOfficial = false}) async {
  final l10n = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.driveDeleteRemoteFileTitle),
      content: Text(
        isOfficial
            ? l10n.driveDeleteOfficialBackupMessage(remote.name)
            : l10n.driveDeleteRemoteBackupMessage(remote.name),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel)),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.commonDelete)),
      ],
    ),
  );
  if (ok != true) return;
  if (!context.mounted) return;
  Object? error;
  await _withLoading(context, () async {
    try {
      await ref.read(driveSyncServiceProvider).deleteRemote(remote.id);
    } catch (e) {
      error = e;
    }
  });
  if (!context.mounted) return;
  if (error != null) {
    _showDriveError(context, error!);
    return;
  }
  showInfo(context, l10n.driveDeletedFromDrive);
}

Future<File?> _download(
    BuildContext context, WidgetRef ref, RemoteFileMetadata remote) async {
  File? file;
  Object? error;
  await _withLoading(context, () async {
    try {
      file = await ref.read(driveSyncServiceProvider).downloadToTemp(remote);
    } catch (e) {
      error = e;
    }
  });
  if (!context.mounted) return null;
  if (error != null) {
    _showDriveError(context, error!);
    return null;
  }
  return file;
}

Future<String?> _promptFolderId(BuildContext context,
    {String? initial}) async {
  final l10n = AppLocalizations.of(context);
  final controller = TextEditingController(text: initial ?? '');
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.driveGoogleDriveFolderTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.driveFolderPromptMessage),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: l10n.driveFolderLinkOrIdLabel,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx), child: Text(l10n.commonCancel)),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, controller.text.trim()),
          child: Text(l10n.commonSave),
        ),
      ],
    ),
  );
}

/// Rebuilds the remote manifest from a user-chosen backup file (recovery for a
/// missing/corrupt manifest). Does not decrypt anything.
Future<void> rebuildManifest(
    BuildContext context, WidgetRef ref, RemoteFileMetadata chosen) async {
  final l10n = AppLocalizations.of(context);
  if (!await ensureUnlockedFor(context, ref, SensitiveAction.backupRestore,
      reason: l10n.driveConfirmRebuildManifest)) {
    return;
  }
  if (!context.mounted) return;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.driveRebuildRemoteManifestTitle),
      content: Text(l10n.driveRebuildRemoteManifestMessage(chosen.name)),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel)),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.driveRebuild)),
      ],
    ),
  );
  if (ok != true) return;
  if (!context.mounted) return;
  Object? error;
  await _withLoading(context, () async {
    try {
      await ref.read(driveSyncServiceProvider).rebuildManifest(chosen);
    } catch (e) {
      error = e;
    }
  });
  if (!context.mounted) return;
  if (error != null) {
    _showDriveError(context, error!);
    return;
  }
  ref.invalidate(driveRemoteStateProvider);
  showInfo(context, l10n.driveRemoteManifestRebuilt);
}

/// Clears the locally stored "last Drive error".
Future<void> clearDriveError(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  await ref.read(driveConfigProvider.notifier).setLastError(null);
  if (context.mounted) showInfo(context, l10n.driveClearedDriveError);
}

/// Clears the cached copy of the remote manifest (forces a fresh read).
Future<void> clearCachedManifest(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  await ref.read(driveConfigProvider.notifier).clearCachedManifest();
  if (context.mounted) {
    ref.invalidate(driveRemoteStateProvider);
    showInfo(context, l10n.driveClearedCachedManifest);
  }
}

/// Resets ALL local Drive configuration after strong confirmation. Does not
/// delete remote files or local inventory data.
Future<void> resetDriveConfiguration(
    BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  if (ref.read(driveSyncServiceProvider).isBusy) {
    showError(context, l10n.driveOperationRunningTryAgain);
    return;
  }
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.driveResetConfigurationTitle),
      content: Text(l10n.driveResetConfigurationMessage),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel)),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.driveReset)),
      ],
    ),
  );
  if (ok != true) return;
  await ref.read(driveAuthServiceProvider).signOut();
  await ref.read(driveConfigProvider.notifier).resetAll();
  if (context.mounted) {
    ref.invalidate(driveRemoteStateProvider);
    showInfo(context, l10n.driveConfigurationReset);
  }
}
