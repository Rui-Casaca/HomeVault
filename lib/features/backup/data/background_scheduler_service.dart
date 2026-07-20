import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workmanager/workmanager.dart';

import 'background_backup.dart';
import 'backup_settings.dart';

/// Registers/cancels the OS background backup task based on user settings.
///
/// Keeps all WorkManager calls in one place. Initialization is idempotent and
/// must run once at app start (see `main`).
class BackgroundScheduler {
  BackgroundScheduler();

  bool _initialized = false;

  /// Wires up the background isolate entry point. Safe to call multiple times.
  Future<void> initialize() async {
    if (_initialized) return;
    await Workmanager().initialize(callbackDispatcher);
    _initialized = true;
  }

  /// Reconciles the scheduled background task with current [settings] and
  /// whether a background-enabled key is available ([keyBackgroundReady]).
  ///
  /// Registers the periodic task only when background backups are switched on,
  /// automatic backups are enabled, and a usable background key exists. The job
  /// itself re-checks all of these (fail-safe) before doing any work.
  Future<void> reconcile(
    BackupSettingsData settings, {
    required bool keyBackgroundReady,
  }) async {
    await initialize();
    final shouldRun = settings.autoBackupEnabled &&
        settings.backgroundEnabled &&
        keyBackgroundReady;
    if (!shouldRun) {
      await cancel();
      return;
    }
    await Workmanager().registerPeriodicTask(
      kAutoBackupUniqueName,
      kAutoBackupTaskName,
      frequency: kAutoBackupInterval,
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
      constraints: Constraints(
        networkType:
            settings.unmeteredOnly ? NetworkType.unmetered : NetworkType.notRequired,
        requiresCharging: settings.chargingOnly,
      ),
      backoffPolicy: BackoffPolicy.exponential,
      backoffPolicyDelay: const Duration(minutes: 5),
    );
  }

  /// Cancels any scheduled background backup task.
  Future<void> cancel() async {
    await initialize();
    await Workmanager().cancelByUniqueName(kAutoBackupUniqueName);
  }
}

final backgroundSchedulerProvider =
    Provider<BackgroundScheduler>((ref) => BackgroundScheduler());
