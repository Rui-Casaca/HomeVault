import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../../core/widgets/state_widgets.dart';
import '../../../core/database/daos/items_dao.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/pickers.dart';
import '../../export/presentation/export_actions.dart';
import '../../export/presentation/pdf_export_actions.dart';
import '../../items/data/items_repository.dart';
import '../../rooms/data/rooms_repository.dart';
import '../data/homes_repository.dart';

class HomeDetailScreen extends ConsumerWidget {
  const HomeDetailScreen({super.key, required this.homeId});

  final String homeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final home = ref.watch(homeByIdProvider(homeId));
    final rooms = ref.watch(roomsByHomeProvider(homeId));
    final homeItems =
        ref.watch(filteredItemsProvider(ItemFilter(homeId: homeId)));
    final itemCountByRoom = <String, int>{};
    for (final it in homeItems.asData?.value ?? const []) {
      itemCountByRoom[it.roomId] = (itemCountByRoom[it.roomId] ?? 0) + 1;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homesDetailTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download_outlined),
            tooltip: l10n.homesExportToExcel,
            onPressed: () => exportHomeToExcel(context, ref, homeId),
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_outlined),
            tooltip: l10n.homesExportToPdf,
            onPressed: () => exportHomeToPdf(context, ref, homeId),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push('/home-form?homeId=$homeId'),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final shouldDelete = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(
                    l10n.homesDeleteConfirm(l10n.homesDetailDeleteSubject),
                  ),
                  content: Text(l10n.homesDeleteSoftDeleteMessage),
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
              if (shouldDelete ?? false) {
                await ref.read(homesRepositoryProvider).delete(homeId);
                if (context.mounted) context.go('/homes');
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/room-form?homeId=$homeId'),
        icon: const Icon(Icons.add),
        label: Text(l10n.homesNewRoom),
      ),
      body: AsyncValueView(
        value: home,
        data: (h) {
          if (h == null || h.deletedAt != null) {
            return EmptyState(title: l10n.homesNotFound);
          }
          return ListView(
            padding: const EdgeInsets.only(bottom: 88),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(h.name,
                        style: Theme.of(context).textTheme.headlineSmall),
                    if (h.description != null) ...[
                      const SizedBox(height: 4),
                      Text(h.description!),
                    ],
                    if (h.addressOptional != null) ...[
                      const SizedBox(height: 4),
                      Row(children: [
                        const Icon(Icons.place_outlined, size: 16),
                        const SizedBox(width: 4),
                        Expanded(child: Text(h.addressOptional!)),
                      ]),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(l10n.homesRooms,
                    style: Theme.of(context).textTheme.titleMedium),
              ),
              AsyncValueView(
                value: rooms,
                data: (roomList) {
                  if (roomList.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(24),
                      child: EmptyState(
                        title: l10n.homesNoRoomsYet,
                        message: l10n.homesNoRoomsMessage,
                        icon: Icons.meeting_room_outlined,
                      ),
                    );
                  }
                  return Column(
                    children: roomList.map((room) {
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: colorFromHex(room.color),
                            child: Icon(iconFromName(room.icon) ??
                                Icons.meeting_room_outlined),
                          ),
                          title: Text(room.name),
                          subtitle: Text(
                            [
                              l10n.homesRoomItemCount(
                                  itemCountByRoom[room.id] ?? 0),
                              if (room.floorOptional != null)
                                l10n.homesFloorLabel(room.floorOptional!),
                            ].join('  ·  '),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context
                              .go('/homes/$homeId/rooms/${room.id}'),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
