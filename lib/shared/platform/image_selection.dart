import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';

final class SelectedImage {
  const SelectedImage({required this.name, required this.bytes});
  final String name;
  final Uint8List bytes;
}

/// User-selected file bytes only. Native filesystem paths never enter features.
abstract interface class ImageSelectionPort {
  Future<Result<SelectedImage?>> choose({
    required int maxBytes,
    required String typeLabel,
  });
}

final imageSelectionPortProvider = Provider<ImageSelectionPort>(
  (_) => throw StateError('Image selection composition missing'),
);
