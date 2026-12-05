import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/game_audio_policy_adapter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('ir.mci.mygame.p2e/game_audio_policy');
  test(
    'Native policy acknowledgement is strict and stage release is scoped',
    () async {
      final calls = <MethodCall>[];
      Object? response = true;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            return call.method == 'release' ? null : response;
          });
      addTearDown(() {
        debugDefaultTargetPlatformOverride = null;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });
      final port = SystemGameAudioPolicyPort();
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(port.supportsBackground, isTrue);
      expect(await port.configure('one', muteWhenSilent: true), isTrue);
      expect(calls.single.arguments, {'stage': 'one', 'muteWhenSilent': true});
      response = false;
      expect(await port.configure('two', muteWhenSilent: false), isFalse);
      response = null;
      await expectLater(
        port.configure('one', muteWhenSilent: true),
        throwsStateError,
      );
      await port.release('one');
      expect(calls.last.arguments, 'one');
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(port.supportsBackground, isFalse);
      expect(await port.silentChanges.toList(), isEmpty);
    },
  );
}
