import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:homevault/l10n/gen/app_localizations.dart';
import '../../../app/currency/currency_controller.dart';
import '../../../core/database/app_database.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/models/enums_l10n.dart';
import '../../../shared/widgets/pickers.dart';
import '../data/items_repository.dart';

/// Reusable list tile for an item, used in lists, rooms and search.
class ItemTile extends ConsumerWidget {
  const ItemTile({super.key, required this.item});

  final Item item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final currency = ref.watch(currencyFormatProvider);
    final condition = ItemCondition.fromValue(item.condition);
    final total = itemTotalValue(item);
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colorFromHex(item.color),
          child: Icon(iconFromName(item.icon) ?? Icons.inventory_2_outlined),
        ),
        title: Text(item.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.brand != null || item.model != null)
              Text([item.brand, item.model].whereType<String>().join(' · '),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
            Row(children: [
              if (condition != null)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(condition.localizedLabel(l10n),
                      style: Theme.of(context).textTheme.labelSmall),
                ),
              if (item.quantity > 1) Text('×${item.quantity}  '),
              if (total > 0) Text(currency.format(total)),
            ]),
          ],
        ),
        isThreeLine: item.brand != null || item.model != null,
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/item?itemId=${item.id}'),
      ),
    );
  }
}
