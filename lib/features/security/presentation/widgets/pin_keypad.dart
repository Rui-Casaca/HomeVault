import 'package:flutter/material.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../../../app/constants/app_constants.dart';
import '../../data/pin_service.dart';

/// A numeric PIN entry pad with a dot indicator and an OK action. Stateless
/// about *what* the PIN protects — callers handle verification via [onSubmit].
class PinKeypad extends StatefulWidget {
  const PinKeypad({
    super.key,
    required this.onSubmit,
    this.title,
    this.subtitle,
    this.errorText,
    this.enabled = true,
    this.showBiometric = false,
    this.onBiometric,
    this.clearSignal = 0,
    this.submitLabel,
  });

  final String? title;
  final String? subtitle;
  final String? errorText;
  final bool enabled;
  final bool showBiometric;
  final VoidCallback? onBiometric;
  final ValueChanged<String> onSubmit;
  final String? submitLabel;

  /// Increment this from the parent to clear the current entry (e.g. after a
  /// wrong PIN).
  final int clearSignal;

  @override
  State<PinKeypad> createState() => _PinKeypadState();
}

class _PinKeypadState extends State<PinKeypad> {
  String _value = '';

  @override
  void didUpdateWidget(PinKeypad oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clearSignal != widget.clearSignal) {
      setState(() => _value = '');
    }
  }

  void _press(String digit) {
    if (!widget.enabled) return;
    if (_value.length >= PinPolicy.maxLength) return;
    setState(() => _value += digit);
  }

  void _backspace() {
    if (_value.isEmpty) return;
    setState(() => _value = _value.substring(0, _value.length - 1));
  }

  void _submit() {
    if (_value.length < PinPolicy.minLength) return;
    widget.onSubmit(_value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final canSubmit = widget.enabled && _value.length >= PinPolicy.minLength;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.title != null)
          Text(widget.title!, style: theme.textTheme.titleLarge),
        if (widget.subtitle != null) ...[
          const SizedBox(height: AppConstants.spacingS),
          Text(widget.subtitle!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
        const SizedBox(height: AppConstants.spacingL),
        _Dots(length: _value.length),
        const SizedBox(height: AppConstants.spacingS),
        SizedBox(
          height: 24,
          child: widget.errorText != null
              ? Text(widget.errorText!,
                  style: TextStyle(color: theme.colorScheme.error))
              : null,
        ),
        const SizedBox(height: AppConstants.spacingS),
        _Keypad(
          enabled: widget.enabled,
          onDigit: _press,
          onBackspace: _backspace,
          showBiometric: widget.showBiometric,
          onBiometric: widget.onBiometric,
        ),
        const SizedBox(height: AppConstants.spacingM),
        FilledButton(
          onPressed: canSubmit ? _submit : null,
          child: Text(widget.submitLabel ?? l10n.securityUnlock),
        ),
      ],
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.length});
  final int length;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        length.clamp(0, PinPolicy.maxLength),
        (_) => Container(
          width: 14,
          height: 14,
          margin: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({
    required this.enabled,
    required this.onDigit,
    required this.onBackspace,
    required this.showBiometric,
    required this.onBiometric,
  });

  final bool enabled;
  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final bool showBiometric;
  final VoidCallback? onBiometric;

  @override
  Widget build(BuildContext context) {
    Widget digit(String d) => _KeyButton(
          label: d,
          onTap: enabled ? () => onDigit(d) : null,
        );

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 280),
      child: Column(
        children: [
          Row(children: [digit('1'), digit('2'), digit('3')]),
          Row(children: [digit('4'), digit('5'), digit('6')]),
          Row(children: [digit('7'), digit('8'), digit('9')]),
          Row(children: [
            showBiometric
                ? _KeyButton(
                    icon: Icons.fingerprint,
                    onTap: enabled ? onBiometric : null,
                  )
                : const Expanded(child: SizedBox()),
            digit('0'),
            _KeyButton(
              icon: Icons.backspace_outlined,
              onTap: enabled ? onBackspace : null,
            ),
          ]),
        ],
      ),
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({this.label, this.icon, this.onTap});

  final String? label;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingS),
        child: AspectRatio(
          aspectRatio: 1.6,
          child: Material(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppConstants.radius),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppConstants.radius),
              onTap: onTap,
              child: Center(
                child: icon != null
                    ? Icon(icon, color: theme.colorScheme.onSurface)
                    : Text(label ?? '',
                        style: theme.textTheme.headlineSmall),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
