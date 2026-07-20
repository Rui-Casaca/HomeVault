import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:homevault/l10n/gen/app_localizations.dart';
import '../../../app/constants/app_constants.dart';
import '../../../app/currency/currency_controller.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/models/enums_l10n.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../custom_fields/data/custom_fields_repository.dart';
import '../../vehicles/vehicle_l10n.dart';
import '../../vehicles/vehicle_seed.dart';
import '../data/items_repository.dart';
import 'widgets/item_attachment_section.dart';
import 'widgets/item_photos_section.dart';

class ItemDetailScreen extends ConsumerWidget {
  const ItemDetailScreen({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final currency = ref.watch(currencyFormatProvider);
    String money(double? value) =>
        value == null ? '—' : currency.format(value);
    final item = ref.watch(itemByIdProvider(itemId));
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.itemsDetailTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_2),
            tooltip: l10n.itemsQrTitle,
            onPressed: () => context.push(
                '/qr?title=${Uri.encodeComponent(l10n.itemsQrTitle)}&data=${Uri.encodeComponent(AppConstants.itemQrValue(itemId))}'),
          ),
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: l10n.itemsFieldsTitle,
            onPressed: () => context.push(
                '/custom-fields?scope=${CustomFieldScope.item.value}&scopeId=$itemId&title=${Uri.encodeComponent(l10n.itemsFieldsTitle)}'),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: l10n.commonEdit,
            onPressed: () => context.push('/item-form?itemId=$itemId'),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: l10n.commonDelete,
            onPressed: () async {
              if (await _confirmDelete(context, l10n, l10n.itemsItemTarget)) {
                await ref.read(itemsRepositoryProvider).delete(itemId);
                if (context.mounted) context.pop();
              }
            },
          ),
        ],
      ),
      body: AsyncValueView(
        value: item,
        data: (it) {
          if (it == null || it.deletedAt != null) {
            return EmptyState(title: l10n.itemsNotFound);
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(it.name, style: Theme.of(context).textTheme.headlineSmall),
              if (it.description != null) ...[
                const SizedBox(height: 8),
                Text(it.description!),
              ],
              const SizedBox(height: 16),
              _row(l10n.itemsQuantityLabel, it.quantity.toString()),
              _row(
                l10n.itemsConditionLabel,
                ItemCondition.fromValue(it.condition)?.localizedLabel(l10n) ??
                    '—',
              ),
              _row(
                l10n.materialFieldLabel,
                ItemMaterial.fromValue(it.material)?.localizedLabel(l10n) ??
                    '—',
              ),
              _row(l10n.itemsBrandLabel, it.brand ?? '—'),
              _row(l10n.itemsModelLabel, it.model ?? '—'),
              _row(l10n.itemsSerialNumberLabel, it.serialNumber ?? '—'),
              _row(l10n.itemsBarcodeLabel, it.barcode ?? '—'),
              _row(l10n.itemsPurchaseDateLabel,
                  AppDateUtils.formatDate(it.purchaseDate)),
              _row(l10n.itemsPurchasePriceLabel, money(it.purchasePrice)),
              _row(l10n.itemsEstimatedValueLabel, money(it.estimatedValue)),
              _row(l10n.itemsTotalEstimatedLabel,
                  currency.format(itemTotalValue(it))),
              _row(l10n.itemsWarrantyUntilLabel,
                  AppDateUtils.formatDate(it.warrantyUntil)),
              if (it.notes != null) _row(l10n.itemsNotesLabel, it.notes!),
              _row(l10n.itemsQrValueLabel, it.qrCodeValue ?? '—'),
              const Divider(height: 32),
              ItemPhotosSection(itemId: itemId),
              const Divider(height: 32),
              ItemAttachmentSection(itemId: itemId),
              const Divider(height: 32),
              _CustomFieldValues(item: it),
            ],
          );
        },
      ),
    );
  }

  static Future<bool> _confirmDelete(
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

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 140, child: Text(label)),
          Expanded(
              child: Text(value,
                  style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}

class _CustomFieldValues extends ConsumerWidget {
  const _CustomFieldValues({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.watch(customFieldsRepositoryProvider);
    // Re-read when values change.
    ref.watch(itemFieldValuesProvider(item.id));

    return FutureBuilder(
      future: Future.wait([
        repo.applicableForItem(
          itemId: item.id,
          categoryId: item.categoryId,
          subcategoryId: item.subcategoryId,
        ),
        repo.valuesForItem(item.id),
      ]),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final fields = snapshot.data![0] as List<CustomField>;
        final values = snapshot.data![1] as List<CustomFieldValue>;
        if (fields.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.itemsCustomFieldsTitle,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final f in fields)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                        width: 140,
                        child: Text(localizedVehicleFieldName(
                            l10n, f.id, f.name))),
                    Expanded(
                      child: Text(
                        _formatValue(
                          l10n,
                          f,
                          values
                              .where((v) => v.customFieldId == f.id)
                              .firstOrNull,
                        ),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  String _formatValue(
      AppLocalizations l10n, CustomField field, CustomFieldValue? value) {
    if (value == null) return '—';
    final type = CustomFieldType.fromValue(field.fieldType);
    switch (type) {
      case CustomFieldType.boolean:
        return value.valueText == 'true' ? l10n.commonYes : l10n.commonNo;
      case CustomFieldType.date:
        return AppDateUtils.formatDate(value.valueDate);
      case CustomFieldType.integer:
      case CustomFieldType.decimal:
      case CustomFieldType.currency:
      case CustomFieldType.weight:
        return value.valueNumber?.toString() ?? '—';
      case CustomFieldType.multiSelect:
        if (value.valueJson == null) return '—';
        final decoded = jsonDecode(value.valueJson!);
        return decoded is List ? decoded.join(', ') : '—';
      default:
        final text = value.valueText;
        if (text == null || text.isEmpty) return '—';
        if (field.id == VehicleSeed.fieldFuel) {
          return localizedVehicleFuelOption(l10n, text);
        }
        return text;
    }
  }
}
