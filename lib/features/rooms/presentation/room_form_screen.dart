import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../../app/constants/app_constants.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/pickers.dart';
import '../data/rooms_repository.dart';

class RoomFormScreen extends ConsumerStatefulWidget {
  const RoomFormScreen({super.key, required this.homeId, this.roomId});

  final String homeId;
  final String? roomId;

  @override
  ConsumerState<RoomFormScreen> createState() => _RoomFormScreenState();
}

class _RoomFormScreenState extends ConsumerState<RoomFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _floor = TextEditingController();
  String? _icon;
  String? _color;
  bool _loading = true;
  bool _saving = false;

  bool get _isEdit => widget.roomId != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_isEdit) {
      final room =
          await ref.read(roomsRepositoryProvider).findById(widget.roomId!);
      if (room != null) {
        _name.text = room.name;
        _description.text = room.description ?? '';
        _icon = room.icon;
        _color = room.color;
        _floor.text = room.floorOptional ?? '';
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _floor.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref.read(roomsRepositoryProvider).save(
            id: widget.roomId,
            homeId: widget.homeId,
            name: _name.text,
            description: _description.text,
            icon: _icon,
            color: _color,
            floor: _floor.text,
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
        title: Text(_isEdit ? l10n.roomsEditTitle : l10n.roomsNewTitle),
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
                    decoration: InputDecoration(labelText: l10n.roomsNameLabel),
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? l10n.roomsNameRequired
                        : null,
                  ),
                  const SizedBox(height: AppConstants.spacingM),
                  TextFormField(
                    controller: _description,
                    decoration:
                        InputDecoration(labelText: l10n.roomsDescriptionLabel),
                    maxLines: 2,
                  ),
                  const SizedBox(height: AppConstants.spacingM),
                  TextFormField(
                    controller: _floor,
                    decoration: InputDecoration(labelText: l10n.roomsFloorLabel),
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
                    label:
                        Text(_isEdit ? l10n.commonSave : l10n.roomsCreateRoom),
                  ),
                ],
              ),
            ),
    );
  }
}
