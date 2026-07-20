import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'constants/app_constants.dart';
import 'locale/locale_controller.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';
import 'widgets/startup_splash.dart';
import '../core/services/providers.dart';
import '../features/backup/data/backup_scheduler.dart';
import '../features/backup/data/session_password.dart';
import '../features/backup/presentation/automatic_backup_actions.dart';
import '../features/security/application/auth_controller.dart';
import '../features/security/presentation/widgets/security_gate.dart';
import '../features/vehicles/vehicle_notification_sync.dart';
import '../l10n/gen/app_localizations.dart';

class HomeVaultApp extends ConsumerStatefulWidget {
  const HomeVaultApp({super.key});

  @override
  ConsumerState<HomeVaultApp> createState() => _HomeVaultAppState();
}

class _HomeVaultAppState extends ConsumerState<HomeVaultApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // In-session automatic backups: when the app is paused/backgrounded and the
    // user has unlocked backups this session, create a snapshot. This never
    // runs while the app is fully closed (the password is never persisted).
    if (state == AppLifecycleState.paused) {
      final password = ref.read(sessionPasswordProvider);
      maybeRunAutomaticBackup(ref, sessionPassword: password).then((didRun) {
        // If no session password was set, fall back to the securely stored key
        // so in-session auto-backup still works without the password.
        if (!didRun) maybeRunStoredKeyBackup(ref);
      });
      // Record pause time for auto-lock. Never runs biometric prompts here.
      ref.read(authControllerProvider.notifier).handlePause();
    } else if (state == AppLifecycleState.resumed) {
      // Decide whether the session must re-lock based on background duration,
      // THEN only auto-sync if the app is not (re)locked. A locked app must not
      // use the backup key for Drive sync.
      ref
          .read(authControllerProvider.notifier)
          .handleResume()
          .then((_) {
        final locked = ref.read(authControllerProvider).isLocked;
        if (!locked) {
          // Opportunistic publisher auto-sync (no-op unless enabled + key stored
          // + pending changes). Fire-and-forget; never throws.
          runAutoSyncNow(ref);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeControllerProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
      builder: (context, child) => VehicleNotificationSync(
        child: StartupSplash(
          child: SecurityGate(child: child ?? const SizedBox.shrink()),
        ),
      ),
    );
  }
}
