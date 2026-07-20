import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';

import 'package:homevault/l10n/gen/app_localizations.dart';
import '../../../../app/constants/app_constants.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/services/providers.dart';
import '../../../../shared/widgets/dialogs.dart';
import '../../data/item_attachments_repository.dart';

/// Single-attachment card with add/replace/open/remove controls.
class ItemAttachmentSection extends ConsumerWidget {
  const ItemAttachmentSection({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final attachmentAsync = ref.watch(itemAttachmentProvider(itemId));
    final attachment = attachmentAsync.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(l10n.itemsAttachmentTitle,
                style: Theme.of(context).textTheme.titleMedium),
            const Spacer(),
            TextButton.icon(
              icon: const Icon(Icons.attach_file),
              label: Text(attachment == null
                  ? l10n.commonAdd
                  : l10n.itemsReplaceAttachment),
              onPressed: () => _pick(context, ref),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spacingS),
        if (attachment == null)
          Container(
            height: 56,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Text(l10n.itemsNoAttachment),
          )
        else
          _AttachmentCard(itemId: itemId, attachment: attachment),
      ],
    );
  }

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final picker = ref.read(mediaPickerServiceProvider);
    try {
      final picked = await picker.pickAttachment();
      if (picked == null) return;
      await ref.read(itemAttachmentsRepositoryProvider).setAttachment(
            itemId: itemId,
            source: picked.file,
            originalFileName: picked.originalName,
            attachmentType: picked.extension,
          );
    } catch (e) {
      if (context.mounted) {
        showError(context, l10n.itemsCouldNotSaveAttachment(e));
      }
    }
  }
}

class _AttachmentCard extends ConsumerWidget {
  const _AttachmentCard({required this.itemId, required this.attachment});

  final String itemId;
  final ItemAttachment attachment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: const Icon(Icons.insert_drive_file_outlined),
        title: Text(attachment.originalFileName,
            maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(_subtitle()),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.open_in_new),
              tooltip: l10n.commonOpen,
              onPressed: () => _open(context, ref),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: l10n.commonRemove,
              onPressed: () => _remove(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  String _subtitle() {
    final size = attachment.fileSize;
    if (size == null) return attachment.attachmentType ?? '';
    final kb = size / 1024;
    final label = kb >= 1024
        ? '${(kb / 1024).toStringAsFixed(1)} MB'
        : '${kb.toStringAsFixed(0)} KB';
    final type = attachment.attachmentType;
    return type == null ? label : '$type · $label';
  }

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    try {
      final file = await ref
          .read(itemAttachmentsRepositoryProvider)
          .resolveFile(attachment);
      if (!await file.exists()) {
        if (context.mounted) showError(context, l10n.itemsFileNoLongerExists);
        return;
      }
      final result = await OpenFilex.open(file.path);
      if (result.type != ResultType.done && context.mounted) {
        showError(context, l10n.itemsCouldNotOpenFile(result.message));
      }
    } catch (e) {
      if (context.mounted) showError(context, l10n.itemsCouldNotOpenFile(e));
    }
  }

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final ok = await _confirmDelete(context, l10n, l10n.itemsAttachmentTarget);
    if (!ok) return;
    try {
      await ref
          .read(itemAttachmentsRepositoryProvider)
          .removeAttachment(attachment);
    } catch (e) {
      if (context.mounted) showError(context, l10n.itemsCouldNotRemove(e));
    }
  }

  Future<bool> _confirmDelete(
      BuildContext context, AppLocalizations l10n, String label) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.itemsDeleteTargetTitle(label)),
        content: Text(l10n.itemsDeleteSoftDeleteMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
