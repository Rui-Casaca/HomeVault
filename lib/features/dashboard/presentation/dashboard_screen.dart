import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../../app/constants/app_constants.dart';
import '../../../app/currency/currency_controller.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/models/enums_l10n.dart';
import '../../../shared/l10n/seed_l10n.dart';
import '../../items/presentation/item_tile.dart';
import '../../vehicles/vehicle_reminders.dart';
import '../data/dashboard_metrics.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final currency = ref.watch(currencyFormatProvider);
    final m = ref.watch(dashboardMetricsProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppConstants.spacingM,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              Theme.of(context).brightness == Brightness.dark
                  ? 'assets/images/app_logo.png'
                  : 'assets/images/app_logo_black.png',
              height: 32,
              width: 32,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: AppConstants.spacingS),
            const Text(AppConstants.appName),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppConstants.spacingM,
            crossAxisSpacing: AppConstants.spacingM,
            childAspectRatio: 1.6,
            children: [
              _MetricCard(
                  label: l10n.dashboardMetricHomes,
                  value: m.totalHomes.toString(),
                  icon: Icons.home),
              _MetricCard(
                  label: l10n.dashboardMetricRooms,
                  value: m.totalRooms.toString(),
                  icon: Icons.meeting_room),
              _MetricCard(
                  label: l10n.dashboardMetricItems,
                  value: m.totalItems.toString(),
                  icon: Icons.inventory_2),
              _MetricCard(
                  label: l10n.dashboardMetricEstimatedValue,
                  value: currency.format(m.totalValue),
                  icon: Icons.savings),
              _MetricCard(
                  label: l10n.dashboardMetricPhotos,
                  value: m.totalPhotos.toString(),
                  icon: Icons.photo_library),
              _MetricCard(
                  label: l10n.dashboardMetricWithAttachment,
                  value: m.itemsWithAttachments.toString(),
                  icon: Icons.attach_file),
              _MetricCard(
                  label: l10n.dashboardMetricNoPhotos,
                  value: m.itemsWithoutPhotos.toString(),
                  icon: Icons.image_not_supported),
              _MetricCard(
                  label: l10n.dashboardMetricNoAttachment,
                  value: m.itemsWithoutAttachments.toString(),
                  icon: Icons.note_outlined),
            ],
          ),
          const SizedBox(height: AppConstants.spacingL),
          _VehicleRemindersSection(),
          const SizedBox(height: AppConstants.spacingM),
          _Section(
            title: l10n
                .dashboardWarrantyExpiringSoon(m.warrantyExpiringSoon.length),
            child: m.warrantyExpiringSoon.isEmpty
                ? _EmptyHint(l10n.dashboardNoWarrantiesExpiring)
                : Column(
                    children: [
                      for (final it in m.warrantyExpiringSoon.take(10))
                        ListTile(
                          dense: true,
                          leading: const Icon(Icons.verified_user_outlined),
                          title: Text(it.name),
                          trailing: Text(
                              AppDateUtils.formatDate(it.warrantyUntil)),
                          onTap: () =>
                              context.push('/item?itemId=${it.id}'),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: AppConstants.spacingM),
          _Section(
            title: l10n.dashboardValueByHome,
            child: m.valueByHome.isEmpty
                ? _EmptyHint(l10n.dashboardNoItemsYet)
                : Column(
                    children: [
                      for (final e in m.valueByHome)
                        ListTile(
                          dense: true,
                          title: Text(e.key),
                          trailing: Text(currency.format(e.value)),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: AppConstants.spacingM),
          _Section(
            title: l10n.dashboardTopRoomsByValue,
            child: m.valueByRoom.isEmpty
                ? _EmptyHint(l10n.dashboardNoItemsYet)
                : Column(
                    children: [
                      for (final e in m.valueByRoom.take(5))
                        ListTile(
                          dense: true,
                          title: Text(e.key),
                          trailing: Text(currency.format(e.value)),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: AppConstants.spacingM),
          _Section(
            title: l10n.dashboardTopCategories,
            child: m.byCategory.isEmpty
                ? _EmptyHint(l10n.dashboardNoItemsYet)
                : Column(
                    children: [
                      for (final e in m.byCategory.take(5))
                        ListTile(
                          dense: true,
                          title: Text(localizedSeedCategoryName(l10n, e.key)),
                          trailing: Text(e.value.toString()),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: AppConstants.spacingM),
          _Section(
            title: l10n.dashboardItemsByCondition,
            child: m.byCondition.isEmpty
                ? _EmptyHint(l10n.dashboardNoItemsYet)
                : Column(
                    children: [
                      for (final e in m.byCondition)
                        ListTile(
                          dense: true,
                          title: Text(_conditionLabel(e.key, l10n)),
                          trailing: Text(e.value.toString()),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: AppConstants.spacingM),
          _Section(
            title: l10n.dashboardRecentlyAdded,
            child: m.recentlyAdded.isEmpty
                ? _EmptyHint(l10n.dashboardNothingYet)
                : Column(
                    children: [
                      for (final it in m.recentlyAdded) ItemTile(item: it)
                    ],
                  ),
          ),
          const SizedBox(height: AppConstants.spacingM),
          _Section(
            title: l10n.dashboardRecentlyUpdated,
            child: m.recentlyUpdated.isEmpty
                ? _EmptyHint(l10n.dashboardNothingYet)
                : Column(
                    children: [
                      for (final it in m.recentlyUpdated) ItemTile(item: it)
                    ],
                  ),
          ),
          const SizedBox(height: AppConstants.spacingM),
          _Section(
            title: l10n.dashboardItemsWithoutBarcode(m.itemsWithoutBarcode),
            child: m.itemsWithoutBarcode == 0
                ? _EmptyHint(l10n.dashboardAllItemsHaveBarcode)
                : _EmptyHint(l10n.dashboardOpenSearchReviewBarcode),
          ),
        ],
      ),
    );
  }

  static String _conditionLabel(String value, AppLocalizations l10n) =>
      ItemCondition.fromValue(value)?.localizedLabel(l10n) ?? value;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard(
      {required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const Spacer(),
            Text(value,
                style: theme.textTheme.headlineSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
            Text(label, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spacingS,
              vertical: AppConstants.spacingS),
          child:
              Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        Card(margin: EdgeInsets.zero, child: child),
      ],
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
    );
  }
}

/// Dashboard card listing upcoming/overdue vehicle obligations (insurance,
/// inspection/IPO and maintenance) computed from the vehicle date fields.
class _VehicleRemindersSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(vehicleRemindersProvider);
    final reminders = async.asData?.value ?? const <VehicleReminder>[];
    return _Section(
      title: l10n.dashboardVehicleReminders(reminders.length),
      child: reminders.isEmpty
          ? _EmptyHint(l10n.dashboardNoVehicleReminders)
          : Column(
              children: [
                for (final r in reminders.take(15))
                  ListTile(
                    dense: true,
                    leading: Icon(_iconFor(r.type)),
                    title: Text(r.itemName),
                    subtitle: Text(_typeLabel(r.type, l10n)),
                    trailing: _DueChip(reminder: r),
                    onTap: () => context.push('/item?itemId=${r.itemId}'),
                  ),
              ],
            ),
    );
  }

  static IconData _iconFor(VehicleReminderType type) {
    switch (type) {
      case VehicleReminderType.insurance:
        return Icons.shield_outlined;
      case VehicleReminderType.inspection:
        return Icons.fact_check_outlined;
      case VehicleReminderType.maintenance:
        return Icons.build_outlined;
    }
  }

  static String _typeLabel(VehicleReminderType type, AppLocalizations l10n) {
    switch (type) {
      case VehicleReminderType.insurance:
        return l10n.vehicleReminderInsurance;
      case VehicleReminderType.inspection:
        return l10n.vehicleReminderInspection;
      case VehicleReminderType.maintenance:
        return l10n.vehicleReminderMaintenance;
    }
  }
}

class _DueChip extends StatelessWidget {
  const _DueChip({required this.reminder});

  final VehicleReminder reminder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final days = reminder.daysUntil;
    final String label;
    final Color color;
    if (days < 0) {
      label = l10n.reminderOverdue(-days);
      color = theme.colorScheme.error;
    } else if (days == 0) {
      label = l10n.reminderDueToday;
      color = theme.colorScheme.error;
    } else if (days <= 14) {
      label = l10n.reminderDueInDays(days);
      color = theme.colorScheme.tertiary;
    } else {
      label = l10n.reminderDueInDays(days);
      color = theme.colorScheme.outline;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(AppDateUtils.formatDate(reminder.dueDate),
            style: theme.textTheme.bodySmall),
        Text(label,
            style: theme.textTheme.labelSmall?.copyWith(
                color: color, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
