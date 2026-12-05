import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/invite_media_adapter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('direct QR save sends original PNG bytes only to the system gallery channel', () async {
    const channel = MethodChannel('ir.mci.mygame.p2e/invite_gallery');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final png = Uint8List.fromList([0x89, 0x50, 0x4e, 0x47]);
    final received = <MethodCall>[];
    var permission = false;
    messenger.setMockMethodCallHandler(channel, (call) async {
      received.add(call);
      if (call.method == 'ensureAccess') return permission;
      if (call.method == 'savePng' && permission) return null;
      throw PlatformException(code: 'gallery_access_denied');
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    const gallery = SystemInviteGallery();
    expect(await gallery.ensureAccess(), isFalse);
    permission = true;
    expect(await gallery.ensureAccess(), isTrue);
    await gallery.savePng(png);

    expect(received.map((call) => call.method), [
      'ensureAccess',
      'ensureAccess',
      'savePng',
    ]);
    expect(received.last.arguments, png);
  });

  test('native write failure is observable by the QR sheet', () async {
    const channel = MethodChannel('ir.mci.mygame.p2e/invite_gallery');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async {
      throw PlatformException(code: 'gallery_write_failed');
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    expect(
      const SystemInviteGallery().savePng(Uint8List(1)),
      throwsA(
        isA<PlatformException>().having(
          (error) => error.code,
          'code',
          'gallery_write_failed',
        ),
      ),
    );
  });
}
