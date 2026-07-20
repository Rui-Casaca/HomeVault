import 'dart:io';

import 'package:excel/excel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../../app/constants/app_constants.dart';
import '../../../app/currency/currency_controller.dart';
import '../../../core/services/file_storage_service.dart';
import '../../../core/services/providers.dart';
import '../../../shared/models/enums.dart';
import 'inventory_export_repository.dart';

/// Builds a professionally formatted .xlsx workbook for a single home.
class ExcelExportService {
  ExcelExportService(this._storage);

  final HomeVaultFileStorageService _storage;

  static final _fileStamp = DateFormat('yyyyMMdd_HHmm');
  static final _displayStamp = DateFormat('yyyy-MM-dd HH:mm');
  late NumberFormat _currency;
  static final _date = DateFormat('yyyy-MM-dd');

  static const _itemHeaders = [
    'Item Name',
    'Category',
    'Subcategory',
    'Quantity',
    'Condition',
    'Brand',
    'Model',
    'Serial Number',
    'Barcode',
    'Purchase Date',
    'Purchase Price',
    'Estimated Unit Value',
    'Estimated Total Value',
    'Warranty Until',
    'Has Photos',
    'Photo Count',
    'Has Attachment',
    'Attachment Name',
    'Notes',
    'Last Updated',
  ];

