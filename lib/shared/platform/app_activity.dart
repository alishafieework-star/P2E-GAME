import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// True while the app is in the foreground (resumed). Notifications use it to
/// choose between an in-app banner and a system notification (D-455).
final appForegroundProvider = NotifierProvider<AppForeground, bool>(
  AppForeground.new,
);

class AppForeground extends Notifier<bool> with WidgetsBindingObserver {
  @override
  bool build() {
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() => WidgetsBinding.instance.removeObserver(this));
    final current = WidgetsBinding.instance.lifecycleState;
    return current == null || current == AppLifecycleState.resumed;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) =>
      this.state = state == AppLifecycleState.resumed;
}

/// True while a game is actually running. The games stage publishes it through
/// [GamePlaying.set]; features cannot read each other's private stage state.
final gamePlayingProvider = NotifierProvider<GamePlaying, bool>(
  GamePlaying.new,
);

class GamePlaying extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool playing) => state = playing;
}
