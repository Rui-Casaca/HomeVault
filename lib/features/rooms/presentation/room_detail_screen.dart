import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../../app/constants/app_constants.dart';
import '../../../core/database/daos/items_dao.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../export/presentation/pdf_export_actions.dart';
import '../../items/data/items_repository.dart';
import '../../items/presentation/item_tile.dart';
import '../data/rooms_repository.dart';

class RoomDetailScreen extends ConsumerWidget {
  const RoomDetailScreen({
    super.key,
    required this.homeId,
    required this.roomId,
  });

  final String homeId;
  final String roomId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final room = ref.watch(roomByIdProvider(roomId));
    final items =
        ref.watch(filteredItemsProvider(ItemFilter(roomId: roomId)));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.roomsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_2),
            tooltip: l10n.roomsQrTooltip,
            onPressed: () => context.push(
                '/qr?title=${Uri.encodeComponent(l10n.roomsQrTooltip)}&data=${Uri.encodeComponent(AppConstants.roomQrValue(roomId))}'),
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_outlined),
            tooltip: l10n.roomsExportToPdf,
            onPressed: () => exportRoomToPdf(context, ref, homeId, roomId),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context
                .push('/room-form?homeId=$homeId&roomId=$roomId'),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              if (await _confirmDeleteRoom(context, l10n)) {
                await ref.read(roomsRepositoryProvider).delete(roomId);
                if (context.mounted) context.go('/homes/$homeId');
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context
            .push('/item-form?homeId=$homeId&roomId=$roomId'),
        icon: const Icon(Icons.add),
        label: Text(l10n.roomsNewItem),
      ),
      body: AsyncValueView(
        value: room,
        data: (r) {
          if (r == null || r.deletedAt != null) {
            return EmptyState(title: l10n.roomsNotFound);
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.name,
                        style: Theme.of(context).textTheme.headlineSmall),
                    if (r.description != null) Text(r.description!),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(l10n.roomsItemsTitle),
                ),
              ),
              Expanded(
                child: AsyncValueView(
                  value: items,
                  data: (list) {
                    if (list.isEmpty) {
                      return EmptyState(
                        title: l10n.roomsNoItemsYet,
                        message: l10n.roomsNoItemsMessage,
                        icon: Icons.inventory_2_outlined,
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.only(bottom: 88),
                      itemCount: list.length,
                      itemBuilder: (_, i) => ItemTile(item: list[i]),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

Future<bool> _confirmDeleteRoom(
  BuildContext context,
  AppLocalizations l10n,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.roomsDeleteRoomTitle),
      content: Text(l10n.roomsSoftDeleteMessage),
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
