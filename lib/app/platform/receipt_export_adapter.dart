import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:share_plus/share_plus.dart';

import '../../shared/platform/receipt_export.dart';

/// Native share/save UI is provided by the OS; no platform styling in the UI.
class SystemReceiptExport implements ReceiptExportPort {
  const SystemReceiptExport();

  @override
  Future<void> savePng(
    Uint8List bytes, {
    required String fileName,
    required Rect origin,
  }) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: 'image/png')],
        fileNameOverrides: [fileName],
        sharePositionOrigin: origin,
      ),
    );
  }
}
