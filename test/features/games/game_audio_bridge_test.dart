import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/games/src/stage/game_audio_bridge.dart';
import 'package:mygame_p2e/shared/preferences/device_audio_preferences.dart';
import 'package:mygame_p2e/shared/preferences/device_audio_processing.dart';

void main() {
  test(
    'Spatial accepts only an exact supported processing acknowledgement',
    () async {
      for (final value in [true, false]) {
        final settings = DeviceAudioProcessing(spatial: value);
        final applied = await GameAudioBridge.configureProcessing(settings, (
          source,
        ) async {
          expect(source, contains('"spatial":$value'));
          return '{"version":1,"applied":{"spatial":$value}}';
        });
        expect(applied, {GameAudioProcessingFeature.spatial});
      }
      for (final response in [
        null,
        'invalid',
        '{"version":1,"applied":{"spatial":"true"}}',
        '{"version":2,"applied":{"spatial":true}}',
        '{"version":1,"applied":{"spatial":false}}',
      ]) {
        expect(
          await GameAudioBridge.configureProcessing(
            const DeviceAudioProcessing(),
            (_) async => response,
          ),
          isEmpty,
        );
      }
    },
  );
  test('the HTML5 bridge accepts only matching, declared channels', () async {
    final levels = const DeviceAudioLevels().withLevel(AudioVolume.master, 0);
    final result = await GameAudioBridge.apply(levels, (source) async {
      expect(source, contains('"master":0'));
      expect(source, isNot(contains('"menu"')));
      return '{"version":1,"applied":{"master":0,"music":60,"effects":99,"menu":40}}';
    });
    expect(result, {AudioVolume.master, AudioVolume.music});
  });

  test(
    'unsupported games and malformed or unknown receipts apply nothing',
    () async {
      for (final reply in [
        null,
        '{"version":2,"applied":{"music":60}}',
        '{"version":1,"applied":{"music":"60"}}',
        'invalid JSON',
      ]) {
        expect(
          await GameAudioBridge.apply(
            const DeviceAudioLevels(),
            (_) async => reply,
          ),
          isEmpty,
        );
      }
    },
  );
}
