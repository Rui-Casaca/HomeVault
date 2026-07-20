import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../../core/widgets/state_widgets.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/pickers.dart';
import '../../../shared/l10n/seed_l10n.dart';
import '../data/categories_repository.dart';

class CategoriesListScreen extends ConsumerWidget {
  const CategoriesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final categories = ref.watch(categoriesListProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.categoriesTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/category-form'),
        icon: const Icon(Icons.add),
        label: Text(l10n.categoriesNewCategory),
      ),
      body: AsyncValueView(
        value: categories,
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              title: l10n.categoriesEmpty,
              icon: Icons.category_outlined,
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final c = list[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colorFromHex(c.color),
                    child: Icon(
                        iconFromName(c.icon) ?? Icons.category_outlined),
                  ),
                  title: Text(localizedSeedCategoryName(l10n, c.name,
                      isSystemDefault: c.isSystemDefault)),
                  subtitle: c.isSystemDefault
                      ? Text(l10n.categoriesDefault)
                      : null,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/settings/categories/${c.id}'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
