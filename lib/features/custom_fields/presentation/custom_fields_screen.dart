import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../../core/widgets/state_widgets.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/models/enums_l10n.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../data/custom_fields_repository.dart';

class CustomFieldsScreen extends ConsumerWidget {
  const CustomFieldsScreen({
    super.key,
    required this.scope,
    required this.scopeId,
    required this.title,
  });

  final String scope;
  final String scopeId;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scopeEnum = CustomFieldScope.fromValue(scope);
    final fields =
        ref.watch(customFieldsByScopeProvider(ScopeArgs(scopeEnum, scopeId)));

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(
            '/custom-field-form?scope=$scope&scopeId=$scopeId'),
        icon: const Icon(Icons.add),
        label: Text(l10n.customFieldsNewField),
      ),
      body: AsyncValueView(
        value: fields,
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              title: l10n.customFieldsEmptyTitle,
              message: l10n.customFieldsEmptyMessage,
              icon: Icons.tune,
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final f = list[i];
              final type = CustomFieldType.fromValue(f.fieldType);
              final typeLabel = type.localizedLabel(l10n);
              final subtitle = f.isRequired
                  ? l10n.customFieldsRequiredTypeSubtitle(typeLabel)
                  : typeLabel;
              return Card(
                child: ListTile(
                  title: Text(f.name),
                  subtitle: Text(subtitle),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => context.push(
                            '/custom-field-form?scope=$scope&scopeId=$scopeId&fieldId=${f.id}'),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          if (await _confirmDeleteField(context, l10n)) {
                            await ref
                                .read(customFieldsRepositoryProvider)
                                .deleteField(f.id);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

Future<bool> _confirmDeleteField(
  BuildContext context,
  AppLocalizations l10n,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.customFieldsDeleteFieldTitle),
      content: Text(l10n.customFieldsSoftDeleteMessage),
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
