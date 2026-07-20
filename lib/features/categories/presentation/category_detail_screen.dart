import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../../core/widgets/state_widgets.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/l10n/seed_l10n.dart';
import '../data/categories_repository.dart';

class CategoryDetailScreen extends ConsumerWidget {
  const CategoryDetailScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final category = ref.watch(categoryByIdProvider(categoryId));
    final subcategories = ref.watch(subcategoriesProvider(categoryId));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.categoriesDetailTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () =>
                context.push('/category-form?categoryId=$categoryId'),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              if (await _confirmDeleteCategory(context, l10n)) {
                await ref
                    .read(categoriesRepositoryProvider)
                    .deleteCategory(categoryId);
                if (context.mounted) context.go('/settings/categories');
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            context.push('/subcategory-form?categoryId=$categoryId'),
        icon: const Icon(Icons.add),
        label: Text(l10n.categoriesNewSubcategory),
      ),
      body: AsyncValueView(
        value: category,
        data: (c) {
          if (c == null || c.deletedAt != null) {
            return EmptyState(title: l10n.categoriesNotFound);
          }
          return ListView(
            padding: const EdgeInsets.only(bottom: 88),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                    localizedSeedCategoryName(l10n, c.name,
                        isSystemDefault: c.isSystemDefault),
                    style: Theme.of(context).textTheme.headlineSmall),
              ),
              ListTile(
                leading: const Icon(Icons.tune),
                title: Text(l10n.categoriesCustomFieldsTitle),
                subtitle: Text(l10n.categoriesCustomFieldsSubtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(
                    '/custom-fields?scope=${CustomFieldScope.category.value}&scopeId=$categoryId&title=${Uri.encodeComponent(l10n.categoriesCategoryFieldsTitle)}'),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(l10n.categoriesSubcategoriesTitle,
                    style: Theme.of(context).textTheme.titleMedium),
              ),
              AsyncValueView(
                value: subcategories,
                data: (subs) {
                  if (subs.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(24),
                      child: EmptyState(
                        title: l10n.categoriesEmptySubcategories,
                        icon: Icons.subdirectory_arrow_right,
                      ),
                    );
                  }
                  return Column(
                    children: subs.map((s) {
                      return Card(
                        child: ListTile(
                          title: Text(localizedSeedSubcategoryName(
                              l10n, s.name,
                              isSystemDefault: s.isSystemDefault)),
                          subtitle: s.isSystemDefault
                              ? Text(l10n.categoriesDefault)
                              : null,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.tune),
                                tooltip: l10n.categoriesCustomFieldsTitle,
                                onPressed: () => context.push(
                                    '/custom-fields?scope=${CustomFieldScope.subcategory.value}&scopeId=${s.id}&title=${Uri.encodeComponent(l10n.categoriesSubcategoryFieldsTitle)}'),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () => context.push(
                                    '/subcategory-form?categoryId=$categoryId&subcategoryId=${s.id}'),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () async {
                                  if (await _confirmDeleteSubcategory(
                                      context, l10n)) {
                                    await ref
                                        .read(categoriesRepositoryProvider)
                                        .deleteSubcategory(s.id);
                                  }
                                },
                              ),
                            ],
                          ),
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

Future<bool> _confirmDeleteCategory(
  BuildContext context,
  AppLocalizations l10n,
) => _confirmDelete(context, l10n, l10n.categoriesDeleteCategoryTitle);

Future<bool> _confirmDeleteSubcategory(
  BuildContext context,
  AppLocalizations l10n,
) => _confirmDelete(context, l10n, l10n.categoriesDeleteSubcategoryTitle);

Future<bool> _confirmDelete(
  BuildContext context,
  AppLocalizations l10n,
  String title,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(l10n.categoriesSoftDeleteMessage),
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
