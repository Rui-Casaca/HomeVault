import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../core/widgets/state_widgets.dart';

/// Renders an [AsyncValue] with consistent loading/error handling.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.data,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return value.when(
      data: data,
      loading: () => LoadingState(message: l10n.commonLoading),
      error: (e, _) => ErrorState(message: l10n.commonError),
    );
  }
}
