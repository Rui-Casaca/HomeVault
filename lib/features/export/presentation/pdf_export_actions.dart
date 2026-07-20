import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';
import 'package:open_filex/open_filex.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../../shared/widgets/dialogs.dart';
import '../../../shared/l10n/seed_l10n.dart';
import '../../../app/currency/currency_controller.dart';
import '../../security/presentation/require_unlock.dart';
import '../data/inventory_export_repository.dart';
import '../data/pdf_export_service.dart';

/// Builds the localized strings the PDF service needs from the current context.
PdfStrings _pdfStrings(AppLocalizations l10n, String currencyCode) => PdfStrings(
      docTitle: l10n.pdfDocTitle,
      generatedOn: l10n.pdfGeneratedOn,
      homeLabel: l10n.pdfHomeLabel,
      roomLabel: l10n.pdfRoomLabel,
      floorLabel: l10n.pdfFloorLabel,
      summaryRooms: l10n.pdfSummaryRooms,
      summaryItems: l10n.pdfSummaryItems,
      summaryValue: l10n.pdfSummaryValue,
      colItem: l10n.pdfColItem,
      colCategory: l10n.pdfColCategory,
      colQty: l10n.pdfColQty,
      colCondition: l10n.pdfColCondition,
      colBrandModel: l10n.pdfColBrandModel,
      colValue: l10n.pdfColValue,
      roomItemsValue: l10n.pdfRoomItemsValue,
      noItemsInRoom: l10n.pdfNoItemsInRoom,
      pageOf: l10n.pdfPageOf,
      confidentialFooter: l10n.pdfConfidentialFooter,
      currencyCode: currencyCode,
    );

/// Exports an entire home to a PDF report (organised by room).
Future<void> exportHomeToPdf(
  BuildContext context,
  WidgetRef ref,
  String homeId,
) {
  final l10n = AppLocalizations.of(context);
  return _exportPdf(
    context,
    ref,
    build: (r) => r.read(inventoryExportRepositoryProvider).buildForHome(
          homeId,
          categoryLocalizer: (name, sys) =>
              localizedSeedCategoryName(l10n, name, isSystemDefault: sys),
          subcategoryLocalizer: (name, sys) =>
              localizedSeedSubcategoryName(l10n, name, isSystemDefault: sys),
        ),
  );
}

/// Exports a single room to a PDF report.
Future<void> exportRoomToPdf(
  BuildContext context,
  WidgetRef ref,
  String homeId,
  String roomId,
) {
  final l10n = AppLocalizations.of(context);
  return _exportPdf(
    context,
    ref,
    build: (r) => r.read(inventoryExportRepositoryProvider).buildForRoom(
          homeId,
          roomId,
          categoryLocalizer: (name, sys) =>
              localizedSeedCategoryName(l10n, name, isSystemDefault: sys),
          subcategoryLocalizer: (name, sys) =>
              localizedSeedSubcategoryName(l10n, name, isSystemDefault: sys),
        ),
  );
}

Future<void> _exportPdf(
  BuildContext context,
  WidgetRef ref, {
  required Future<HomeExportData> Function(WidgetRef ref) build,
}) async {
  final l10n = AppLocalizations.of(context);
  final currencyCode = ref.read(currencyCodeProvider);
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
    final data = await build(ref);
    final file = await ref
        .read(pdfExportServiceProvider)
        .export(data, _pdfStrings(l10n, currencyCode));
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
            child: Text(filePath, style: Theme.of(ctx).textTheme.bodySmall),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.print_outlined),
            title: Text(l10n.exportPrintFile),
            onTap: () async {
              Navigator.of(ctx).pop();
              final bytes = await File(filePath).readAsBytes();
              await Printing.layoutPdf(onLayout: (_) async => bytes);
            },
          ),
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
