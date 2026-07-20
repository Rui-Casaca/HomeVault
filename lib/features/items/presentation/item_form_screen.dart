import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:homevault/l10n/gen/app_localizations.dart';
import '../../../app/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/models/enums_l10n.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/pickers.dart';
import '../../categories/data/categories_repository.dart';
import '../../custom_fields/data/custom_fields_repository.dart';
import '../../custom_fields/presentation/custom_field_input.dart';
import '../../homes/data/homes_repository.dart';
import '../../rooms/data/rooms_repository.dart';
import '../../../shared/l10n/seed_l10n.dart';
import '../data/items_repository.dart';

class ItemFormScreen extends ConsumerStatefulWidget {
  const ItemFormScreen({super.key, this.itemId, this.homeId, this.roomId});

  final String? itemId;
  final String? homeId;
  final String? roomId;

  @override
  ConsumerState<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends ConsumerState<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _brand = TextEditingController();
  final _model = TextEditingController();
  final _serial = TextEditingController();
  final _barcode = TextEditingController();
  final _quantity = TextEditingController(text: '1');
  final _purchasePrice = TextEditingController();
  final _estimatedValue = TextEditingController();
  final _notes = TextEditingController();

  String? _homeId;
  String? _roomId;
  String? _categoryId;
  String? _subcategoryId;
  String? _condition;
  String? _material;
  String? _icon;
  String? _color;
  DateTime? _purchaseDate;
  DateTime? _warrantyUntil;

  final _customFields = CustomFieldsController();
  bool _loading = true;
  bool _saving = false;

  bool get _isEdit => widget.itemId != null;

  @override
  void initState() {
    super.initState();
    _homeId = widget.homeId;
    _roomId = widget.roomId;
    _load();
  }

