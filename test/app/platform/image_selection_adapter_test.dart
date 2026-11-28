import 'dart:convert';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/image_selection_adapter.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/shared/platform/image_selection.dart';

import '../../support/shop_identity_image.dart';

void main() {
  test(
    'selection provides bytes/name and a shared Android/iOS image filter',
    () async {
      final bytes = base64Decode(shopIdentityImageBase64);
      final adapter = SystemImageSelection(
        selectImage: (groups) async {
          expect(groups.single.extensions, ['jpg', 'jpeg', 'png']);
          expect(groups.single.uniformTypeIdentifiers, [
            'public.jpeg',
            'public.png',
          ]);
          return XFile.fromData(
            bytes,
            name: 'identity.png',
            path: 'identity.png',
          );
        },
      );
      final result = await adapter.choose(maxBytes: 1024, typeLabel: 'Images');
      final image = (result as Success<SelectedImage?>).value!;
      expect(image.name, 'identity.png');
      expect(image.bytes, bytes);
    },
  );

  test('cancellation does not fabricate a file or failure', () async {
    final result = await SystemImageSelection(selectImage: (_) async => null)
        .choose(maxBytes: 1024, typeLabel: 'Images');
    expect((result as Success<SelectedImage?>).value, isNull);
  });

  test(
    'empty/oversized images and picker failures return typed failures',
    () async {
      for (final bytes in [Uint8List(0), Uint8List(2048)]) {
        final result = await SystemImageSelection(
          selectImage: (_) async =>
              XFile.fromData(bytes, name: 'id.png', path: 'id.png'),
        ).choose(maxBytes: 1024, typeLabel: 'Images');
        expect(
          (result as Failure<SelectedImage?>).error,
          isA<ValidationFailure>(),
        );
      }
      final failed = await SystemImageSelection(
        selectImage: (_) async => throw StateError('picker unavailable'),
      ).choose(maxBytes: 1024, typeLabel: 'Images');
      expect((failed as Failure<SelectedImage?>).error, isA<UnknownFailure>());
    },
  );
}
