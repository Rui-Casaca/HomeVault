import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../app/constants/app_constants.dart';
import '../../../app/currency/currency_controller.dart';
import '../../../core/services/file_storage_service.dart';
import '../../../core/services/providers.dart';
import '../../../shared/models/enums.dart';
import 'inventory_export_repository.dart';

/// Localized strings the PDF needs, resolved from the UI before generation so
/// the service stays free of any `BuildContext`/`AppLocalizations` dependency.
class PdfStrings {
  const PdfStrings({
    required this.docTitle,
    required this.generatedOn,
    required this.homeLabel,
    required this.roomLabel,
    required this.floorLabel,
    required this.summaryRooms,
    required this.summaryItems,
    required this.summaryValue,
    required this.colItem,
    required this.colCategory,
    required this.colQty,
    required this.colCondition,
    required this.colBrandModel,
    required this.colValue,
    required this.roomItemsValue,
    required this.noItemsInRoom,
    required this.pageOf,
    required this.confidentialFooter,
    required this.currencyCode,
  });

  final String docTitle;
  final String Function(String date) generatedOn;
  final String homeLabel;
  final String roomLabel;
  final String floorLabel;
  final String summaryRooms;
  final String summaryItems;
  final String summaryValue;
  final String colItem;
  final String colCategory;
  final String colQty;
  final String colCondition;
  final String colBrandModel;
  final String colValue;
  final String Function(int count, String value) roomItemsValue;
  final String noItemsInRoom;
  final String Function(int current, int total) pageOf;
  final String Function(String app) confidentialFooter;

  /// ISO 4217 currency code used to format all monetary values in the report.
  final String currencyCode;
}

/// Builds a simple but professional PDF inventory report for a whole home or a
/// single room, organised by room. No secrets are included.
class PdfExportService {
  PdfExportService(this._storage);

  final HomeVaultFileStorageService _storage;

  static final _fileStamp = DateFormat('yyyyMMdd_HHmm');
  static final _displayStamp = DateFormat('yyyy-MM-dd HH:mm');
  late NumberFormat _currency;

  // Brand palette (kept understated for a professional look).
  static const _accent = PdfColor.fromInt(0xFF37474F); // blue-grey 800
  static const _accentSoft = PdfColor.fromInt(0xFFECEFF1); // blue-grey 50
  static const _muted = PdfColor.fromInt(0xFF607D8B); // blue-grey 500

  Uint8List? _logoCache;

  Future<Uint8List?> _logo() async {
    if (_logoCache != null) return _logoCache;
    try {
      final data = await rootBundle.load('assets/images/app_logo_black.png');
      _logoCache = data.buffer.asUint8List();
    } catch (_) {
      _logoCache = null;
    }
    return _logoCache;
  }

