import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/services/providers.dart';
import 'vehicle_seed.dart';

/// The kind of vehicle reminder, derived from the source custom field.
enum VehicleReminderType { insurance, inspection, maintenance }

VehicleReminderType? _typeForField(String fieldId) {
  switch (fieldId) {
    case VehicleSeed.fieldInsuranceExpiry:
      return VehicleReminderType.insurance;
    case VehicleSeed.fieldInspection:
      return VehicleReminderType.inspection;
    case VehicleSeed.fieldMaintenance:
      return VehicleReminderType.maintenance;
    default:
      return null;
  }
}

/// A single upcoming/overdue vehicle obligation (insurance, inspection/IPO or
/// maintenance) computed from the vehicle's date custom fields.
class VehicleReminder {
  const VehicleReminder({
    required this.itemId,
    required this.itemName,
    required this.type,
    required this.dueDate,
  });

  final String itemId;
  final String itemName;
  final VehicleReminderType type;
  final DateTime dueDate;

  /// Whole days from today (date-only) until [dueDate]. Negative when overdue.
  int get daysUntil {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return due.difference(today).inDays;
  }

  bool get isOverdue => daysUntil < 0;
}

/// Reads vehicle reminder dates from custom field values. Folder/owner agnostic
/// and entirely local; no network or notification side effects.
class VehicleRemindersRepository {
  VehicleRemindersRepository(this._db);

  final AppDatabase _db;

  /// Watches all reminders due within [withinDays] (or already overdue),
  /// ordered by soonest first.
  Stream<List<VehicleReminder>> watch({int withinDays = 60}) {
    final cfv = _db.customFieldValues;
    final items = _db.items;
    final query = _db.select(cfv).join([
      innerJoin(items, items.id.equalsExp(cfv.itemId)),
    ])
      ..where(cfv.customFieldId.isIn(VehicleSeed.reminderFieldIds.toList()) &
          cfv.valueDate.isNotNull() &
          cfv.deletedAt.isNull() &
          items.deletedAt.isNull());

    return query.watch().map((rows) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final reminders = <VehicleReminder>[];
      for (final row in rows) {
        final value = row.readTable(cfv);
        final item = row.readTable(items);
        final type = _typeForField(value.customFieldId);
        final due = value.valueDate;
        if (type == null || due == null) continue;
        final dueDate = DateTime(due.year, due.month, due.day);
        final days = dueDate.difference(today).inDays;
        if (days > withinDays) continue;
        reminders.add(VehicleReminder(
          itemId: item.id,
          itemName: item.name,
          type: type,
          dueDate: due,
        ));
      }
      reminders.sort((a, b) => a.dueDate.compareTo(b.dueDate));
      return reminders;
    });
  }

  /// One-shot read of reminders due within [withinDays] (or already overdue),
  /// ordered by soonest first. Used by the background notification scheduler,
  /// which has no Riverpod/stream context.
  Future<List<VehicleReminder>> readDue({int withinDays = 60}) async {
    final cfv = _db.customFieldValues;
    final items = _db.items;
    final query = _db.select(cfv).join([
      innerJoin(items, items.id.equalsExp(cfv.itemId)),
    ])
      ..where(cfv.customFieldId.isIn(VehicleSeed.reminderFieldIds.toList()) &
          cfv.valueDate.isNotNull() &
          cfv.deletedAt.isNull() &
          items.deletedAt.isNull());

    final rows = await query.get();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final reminders = <VehicleReminder>[];
    for (final row in rows) {
      final value = row.readTable(cfv);
      final item = row.readTable(items);
      final type = _typeForField(value.customFieldId);
      final due = value.valueDate;
      if (type == null || due == null) continue;
      final dueDate = DateTime(due.year, due.month, due.day);
      final days = dueDate.difference(today).inDays;
      if (days > withinDays) continue;
      reminders.add(VehicleReminder(
        itemId: item.id,
        itemName: item.name,
        type: type,
        dueDate: due,
      ));
    }
    reminders.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return reminders;
  }
}

final vehicleRemindersRepositoryProvider =
    Provider<VehicleRemindersRepository>(
        (ref) => VehicleRemindersRepository(ref.watch(databaseProvider)));

final vehicleRemindersProvider = StreamProvider<List<VehicleReminder>>(
    (ref) => ref.watch(vehicleRemindersRepositoryProvider).watch());
