import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/profile_photo_adapter.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/shared/platform/image_selection.dart';
import 'package:mygame_p2e/shared/platform/profile_photo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const adapter = SystemProfilePhoto();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(
    () => messenger.setMockMethodCallHandler(SystemProfilePhoto.channel, null),
  );

  test('passes only the selected source and returns the system JPEG', () async {
    final bytes = Uint8List.fromList([0xff, 0xd8, 0xff, 0xd9]);
    final requests = <String>[];
    messenger.setMockMethodCallHandler(SystemProfilePhoto.channel, (
      call,
    ) async {
      expect(call.method, 'select');
      requests.add(call.arguments as String);
      return bytes;
    });

    for (final source in ProfilePhotoSource.values) {
      final result = await adapter.select(source) as Success<SelectedImage?>;
      expect(result.value?.bytes, bytes);
    }
    expect(requests, ['library', 'camera']);
  });

  test('preserves cancellation and distinguishes camera denial', () async {
    messenger.setMockMethodCallHandler(SystemProfilePhoto.channel, (
      call,
    ) async {
      if (call.arguments == 'camera') {
        throw PlatformException(code: 'camera_denied');
      }
      return null;
    });

    final cancelled = await adapter.select(
      ProfilePhotoSource.library,
    ) as Success<SelectedImage?>;
    expect(cancelled.value, isNull);
    final denied = await adapter.select(
      ProfilePhotoSource.camera,
    ) as Failure<SelectedImage?>;
    expect(denied.error, isA<ForbiddenFailure>());
  });
}
