import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Outcome categories for an automatic backup/sync attempt.
enum AutomationOutcome { none, success, skipped, failed }

AutomationOutcome _outcomeFrom(String? v) {
  switch (v) {
    case 'success':
      return AutomationOutcome.success;
    case 'skipped':
      return AutomationOutcome.skipped;
    case 'failed':
      return AutomationOutcome.failed;
    default:
      return AutomationOutcome.none;
  }
}

/// Immutable snapshot of the last automatic backup/sync run, surfaced in the UI.
class AutomationStatusData {
  const AutomationStatusData({
    this.lastBackupAt,
    this.lastSyncAt,
    this.lastAttemptAt,
    this.lastOutcome = AutomationOutcome.none,
    this.lastError,
  });

  final DateTime? lastBackupAt;
  final DateTime? lastSyncAt;
  final DateTime? lastAttemptAt;
  final AutomationOutcome lastOutcome;

  /// Non-sensitive, human-readable reason of the last failure/skip. Never holds
  /// passwords, keys or inventory content.
  final String? lastError;
}

/// Shared, non-sensitive automation status persisted in SharedPreferences.
///
/// Plain SharedPreferences keys are used (not secure storage) because none of
/// these values are secret and because the WorkManager background ISOLATE must
/// be able to write them without any Riverpod/plugin wiring. The background job
/// calls [AutomationStatus.record]; the UI watches [automationStatusProvider].
class AutomationStatus {
  static const _kLastBackupAt = 'automation.last_backup_at';
  static const _kLastSyncAt = 'automation.last_sync_at';
  static const _kLastAttemptAt = 'automation.last_attempt_at';
  static const _kLastOutcome = 'automation.last_outcome';
  static const _kLastError = 'automation.last_error';

  static Future<AutomationStatusData> read(SharedPreferences prefs) async {
    DateTime? parse(String key) {
      final s = prefs.getString(key);
      return s == null ? null : DateTime.tryParse(s);
    }

    return AutomationStatusData(
      lastBackupAt: parse(_kLastBackupAt),
      lastSyncAt: parse(_kLastSyncAt),
      lastAttemptAt: parse(_kLastAttemptAt),
      lastOutcome: _outcomeFrom(prefs.getString(_kLastOutcome)),
      lastError: prefs.getString(_kLastError),
    );
  }

  /// Records an attempt outcome. Safe to call from a background isolate.
  static Future<void> record({
    required AutomationOutcome outcome,
    DateTime? backupAt,
    DateTime? syncAt,
    String? error,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().toIso8601String();
    await prefs.setString(_kLastAttemptAt, now);
    await prefs.setString(_kLastOutcome, outcome.name);
    if (backupAt != null) {
      await prefs.setString(_kLastBackupAt, backupAt.toIso8601String());
    }
    if (syncAt != null) {
      await prefs.setString(_kLastSyncAt, syncAt.toIso8601String());
    }
    if (error == null) {
      await prefs.remove(_kLastError);
    } else {
      // Defensive: never let an unexpectedly long/odd message bloat prefs.
      final trimmed = error.length > 300 ? error.substring(0, 300) : error;
      await prefs.setString(_kLastError, trimmed);
    }
  }
}

class AutomationStatusController extends AsyncNotifier<AutomationStatusData> {
  @override
  Future<AutomationStatusData> build() async {
    final prefs = await SharedPreferences.getInstance();
    return AutomationStatus.read(prefs);
  }

  Future<void> refresh() async {
    final prefs = await SharedPreferences.getInstance();
    state = AsyncData(await AutomationStatus.read(prefs));
  }
}

final automationStatusProvider =
    AsyncNotifierProvider<AutomationStatusController, AutomationStatusData>(
        AutomationStatusController.new);
