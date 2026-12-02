import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../core/tokens.dart';

/// A scan code as the camera read it.
typedef QrCodeCallback = void Function(String raw);

/// Builds the camera surface. Everything the page knows about the camera sits
/// behind this seam, so widget and golden tests run without a camera plugin
/// (the same shape the viewer uses for `video_player`).
typedef QrScannerViewBuilder = Widget Function(
  BuildContext context, {
  required QrCodeCallback onCode,
  required Widget unavailable,
});

/// The live surface: the platform's own barcode scanner. The widget renders
/// [unavailable] itself when the camera cannot start (no device, permission
/// refused), so the page degrades to a state it can explain rather than a
/// black rectangle.
Widget liveQrScannerView(
  BuildContext context, {
  required QrCodeCallback onCode,
  required Widget unavailable,
}) {
  return MobileScanner(
    onDetect: (capture) {
      for (final barcode in capture.barcodes) {
        final raw = barcode.rawValue;
        if (raw != null && raw.isNotEmpty) {
          onCode(raw);
          return;
        }
      }
    },
    errorBuilder: (context, error) => unavailable,
    placeholderBuilder: (context) => const ColoredBox(
      color: LumemorPalette.night,
      child: Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: LumemorPalette.creamText,
          ),
        ),
      ),
    ),
  );
}

/// Overridden in tests with a scripted fake.
final qrScannerViewProvider = Provider<QrScannerViewBuilder>(
  (ref) => liveQrScannerView,
);
