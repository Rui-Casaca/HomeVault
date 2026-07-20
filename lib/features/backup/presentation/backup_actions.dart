import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../security/data/security_events.dart';
import '../../security/presentation/require_unlock.dart';
import '../data/backup_manifest.dart';
import '../data/backup_providers.dart';
import '../data/backup_service.dart';
import '../data/restore_service.dart';
import '../data/session_password.dart';
import 'widgets/password_dialog.dart';

final _dateFmt = DateFormat('yyyy-MM-dd HH:mm');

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

/// Creates a backup of the given [type], prompting for a password (reusing the
/// session password if one was already entered).
Future<void> createBackup(
  BuildContext context,
  WidgetRef ref,
  BackupType type,
) async {
  final l10n = AppLocalizations.of(context);
  if (!await ensureUnlockedFor(context, ref, SensitiveAction.backupRestore,
      reason: l10n.backupConfirmCreateReason)) {
    return;
  }
  if (!context.mounted) return;
  final existing = ref.read(sessionPasswordProvider);
  final password = existing ??
      await promptBackupPassword(
        context,
        title: AppLocalizations.of(context).backupSetPasswordTitle,
        message: AppLocalizations.of(context).backupCreatePasswordMessage,
        confirm: true,
      );
  if (password == null) return;
  ref.read(sessionPasswordProvider.notifier).set(password);

  BackupResult? result;
  String? error;
  if (!context.mounted) return;
  await _withLoading(context, () async {
    try {
      result = await ref.read(backupServiceProvider).createBackup(
            type: type,
            scope: BackupScope.manual,
            password: password,
          );
    } on BackupInProgressException catch (e) {
      error = e.toString();
    } catch (e) {
      error = e.toString();
    }
  });

  if (!context.mounted) return;
  final currentL10n = AppLocalizations.of(context);
  if (error != null) {
    showError(context, currentL10n.backupCreateFailed(error!));
    return;
  }
  showInfo(context,
      currentL10n.backupCreated(result!.manifest.itemsCount));
}

/// Shares a backup file via the OS share sheet.
Future<void> shareBackup(BuildContext context, BackupRecord record) async {
  try {
    await Share.shareXFiles([XFile(record.filePath)],
        subject: record.fileName);
  } catch (e) {
    if (context.mounted) {
      showError(context, AppLocalizations.of(context).backupShareFailed(e.toString()));
    }
  }
}

/// Deletes a backup record and its file after confirmation.
Future<void> deleteBackup(
    BuildContext context, WidgetRef ref, BackupRecord record) async {
  final l10n = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.backupDeleteTitle),
      content: Text(record.fileName),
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
  try {
    await ref.read(backupServiceProvider).deleteRecord(record.id);
    if (context.mounted) showInfo(context, AppLocalizations.of(context).backupDeleted);
  } catch (e) {
    if (context.mounted) {
      showError(context, AppLocalizations.of(context).backupDeleteFailed(e.toString()));
    }
  }
}

/// Inspects a backup file (decrypt + read manifest) and shows its details.
Future<void> inspectBackup(
    BuildContext context, WidgetRef ref, BackupRecord record) async {
  final l10n = AppLocalizations.of(context);
  if (!await ensureUnlockedFor(context, ref, SensitiveAction.backupRestore,
      reason: l10n.backupConfirmInspectReason)) {
    return;
  }
  if (!context.mounted) return;
  final password = await _resolvePassword(context, ref);
  if (password == null) return;

  BackupInspection? inspection;
  String? error;
  if (!context.mounted) return;
  await _withLoading(context, () async {
    try {
      inspection = await ref
          .read(backupServiceProvider)
          .inspectBackup(_fileFor(record), password);
    } catch (e) {
      error = e.toString();
    }
  });

  if (!context.mounted) return;
  if (error != null) {
    showError(context, AppLocalizations.of(context).backupReadFailed(error!));
    return;
  }
  await ref
      .read(securityEventLogProvider)
      .record(SecurityEventType.backupInspected);
  if (!context.mounted) return;
  await _showManifestSheet(context, inspection!.manifest);
}

