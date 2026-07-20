import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../../app/constants/app_constants.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/models/enums_l10n.dart';
import '../../../shared/widgets/dialogs.dart';
import '../data/custom_fields_repository.dart';

/// Field types that require a configurable option list.
bool _typeNeedsOptions(CustomFieldType type) =>
    type == CustomFieldType.singleSelect ||
    type == CustomFieldType.multiSelect;

class CustomFieldFormScreen extends ConsumerStatefulWidget {
  const CustomFieldFormScreen({
    super.key,
    required this.scope,
    required this.scopeId,
    this.fieldId,
  });

  final String scope;
  final String scopeId;
  final String? fieldId;

  @override
  ConsumerState<CustomFieldFormScreen> createState() =>
      _CustomFieldFormScreenState();
}

class _CustomFieldFormScreenState extends ConsumerState<CustomFieldFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _defaultValue = TextEditingController();
  final _options = TextEditingController();
  final _sortOrder = TextEditingController(text: '0');
  CustomFieldType _type = CustomFieldType.text;
  bool _required = false;
  bool _loading = true;
  bool _saving = false;

  bool get _isEdit => widget.fieldId != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_isEdit) {
      final f = await ref
          .read(customFieldsRepositoryProvider)
          .findFieldById(widget.fieldId!);
      if (f != null) {
        _name.text = f.name;
        _type = CustomFieldType.fromValue(f.fieldType);
        _required = f.isRequired;
        _defaultValue.text = f.defaultValue ?? '';
        _sortOrder.text = f.sortOrder.toString();
        if (f.optionsJson != null) {
          final decoded = jsonDecode(f.optionsJson!);
          if (decoded is List) _options.text = decoded.join(', ');
        }
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _name.dispose();
    _defaultValue.dispose();
    _options.dispose();
    _sortOrder.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      String? optionsJson;
      if (_typeNeedsOptions(_type)) {
        final opts = _options.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
        optionsJson = jsonEncode(opts);
      }
      await ref.read(customFieldsRepositoryProvider).saveField(
            id: widget.fieldId,
            scope: CustomFieldScope.fromValue(widget.scope),
            scopeId: widget.scopeId,
            name: _name.text,
            type: _type,
            isRequired: _required,
            defaultValue: _defaultValue.text,
            optionsJson: optionsJson,
            sortOrder: int.tryParse(_sortOrder.text.trim()) ?? 0,
          );
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit
            ? l10n.customFieldsEditFieldTitle
            : l10n.customFieldsNewFieldTitle),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(AppConstants.spacingM),
                children: [
                  TextFormField(
                    controller: _name,
                    decoration:
                        InputDecoration(labelText: l10n.customFieldsNameLabel),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? l10n.customFieldsNameRequired
                        : null,
                  ),
                  const SizedBox(height: AppConstants.spacingM),
                  DropdownButtonFormField<CustomFieldType>(
                    initialValue: _type,
                    decoration:
                        InputDecoration(labelText: l10n.customFieldsTypeLabel),
                    items: CustomFieldType.values
                        .map((t) => DropdownMenuItem(
                            value: t, child: Text(t.localizedLabel(l10n))))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _type = v ?? CustomFieldType.text),
                  ),
                  if (_typeNeedsOptions(_type)) ...[
                    const SizedBox(height: AppConstants.spacingM),
                    TextFormField(
                      controller: _options,
                      decoration: InputDecoration(
                        labelText: l10n.customFieldsOptionsLabel,
                        hintText: l10n.customFieldsOptionsHint,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppConstants.spacingM),
                  TextFormField(
                    controller: _defaultValue,
                    decoration:
                        InputDecoration(labelText: l10n.customFieldsDefaultValueLabel),
                  ),
                  const SizedBox(height: AppConstants.spacingM),
                  TextFormField(
                    controller: _sortOrder,
                    decoration: InputDecoration(
                        labelText: l10n.customFieldsSortOrderLabel),
                    keyboardType: TextInputType.number,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.customFieldsRequiredSwitch),
                    value: _required,
                    onChanged: (v) => setState(() => _required = v),
                  ),
                  const SizedBox(height: AppConstants.spacingL),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: const Icon(Icons.save),
                    label: Text(_isEdit
                        ? l10n.commonSave
                        : l10n.customFieldsCreateField),
                  ),
                ],
              ),
            ),
    );
  }
}
