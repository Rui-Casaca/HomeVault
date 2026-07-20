import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../../../core/database/app_database.dart';
import '../../../core/services/file_storage_service.dart';
import '../../security/data/secure_backup_key_service.dart';
import '../../security/data/secure_storage_service.dart';
import '../../vehicles/vehicle_notification_service.dart';
import 'automation_status.dart';
import 'backup_archive_service.dart';
import 'backup_encryption_service.dart';
import 'backup_manifest.dart';
import 'backup_scheduler.dart';
import 'backup_service.dart';
import 'backup_settings.dart';

/// WorkManager unique names / task ids.
const String kAutoBackupUniqueName = 'homevault.auto_backup';
const String kAutoBackupTaskName = 'autoBackup';

/// How often the OS is asked to run an automatic background backup. WorkManager
/// enforces a 15-minute minimum; a longer interval is chosen deliberately to be
/// battery/storage friendly for a personal inventory app. The OS may run it
/// less often depending on device conditions.
const Duration kAutoBackupInterval = Duration(hours: 6);

/// Entry point executed by Android WorkManager in a SEPARATE isolate. Must be a
/// top-level function annotated with `@pragma('vm:entry-point')` so it is not
/// tree-shaken and can be invoked by the native side.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    switch (task) {
      case kAutoBackupTaskName:
        return runBackgroundAutoBackup();
      case kVehicleNotifTaskName:
        // Safety-net re-scheduling of vehicle reminder notifications so they
        // keep rolling forward even if the app is never reopened. Never fails
        // the task (notifications are best-effort).
        try {
          await runVehicleNotificationResyncBackground();
        } catch (_) {/* best effort */}
        return true;
      default:
        // Unknown task: do nothing, don't retry.
        return true;
    }
  });
}

/// Self-contained background auto-backup. Re-creates only the dependencies it
/// needs (no Riverpod) and is written to FAIL SAFE:
///   * If automatic/background backups are disabled, or no background-allowed
///     key is stored, it skips and does NOT retry.
///   * It only CREATES a new encrypted snapshot (never restores or replaces the
///     live database) and prunes old snapshots per retention.
///   * Drive upload is intentionally NOT attempted here (headless Google
///     sign-in is unreliable); the upload happens on the next foreground sync.
///   * Transient failures return `false` so WorkManager retries with backoff;
///     permanent failures return `true` (no point retrying) and are recorded.
///
/// Returns true if the task is considered handled (success or permanent skip),
/// false to request a retry.
Future<bool> runBackgroundAutoBackup() async {
  AppDatabase? db;
  try {
    final prefs = await SharedPreferences.getInstance();
    final settings = await _readSettings(prefs);

    // Gate 1: feature switches.
    if (!settings.autoBackupEnabled || !settings.backgroundEnabled) {
      await AutomationStatus.record(
        outcome: AutomationOutcome.skipped,
        error: 'Automatic background backups are turned off.',
      );
      return true;
    }

    // Gate 2: a usable, background-allowed stored key must exist.
    final storage = SecureStorageService();
    final keyService = SecureBackupKeyService(storage);
    if (!await keyService.hasKey() || !await keyService.isBackgroundAllowed()) {
      await AutomationStatus.record(
        outcome: AutomationOutcome.skipped,
        error: 'No background-enabled backup key is stored.',
      );
      return true;
    }
    final loaded = await keyService.load();
    if (loaded.status != BackupKeyLoadStatus.ok || loaded.material == null) {
      // Key present but unusable (Keystore reset / credential change). This is
      // permanent until the user re-stores the key, so don't retry.
      await AutomationStatus.record(
        outcome: AutomationOutcome.failed,
        error: 'Stored backup key could not be unlocked. Re-store it in '
            'Settings to resume automatic backups.',
      );
      return true;
    }

    // Build the backup pipeline directly against a fresh DB connection.
    db = AppDatabase();
    final storageService = HomeVaultFileStorageService();
    final service = BackupService(
      db: db,
      storage: storageService,
      encryption: BackupEncryptionService(),
      archive: BackupArchiveService(),
      recordsDao: db.backupRecordsDao,
      syncDao: db.syncDao,
    );
    final scheduler = BackupScheduler(service, db.backupRecordsDao);

    final recordId = await scheduler.runStoredKeySnapshot(
      material: loaded.material!,
      retention: settings.snapshotRetention,
      type: settings.autoBackupType,
    );

    if (recordId == null) {
      // A backup was already running; treat as transient and retry later.
      await AutomationStatus.record(
        outcome: AutomationOutcome.skipped,
        error: 'A backup was already in progress.',
      );
      return false;
    }

    await AutomationStatus.record(
      outcome: AutomationOutcome.success,
      backupAt: DateTime.now(),
    );
    return true;
  } on ArgumentError catch (e) {
    // Programming/config error: permanent, do not retry.
    await AutomationStatus.record(
      outcome: AutomationOutcome.failed,
      error: 'Backup configuration error: ${e.message}',
    );
    return true;
  } catch (e) {
    // Transient (DB busy, I/O, storage) — request a retry with backoff.
    await AutomationStatus.record(
      outcome: AutomationOutcome.failed,
      error: 'Automatic backup failed and will be retried.',
    );
    return false;
  } finally {
    if (db != null) {
      try {
        await db.close();
      } catch (_) {/* best effort */}
    }
  }
}

Future<BackupSettingsData> _readSettings(SharedPreferences prefs) async {
  // Mirror BackupSettingsController.build() without Riverpod (the background
  // isolate has no ProviderContainer). Keys must stay in sync with
  // BackupSettingsController.
  return _settingsFromPrefs(prefs);
}

BackupSettingsData _settingsFromPrefs(SharedPreferences prefs) {
  return BackupSettingsData(
    autoBackupEnabled: prefs.getBool('backup.auto_enabled') ?? false,
    autoBackupType: BackupType.fromValue(prefs.getString('backup.auto_type')),
    snapshotRetention: prefs.getInt('backup.snapshot_retention') ?? 3,
    publisherEnabled: prefs.getBool('backup.publisher_enabled') ?? false,
    autoSyncEnabled: prefs.getBool('backup.auto_sync_enabled') ?? false,
    backgroundEnabled: prefs.getBool('backup.background_enabled') ?? false,
    unmeteredOnly: prefs.getBool('backup.unmetered_only') ?? true,
    chargingOnly: prefs.getBool('backup.charging_only') ?? false,
  );
}
