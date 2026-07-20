import 'package:flutter/material.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

/// Prompts for a backup password. When [confirm] is true, the user must type
/// the password twice (used when creating a new backup). Returns the password,
/// or null if cancelled.
Future<String?> promptBackupPassword(
  BuildContext context, {
  required String title,
  String? message,
  bool confirm = false,
  String? initialValue,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _PasswordDialog(
      title: title,
      message: message,
      confirm: confirm,
      initialValue: initialValue,
    ),
  );
}

class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog({
    required this.title,
    required this.confirm,
    this.message,
    this.initialValue,
  });

  final String title;
  final String? message;
  final bool confirm;
  final String? initialValue;

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  late final TextEditingController _password =
      TextEditingController(text: widget.initialValue ?? '');
  final TextEditingController _repeat = TextEditingController();
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _repeat.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    final value = _password.text;
    if (value.length < 6) {
      setState(() => _error = l10n.backupPasswordMinLengthError);
      return;
    }
    if (widget.confirm && value != _repeat.text) {
      setState(() => _error = l10n.backupPasswordsDoNotMatch);
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      // Scrollable so the (re)enter-password fields stay reachable above the
      // action buttons when the on-screen keyboard reduces available height.
      scrollable: true,
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.message != null) ...[
            Text(widget.message!,
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _password,
            obscureText: _obscure,
            autofocus: true,
            decoration: InputDecoration(
              labelText: l10n.backupPasswordLabel,
              suffixIcon: IconButton(
                icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            onSubmitted: (_) => widget.confirm ? null : _submit(),
          ),
          if (widget.confirm) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _repeat,
              obscureText: _obscure,
              decoration: InputDecoration(labelText: l10n.backupRepeatPasswordLabel),
              onSubmitted: (_) => _submit(),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.commonContinue)),
      ],
    );
  }
}
