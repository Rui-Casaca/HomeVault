import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/constants/app_constants.dart';
import '../../../shared/widgets/dialogs.dart';

/// Renders a QR code for an internal deep-link value, with share support.
///
/// The QR encodes ONLY the internal deep link (e.g. homevault://item/{id}); it
/// never contains item details.
class QrViewScreen extends StatelessWidget {
  const QrViewScreen({super.key, required this.data, required this.title});

  final String data;
  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: l10n.commonShare,
            onPressed: () => _share(context),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(AppConstants.spacingL),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppConstants.radius),
                ),
                child: QrImageView(
                  data: data,
                  size: 240,
                  backgroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: AppConstants.spacingM),
              SelectableText(
                data,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _share(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    try {
      final bytes = await _renderPng();
      final dir = await getTemporaryDirectory();
      final file = File(p.join(dir.path, 'homevault_qr.png'));
      await file.writeAsBytes(bytes);
      await Share.shareXFiles([XFile(file.path)], text: title);
    } catch (e) {
      if (context.mounted) showError(context, l10n.qrShareFailed(e.toString()));
    }
  }

  Future<Uint8List> _renderPng() async {
    final painter = QrPainter(
      data: data,
      version: QrVersions.auto,
      gapless: true,
      // ignore: deprecated_member_use
      color: const Color(0xFF000000),
      // ignore: deprecated_member_use
      emptyColor: const Color(0xFFFFFFFF),
    );
    final image = await painter.toImage(600);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }
}
