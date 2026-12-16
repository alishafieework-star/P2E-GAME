import 'dart:async';
import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../shared/preferences/device_audio_preferences.dart';
import '../../../../shared/preferences/device_audio_processing.dart';
import '../../../../shared/preferences/device_audio_playback.dart';
import '../../../../shared/preferences/device_game_audio.dart';
import '../../../../shared/platform/app_activity.dart';
import '../../../../shared/platform/game_audio_policy.dart';
import '../../../../shared/platform/game_play_history.dart';
import '../../../../shared/platform/native_game_play.dart';
import '../../../../shared/platform/daily_play_limit.dart';
import '../../../../shared/platform/play_reminders.dart';
import '../../../../shared/platform/play_warnings.dart';
import '../../../../shared/navigation/daily_limit_reached_sheet.dart';
import '../../../../core/time/clock.dart';
import '../../../../shared/platform/responsible_break.dart';
import '../../../../shared/navigation/responsible_game_launch.dart';
import '../../../../shared/session/session.dart';
import '../../../../shared/widgets/confirmation_toast.dart';
import '../../../../shared/platform/app_haptics.dart';
import '../../../../shared/preferences/device_haptic_preferences.dart';
import 'game_audio_bridge.dart';
import 'game_audio_host.dart';
import 'game_bridge_controller.dart';
import 'active_game_sessions.dart';
import 'stage_hud.dart';

enum _PlayNotice { interval, night, longSession, unusual }

/// Fullscreen HTML5 Game Stage.
///
/// Runs HTML5 web games inside an isolated, hardware-accelerated WebView.
/// Provides a bidirectional bridge for scoring, rewards, and audio control.
class Html5GameStage extends ConsumerStatefulWidget {
  const Html5GameStage({
    super.key,
    required this.gameId,
    required this.url,
    required this.gameName,
  });

  final String gameId;
  final Uri url;
  final String gameName;

