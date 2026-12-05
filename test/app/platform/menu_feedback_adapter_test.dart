import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/menu_feedback_adapter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('ir.mci.mygame.p2e/menu_feedback');
  test(
    'Native adapter prepares bundled PCM once and forwards app-local gain',
    () async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            return call.method == 'play' ? true : null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null),
      );
      final port = SystemMenuFeedbackPort();
      expect(await port.play(.32), isTrue);
      expect(await port.play(.1), isTrue);
      expect(calls.map((c) => c.method), ['prepare', 'play', 'play']);
      final bytes = calls.first.arguments as Uint8List;
      expect(String.fromCharCodes(bytes.take(4)), 'RIFF');
      expect(bytes.length, greaterThan(44));
      expect(calls[1].arguments, {'gain': .32});
      expect(await port.play(0), isFalse);
      expect(await port.play(double.nan), isFalse);
      expect(await port.play(2), isFalse);
      expect(calls, hasLength(3));
    },
  );
}
