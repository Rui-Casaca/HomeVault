import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:homevault/l10n/gen/app_localizations.dart';
import '../../../../app/constants/app_constants.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/services/providers.dart';
import '../../../../shared/widgets/dialogs.dart';
import '../../data/item_photos_repository.dart';

/// Photo gallery + add/remove controls for an item.
class ItemPhotosSection extends ConsumerWidget {
  const ItemPhotosSection({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final photosAsync = ref.watch(itemPhotosProvider(itemId));
    final photos = photosAsync.value ?? const <ItemPhoto>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              l10n.itemsPhotosCount(
                  photos.length, AppConstants.maxPhotosPerItem),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.add_a_photo_outlined),
              tooltip: l10n.itemsAddPhoto,
              onPressed: photos.length >= AppConstants.maxPhotosPerItem
                  ? null
                  : () => _addPhoto(context, ref),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spacingS),
        if (photos.isEmpty)
          const _EmptyPhotos()
        else
          SizedBox(
            height: 110,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: photos.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(width: AppConstants.spacingS),
              itemBuilder: (context, index) =>
                  _PhotoThumb(itemId: itemId, photo: photos[index]),
            ),
          ),
      ],
    );
  }

  Future<void> _addPhoto(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final source = await showModalBottomSheet<ImageSourceChoice>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: Text(l10n.itemsTakePhoto),
              onTap: () => Navigator.pop(ctx, ImageSourceChoice.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.itemsChooseFromGallery),
              onTap: () => Navigator.pop(ctx, ImageSourceChoice.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    final picker = ref.read(mediaPickerServiceProvider);
    try {
      final file = source == ImageSourceChoice.camera
          ? await picker.pickPhotoFromCamera()
          : await picker.pickPhotoFromGallery();
      if (file == null) return;
      await ref
          .read(itemPhotosRepositoryProvider)
          .addPhoto(itemId: itemId, source: file);
    } on PhotoLimitException catch (e) {
      if (context.mounted) showError(context, e);
    } catch (e) {
      if (context.mounted) showError(context, l10n.itemsCouldNotAddPhoto(e));
    }
  }
}

enum ImageSourceChoice { camera, gallery }

class _EmptyPhotos extends StatelessWidget {
  const _EmptyPhotos();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      height: 90,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Text(l10n.itemsNoPhotosYet),
    );
  }
}

class _PhotoThumb extends ConsumerWidget {
  const _PhotoThumb({required this.itemId, required this.photo});

  final String itemId;
  final ItemPhoto photo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(itemPhotosRepositoryProvider);
    return FutureBuilder<File>(
      future: repo.resolveFile(photo),
      builder: (context, snap) {
        final file = snap.data;
        return GestureDetector(
          onTap: file == null ? null : () => _openViewer(context, ref, file),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
            child: SizedBox(
              width: 110,
              height: 110,
              child: file != null && file.existsSync()
                  ? Image.file(file, fit: BoxFit.cover)
                  : Container(
                      color:
                          Theme.of(context).colorScheme.surfaceContainerHighest,
                      child: const Icon(Icons.broken_image_outlined),
                    ),
            ),
          ),
        );
      },
    );
  }

  void _openViewer(BuildContext context, WidgetRef ref, File file) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => _PhotoViewerScreen(
        file: file,
        onDelete: () async {
          await ref.read(itemPhotosRepositoryProvider).removePhoto(photo);
        },
      ),
    ));
  }
}

class _PhotoViewerScreen extends StatelessWidget {
  const _PhotoViewerScreen({required this.file, required this.onDelete});

  final File file;
  final Future<void> Function() onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: l10n.commonDelete,
            onPressed: () async {
              final ok = await _confirmDelete(context, l10n, l10n.itemsPhotoTarget);
              if (!ok) return;
              await onDelete();
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: Center(
        child: InteractiveViewer(
          child: Image.file(file, fit: BoxFit.contain),
        ),
      ),
    );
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
