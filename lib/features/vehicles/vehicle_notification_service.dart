import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../core/database/app_database.dart';
import '../../l10n/gen/app_localizations.dart';
import '../sync/drive/data/drive_config.dart';
import 'vehicle_reminders.dart';

/// SharedPreferences key for the user-facing toggle (default ON).
const String kVehicleNotifEnabledKey = 'notifications.vehicle_enabled';

/// WorkManager identifiers for the daily safety-net re-scheduling job.
const String kVehicleNotifTaskUnique = 'homevault.vehicle_reminders';
const String kVehicleNotifTaskName = 'vehicleReminders';
const Duration kVehicleNotifInterval = Duration(hours: 24);

/// Schedules LOCAL (OS-level) reminder notifications for vehicle obligations
/// (inspection/IPO, insurance, maintenance) so they fire even when the app is
/// closed.
///
/// Design notes:
/// * Uses INEXACT alarms (`inexactAllowWhileIdle`) — a ~09:00 reminder does not
///   justify the Android 12+ exact-alarm permission/Play-policy complexity.
/// * Folder/owner/account agnostic; purely local, no network.
/// * Deterministic notification IDs per (item, type, lead) so re-scheduling
///   replaces in place; stale IDs are tracked in prefs and cancelled (never a
///   blanket `cancelAll`, which could wipe an already-shown notification).
/// * Notification text is rendered at schedule time in the current language;
///   it is refreshed on the next foreground sync if the language changes.
class VehicleNotificationService {
  VehicleNotificationService._();
  static final VehicleNotificationService instance =
      VehicleNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _pluginReady = false;
  bool _tzReady = false;

  static const String _channelId = 'vehicle_reminders';
  static const String _androidIcon = 'ic_stat_homevault';
  static const String _idsKey = 'notifications.vehicle_ids';

  /// Days before the due date at which a reminder is posted.
  static const List<int> _leadDays = <int>[30, 7, 1, 0];

  /// Rolling scheduling horizon. Anything further out is (re)scheduled by a
  /// later foreground/background sync as time passes.
  static const int horizonDays = 400;

  /// Local hour of day at which reminders fire.
  static const int _hour = 9;

  Future<void> _ensureTimeZone() async {
    if (_tzReady) return;
    tzdata.initializeTimeZones();
    try {
      final tzInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(tzInfo.identifier));
    } catch (e) {
      // Fall back to UTC if the platform timezone can't be resolved.
      if (kDebugMode) debugPrint('VehicleNotif: timezone resolve failed: $e');
    }
    _tzReady = true;
  }

  Future<void> _ensurePlugin(
      String channelName, String channelDescription) async {
    await _ensureTimeZone();
    if (!_pluginReady) {
      const androidInit = AndroidInitializationSettings(_androidIcon);
      const initSettings = InitializationSettings(android: androidInit);
      await _plugin.initialize(settings: initSettings);
      _pluginReady = true;
    }
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(AndroidNotificationChannel(
      _channelId,
      channelName,
      description: channelDescription,
      importance: Importance.high,
    ));
  }

  /// Requests the Android 13+ runtime notification permission. Safe to call
  /// repeatedly; returns the granted state (null if undetermined/unsupported).
  Future<bool?> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return null;
    return android.requestNotificationsPermission();
  }

  /// Reconciles all scheduled vehicle reminder notifications with [reminders].
  ///
  /// When [enabled] is false, cancels everything previously scheduled. Otherwise
  /// schedules one notification per (reminder, lead time) that is still in the
  /// future, and cancels any previously-scheduled IDs that are no longer needed.
  Future<void> resync({
    required List<VehicleReminder> reminders,
    required AppLocalizations l10n,
    required String localeName,
    required SharedPreferences prefs,
    required bool enabled,
  }) async {
    final channelName = l10n.vehicleNotifChannelName;
    final channelDescription = l10n.vehicleNotifChannelDescription;
    await _ensurePlugin(channelName, channelDescription);

    final stored = prefs.getStringList(_idsKey) ?? const <String>[];

    if (!enabled) {
      for (final s in stored) {
        final id = int.tryParse(s);
        if (id != null) await _plugin.cancel(id: id);
      }
      await prefs.remove(_idsKey);
      if (kDebugMode) debugPrint('VehicleNotif: disabled, cancelled all.');
      return;
    }

    final now = tz.TZDateTime.now(tz.local);
    final df = DateFormat.yMMMd(localeName);
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.high,
        priority: Priority.high,
        icon: _androidIcon,
        category: AndroidNotificationCategory.reminder,
      ),
    );

    final newIds = <int>{};
    for (final r in reminders) {
      if (r.isOverdue) continue;
      final typeLabel = _typeLabel(l10n, r.type);
      for (final lead in _leadDays) {
        final fireDate = _fireDate(r.dueDate, lead);
        if (!fireDate.isAfter(now)) continue;
        final id = _idFor(r.itemId, r.type, lead);
        final title = '$typeLabel: ${r.itemName}';
        final body = _body(l10n, df, lead, r.dueDate);
        await _plugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: fireDate,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
        newIds.add(id);
      }
    }

    for (final s in stored) {
      final id = int.tryParse(s);
      if (id != null && !newIds.contains(id)) await _plugin.cancel(id: id);
    }
    await prefs.setStringList(
        _idsKey, newIds.map((e) => e.toString()).toList());

    if (kDebugMode) {
      debugPrint('VehicleNotif: scheduled ${newIds.length} reminder(s) '
          'from ${reminders.length} obligation(s).');
    }
  }

  tz.TZDateTime _fireDate(DateTime due, int leadDays) {
    final d = DateTime(due.year, due.month, due.day)
        .subtract(Duration(days: leadDays));
    return tz.TZDateTime(tz.local, d.year, d.month, d.day, _hour);
  }

  String _typeLabel(AppLocalizations l10n, VehicleReminderType type) {
    switch (type) {
      case VehicleReminderType.insurance:
        return l10n.vehicleReminderInsurance;
      case VehicleReminderType.inspection:
        return l10n.vehicleReminderInspection;
      case VehicleReminderType.maintenance:
        return l10n.vehicleReminderMaintenance;
    }
  }

  String _body(
      AppLocalizations l10n, DateFormat df, int leadDays, DateTime due) {
    final date = df.format(due);
    if (leadDays <= 0) return l10n.vehicleNotifBodyToday(date);
    if (leadDays == 1) return l10n.vehicleNotifBodyTomorrow(date);
    return l10n.vehicleNotifBodyInDays(leadDays, date);
  }

  /// Stable, deterministic 31-bit id from the reminder identity (FNV-1a).
  int _idFor(String itemId, VehicleReminderType type, int leadDays) {
    final key = '$itemId|${type.index}|$leadDays';
    var hash = 0x811c9dc5;
    for (final c in key.codeUnits) {
      hash ^= c;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash & 0x7fffffff;
  }
}