  Future<void> _load() async {
    if (_isEdit) {
      final item =
          await ref.read(itemsRepositoryProvider).findById(widget.itemId!);
      if (item != null) {
        _name.text = item.name;
        _description.text = item.description ?? '';
        _brand.text = item.brand ?? '';
        _model.text = item.model ?? '';
        _serial.text = item.serialNumber ?? '';
        _barcode.text = item.barcode ?? '';
        _quantity.text = item.quantity.toString();
        _purchasePrice.text = item.purchasePrice?.toString() ?? '';
        _estimatedValue.text = item.estimatedValue?.toString() ?? '';
        _notes.text = item.notes ?? '';
        _homeId = item.homeId;
        _roomId = item.roomId;
        _categoryId = item.categoryId;
        _subcategoryId = item.subcategoryId;
        _condition = item.condition;
        _material = item.material;
        _icon = item.icon;
        _color = item.color;
        _purchaseDate = item.purchaseDate;
        _warrantyUntil = item.warrantyUntil;
      }
    }
    await _reloadCustomFields();
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _reloadCustomFields() async {
    final repo = ref.read(customFieldsRepositoryProvider);
    final fields = await repo.applicableForItem(
      itemId: widget.itemId ?? '',
      categoryId: _categoryId,
      subcategoryId: _subcategoryId,
    );
    final values =
        _isEdit ? await repo.valuesForItem(widget.itemId!) : <CustomFieldValue>[];
    _customFields.load(fields, values);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _brand.dispose();
    _model.dispose();
    _serial.dispose();
    _barcode.dispose();
    _quantity.dispose();
    _purchasePrice.dispose();
    _estimatedValue.dispose();
    _notes.dispose();
    _customFields.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) return;
    if (_homeId == null || _roomId == null) {
      showError(context, l10n.itemsHomeAndRoomRequired);
      return;
    }
    final fieldError = _customFields.validate();
    if (fieldError != null) {
      showError(context, fieldError);
      return;
    }

    setState(() => _saving = true);
    try {
      final repo = ref.read(itemsRepositoryProvider);
      final id = await repo.save(
        id: widget.itemId,
        homeId: _homeId!,
        roomId: _roomId!,
        categoryId: _categoryId,
        subcategoryId: _subcategoryId,
        name: _name.text,
        description: _description.text,
        brand: _brand.text,
        model: _model.text,
        serialNumber: _serial.text,
        barcode: _barcode.text,
        quantity: int.tryParse(_quantity.text.trim()) ?? 1,
        condition: _condition,
        material: _material,
        icon: _icon,
        color: _color,
        purchaseDate: _purchaseDate,
        purchasePrice: double.tryParse(_purchasePrice.text.trim()),
        estimatedValue: double.tryParse(_estimatedValue.text.trim()),
        warrantyUntil: _warrantyUntil,
        notes: _notes.text,
      );

      final fieldsRepo = ref.read(customFieldsRepositoryProvider);
      for (final entry in _customFields.entries) {
        final mapped = PersistableFieldValue.from(entry);
        await fieldsRepo.saveValue(
          id: entry.valueId,
          itemId: id,
          customFieldId: entry.field.id,
          valueText: mapped.valueText,
          valueNumber: mapped.valueNumber,
          valueDate: mapped.valueDate,
          valueJson: mapped.valueJson,
        );
      }
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _scanBarcode() async {
    final value = await context.push<String>('/scanner?mode=barcode');
    if (value != null && value.isNotEmpty && mounted) {
      setState(() => _barcode.text = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final homes = ref.watch(homesListProvider).value ?? const <Home>[];
    final rooms = _homeId == null
        ? const <Room>[]
        : ref.watch(roomsByHomeProvider(_homeId!)).value ?? const <Room>[];
    final categories =
        ref.watch(categoriesListProvider).value ?? const <Category>[];
    final subcategories = _categoryId == null
        ? const <Subcategory>[]
        : ref.watch(subcategoriesProvider(_categoryId!)).value ??
            const <Subcategory>[];

    return Scaffold(
      appBar: AppBar(
          title: Text(_isEdit ? l10n.itemsEditTitle : l10n.itemsNewTitle)),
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
                        InputDecoration(labelText: l10n.itemsNameRequiredLabel),
                    textCapitalization: TextCapitalization.sentences,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? l10n.itemsNameRequiredError
                        : null,
                  ),
                  const SizedBox(height: AppConstants.spacingM),
                  _dropdown<String>(
                    label: l10n.itemsHomeRequiredLabel,
                    value: homes.any((h) => h.id == _homeId) ? _homeId : null,
                    items: [
                      for (final h in homes)
                        DropdownMenuItem(value: h.id, child: Text(h.name)),
                    ],
                    onChanged: (v) => setState(() {
                      _homeId = v;
                      _roomId = null;
                    }),
                  ),
                  const SizedBox(height: AppConstants.spacingM),
                  _dropdown<String>(
                    label: l10n.itemsRoomRequiredLabel,
                    value: rooms.any((r) => r.id == _roomId) ? _roomId : null,
                    items: [
                      for (final r in rooms)
                        DropdownMenuItem(value: r.id, child: Text(r.name)),
                    ],
                    onChanged: (v) => setState(() => _roomId = v),
                  ),
                  const SizedBox(height: AppConstants.spacingM),
                  _dropdown<String?>(
                    label: l10n.itemsCategoryLabel,
                    value: categories.any((c) => c.id == _categoryId)
                        ? _categoryId
                        : null,
                    items: [
                      DropdownMenuItem(value: null, child: Text(l10n.commonNone)),
                      for (final c in categories)
                        DropdownMenuItem(
                            value: c.id,
                            child: Text(localizedSeedCategoryName(
                                l10n, c.name,
                                isSystemDefault: c.isSystemDefault))),
                    ],
                    onChanged: (v) {
                      setState(() {
                        _categoryId = v;
                        _subcategoryId = null;
                      });
                      _reloadCustomFields();
                    },
                  ),
                  const SizedBox(height: AppConstants.spacingM),
                  _dropdown<String?>(
                    label: l10n.itemsSubcategoryLabel,
                    value: subcategories.any((s) => s.id == _subcategoryId)
                        ? _subcategoryId
                        : null,
                    items: [
                      DropdownMenuItem(value: null, child: Text(l10n.commonNone)),
                      for (final s in subcategories)
                        DropdownMenuItem(
                            value: s.id,
                            child: Text(localizedSeedSubcategoryName(
                                l10n, s.name,
                                isSystemDefault: s.isSystemDefault))),
                    ],
                    onChanged: (v) {
                      setState(() => _subcategoryId = v);
                      _reloadCustomFields();
                    },
                  ),
                  const SizedBox(height: AppConstants.spacingM),
                  TextFormField(
                    controller: _description,
                    decoration:
                        InputDecoration(labelText: l10n.itemsDescriptionLabel),
                    maxLines: 2,
                  ),
                  const SizedBox(height: AppConstants.spacingS),
                  Card(
                    margin: EdgeInsets.zero,
                    child: ExpansionTile(
                      title: Text(l10n.itemsMoreDetailsTitle),
                      childrenPadding:
                          const EdgeInsets.all(AppConstants.spacingM),
                      children: [
                        _text(_brand, l10n.itemsBrandLabel),
                        _text(_model, l10n.itemsModelLabel),
                        _text(_serial, l10n.itemsSerialNumberLabel),
                        Row(
                          children: [
                            Expanded(
                                child: _text(_barcode, l10n.itemsBarcodeLabel)),
                            const SizedBox(width: AppConstants.spacingS),
                            IconButton(
                              icon: const Icon(Icons.qr_code_scanner),
                              tooltip: l10n.itemsScanBarcodeTooltip,
                              onPressed: _scanBarcode,
                            ),
                          ],
                        ),
                        _text(_quantity, l10n.itemsQuantityLabel,
                            keyboard: TextInputType.number),
                        _dropdown<String?>(
                          label: l10n.itemsConditionLabel,
                          value: _condition,
                          items: [
                            DropdownMenuItem(
                                value: null,
                                child: Text(l10n.itemsUnspecified)),
                            for (final c in ItemCondition.values)
                              DropdownMenuItem(
                                  value: c.value,
                                  child: Text(c.localizedLabel(l10n))),
                          ],
                          onChanged: (v) => setState(() => _condition = v),
                        ),
                        const SizedBox(height: AppConstants.spacingM),
                        _dropdown<String?>(
                          label: l10n.materialFieldLabel,
                          value: _material,
                          items: [
                            DropdownMenuItem(
                                value: null,
                                child: Text(l10n.itemsUnspecified)),
                            for (final m in ItemMaterial.values)
                              DropdownMenuItem(
                                  value: m.value,
                                  child: Text(m.localizedLabel(l10n))),
                          ],
                          onChanged: (v) => setState(() => _material = v),
                        ),
                        const SizedBox(height: AppConstants.spacingM),
                        _dateField(l10n, l10n.itemsPurchaseDateLabel,
                            _purchaseDate, (d) => setState(() => _purchaseDate = d)),
                        const SizedBox(height: AppConstants.spacingM),
                        _text(_purchasePrice, l10n.itemsPurchasePriceLabel,
                            keyboard: const TextInputType.numberWithOptions(
                                decimal: true)),
                        _text(_estimatedValue, l10n.itemsEstimatedValueLabel,
                            keyboard: const TextInputType.numberWithOptions(
                                decimal: true)),
                        _dateField(l10n, l10n.itemsWarrantyUntilLabel,
                            _warrantyUntil, (d) => setState(() => _warrantyUntil = d)),
                        const SizedBox(height: AppConstants.spacingM),
                        _text(_notes, l10n.itemsNotesLabel, maxLines: 3),
                        const SizedBox(height: AppConstants.spacingS),
                        IconPicker(
                          value: _icon,
                          onChanged: (v) => setState(() => _icon = v),
                        ),
                        const SizedBox(height: AppConstants.spacingL),
                        SimpleColorPicker(
                          value: _color,
                          onChanged: (c) => setState(() => _color = c),
                        ),
                      ],
                    ),
                  ),
                  if (_customFields.entries.isNotEmpty) ...[
                    const SizedBox(height: AppConstants.spacingL),
                    Text(l10n.itemsCustomFieldsTitle,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: AppConstants.spacingM),
                    DynamicCustomFields(controller: _customFields),
                  ],
                  const SizedBox(height: AppConstants.spacingL),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.save),
                    label: Text(_isEdit
                        ? l10n.itemsSaveChanges
                        : l10n.itemsCreateItem),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _text(TextEditingController c, String label,
      {TextInputType? keyboard, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
      child: TextFormField(
        controller: c,
        decoration: InputDecoration(labelText: label),
        keyboardType: keyboard,
        maxLines: maxLines,
      ),
    );
  }

  Widget _dropdown<T>({
    required String label,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: items,
      onChanged: onChanged,
    );
  }

  Widget _dateField(AppLocalizations l10n, String label, DateTime? value,
      ValueChanged<DateTime?> onChanged) {
    return InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(AppDateUtils.formatDate(value)),
          Row(
            children: [
              if (value != null)
                IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  tooltip: l10n.commonRemove,
                  onPressed: () => onChanged(null),
                ),
              TextButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: value ?? DateTime.now(),
                    firstDate: DateTime(1900),
                    lastDate: DateTime(2200),
                  );
                  if (picked != null) onChanged(picked);
                },
                child: Text(l10n.itemsPickDate),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
