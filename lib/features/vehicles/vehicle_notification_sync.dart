import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/locale/locale_controller.dart';
import '../../l10n/gen/app_localizations.dart';
import '../sync/drive/data/drive_config.dart';
import 'vehicle_notification_service.dart';
import 'vehicle_reminders.dart';

/// Invisible widget that keeps OS-level vehicle reminder notifications in sync
/// with the database while the app is open.
///
/// It listens to the reminder data, the language and the user toggle, and
/// (debounced) re-schedules notifications via [VehicleNotificationService].
/// Placed inside `MaterialApp.builder` so [AppLocalizations] is available.
class VehicleNotificationSync extends ConsumerStatefulWidget {
  const VehicleNotificationSync({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<VehicleNotificationSync> createState() =>
      _VehicleNotificationSyncState();
}

class _VehicleNotificationSyncState
    extends ConsumerState<VehicleNotificationSync> {
  Timer? _debounce;
  bool _permissionRequested = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeRequestPermission();
      _scheduleResync();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _maybeRequestPermission() {
    if (_permissionRequested) return;
    if (!ref.read(vehicleNotifEnabledProvider)) return;
    _permissionRequested = true;
    VehicleNotificationService.instance.requestPermission();
  }

  void _scheduleResync() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), _doResync);
  }

  Future<void> _doResync() async {
    if (!mounted) return;
    final enabled = ref.read(vehicleNotifEnabledProvider);
    final prefs = ref.read(sharedPreferencesProvider);
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).toLanguageTag();
    final reminders = enabled
        ? (ref.read(vehicleReminderScheduleProvider).asData?.value ??
            const <VehicleReminder>[])
        : const <VehicleReminder>[];
    await VehicleNotificationService.instance.resync(
      reminders: reminders,
      l10n: l10n,
      localeName: localeName,
      prefs: prefs,
      enabled: enabled,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Re-schedule whenever the reminder data, language or toggle changes.
    ref.listen(vehicleReminderScheduleProvider, (_, _) => _scheduleResync());
    ref.listen(localeControllerProvider, (_, _) => _scheduleResync());
    ref.listen(vehicleNotifEnabledProvider, (_, next) {
      if (next) {
        _permissionRequested = false;
        _maybeRequestPermission();
      }
      _scheduleResync();
    });
    return widget.child;
  }
}
