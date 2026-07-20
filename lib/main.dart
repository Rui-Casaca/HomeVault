import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import 'app/homevault_app.dart';
import 'core/database/pending_restore.dart';
import 'features/backup/data/background_backup.dart';
import 'features/sync/drive/data/drive_config.dart';
import 'features/vehicles/vehicle_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Apply a pending replace-restore (if any) before Drift opens the database.
  await PendingRestore.applyPendingRestoreIfAny();
  // Register the WorkManager background entry point (no task is scheduled until
  // the user enables background backups with a stored key).
  await Workmanager().initialize(callbackDispatcher);
  // Daily safety-net job that keeps vehicle reminder notifications rolling
  // forward even if the app is never reopened. The task itself re-checks the
  // user toggle and is battery-friendly (no network/charging constraints).
  await Workmanager().registerPeriodicTask(
    kVehicleNotifTaskUnique,
    kVehicleNotifTaskName,
    frequency: kVehicleNotifInterval,
    existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
    constraints: Constraints(networkType: NetworkType.notRequired),
  );
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const HomeVaultApp(),
    ),
  );
}