/// Restores a backup, letting the user choose Replace or Merge (with a
/// duplicate strategy). Returns true if a replace was staged (requires restart).
Future<void> restoreBackup(
    BuildContext context, WidgetRef ref, BackupRecord record) async {
  final l10n = AppLocalizations.of(context);
  if (!await ensureUnlockedFor(context, ref, SensitiveAction.backupRestore,
      reason: l10n.backupConfirmRestoreReason)) {
    return;
  }
  if (!context.mounted) return;
  final mode = await _chooseImportMode(context);
  if (mode == null) return;
  if (!context.mounted) return;

  final password = await _resolvePassword(context, ref);
  if (password == null) return;
  if (!context.mounted) return;

  await ref
      .read(securityEventLogProvider)
      .record(SecurityEventType.backupRestorePerformed);
  if (!context.mounted) return;

  if (mode == ImportMode.replace) {
    await _restoreReplace(context, ref, _fileFor(record), password);
  } else {
    await _restoreMerge(context, ref, _fileFor(record), password);
  }
}

/// Inspects an arbitrary backup [file] (e.g. one downloaded from Drive),
/// reusing the same unlock + password + manifest-sheet flow as local backups.
Future<void> inspectBackupFile(
  BuildContext context,
  WidgetRef ref,
  File file,
) async {
  final l10n = AppLocalizations.of(context);
  if (!await ensureUnlockedFor(context, ref, SensitiveAction.backupRestore,
      reason: l10n.backupConfirmInspectReason)) {
    return;
  }
  if (!context.mounted) return;
  final password = await _resolvePassword(context, ref);
  if (password == null) return;

  BackupInspection? inspection;
  String? error;
  if (!context.mounted) return;
  await _withLoading(context, () async {
    try {
      inspection =
          await ref.read(backupServiceProvider).inspectBackup(file, password);
    } catch (e) {
      error = e.toString();
    }
  });

  if (!context.mounted) return;
  if (error != null) {
    showError(context, AppLocalizations.of(context).backupReadFailed(error!));
    return;
  }
  await ref
      .read(securityEventLogProvider)
      .record(SecurityEventType.backupInspected);
  if (!context.mounted) return;
  await _showManifestSheet(context, inspection!.manifest);
}

/// Restores from an arbitrary backup [file] (e.g. downloaded from Drive),
/// letting the user choose Replace or Merge. Reuses the local restore flow.
Future<void> restoreBackupFile(
  BuildContext context,
  WidgetRef ref,
  File file,
) async {
  final l10n = AppLocalizations.of(context);
  if (!await ensureUnlockedFor(context, ref, SensitiveAction.backupRestore,
      reason: l10n.backupConfirmRestoreReason)) {
    return;
  }
  if (!context.mounted) return;
  final mode = await _chooseImportMode(context);
  if (mode == null) return;
  if (!context.mounted) return;

  final password = await _resolvePassword(context, ref);
  if (password == null) return;
  if (!context.mounted) return;

  await ref
      .read(securityEventLogProvider)
      .record(SecurityEventType.backupRestorePerformed);
  if (!context.mounted) return;

  if (mode == ImportMode.replace) {
    await _restoreReplace(context, ref, file, password);
  } else {
    await _restoreMerge(context, ref, file, password);
  }
}

Future<void> _restoreReplace(BuildContext context, WidgetRef ref,
    File file, String password) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.backupReplaceAllDataTitle),
      content: Text(l10n.backupReplaceAllDataMessage),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel)),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.backupReplaceAction)),
      ],
    ),
  );
  if (confirmed != true) return;

  String? error;
  if (!context.mounted) return;
  await _withLoading(context, () async {
    try {
      await ref.read(restoreServiceProvider).prepareReplace(
            file: file,
            password: password,
          );
    } catch (e) {
      error = e.toString();
    }
  });

  if (!context.mounted) return;
  if (error != null) {
    showError(context, AppLocalizations.of(context).backupRestoreFailed(error!));
    return;
  }
  final currentL10n = AppLocalizations.of(context);
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(currentL10n.backupRestartRequiredTitle),
      content: Text(currentL10n.backupRestartRequiredMessage),
      actions: [
        FilledButton(
            onPressed: () => Navigator.pop(ctx), child: Text(currentL10n.commonOk)),
      ],
    ),
  );
}

Future<void> _restoreMerge(BuildContext context, WidgetRef ref,
    File file, String password) async {
  final strategy = await _chooseDuplicateStrategy(context);
  if (strategy == null) return;

  ImportResultSummary? summary;
  String? error;
  if (!context.mounted) return;
  await _withLoading(context, () async {
    try {
      summary = await ref.read(restoreServiceProvider).merge(
            file: file,
            password: password,
            strategy: strategy,
          );
    } catch (e) {
      error = e.toString();
    }
  });

  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context);
  if (error != null) {
    showError(context, l10n.backupMergeFailed(error!));
    return;
  }
  final s = summary!;
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.backupImportCompleteTitle),
      content: Text(
        l10n.backupImportCompleteSummary(
          s.itemsImported,
          s.homesImported,
          s.roomsImported,
          s.duplicatesSkipped,
          s.duplicatesReplaced,
          s.photosRestored,
          s.attachmentsRestored,
          s.warnings.length,
        ),
      ),
      actions: [
        FilledButton(
            onPressed: () => Navigator.pop(ctx), child: Text(l10n.commonOk)),
      ],
    ),
  );
}

