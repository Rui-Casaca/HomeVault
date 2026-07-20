import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../../app/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/models/enums.dart';
import '../../vehicles/vehicle_l10n.dart';
import '../../vehicles/vehicle_seed.dart';

/// Holds the in-progress value for a single custom field while editing an item.
class CustomFieldEntry {
  CustomFieldEntry(this.field, {CustomFieldValue? existing})
      : valueId = existing?.id {
    final type = CustomFieldType.fromValue(field.fieldType);
    switch (type) {
      case CustomFieldType.boolean:
        boolValue = existing?.valueText == 'true' ||
            (existing == null && field.defaultValue == 'true');
        break;
      case CustomFieldType.date:
        dateValue = existing?.valueDate;
        break;
      case CustomFieldType.integer:
      case CustomFieldType.decimal:
      case CustomFieldType.currency:
        final number = existing?.valueNumber;
        textController = TextEditingController(
            text: number?.toString() ?? field.defaultValue ?? '');
        break;
      case CustomFieldType.multiSelect:
        if (existing?.valueJson != null) {
          final decoded = jsonDecode(existing!.valueJson!);
          if (decoded is List) {
            multiValues.addAll(decoded.map((e) => e.toString()));
          }
        }
        break;
      case CustomFieldType.singleSelect:
        singleValue = existing?.valueText ?? field.defaultValue;
        break;
      default:
        textController = TextEditingController(
            text: existing?.valueText ?? field.defaultValue ?? '');
    }
  }

  final CustomField field;
  final String? valueId;

  TextEditingController? textController;
  bool boolValue = false;
  DateTime? dateValue;
  String? singleValue;
  final Set<String> multiValues = {};

  CustomFieldType get type => CustomFieldType.fromValue(field.fieldType);

  List<String> get options {
    if (field.optionsJson == null) return const [];
    final decoded = jsonDecode(field.optionsJson!);
    return decoded is List ? decoded.map((e) => e.toString()).toList() : const [];
  }

  bool get isEmpty {
    switch (type) {
      case CustomFieldType.boolean:
        return false;
      case CustomFieldType.date:
        return dateValue == null;
      case CustomFieldType.singleSelect:
        return singleValue == null || singleValue!.isEmpty;
      case CustomFieldType.multiSelect:
        return multiValues.isEmpty;
      default:
        return (textController?.text.trim() ?? '').isEmpty;
    }
  }

  void dispose() => textController?.dispose();
}

/// Manages a set of [CustomFieldEntry] objects for the item form.
class CustomFieldsController {
  final List<CustomFieldEntry> entries = [];
  AppLocalizations? _l10n;

  void setLocalizations(AppLocalizations l10n) => _l10n = l10n;

  void load(List<CustomField> fields, List<CustomFieldValue> values) {
    dispose();
    entries.clear();
    for (final field in fields) {
      final existing =
          values.where((v) => v.customFieldId == field.id).firstOrNull;
      entries.add(CustomFieldEntry(field, existing: existing));
    }
  }

  /// Returns an error message if a required field is empty, otherwise null.
  String? validate() {
    for (final e in entries) {
      if (e.field.isRequired && e.isEmpty) {
        final name = _l10n == null
            ? e.field.name
            : localizedVehicleFieldName(_l10n!, e.field.id, e.field.name);
        return _l10n?.customFieldsRequiredError(name) ?? name;
      }
    }
    return null;
  }

  void dispose() {
    for (final e in entries) {
      e.dispose();
    }
  }
}

/// Maps an entry to the storage columns based on its field type.
class PersistableFieldValue {
  PersistableFieldValue({
    this.valueText,
    this.valueNumber,
    this.valueDate,
    this.valueJson,
  });

  final String? valueText;
  final double? valueNumber;
  final DateTime? valueDate;
  final String? valueJson;

