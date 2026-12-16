import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Today's measured foreground time in installed games opened through MyGame.
///
/// The daily play limit adds this to the in-app HTML5 history. It is zero when
/// the platform cannot measure other apps or the player has not allowed it.
final nativeGamePlayTodayProvider = Provider<Future<Duration> Function()>(
  (_) =>
      () async => Duration.zero,
);

/// Today's play that counts toward the daily limit, or null when neither
/// source has anything to say.
Future<Duration?> countedTodayPlay(
  Duration? html5,
  Future<Duration> Function() readNative,
) async {
  var native = Duration.zero;
  try {
    native = await readNative();
  } on Object {
    // Unmeasured time in another app cannot block or release a game.
  }
  if (html5 == null) return native > Duration.zero ? native : null;
  return html5 + native;
}