Future<String?> _resolvePassword(BuildContext context, WidgetRef ref) async {
  final existing = ref.read(sessionPasswordProvider);
  if (existing != null) return existing;
  final l10n = AppLocalizations.of(context);
  final password = await promptBackupPassword(
    context,
    title: l10n.backupEnterPasswordTitle,
    message: l10n.backupEnterPasswordMessage,
  );
  if (password != null) {
    ref.read(sessionPasswordProvider.notifier).set(password);
  }
  return password;
}

Future<ImportMode?> _chooseImportMode(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<ImportMode>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(title: Text(l10n.backupChooseImportModeTitle)),
          ListTile(
            leading: const Icon(Icons.swap_horiz),
            title: Text(l10n.backupReplaceAllData),
            subtitle: Text(l10n.backupReplaceAllDataSubtitle),
            onTap: () => Navigator.pop(ctx, ImportMode.replace),
          ),
          ListTile(
            leading: const Icon(Icons.merge_type),
            title: Text(l10n.backupMergeIntoCurrentData),
            subtitle: Text(l10n.backupMergeIntoCurrentDataSubtitle),
            onTap: () => Navigator.pop(ctx, ImportMode.merge),
          ),
        ],
      ),
    ),
  );
}

Future<DuplicateStrategy?> _chooseDuplicateStrategy(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<DuplicateStrategy>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(title: Text(l10n.backupChooseDuplicateStrategyTitle)),
          ListTile(
            leading: const Icon(Icons.skip_next),
            title: Text(l10n.backupSkipDuplicatesSafest),
            onTap: () => Navigator.pop(ctx, DuplicateStrategy.skip),
          ),
          ListTile(
            leading: const Icon(Icons.copy_all),
            title: Text(l10n.backupKeepBoth),
            onTap: () => Navigator.pop(ctx, DuplicateStrategy.keepBoth),
          ),
          ListTile(
            leading: Icon(Icons.update, color: Theme.of(ctx).colorScheme.error),
            title: Text(l10n.backupReplaceWithImported),
            subtitle: Text(l10n.backupReplaceWithImportedSubtitle),
            onTap: () => Navigator.pop(ctx, DuplicateStrategy.replace),
          ),
          ListTile(
            leading: Icon(Icons.history,
                color: Theme.of(ctx).colorScheme.error),
            title: Text(l10n.backupKeepMostRecentlyUpdated),
            onTap: () => Navigator.pop(ctx, DuplicateStrategy.lastWriteWins),
          ),
        ],
      ),
    ),
  );
}

Future<void> _showManifestSheet(BuildContext context, BackupManifest m) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<void>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.backupDetailsTitle,
                style: Theme.of(ctx).textTheme.titleMedium),
            const SizedBox(height: 8),
            _row(l10n.backupTypeLabel, _localizedBackupType(l10n, m.backupType.value)),
            _row(l10n.backupCreatedLabel, _dateFmt.format(m.createdAt)),
            _row(l10n.backupSchemaVersionLabel, '${m.databaseSchemaVersion}'),
            _row(l10n.backupHomesLabel, '${m.homesCount}'),
            _row(l10n.backupRoomsLabel, '${m.roomsCount}'),
            _row(l10n.backupItemsLabel, '${m.itemsCount}'),
            _row(l10n.backupPhotosLabel, '${m.photoCount}'),
            _row(l10n.backupAttachmentsLabel, '${m.attachmentCount}'),
            _row(l10n.backupEncryptionLabel, m.encryptionAlgorithm),
          ],
        ),
      ),
    ),
  );
}

String _localizedBackupType(AppLocalizations l10n, String value) {
  return switch (value) {
    'full' => l10n.backupTypeFull,
    'light' => l10n.backupTypeLight,
    _ => value,
  };
}

Widget _row(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(width: 140, child: Text(label)),
          Expanded(
              child: Text(value,
                  style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );

File _fileFor(BackupRecord record) => File(record.filePath);
