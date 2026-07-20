import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';

import '../../../shared/widgets/dialogs.dart';
import '../../../shared/l10n/seed_l10n.dart';
import '../../../app/currency/currency_controller.dart';
import '../../security/presentation/require_unlock.dart';
import '../data/excel_export_service.dart';
import '../data/inventory_export_repository.dart';

/// Runs the full Excel export for a home with a loading dialog and a result
/// sheet offering Open / Share actions. Keeps all heavy work out of widgets.
Future<void> exportHomeToExcel(
  BuildContext context,
  WidgetRef ref,
  String homeId,
) async {
  final l10n = AppLocalizations.of(context);
  if (!await ensureUnlockedFor(context, ref, SensitiveAction.export,
      reason: l10n.exportConfirmReason)) {
    return;
  }
  if (!context.mounted) return;
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator()),
  );

  String? filePath;
  try {
    final data =
        await ref.read(inventoryExportRepositoryProvider).buildForHome(
              homeId,
              categoryLocalizer: (name, sys) =>
                  localizedSeedCategoryName(l10n, name, isSystemDefault: sys),
              subcategoryLocalizer: (name, sys) =>
                  localizedSeedSubcategoryName(l10n, name,
                      isSystemDefault: sys),
            );
    final file = await ref
        .read(excelExportServiceProvider)
        .export(data, currencyCode: ref.read(currencyCodeProvider));
    filePath = file.path;
  } catch (e) {
    if (context.mounted) {
      Navigator.of(context).pop(); // dismiss loading
      showError(context, l10n.exportFailed(e.toString()));
    }
    return;
  }

  if (!context.mounted) return;
  Navigator.of(context).pop(); // dismiss loading
  await _showResultSheet(context, filePath);
}

Future<void> _showResultSheet(BuildContext context, String filePath) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<void>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.check_circle_outline),
            title: Text(l10n.exportComplete),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(filePath,
                style: Theme.of(ctx).textTheme.bodySmall),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.open_in_new),
            title: Text(l10n.exportOpenFile),
            onTap: () async {
              Navigator.of(ctx).pop();
              final result = await OpenFilex.open(filePath);
              if (result.type != ResultType.done && ctx.mounted) {
                showError(ctx, l10n.exportOpenFailed(result.message));
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.share_outlined),
            title: Text(l10n.exportShareFile),
            onTap: () async {
              Navigator.of(ctx).pop();
              await Share.shareXFiles([XFile(filePath)]);
            },
          ),
        ],
      ),
    ),
  );
}
