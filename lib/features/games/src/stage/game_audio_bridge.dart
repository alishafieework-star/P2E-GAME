import 'dart:convert';

import '../../../../shared/preferences/device_audio_preferences.dart';
import '../../../../shared/preferences/device_audio_processing.dart';

enum GameAudioProcessingFeature { spatial }

/// D-258: a game acknowledges only channels it actually applied.
abstract final class GameAudioBridge {
  static Future<Set<GameAudioProcessingFeature>> configureProcessing(
    DeviceAudioProcessing settings,
    Future<Object?> Function(String source) evaluate,
  ) async {
    final payload = jsonEncode({'version': 1, 'spatial': settings.spatial});
    final result = await evaluate('''
      (() => {
        const api = window.MyGameAudio;
        if (!api || typeof api.configureProcessing !== 'function') return null;
        const receipt = api.configureProcessing($payload);
        return receipt == null ? null : JSON.stringify(receipt);
      })();
    ''');
    if (result is! String) return const {};
    try {
      final receipt = jsonDecode(result);
      if (receipt case {
        'version': 1,
        'applied': {'spatial': final bool spatial},
      }) {
        if (spatial == settings.spatial) {
          return {GameAudioProcessingFeature.spatial};
        }
      }
    } on FormatException {
      return const {};
    }
    return const {};
  }

  static const channels = {
    'master': AudioVolume.master,
    'music': AudioVolume.music,
    'effects': AudioVolume.effects,
    'voice': AudioVolume.voice,
  };

  static Future<Set<AudioVolume>> apply(
    DeviceAudioLevels levels,
    Future<Object?> Function(String source) evaluate,
  ) async {
    final requested = {
      for (final entry in channels.entries) entry.key: levels[entry.value],
    };
    final payload = jsonEncode({'version': 1, 'levels': requested});
    final result = await evaluate('''
      (() => {
        const api = window.MyGameAudio;
        if (!api || typeof api.apply !== 'function') return null;
        const receipt = api.apply($payload);
        return receipt == null ? null : JSON.stringify(receipt);
      })();
    ''');
    if (result is! String) return const {};
    try {
      final receipt = jsonDecode(result);
      if (receipt case {'version': 1, 'applied': final Map applied}) {
        return {
          for (final entry in channels.entries)
            if (applied[entry.key] == requested[entry.key]) entry.value,
        };
      }
    } on FormatException {
      return const {};
    }
    return const {};
  }
}