  /// Pushes the game stage as a fullscreen modal route.
  static Future<void> open(
    BuildContext context, {
    required String gameId,
    required Uri url,
    required String gameName,
  }) async {
    if (!await allowResponsibleGameLaunch(context) || !context.mounted) return;
    final container = ProviderScope.containerOf(context);
    await _findAppNavigator(context).push<void>(
      PageRouteBuilder<void>(
        opaque: true,
        pageBuilder: (routeContext, _, _) => UncontrolledProviderScope(
          container: container,
          child: UiIdentityScope(
            routeName: 'game.stage',
            instanceKey: 'game.stage:$gameId',
            child: Html5GameStage(gameId: gameId, url: url, gameName: gameName),
          ),
        ),
        transitionsBuilder: (context, animation, _, child) {
          if (MediaQuery.disableAnimationsOf(context)) return child;
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  /// Finds the highest [NavigatorState] within the application's [ProviderScope],
  /// preventing modal routes from escaping the simulated device frame into
  /// host tools like the Inspector.
  static NavigatorState _findAppNavigator(BuildContext context) {
    NavigatorState? appNavigator;
    context.visitAncestorElements((element) {
      if (element.widget is ProviderScope) {
        return false;
      }
      if (element is StatefulElement && element.state is NavigatorState) {
        appNavigator = element.state as NavigatorState;
      }
      return true;
    });
    return appNavigator ?? Navigator.of(context);
  }

  @override
  ConsumerState<Html5GameStage> createState() => _Html5GameStageState();
}

class _Html5GameStageState extends ConsumerState<Html5GameStage>
    with WidgetsBindingObserver {
  static int _nextPolicy = 0;
  late final String _policyId;
  late final GameAudioPolicyPort _policyPort;
  StreamSubscription<bool>? _silentSubscription;
  Future<void> _policyWrites = Future.value();
  DeviceAudioPlayback? _playback;
  bool _policyQueued = false;
  bool _phoneSilent = false;
  int _silentRevision = 0;
  late AppLifecycleState _lifecycle;
  InAppWebViewController? _controller;
  bool _hudVisible = true;
  bool _endingForAccountChange = false;
  bool _audioDocumentReady = false;
  int _audioRevision = 0;
  late final void Function() _unregisterSession;
  late final GamePlayHistory? _playHistory;
  late final SessionScope _stageScope;
  ActiveGamePlay? _playing;
  Future<void> _playWrites = Future.value();
  bool _stageCurrent = false;
  bool _checkingBreak = false;
  bool _limitSheet = false;
  bool _limitRetired = false;
  Duration? _graceUntil;
  DateTime? _limitDay;
  Timer? _limitTimer;
  int _limitGeneration = 0;
  final _reminderElapsed = Stopwatch();
  Duration? _reminderInterval;
  DateTime? _lastLateNightReminder;
  Timer? _reminderTimer;
  _PlayNotice? _playNotice;
  int _reminderSerial = 0;
  final _continuousPlay = Stopwatch();
  bool _longWarningShown = false;
  Timer? _warningTimer;
  late final GamePlaying _playingSignal;
  int _warningGeneration = 0;

  @override
  void initState() {
    super.initState();
    _policyId = 'stage-${++_nextPolicy}';
    _policyPort = ref.read(gameAudioPolicyPortProvider);
    _playHistory = ref.read(gamePlayHistoryProvider);
    _playingSignal = ref.read(gamePlayingProvider.notifier);
    _stageScope = ref.read(sessionScopeProvider);
    _lifecycle =
        WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
    _silentSubscription = _policyPort.silentChanges.listen(
      (silent) {
        if (!_acceptGameEvents) return;
        _silentRevision++;
        _phoneSilent = silent;
        unawaited(
          _applyAudio(ref.read(gameAudioLevelsProvider(widget.gameId)).value),
        );
      },
      onError: (Object _, StackTrace _) {
        if (_acceptGameEvents) _failAudioHost();
      },
    );
    _unregisterSession = ref
        .read(activeGameSessionsProvider)
        .register(_endForAccountChange);
    // Request fullscreen immersion and lock portrait orientation during gameplay.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stageCurrent = ModalRoute.isCurrentOf(context) ?? true;
    _syncPlay(ref.read(gameBridgeProvider));
  }

  void _syncPlay(GameSessionState state) {
    if (_playHistory == null) return;
    if (_acceptGameEvents &&
        !_limitSheet &&
        !_limitRetired &&
        _stageCurrent &&
        _lifecycle == AppLifecycleState.resumed &&
        _audioDocumentReady &&
        state.isReady &&
        !state.isPaused &&
        !state.isGameOver &&
        !state.loadFailed) {
      if (_playing == null) {
        _playing = _playHistory.begin(widget.gameId);
        if (_playing != null) {
          _continuousPlay.start();
          _publishPlaying(true);
        }
        _scheduleLimit();
        _scheduleReminders();
        _scheduleWarnings();
      }
      return;
    }
    unawaited(_finishPlay());
  }

  /// Tells notifications a game is running so banners can wait (D-459). The
  /// write is deferred: it can start from build or dispose.
  void _publishPlaying(bool playing) {
    final signal = _playingSignal;
    scheduleMicrotask(() {
      try {
        signal.set(playing);
      } on Object {
        // The provider scope is already gone.
      }
    });
  }

  Future<void> _finishPlay() {
    _limitGeneration++;
    _limitTimer?.cancel();
    _limitTimer = null;
    _reminderTimer?.cancel();
    _reminderElapsed.stop();
    _warningGeneration++;
    _warningTimer?.cancel();
    _continuousPlay
      ..stop()
      ..reset();
    _longWarningShown = false;
    final play = _playing;
    _playing = null;
    _publishPlaying(false);
    if (play != null) {
      _playWrites = play.finish().catchError((Object _) {});
    }
    return _playWrites;
  }

  void _scheduleLimit() {
    _limitTimer?.cancel();
    final generation = ++_limitGeneration;
    if (_playing == null || _limitSheet || _limitRetired) return;
    final policy = ref.read(dailyPlayLimitProvider);
    if (policy == null || policy.duration <= Duration.zero) return;
    _limitTimer = Timer(
      Duration.zero,
      () => unawaited(_checkLimit(policy, generation)),
    );
  }

  bool _currentLimit(int generation) =>
      _acceptGameEvents &&
      generation == _limitGeneration &&
      _playing != null &&
      ref.read(sessionScopeProvider) == _stageScope;

  void _scheduleReminders() {
    _reminderTimer?.cancel();
    final settings = ref.read(playRemindersProvider);
    if (_reminderInterval != settings?.interval) {
      _reminderInterval = settings?.interval;
      _reminderElapsed.reset();
    }
    _reminderElapsed.stop();
    if (!_acceptGameEvents ||
        _playing == null ||
        settings == null ||
        ref.read(sessionScopeProvider) != _stageScope) {
      return;
    }
    final periodic = settings.interval > Duration.zero;
    if (periodic) _reminderElapsed.start();
    if (_playNotice != null) return;
    final now = ref.read(clockProvider).now().toLocal();
    final night = DateTime(now.year, now.month, now.day, 23);
    final potentiallyLate =
        settings.lateNight && _lastLateNightReminder != night;
    final delays = [
      if (periodic) settings.interval - _reminderElapsed.elapsed,
      if (potentiallyLate) night.difference(now),
      if (settings.lateNight) const Duration(minutes: 1),
    ];
    if (delays.isEmpty) return;
    final delay = delays.reduce((a, b) => a < b ? a : b);
    _reminderTimer = Timer(delay.isNegative ? Duration.zero : delay, () {
      if (!_acceptGameEvents ||
          _playNotice != null ||
          _playing == null ||
          ref.read(sessionScopeProvider) != _stageScope) {
        return;
      }
      final time = ref.read(clockProvider).now().toLocal();
      final localNight = DateTime(time.year, time.month, time.day, 23);
      final late =
          settings.lateNight &&
          !time.isBefore(localNight) &&
          _lastLateNightReminder != localNight;
      final due = periodic && _reminderElapsed.elapsed >= settings.interval;
      if (late) _lastLateNightReminder = localNight;
      if (due) _reminderElapsed.reset();
      if (late || due) {
        _revealPlayNotice(late ? _PlayNotice.night : _PlayNotice.interval);
      }
      _scheduleReminders();
    });
  }

  void _revealPlayNotice(_PlayNotice notice) {
    setState(() {
      _playNotice = notice;
      _reminderSerial++;
    });
  }

  void _dismissPlayNotice() {
    setState(() => _playNotice = null);
    _scheduleReminders();
    _scheduleWarnings();
  }

  void _scheduleWarnings() {
    _warningTimer?.cancel();
    final generation = ++_warningGeneration;
    if (!_acceptGameEvents || _playing == null || _playNotice != null) return;
    final policy = ref.read(playWarningsProvider);
    if (policy == null ||
        (policy.longSession == null && policy.unusualPercent == null)) {
      return;
    }
    _warningTimer = Timer(
      Duration.zero,
      () => unawaited(_checkWarnings(generation, policy)),
    );
  }

  bool _canCheckWarnings(int generation) =>
      _acceptGameEvents &&
      generation == _warningGeneration &&
      _playing != null &&
      _playNotice == null &&
      ref.read(sessionScopeProvider) == _stageScope;

  Future<void> _checkWarnings(int generation, PlayWarnings policy) async {
    if (!_canCheckWarnings(generation)) return;
    final threshold = _longWarningShown ? null : policy.longSession;
    final untilLongSession = threshold == null
        ? null
        : threshold - _continuousPlay.elapsed;
    if (untilLongSession != null && untilLongSession <= Duration.zero) {
      _longWarningShown = true;
      _revealPlayNotice(_PlayNotice.longSession);
      return;
    }
    final now = ref.read(clockProvider).now().toLocal();
    final date = DateTime.utc(now.year, now.month, now.day);
    final seen = ref.read(unusualPlayNoticeProvider);
    Duration? unusualCheck;
    if (policy.unusualPercent case final percent?) {
      final untilMidnight = DateTime(
        now.year,
        now.month,
        now.day + 1,
      ).difference(now);
      unusualCheck = untilMidnight;
      if (seen.day != date) {
        const retry = Duration(minutes: 1);
        unusualCheck = retry < untilMidnight ? retry : untilMidnight;
        Duration? remaining;
        try {
          final history = await _playHistory!.readRecent();
          remaining = timeUntilUnusualPlay(history, date, percent);
        } on Object {
          // A failed observation is unknown and can be retried while playing.
        }
        if (!_canCheckWarnings(generation)) return;
        if (remaining != null && remaining <= Duration.zero) {
          seen.day = date;
          _revealPlayNotice(_PlayNotice.unusual);
          return;
        }
        if (remaining != null && remaining < unusualCheck) {
          unusualCheck = remaining;
        }
      }
    }
    final delays = [?untilLongSession, ?unusualCheck];
    if (delays.isEmpty) return;
    _warningTimer = Timer(
      delays.reduce((a, b) => a < b ? a : b),
      () => unawaited(_checkWarnings(generation, policy)),
    );
  }

  Future<void> _checkLimit(DailyPlayLimit policy, int generation) async {
    if (!_currentLimit(generation)) return;
    final now = ref.read(clockProvider).now().toLocal();
    final day = DateTime(now.year, now.month, now.day);
    if (_limitDay != day) {
      _limitDay = day;
      _graceUntil = null;
    }
    Duration? used;
    try {
      final html5 = await readTodayGamePlay(_playHistory);
      if (!_currentLimit(generation)) return;
      used = html5 == null
          ? null
          : await countedTodayPlay(
              html5,
              ref.read(nativeGamePlayTodayProvider),
            );
    } on Object {
      // Unknown time cannot become a measured threshold.
    }
    if (!_currentLimit(generation)) return;
    final lock = policy.action == DailyPlayLimitAction.lock;
    final budget = !lock && (_graceUntil ?? Duration.zero) > policy.duration
        ? _graceUntil!
        : policy.duration;
    final remaining = used == null ? null : budget - used;
    if (remaining == null || remaining > Duration.zero) {
      final untilMidnight = DateTime(
        now.year,
        now.month,
        now.day + 1,
      ).difference(now);
      final delay = [
        const Duration(minutes: 1),
        ?remaining,
        untilMidnight,
      ].reduce((a, b) => a < b ? a : b);
      _limitTimer = Timer(
        delay,
        () => unawaited(_checkLimit(policy, generation)),
      );
      return;
    }
    await _onDailyLimit(policy, day, used!);
  }

  Future<void> _onDailyLimit(
    DailyPlayLimit policy,
    DateTime day,
    Duration reachedAt,
  ) async {
    final lock = policy.action == DailyPlayLimitAction.lock;
    setState(() {
      _limitSheet = true;
      _limitRetired = lock;
      _playNotice = null;
    });
    final finished = _finishPlay();
    if (!lock) _togglePause();
    await finished;
    if (!mounted ||
        !_acceptGameEvents ||
        ref.read(sessionScopeProvider) != _stageScope) {
      return;
    }
    final extend = await showDailyLimitReached(
      context,
      limit: policy.duration,
      canContinue: !lock,
    );
    if (!mounted ||
        !_acceptGameEvents ||
        ref.read(sessionScopeProvider) != _stageScope) {
      return;
    }
    if (!extend || lock) {
      if (ModalRoute.isCurrentOf(context) == true) _onExit();
      return;
    }
    _graceUntil = reachedAt + const Duration(minutes: 15);
    _limitDay = day;
    setState(() => _limitSheet = false);
    if (ref.read(gameBridgeProvider).isPaused) _togglePause();
  }

  @override
  void dispose() {
    _endingForAccountChange = true;
    unawaited(_finishPlay());
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_silentSubscription?.cancel());
    unawaited(
      _policyWrites
          .then((_) => _policyPort.release(_policyId))
          .catchError((Object _) {}),
    );
    _unregisterSession();
    // Restore system chrome and orientation when leaving the stage.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  Future<void> _endForAccountChange() async {
    if (!mounted || _endingForAccountChange) return;
    _endingForAccountChange = true;
    final finishPlay = _finishPlay();
    ref.read(gameBridgeProvider.notifier).reset();
    final route = ModalRoute.of(context);
    final navigator = Navigator.of(context);
    try {
      await _controller?.stopLoading();
    } finally {
      await finishPlay;
      if (mounted && route != null && route.isActive) {
        navigator.removeRoute(route);
      }
    }
  }

  bool get _acceptGameEvents => mounted && !_endingForAccountChange;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycle = state;
    if (_acceptGameEvents) {
      _syncPlay(ref.read(gameBridgeProvider));
      if (state == AppLifecycleState.resumed) unawaited(_recheckBreak());
      unawaited(
        _applyAudio(ref.read(gameAudioLevelsProvider(widget.gameId)).value),
      );
    }
  }

  Future<void> _recheckBreak() async {
    final gateway = ref.read(responsibleBreakGatewayProvider);
    if (gateway == null || _checkingBreak || !_acceptGameEvents) return;
    _checkingBreak = true;
    try {
      final restriction = await gateway.read();
      if (restriction.activeUntil != null &&
          _acceptGameEvents &&
          _lifecycle == AppLifecycleState.resumed &&
          ref.read(sessionScopeProvider) == _stageScope &&
          identical(ref.read(responsibleBreakGatewayProvider), gateway)) {
        await _endForAccountChange();
      }
    } on Object {
      // An unconfirmed read cannot remove an already loaded game.
    } finally {
      _checkingBreak = false;
    }
  }

  Future<void> _stopForConfirmedBreak() async {
    try {
      await _endForAccountChange();
    } on Object {
      // Native retirement removes the route even if stopLoading throws.
    }
  }

  int _effectiveMaster(int requested) =>
      _lifecycle == AppLifecycleState.detached
      ? 0
      : _playback?.master(
              requested,
              foreground: _lifecycle == AppLifecycleState.resumed,
              silent: _phoneSilent,
            ) ??
            0;

  void _configurePlayback(DeviceAudioPlayback? settings) {
    if (settings == null || !_acceptGameEvents) return;
    _policyQueued = true;
    _policyWrites = _policyWrites.then((_) async {
      if (!_acceptGameEvents) return;
      try {
        final silentRevision = _silentRevision;
        final silent = await _policyPort.configure(
          _policyId,
          muteWhenSilent: settings.muteWhenSilent,
        );
        if (!_acceptGameEvents) return;
        final applied = settings.copyWith(
          background: settings.background && _policyPort.supportsBackground,
        );
        if (silentRevision == _silentRevision) _phoneSilent = silent;
        setState(() => _playback = applied);
        await _controller?.setSettings(
          settings: InAppWebViewSettings(
            allowBackgroundAudioPlaying: applied.background,
          ),
        );
        if (_acceptGameEvents) {
          await _applyAudio(
            ref.read(gameAudioLevelsProvider(widget.gameId)).value,
          );
        }
      } on Object {
        if (_acceptGameEvents) _failAudioHost();
      } finally {
        _policyQueued = false;
      }
    });
  }

  Future<void> _applyAudio(DeviceAudioLevels? levels) async {
    final controller = _controller;
    final processing = ref.read(deviceAudioProcessingProvider).value;
    if (!_acceptGameEvents ||
        !_audioDocumentReady ||
        controller == null ||
        levels == null ||
        _playback == null ||
        processing == null) {
      return;
    }
    final revision = ++_audioRevision;
    final master = _effectiveMaster(levels[AudioVolume.master]);
    var hostAcknowledged = false;
    try {
      final host = await GameAudioHost.apply(
        master,
        (source) => controller.evaluateJavascript(source: source),
        mono: processing.mono,
        background: _playback!.background,
      );
      if (!_acceptGameEvents || revision != _audioRevision) return;
      if (host == null) {
        _failAudioHost();
        return;
      }
      hostAcknowledged = true;
      var processingApplied = const <GameAudioProcessingFeature>{};
      try {
        processingApplied = await GameAudioBridge.configureProcessing(
          processing,
          (source) => controller.evaluateJavascript(source: source),
        );
      } on Exception {
        // Optional processing support must not prevent ordinary channel levels.
      }
      if (!_acceptGameEvents || revision != _audioRevision) return;
      final applied = await GameAudioBridge.apply(
        // D-264: host owns Master once; optional SDK owns its separate channels.
        levels.withLevel(AudioVolume.master, 100),
        (source) => controller.evaluateJavascript(source: source),
      );
      if (!_acceptGameEvents || revision != _audioRevision) return;
      assert(() {
        final hostStatus =
            (host['limitedMedia'] as int? ?? 0) > 0 ||
                (host['limitedMonoMedia'] as int? ?? 0) > 0
            ? 'partial'
            : 'applied';
        debugPrint(
          'Host game audio $hostStatus: master=$master, mono=${host['mono']}, monoContexts=${host['monoContexts']}, limitedMonoMedia=${host['limitedMonoMedia']}, media=${host['media']}, contexts=${host['contexts']}, limitedMedia=${host['limitedMedia']}, background=${host['background']}, effectiveMaster=${host['effectiveMaster']}',
        );
        debugPrint(
          'Game audio processing applied: ${processingApplied.map((feature) => '${feature.name}=${processing.spatial}').join(', ')}',
        );
        debugPrint(
          'Game audio applied: ${applied.map((channel) => '${channel.name}=${channel == AudioVolume.master ? 100 : levels[channel]}').join(', ')}',
        );
        return true;
      }());
    } on Exception {
      if (_acceptGameEvents &&
          revision == _audioRevision &&
          !hostAcknowledged) {
        _failAudioHost();
      }
      // A channel SDK failure does not remove the already-applied host Master.
    }
  }

  void _failAudioHost() {
    _playback = null;
    _audioDocumentReady = false;
    _controller = null;
    // Dispose the WebView instead of leaving uncontrolled audio behind an error.
    ref.read(gameBridgeProvider.notifier).markLoadFailed();
  }

  void _setupBridgeHandlers(InAppWebViewController controller) {
    controller.addJavaScriptHandler(
      handlerName: 'onHaptic',
      callback: (args) async {
        if (!_acceptGameEvents ||
            args.length != 1 ||
            args.first is! Map ||
            args.first['version'] != 1 ||
            args.first['event'] != 'impact') {
          return;
        }
        await ref.read(appHapticsProvider).emit(HapticEvent.game);
      },
    );
    controller.addJavaScriptHandler(
      handlerName: 'onGameReady',
      callback: (_) {
        if (!_acceptGameEvents) return;
        ref.read(gameBridgeProvider.notifier).markReady();
        unawaited(
          _applyAudio(ref.read(gameAudioLevelsProvider(widget.gameId)).value),
        );
      },
    );

    controller.addJavaScriptHandler(
      handlerName: 'onScore',
      callback: (args) {
        if (!_acceptGameEvents) return;
        if (args.isNotEmpty && args[0] is num) {
          final score = (args[0] as num).toInt();
          ref.read(gameBridgeProvider.notifier).updateScore(score);
        }
      },
    );

    controller.addJavaScriptHandler(
      handlerName: 'onReward',
      callback: (args) {
        if (!_acceptGameEvents) return;
        if (args.isNotEmpty && args[0] is num) {
          final pts = (args[0] as num).toInt();
          ref.read(gameBridgeProvider.notifier).addReward(pts);
        }
      },
    );

    controller.addJavaScriptHandler(
      handlerName: 'onGameOver',
      callback: (_) {
        if (!_acceptGameEvents) return;
        ref.read(gameBridgeProvider.notifier).setGameOver();
      },
    );
  }

  void _togglePause() {
    if (!_acceptGameEvents) return;
    final notifier = ref.read(gameBridgeProvider.notifier);
    final isPaused = ref.read(gameBridgeProvider).isPaused;
    if (isPaused) {
      _controller?.evaluateJavascript(
        source: 'window.dispatchEvent(new CustomEvent("p2e:resume"));',
      );
    } else {
      _controller?.evaluateJavascript(
        source: 'window.dispatchEvent(new CustomEvent("p2e:pause"));',
      );
    }
    notifier.togglePause();
  }

  void _onExit() {
    unawaited(_finishPlay());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(deviceHapticSettingsProvider);
    ref.listen(dailyPlayLimitProvider, (_, _) => _scheduleLimit());
    ref.listen(playRemindersProvider, (_, _) => _scheduleReminders());
    ref.listen(playWarningsProvider, (_, _) => _scheduleWarnings());
    ref.listen(responsibleBreakStartedProvider, (_, until) {
      if (until != null &&
          _acceptGameEvents &&
          ref.read(sessionScopeProvider) == _stageScope) {
        unawaited(_stopForConfirmedBreak());
      }
    });
    ref.listen(gameBridgeProvider, (_, state) => _syncPlay(state));
    ref.listen(gameAudioLevelsProvider(widget.gameId), (_, next) {
      unawaited(_applyAudio(next.value));
    });
    ref.listen(deviceAudioProcessingProvider, (_, next) {
      unawaited(
        _applyAudio(ref.read(gameAudioLevelsProvider(widget.gameId)).value),
      );
    });
    ref.listen(
      deviceAudioPlaybackProvider,
      (_, next) => _configurePlayback(next.value),
    );
    final strings = AppLocalizations.of(context);
    final session = ref.watch(gameBridgeProvider);
    final audioSupport = ref.watch(gameAudioDocumentStartProvider);
    final processing = ref.watch(deviceAudioProcessingProvider);
    final playback = ref.watch(deviceAudioPlaybackProvider);
    final gameLevels = ref.watch(gameAudioLevelsProvider(widget.gameId));
    if (_playback == null &&
        !_policyQueued &&
        !session.loadFailed &&
        playback.value != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_playback == null && !_policyQueued && _acceptGameEvents) {
          _configurePlayback(playback.value);
        }
      });
    }
    if (!session.loadFailed &&
        !audioSupport.isLoading &&
        (audioSupport.hasError ||
            audioSupport.value == false ||
            processing.hasError ||
            gameLevels.hasError ||
            playback.hasError)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_acceptGameEvents && !ref.read(gameBridgeProvider).loadFailed) {
          _failAudioHost();
        }
      });
    }
    final pageBg = GameDetailsRoles.page.resolve(context);
    final emphasisColor = GameDetailsRoles.emphasis.resolve(context);

    return Scaffold(
      backgroundColor: pageBg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── WebView ────────────────────────────────────────────────────────
          if (!_limitRetired &&
              !session.loadFailed &&
              _playback != null &&
              !audioSupport.isLoading &&
              !audioSupport.hasError &&
              audioSupport.value == true)
            InAppWebView(
              initialUserScripts: UnmodifiableListView([
                UserScript(
                  groupName: 'mygame.host-audio',
                  source: GameAudioHost.install(
                    processing.value == null
                        ? 0
                        : _effectiveMaster(
                            ref
                                    .read(
                                      gameAudioLevelsProvider(widget.gameId),
                                    )
                                    .value?[AudioVolume.master] ??
                                0,
                          ),
                    mono: processing.value?.mono ?? false,
                    background: _playback?.background ?? false,
                  ),
                  injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
                  forMainFrameOnly: false,
                ),
              ]),
              initialFile: widget.url.scheme == 'asset'
                  ? widget.url.path
                  : null,
              initialUrlRequest: widget.url.scheme != 'asset'
                  ? URLRequest(url: WebUri.uri(widget.url))
                  : null,
              initialSettings: InAppWebViewSettings(
                javaScriptEnabled: true,
                mediaPlaybackRequiresUserGesture: false,
                allowsInlineMediaPlayback: true,
                allowBackgroundAudioPlaying: _playback?.background ?? false,
                transparentBackground: true,
                useHybridComposition: true,
                supportZoom: false,
                disableContextMenu: true,
                hardwareAcceleration: true,
                domStorageEnabled: true,
                databaseEnabled: true,
                mixedContentMode: MixedContentMode.MIXED_CONTENT_ALWAYS_ALLOW,
                javaScriptCanOpenWindowsAutomatically: false,
              ),
              shouldOverrideUrlLoading: (controller, navigationAction) async {
                return NavigationActionPolicy.ALLOW;
              },
              onWebViewCreated: (controller) {
                if (!_acceptGameEvents) return;
                _controller = controller;
                _setupBridgeHandlers(controller);
              },
              onLoadStart: (_, _) {
                _audioDocumentReady = false;
                _audioRevision++;
                unawaited(_finishPlay());
              },
              onLoadStop: (controller, url) {
                if (!_acceptGameEvents) return;
                _audioDocumentReady = true;
                unawaited(
                  _applyAudio(
                    ref.read(gameAudioLevelsProvider(widget.gameId)).value,
                  ),
                );
                ref.read(gameBridgeProvider.notifier).markReady();
                // Inject CSS reset to prevent layout jitter, zooming or text selection
                controller.evaluateJavascript(
                  source: '''
                (function() {
                  var style = document.createElement('style');
                  style.textContent = [
                    'html, body {',
                    '  margin: 0; padding: 0; overflow: hidden;',
                    '  width: 100%; height: 100%;',
                    '  touch-action: none;',
                    '  -webkit-touch-callout: none;',
                    '  -webkit-user-select: none;',
                    '  user-select: none;',
                    '}'
                  ].join('\\n');
                  document.head.appendChild(style);
                })();
              ''',
                );
              },
              onReceivedError: (_, request, _) {
                if (!_acceptGameEvents) return;
                if (request.isForMainFrame ?? false) {
                  ref.read(gameBridgeProvider.notifier).markLoadFailed();
                }
              },
              onReceivedHttpError: (_, request, _) {
                if (_acceptGameEvents && request.isForMainFrame == true) {
                  ref.read(gameBridgeProvider.notifier).markLoadFailed();
                }
              },
              onConsoleMessage: (controller, consoleMessage) {
                // Third-party game text: debug builds only (audit 3, F11).
                assert(() {
                  debugPrint(
                    'GameJS: [${consoleMessage.messageLevel}] '
                    '${consoleMessage.message}',
                  );
                  return true;
                }());
              },
            ),

          // ── HUD Overlay ────────────────────────────────────────────────────
          if (_hudVisible)
            StageHud(
              session: session,
              gameName: widget.gameName,
              onExit: _onExit,
              onTogglePause: _togglePause,
              onHide: () => setState(() => _hudVisible = false),
            ),

          // ── Reveal HUD Tab (shown when HUD is hidden) ──────────────────────
          if (!_hudVisible)
            SafeArea(
              child: Align(
                alignment: AlignmentDirectional.topEnd,
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(
                    GameDetailsTokens.pagePadding,
                  ),
                  child: Semantics(
                    label: strings.gameStageShowControls,
                    button: true,
                    child: GestureDetector(
                      onTap: () => setState(() => _hudVisible = true),
                      behavior: HitTestBehavior.opaque,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: GameDetailsRoles.card.resolve(context),
                          shape: BoxShape.circle,
                          border: GameDetailsStrokes.card.resolve(context),
                        ),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.all(
                            GameDetailsTokens.statsGap,
                          ),
                          child: AssetAppIcon(
                            AppIconId.visibility,
                            size: GameDetailsTokens.star,
                            color: emphasisColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

          // ── Loading Skeleton / Overlay ────────────────────────────────────
          if (!session.isReady && !session.loadFailed)
            DecoratedBox(
              decoration: BoxDecoration(color: pageBg),
              child: Center(
                child: SizedBox.square(
                  dimension: GameDetailsTokens.playIcon,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: emphasisColor,
                  ),
                ),
              ),
            ),

          // ── Error Fallback View ───────────────────────────────────────────
          if (session.loadFailed)
            DecoratedBox(
              decoration: BoxDecoration(color: pageBg),
              child: Center(
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(
                    GameDetailsTokens.pagePadding,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        strings.gameLoadError,
                        style: GameDetailsText.numberLarge.copyWith(
                          color: emphasisColor,
                        ),
                      ),
                      const SizedBox(height: GameDetailsTokens.primaryGap),
                      AppButton(
                        elementId: 'stage.retry',
                        label: strings.gameStageRetry,
                        family: AppButtonFamily.fill,
                        size: AppButtonSize.medium,
                        type: AppButtonType.tonal,
                        onPressed: () {
                          ref.invalidate(gameAudioDocumentStartProvider);
                          if (ref
                              .read(deviceGameAudioOverridesProvider)
                              .hasError) {
                            ref.invalidate(deviceGameAudioOverridesProvider);
                          }
                          if (ref.read(deviceAudioLevelsProvider).hasError) {
                            ref.invalidate(deviceAudioLevelsProvider);
                          }
                          if (ref
                              .read(deviceAudioProcessingProvider)
                              .hasError) {
                            ref.invalidate(deviceAudioProcessingProvider);
                          }
                          if (ref.read(deviceAudioPlaybackProvider).hasError) {
                            ref.invalidate(deviceAudioPlaybackProvider);
                          }
                          _configurePlayback(
                            ref.read(deviceAudioPlaybackProvider).value,
                          );
                          ref.read(gameBridgeProvider.notifier).reset();
                          _controller?.reload();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (_playNotice case final notice?)
            ConfirmationToast(
              key: ValueKey(_reminderSerial),
              serial: _reminderSerial,
              message: switch (notice) {
                _PlayNotice.interval => strings.accountResponsibleBreakNudge,
                _PlayNotice.night => strings.accountResponsibleNightNudge,
                _PlayNotice.longSession => strings.accountResponsibleLongNudge,
                _PlayNotice.unusual => strings.accountResponsibleUnusualNudge,
              },
              showCheck: false,
              onDismiss: _dismissPlayNotice,
            ),
        ],
      ),
    );
  }
}
