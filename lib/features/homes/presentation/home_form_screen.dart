import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../../app/constants/app_constants.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/pickers.dart';
import '../data/homes_repository.dart';

class HomeFormScreen extends ConsumerStatefulWidget {
  const HomeFormScreen({super.key, this.homeId});

  final String? homeId;

  @override
  ConsumerState<HomeFormScreen> createState() => _HomeFormScreenState();
}

class _HomeFormScreenState extends ConsumerState<HomeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _address = TextEditingController();
  String? _icon;
  String? _color;
  bool _loading = true;
  bool _saving = false;

  bool get _isEdit => widget.homeId != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_isEdit) {
      final home =
          await ref.read(homesRepositoryProvider).findById(widget.homeId!);
      if (home != null) {
        _name.text = home.name;
        _description.text = home.description ?? '';
        _address.text = home.addressOptional ?? '';
        _icon = home.icon;
        _color = home.color;
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref.read(homesRepositoryProvider).save(
            id: widget.homeId,
            name: _name.text,
            description: _description.text,
            address: _address.text,
            icon: _icon,
            color: _color,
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
          title: Text(_isEdit ? l10n.homesEditHome : l10n.homesNewHome)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(AppConstants.spacingM),
                children: [
                  TextFormField(
                    controller: _name,
                    decoration: InputDecoration(labelText: l10n.homesNameLabel),
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? l10n.homesNameRequired
                        : null,
                  ),
                  const SizedBox(height: AppConstants.spacingM),
                  TextFormField(
                    controller: _description,
                    decoration:
                        InputDecoration(labelText: l10n.homesDescriptionLabel),
                    maxLines: 2,
                  ),
                  const SizedBox(height: AppConstants.spacingM),
                  TextFormField(
                    controller: _address,
                    decoration:
                        InputDecoration(labelText: l10n.homesAddressLabel),
                  ),
                  const SizedBox(height: AppConstants.spacingL),
                  IconPicker(
                    value: _icon,
                    onChanged: (v) => setState(() => _icon = v),
                  ),
                  const SizedBox(height: AppConstants.spacingL),
                  SimpleColorPicker(
                    value: _color,
                    onChanged: (c) => setState(() => _color = c),
                  ),
                  const SizedBox(height: AppConstants.spacingXl),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.save),
                    label: Text(
                        _isEdit ? l10n.homesSaveChanges : l10n.homesCreateHome),
                  ),
                ],
              ),
            ),
    );
  }
}
