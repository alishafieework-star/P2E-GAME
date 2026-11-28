import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// OS handoff boundary. Product widgets supply PNG bytes, never filesystem paths.
abstract interface class ReceiptExportPort {
  Future<void> savePng(
    Uint8List bytes, {
    required String fileName,
    required Rect origin,
  });
}

final receiptExportPortProvider = Provider<ReceiptExportPort>(
  (_) => throw StateError('Receipt export composition missing'),
);
