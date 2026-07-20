import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:homevault/l10n/gen/app_localizations.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/utils/deep_link.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../items/data/items_repository.dart';
import '../../rooms/data/rooms_repository.dart';

/// What the scanner should do with a detected code.
enum ScannerMode {
  /// Read HomeVault QR deep links and navigate to the item/room.
  deepLink,

  /// Read any barcode/QR and return its raw value to the caller via pop.
  barcodeValue,
}

class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key, this.mode = ScannerMode.deepLink});

  final ScannerMode mode;

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _handling = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = widget.mode == ScannerMode.barcodeValue
        ? l10n.scannerBarcodeTitle
        : l10n.scannerQrTitle;
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on),
            tooltip: l10n.scannerToggleTorch,
            onPressed: () => _controller.toggleTorch(),
          ),
          IconButton(
            icon: const Icon(Icons.cameraswitch_outlined),
            tooltip: l10n.scannerSwitchCamera,
            onPressed: () => _controller.switchCamera(),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            errorBuilder: (context, error) => _PermissionError(error: error),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              margin: const EdgeInsets.all(24),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                widget.mode == ScannerMode.barcodeValue
                    ? l10n.scannerPointAtBarcode
                    : l10n.scannerPointAtHomeVaultQr,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_handling) return;
    final raw = capture.barcodes
        .map((b) => b.rawValue)
        .firstWhere((v) => v != null && v.isNotEmpty, orElse: () => null);
    if (raw == null) return;

    _handling = true;

    if (widget.mode == ScannerMode.barcodeValue) {
      if (mounted) context.pop(raw);
      return;
    }

    await _handleDeepLink(raw);
    // Allow re-scanning if the previous code was not actionable.
    if (mounted) _handling = false;
  }

  Future<void> _handleDeepLink(String raw) async {
    final l10n = AppLocalizations.of(context);
    final link = HomeVaultDeepLink.tryParse(raw);
    if (link == null) {
      if (mounted) showError(context, l10n.scannerUnsupportedQr);
      return;
    }

    if (link.type == DeepLinkType.item) {
      final item = await ref.read(itemsRepositoryProvider).findById(link.id);
      if (!mounted) return;
      if (item == null || item.deletedAt != null) {
        showError(context, l10n.scannerItemNotFound);
        return;
      }
      context.pop();
      context.push('/item?itemId=${item.id}');
    } else {
      final room = await ref.read(roomsRepositoryProvider).findById(link.id);
      if (!mounted) return;
      if (room == null || room.deletedAt != null) {
        showError(context, l10n.scannerRoomNotFound);
        return;
      }
      context.pop();
      context.push('/homes/${room.homeId}/rooms/${room.id}');
    }
  }
}

class _PermissionError extends StatelessWidget {
  const _PermissionError({required this.error});

  final MobileScannerException error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final denied =
        error.errorCode == MobileScannerErrorCode.permissionDenied;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.no_photography_outlined, size: 48),
            const SizedBox(height: 16),
            Text(
              denied
                  ? l10n.scannerCameraPermissionRequired
                  : l10n.scannerCameraCouldNotStart,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