/// Resolves the locale used for notification text: the user override
/// (`app.locale`) if set, otherwise the system language, constrained to the
/// app's supported languages (defaults to English).
Locale _resolveNotifLocale(SharedPreferences prefs) {
  final saved = prefs.getString('app.locale');
  final code = (saved != null && saved.isNotEmpty)
      ? saved
      : ui.PlatformDispatcher.instance.locale.languageCode;
  const supported = {'en', 'pt'};
  return Locale(supported.contains(code) ? code : 'en');
}

/// Headless re-schedule used by the WorkManager safety-net job. Opens its own
/// DB connection (separate isolate, mirrors the background backup task) and
/// closes it when done.
Future<void> runVehicleNotificationResyncBackground() async {
  final prefs = await SharedPreferences.getInstance();
  final enabled = prefs.getBool(kVehicleNotifEnabledKey) ?? true;
  final locale = _resolveNotifLocale(prefs);
  final l10n = await AppLocalizations.delegate.load(locale);

  AppDatabase? db;
  try {
    final reminders = <VehicleReminder>[];
    if (enabled) {
      db = AppDatabase();
      final repo = VehicleRemindersRepository(db);
      reminders.addAll(
          await repo.readDue(withinDays: VehicleNotificationService.horizonDays));
    }
    await VehicleNotificationService.instance.resync(
      reminders: reminders,
      l10n: l10n,
      localeName: locale.toLanguageTag(),
      prefs: prefs,
      enabled: enabled,
    );
  } finally {
    if (db != null) {
      try {
        await db.close();
      } catch (_) {/* best effort */}
    }
  }
}

/// User toggle for vehicle reminder notifications (default ON).
class VehicleNotifEnabledController extends Notifier<bool> {
  @override
  bool build() =>
      ref.watch(sharedPreferencesProvider).getBool(kVehicleNotifEnabledKey) ??
      true;

  Future<void> set(bool value) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(kVehicleNotifEnabledKey, value);
    state = value;
  }
}

final vehicleNotifEnabledProvider =
    NotifierProvider<VehicleNotifEnabledController, bool>(
        VehicleNotifEnabledController.new);

/// Stream of reminders within the scheduling horizon (drives foreground sync).
final vehicleReminderScheduleProvider =
    StreamProvider<List<VehicleReminder>>((ref) => ref
        .watch(vehicleRemindersRepositoryProvider)
        .watch(withinDays: VehicleNotificationService.horizonDays));