  /// Generates the workbook and returns the written [File].
  Future<File> export(HomeExportData data, {required String currencyCode}) async {
    _currency = currencyFormatFor(currencyCode);
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet();

    _buildSummarySheet(excel, data);

    final usedNames = <String>{'Summary'};
    for (final room in data.rooms) {
      final sheetName = _uniqueSheetName(room.room.name, usedNames);
      _buildRoomSheet(excel, sheetName, data, room);
    }

    // Remove the auto-created default sheet if it is not one of ours.
    if (defaultSheet != null &&
        defaultSheet != 'Summary' &&
        !usedNames.contains(defaultSheet)) {
      excel.delete(defaultSheet);
    }

    final bytes = excel.save();
    if (bytes == null) {
      throw StateError('Failed to encode the Excel file.');
    }

    final dir = await _storage.excelExportDir();
    final fileName =
        'HomeVault_${_safeNamePart(data.home.name)}_${_fileStamp.format(data.generatedAt)}.xlsx';
    final file = File(p.join(dir.path, fileName));
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  void _buildSummarySheet(Excel excel, HomeExportData data) {
    final sheet = excel['Summary'];
    var row = 0;

    void title(String text) {
      final cell = sheet.cell(CellIndex.indexByColumnRow(
          columnIndex: 0, rowIndex: row));
      cell.value = TextCellValue(text);
      cell.cellStyle = CellStyle(bold: true, fontSize: 14);
      row++;
    }

    void pair(String label, CellValue value) {
      final labelCell = sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row));
      labelCell.value = TextCellValue(label);
      labelCell.cellStyle = CellStyle(bold: true);
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row))
          .value = value;
      row++;
    }

    void blank() => row++;

    title('${AppConstants.appName} — Inventory Summary');
    pair('Home', TextCellValue(data.home.name));
    pair('Export date', TextCellValue(_displayStamp.format(data.generatedAt)));
    pair('User', TextCellValue(data.userName));
    blank();
    pair('Total rooms', IntCellValue(data.totalRooms));
    pair('Total items', IntCellValue(data.totalItems));
    pair('Total estimated value', TextCellValue(_currency.format(data.totalValue)));
    pair('Total photos', IntCellValue(data.totalPhotos));
    pair('Items with photos', IntCellValue(data.itemsWithPhotos));
    pair('Items without photos', IntCellValue(data.itemsWithoutPhotos));
    pair('Items with attachments', IntCellValue(data.itemsWithAttachments));
    pair('Items without attachments',
        IntCellValue(data.itemsWithoutAttachments));

    blank();
    _sectionHeader(sheet, row++, 'Items by category');
    data.itemsByCategory.forEach((name, count) {
      _twoCol(sheet, row++, name.isEmpty ? 'Uncategorized' : name,
          IntCellValue(count));
    });

    blank();
    _sectionHeader(sheet, row++, 'Items by condition');
    data.itemsByCondition.forEach((cond, count) {
      _twoCol(sheet, row++, _conditionLabel(cond), IntCellValue(count));
    });

    blank();
    _sectionHeader(sheet, row++, 'Value by room');
    for (final room in data.rooms) {
      _twoCol(sheet, row++, room.room.name,
          TextCellValue(_currency.format(room.totalValue)));
    }

    sheet.setColumnWidth(0, 28);
    sheet.setColumnWidth(1, 24);
  }

  void _buildRoomSheet(
    Excel excel,
    String sheetName,
    HomeExportData data,
    ExportRoom room,
  ) {
    final sheet = excel[sheetName];
    var row = 0;

    void meta(String label, String value) {
      final labelCell = sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row));
      labelCell.value = TextCellValue(label);
      labelCell.cellStyle = CellStyle(bold: true);
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row))
          .value = TextCellValue(value);
      row++;
    }

    meta('App', AppConstants.appName);
    meta('Export date', _displayStamp.format(data.generatedAt));
    meta('User', data.userName);
    meta('Home', data.home.name);
    meta('Room', room.room.name);
    meta('Total items', room.itemCount.toString());
    meta('Total estimated value', _currency.format(room.totalValue));
    row++; // blank line

    // Header row.
    for (var c = 0; c < _itemHeaders.length; c++) {
      final cell = sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: row));
      cell.value = TextCellValue(_itemHeaders[c]);
      cell.cellStyle = CellStyle(
        bold: true,
        backgroundColorHex: ExcelColor.fromHexString('FFE3F2FD'),
      );
    }
    row++;

    for (final e in room.items) {
      final it = e.item;
      final cells = <CellValue?>[
        TextCellValue(it.name),
        TextCellValue(e.categoryName),
        TextCellValue(e.subcategoryName),
        IntCellValue(it.quantity),
        TextCellValue(_conditionLabel(it.condition)),
        TextCellValue(it.brand ?? ''),
        TextCellValue(it.model ?? ''),
        TextCellValue(it.serialNumber ?? ''),
        TextCellValue(it.barcode ?? ''),
        _dateCell(it.purchaseDate),
        _numCell(it.purchasePrice),
        _numCell(it.estimatedValue),
        DoubleCellValue(e.totalValue),
        _dateCell(it.warrantyUntil),
        TextCellValue(e.hasPhotos ? 'Yes' : 'No'),
        IntCellValue(e.photoCount),
        TextCellValue(e.hasAttachment ? 'Yes' : 'No'),
        TextCellValue(e.attachmentName ?? ''),
        TextCellValue(it.notes ?? ''),
        TextCellValue(_date.format(it.updatedAt)),
      ];
      _writeRow(sheet, row++, cells);
    }

    // Totals row.
    final totalRowIndex = row;
    final totalLabel = sheet.cell(
        CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: totalRowIndex));
    totalLabel.value = TextCellValue('TOTAL');
    totalLabel.cellStyle = CellStyle(bold: true);
    final totalValueCell = sheet.cell(CellIndex.indexByColumnRow(
        columnIndex: 12, rowIndex: totalRowIndex));
    totalValueCell.value = DoubleCellValue(room.totalValue);
    totalValueCell.cellStyle = CellStyle(bold: true);

    _applyRoomColumnWidths(sheet);
  }

  void _writeRow(Sheet sheet, int rowIndex, List<CellValue?> cells) {
    for (var c = 0; c < cells.length; c++) {
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: rowIndex))
          .value = cells[c];
    }
  }

  void _sectionHeader(Sheet sheet, int rowIndex, String text) {
    final cell = sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex));
    cell.value = TextCellValue(text);
    cell.cellStyle = CellStyle(bold: true);
  }

  void _twoCol(Sheet sheet, int rowIndex, String label, CellValue value) {
    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex))
        .value = TextCellValue(label);
    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex))
        .value = value;
  }

  void _applyRoomColumnWidths(Sheet sheet) {
    const widths = <int, double>{
      0: 26, // name
      1: 16, // category
      2: 16, // subcategory
      4: 14, // condition
      5: 16, // brand
      6: 16, // model
      7: 18, // serial
      8: 16, // barcode
      9: 14, // purchase date
      17: 24, // attachment name
      18: 28, // notes
      19: 14, // last updated
    };
    widths.forEach(sheet.setColumnWidth);
  }

  CellValue _numCell(double? value) =>
      value == null ? TextCellValue('') : DoubleCellValue(value);

  CellValue _dateCell(DateTime? value) => value == null
      ? TextCellValue('')
      : DateCellValue(
          year: value.year, month: value.month, day: value.day);

  String _conditionLabel(String? value) {
    if (value == null || value.isEmpty) return '';
    return ItemCondition.fromValue(value)?.label ?? value;
  }

  /// Excel sheet names: <=31 chars, no []:*?/\, unique.
  String _uniqueSheetName(String raw, Set<String> used) {
    var base = raw.replaceAll(RegExp(r'[\[\]:*?/\\]'), ' ').trim();
    if (base.isEmpty) base = 'Room';
    if (base.length > 31) base = base.substring(0, 31);
    var candidate = base;
    var n = 2;
    while (used.contains(candidate)) {
      final suffix = ' ($n)';
      final trimTo = 31 - suffix.length;
      final head = base.length > trimTo ? base.substring(0, trimTo) : base;
      candidate = '$head$suffix';
      n++;
    }
    used.add(candidate);
    return candidate;
  }

  String _safeNamePart(String name) {
    final s = name.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_');
    final trimmed = s.replaceAll(RegExp(r'^_+|_+$'), '');
    return trimmed.isEmpty ? 'Home' : trimmed;
  }
}

final excelExportServiceProvider = Provider<ExcelExportService>(
    (ref) => ExcelExportService(ref.watch(fileStorageServiceProvider)));
