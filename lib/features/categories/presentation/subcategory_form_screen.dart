import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../../app/constants/app_constants.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/pickers.dart';
import '../data/categories_repository.dart';

class SubcategoryFormScreen extends ConsumerStatefulWidget {
  const SubcategoryFormScreen({
    super.key,
    required this.categoryId,
    this.subcategoryId,
  });

  final String categoryId;
  final String? subcategoryId;

  @override
  ConsumerState<SubcategoryFormScreen> createState() =>
      _SubcategoryFormScreenState();
}

class _SubcategoryFormScreenState extends ConsumerState<SubcategoryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  String? _iconName;
  bool _loading = true;
  bool _saving = false;

  bool get _isEdit => widget.subcategoryId != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_isEdit) {
      final s = await ref
          .read(categoriesRepositoryProvider)
          .findSubcategoryById(widget.subcategoryId!);
      if (s != null) {
        _name.text = s.name;
        _iconName = s.icon;
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref.read(categoriesRepositoryProvider).saveSubcategory(
            id: widget.subcategoryId,
            categoryId: widget.categoryId,
            name: _name.text,
            icon: _iconName,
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
            ? l10n.categoriesEditSubcategoryTitle
            : l10n.categoriesNewSubcategoryTitle),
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
                        InputDecoration(labelText: l10n.categoriesNameLabel),
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? l10n.categoriesNameRequired
                        : null,
                  ),
                  const SizedBox(height: AppConstants.spacingL),
                  IconPicker(
                    value: _iconName,
                    onChanged: (v) => setState(() => _iconName = v),
                  ),
                  const SizedBox(height: AppConstants.spacingXl),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: const Icon(Icons.save),
                    label: Text(_isEdit
                        ? l10n.commonSave
                        : l10n.categoriesCreateSubcategory),
                  ),
                ],
              ),
            ),
    );
  }
}
