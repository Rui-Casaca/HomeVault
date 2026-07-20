import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/auth_controller.dart';
import '../lock_screen.dart';

/// Wraps the app's router output. Shows the protected [child] normally, but
/// overlays an opaque [LockScreen] when the session is locked, and a neutral
/// splash while the auth state is still initializing. Using an overlay (rather
/// than go_router redirects) keeps router state intact and avoids redirect
/// loops.
class SecurityGate extends ConsumerWidget {
  const SecurityGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(authControllerProvider).status;
    return Stack(
      children: [
        child,
        if (status == AuthStatus.locked)
          const Positioned.fill(child: LockScreen())
        else if (status == AuthStatus.initializing)
          const Positioned.fill(child: _SplashGate()),
      ],
    );
  }
}

class _SplashGate extends StatelessWidget {
  const _SplashGate();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      child: const Center(child: CircularProgressIndicator()),
    );
  }
}