  factory PersistableFieldValue.from(CustomFieldEntry e) {
    switch (e.type) {
      case CustomFieldType.boolean:
        return PersistableFieldValue(valueText: e.boolValue ? 'true' : 'false');
      case CustomFieldType.date:
        return PersistableFieldValue(valueDate: e.dateValue);
      case CustomFieldType.integer:
      case CustomFieldType.decimal:
      case CustomFieldType.currency:
        return PersistableFieldValue(
            valueNumber: double.tryParse(e.textController?.text.trim() ?? ''));
      case CustomFieldType.singleSelect:
        return PersistableFieldValue(valueText: e.singleValue);
      case CustomFieldType.multiSelect:
        return PersistableFieldValue(
            valueJson: jsonEncode(e.multiValues.toList()));
      default:
        return PersistableFieldValue(
            valueText: e.textController?.text.trim());
    }
  }
}

/// Renders the dynamic input controls for all custom fields.
class DynamicCustomFields extends StatefulWidget {
  const DynamicCustomFields({super.key, required this.controller});

  final CustomFieldsController controller;

  @override
  State<DynamicCustomFields> createState() => _DynamicCustomFieldsState();
}

class _DynamicCustomFieldsState extends State<DynamicCustomFields> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    widget.controller.setLocalizations(l10n);
    final entries = widget.controller.entries;
    if (entries.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final entry in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
            child: _buildInput(context, entry, l10n),
          ),
      ],
    );
  }

  Widget _buildInput(
    BuildContext context,
    CustomFieldEntry e,
    AppLocalizations l10n,
  ) {
    final fieldName =
        localizedVehicleFieldName(l10n, e.field.id, e.field.name);
    final label = e.field.isRequired
        ? l10n.customFieldsRequiredFieldLabel(fieldName)
        : fieldName;
    switch (e.type) {
      case CustomFieldType.longText:
        return TextField(
          controller: e.textController,
          decoration: InputDecoration(labelText: label),
          maxLines: 3,
        );
      case CustomFieldType.integer:
        return TextField(
          controller: e.textController,
          decoration: InputDecoration(labelText: label),
          keyboardType: TextInputType.number,
        );
      case CustomFieldType.decimal:
      case CustomFieldType.currency:
      case CustomFieldType.weight:
        return TextField(
          controller: e.textController,
          decoration: InputDecoration(labelText: label),
          keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
        );
      case CustomFieldType.boolean:
        return SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(label),
          value: e.boolValue,
          onChanged: (v) => setState(() => e.boolValue = v),
        );
      case CustomFieldType.date:
        return InputDecorator(
          decoration: InputDecoration(labelText: label),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppDateUtils.formatDate(e.dateValue)),
              TextButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: e.dateValue ?? DateTime.now(),
                    firstDate: DateTime(1900),
                    lastDate: DateTime(2200),
                  );
                  if (picked != null) setState(() => e.dateValue = picked);
                },
                child: Text(l10n.customFieldsPickDate),
              ),
            ],
          ),
        );
      case CustomFieldType.singleSelect:
        final isFuel = e.field.id == VehicleSeed.fieldFuel;
        String optionLabel(String o) =>
            isFuel ? localizedVehicleFuelOption(l10n, o) : o;
        return DropdownButtonFormField<String>(
          initialValue: e.options.contains(e.singleValue) ? e.singleValue : null,
          decoration: InputDecoration(labelText: label),
          items: e.options
              .map((o) =>
                  DropdownMenuItem(value: o, child: Text(optionLabel(o))))
              .toList(),
          onChanged: (v) => setState(() => e.singleValue = v),
        );
      case CustomFieldType.multiSelect:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelLarge),
            Wrap(
              spacing: 8,
              children: e.options.map((o) {
                final selected = e.multiValues.contains(o);
                return FilterChip(
                  label: Text(o),
                  selected: selected,
                  onSelected: (s) => setState(() {
                    if (s) {
                      e.multiValues.add(o);
                    } else {
                      e.multiValues.remove(o);
                    }
                  }),
                );
              }).toList(),
            ),
          ],
        );
      default:
        return TextField(
          controller: e.textController,
          decoration: InputDecoration(labelText: label),
        );
    }
  }
}
