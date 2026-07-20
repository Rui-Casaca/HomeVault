import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../../app/constants/app_constants.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/pickers.dart';
import '../data/homes_repository.dart';

class HomesListScreen extends ConsumerWidget {
  const HomesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final homes = ref.watch(homesListProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.homesTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/home-form'),
        icon: const Icon(Icons.add),
        label: Text(l10n.homesNewHome),
      ),
      body: AsyncValueView(
        value: homes,
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              title: l10n.homesEmptyTitle,
              message: l10n.homesEmptyMessage,
              icon: Icons.home_outlined,
              action: FilledButton.icon(
                onPressed: () => context.push('/home-form'),
                icon: const Icon(Icons.add),
                label: Text(l10n.homesNewHome),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final home = list[i];
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.spacingM,
                      vertical: AppConstants.spacingS),
                  leading: CircleAvatar(
                    backgroundColor: colorFromHex(home.color),
                    child: Icon(iconFromName(home.icon) ?? Icons.home),
                  ),
                  title: Text(home.name),
                  subtitle: home.description == null
                      ? null
                      : Text(home.description!,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/homes/${home.id}'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