  /// Generates the report and returns the raw PDF bytes.
  Future<Uint8List> buildBytes(HomeExportData data, PdfStrings s) async {
    _currency = currencyFormatFor(s.currencyCode);
    final logoBytes = await _logo();
    final logo = logoBytes == null ? null : pw.MemoryImage(logoBytes);
    final doc = pw.Document(
      title: '${AppConstants.appName} — ${s.docTitle}',
      author: AppConstants.appName,
    );

    doc.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.fromLTRB(32, 28, 32, 36),
        ),
        header: (ctx) => _header(ctx, logo, s),
        footer: (ctx) => _footer(ctx, s),
        build: (ctx) => _body(data, s),
      ),
    );

    return doc.save();
  }

  /// Generates the report and writes it to a file, returning that file.
  Future<File> export(HomeExportData data, PdfStrings s) async {
    final bytes = await buildBytes(data, s);
    final dir = await _storage.pdfExportDir();
    final scope = data.rooms.length == 1
        ? data.rooms.first.room.name
        : data.home.name;
    final fileName =
        'HomeVault_${_safeNamePart(scope)}_${_fileStamp.format(data.generatedAt)}.pdf';
    final file = File(p.join(dir.path, fileName));
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  pw.Widget _header(pw.Context ctx, pw.MemoryImage? logo, PdfStrings s) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 14),
      padding: const pw.EdgeInsets.only(bottom: 8),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: _accent, width: 1.4)),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          if (logo != null)
            pw.Container(
              width: 30,
              height: 30,
              margin: const pw.EdgeInsets.only(right: 10),
              child: pw.Image(logo),
            ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                AppConstants.appName,
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                  color: _accent,
                ),
              ),
              pw.Text(
                s.docTitle,
                style: const pw.TextStyle(fontSize: 9, color: _muted),
              ),
            ],
          ),
          pw.Spacer(),
          pw.Text(
            s.docTitle,
            style: const pw.TextStyle(fontSize: 8, color: _muted),
          ),
        ],
      ),
    );
  }

  pw.Widget _footer(pw.Context ctx, PdfStrings s) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 10),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            s.confidentialFooter(AppConstants.appName),
            style: const pw.TextStyle(fontSize: 7.5, color: _muted),
          ),
          pw.Text(
            s.pageOf(ctx.pageNumber, ctx.pagesCount),
            style: const pw.TextStyle(fontSize: 7.5, color: _muted),
          ),
        ],
      ),
    );
  }

  List<pw.Widget> _body(HomeExportData data, PdfStrings s) {
    final widgets = <pw.Widget>[
      _titleBlock(data, s),
      pw.SizedBox(height: 14),
    ];
    for (final room in data.rooms) {
      widgets.add(_roomSection(room, s));
      widgets.add(pw.SizedBox(height: 16));
    }
    return widgets;
  }

  pw.Widget _titleBlock(HomeExportData data, PdfStrings s) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          data.home.name,
          style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          s.generatedOn(_displayStamp.format(data.generatedAt)),
          style: const pw.TextStyle(fontSize: 9, color: _muted),
        ),
        pw.SizedBox(height: 10),
        pw.Row(
          children: [
            _summaryChip(s.summaryRooms, '${data.totalRooms}'),
            pw.SizedBox(width: 8),
            _summaryChip(s.summaryItems, '${data.totalItems}'),
            pw.SizedBox(width: 8),
            _summaryChip(s.summaryValue, _currency.format(data.totalValue)),
          ],
        ),
      ],
    );
  }

  pw.Widget _summaryChip(String label, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: pw.BoxDecoration(
        color: _accentSoft,
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(label.toUpperCase(),
              style: const pw.TextStyle(fontSize: 7, color: _muted)),
          pw.SizedBox(height: 2),
          pw.Text(value,
              style: pw.TextStyle(
                  fontSize: 11, fontWeight: pw.FontWeight.bold, color: _accent)),
        ],
      ),
    );
  }

  pw.Widget _roomSection(ExportRoom room, PdfStrings s) {
    final floor = room.room.floorOptional;
    final heading = floor == null || floor.isEmpty
        ? room.room.name
        : '${room.room.name}  ·  ${s.floorLabel}: $floor';

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          color: _accent,
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                heading,
                style: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
              ),
              pw.Text(
                s.roomItemsValue(
                    room.itemCount, _currency.format(room.totalValue)),
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.white),
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 6),
        if (room.items.isEmpty)
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            child: pw.Text(s.noItemsInRoom,
                style: const pw.TextStyle(fontSize: 9, color: _muted)),
          )
        else
          _itemsTable(room, s),
      ],
    );
  }

  pw.Widget _itemsTable(ExportRoom room, PdfStrings s) {
    final headers = [
      s.colItem,
      s.colCategory,
      s.colQty,
      s.colCondition,
      s.colBrandModel,
      s.colValue,
    ];
    final rows = room.items.map((e) {
      final it = e.item;
      final brandModel = [it.brand, it.model]
          .where((v) => v != null && v.isNotEmpty)
          .join(' / ');
      return [
        it.name,
        e.categoryName.isEmpty ? '—' : e.categoryName,
        '${it.quantity}',
        _conditionLabel(it.condition),
        brandModel.isEmpty ? '—' : brandModel,
        e.totalValue == 0 ? '—' : _currency.format(e.totalValue),
      ];
    }).toList();

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: rows,
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      headerStyle: pw.TextStyle(
          fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: _accent),
      headerDecoration: const pw.BoxDecoration(color: _accentSoft),
      cellStyle: const pw.TextStyle(fontSize: 8.5),
      cellHeight: 18,
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.centerLeft,
        2: pw.Alignment.center,
        3: pw.Alignment.centerLeft,
        4: pw.Alignment.centerLeft,
        5: pw.Alignment.centerRight,
      },
      columnWidths: {
        0: const pw.FlexColumnWidth(2.6),
        1: const pw.FlexColumnWidth(1.8),
        2: const pw.FlexColumnWidth(0.7),
        3: const pw.FlexColumnWidth(1.3),
        4: const pw.FlexColumnWidth(2.2),
        5: const pw.FlexColumnWidth(1.3),
      },
    );
  }

  String _conditionLabel(String? value) {
    if (value == null || value.isEmpty) return '—';
    return ItemCondition.fromValue(value)?.label ?? value;
  }

  String _safeNamePart(String name) {
    final s = name.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_');
    final trimmed = s.replaceAll(RegExp(r'^_+|_+$'), '');
    return trimmed.isEmpty ? 'Inventory' : trimmed;
  }
}

final pdfExportServiceProvider = Provider<PdfExportService>(
    (ref) => PdfExportService(ref.watch(fileStorageServiceProvider)));
