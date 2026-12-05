import 'dart:async';
import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../shared/preferences/device_audio_preferences.dart';
import '../../../../shared/preferences/device_audio_processing.dart';
import '../../../../shared/preferences/device_audio_playback.dart';
import '../../../../shared/preferences/device_game_audio.dart';
import '../../../../shared/platform/game_audio_policy.dart';
import '../../../../shared/platform/app_haptics.dart';
import '../../../../shared/preferences/device_haptic_preferences.dart';
import 'game_audio_bridge.dart';
import 'game_audio_host.dart';
import 'game_bridge_controller.dart';
import 'active_game_sessions.dart';
import 'stage_hud.dart';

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
  }) {
    final container = ProviderScope.containerOf(context);
    return _findAppNavigator(context).push(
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

  @override
  void initState() {
    super.initState();
    _policyId = 'stage-${++_nextPolicy}';
    _policyPort = ref.read(gameAudioPolicyPortProvider);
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
  void dispose() {
    _endingForAccountChange = true;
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
    ref.read(gameBridgeProvider.notifier).reset();
    final route = ModalRoute.of(context);
    final navigator = Navigator.of(context);
    try {
      await _controller?.stopLoading();
    } finally {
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
      unawaited(
        _applyAudio(ref.read(gameAudioLevelsProvider(widget.gameId)).value),
      );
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
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(deviceHapticSettingsProvider);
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
          if (!session.loadFailed &&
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
              onConsoleMessage: (controller, consoleMessage) {
                debugPrint(
                  'GameJS: [${consoleMessage.messageLevel}] ${consoleMessage.message}',
                );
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
        ],
      ),
    );
  }
}
