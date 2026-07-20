import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';

import '../../../app/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../homes/data/homes_repository.dart';
import 'export_actions.dart';

/// Lets the user pick a home and export it to Excel.
class ExportScreen extends ConsumerWidget {
  const ExportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final homes = ref.watch(homesListProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.exportTitle)),
      body: AsyncValueView(
        value: homes,
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              title: l10n.exportNoHomesTitle,
              message: l10n.exportNoHomesMessage,
              icon: Icons.home_outlined,
            );
          }
          return ListView(
            padding: const EdgeInsets.all(AppConstants.spacingM),
            children: [
              Padding(
                padding: const EdgeInsets.all(AppConstants.spacingS),
                child: Text(l10n.exportChooseHomeDescription),
              ),
              for (final Home home in list)
                Card(
                  margin: const EdgeInsets.only(bottom: AppConstants.spacingS),
                  child: ListTile(
                    leading: const Icon(Icons.home_outlined),
                    title: Text(home.name),
                    trailing: const Icon(Icons.file_download_outlined),
                    onTap: () => exportHomeToExcel(context, ref, home.id),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
