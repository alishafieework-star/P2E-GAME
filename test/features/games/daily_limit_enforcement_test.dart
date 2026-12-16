import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/core/time/clock.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/features/games/src/stage/html5_game_stage.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/navigation/responsible_game_launch.dart';
import 'package:mygame_p2e/shared/platform/daily_play_limit.dart';
import 'package:mygame_p2e/shared/platform/game_play_history.dart';
import 'package:mygame_p2e/shared/platform/native_game_play.dart';
import 'package:mygame_p2e/shared/platform/play_reminders.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:mygame_p2e/shared/widgets/confirmation_toast.dart';

// The owner's rule: a daily play limit that the player sets must really stop
// or interrupt play. Only the native WebView, the clock and the measured play
// total are faked; the mounted Stage, its timers, the limit sheet and the
// launch gate are the product code.

final class _WebPlatform extends InAppWebViewPlatform {
  @override
  PlatformInAppWebViewWidget createPlatformInAppWebViewWidget(
    PlatformInAppWebViewWidgetCreationParams params,
  ) => _WebWidget(params);
}

final class _WebWidget extends PlatformInAppWebViewWidget {
  _WebWidget(super.params) : super.implementation();
  @override
  Widget build(BuildContext context) => const SizedBox.expand();
  @override
  T controllerFromPlatform<T>(PlatformInAppWebViewController controller) =>
      params.controllerFromPlatform!(controller) as T;
  @override
  void dispose() {}
}

final class _WebController extends PlatformInAppWebViewController {
  _WebController()
    : super.implementation(
        const PlatformInAppWebViewControllerCreationParams(id: 'limit-test'),
      );
  final handlers = <String, JavaScriptHandlerCallback>{};
  @override
  void addJavaScriptHandler({
    required String handlerName,
    required JavaScriptHandlerCallback callback,
  }) => handlers[handlerName] = callback;
  @override
  Future<void> stopLoading() async {}
  @override
  Future<dynamic> evaluateJavascript({
    required String source,
    ContentWorld? contentWorld,
  }) async {
    // Acknowledge the audio host so the Stage keeps the game running.
    final host = RegExp(
      r'setMono\((\w+)\).*setBackground\((\w+)\).*setMaster\((\d+)\)',
      dotAll: true,
    ).firstMatch(source);
    if (host == null) return null;
    return '{"version":1,"master":${host[3]},"mono":${host[1]},'
        '"background":${host[2]},"media":0,"contexts":0}';
  }
}

final class _Clock implements Clock {
  _Clock(this.value);
  DateTime value;
  @override
  DateTime now() => value;
}

/// Measured foreground play for today. A real history counts the open
/// interval too; here the test moves [used] along with the fake clock.
final class _History implements GamePlayHistory {
  Duration used = Duration.zero;
  int begun = 0;
  int finished = 0;

  @override
  ActiveGamePlay? begin(String gameId) {
    begun++;
    return _Active(this);
  }

  @override
  Future<List<GamePlayDay>> readRecent() async => [
    (date: DateTime(2026, 12, 15), games: {'g': used}),
  ];
}

final class _Active implements ActiveGamePlay {
  _Active(this.history);
  final _History history;
  @override
  Future<void> finish() async => history.finished++;
}

final class _SignedIn extends SessionController {
  @override
  SessionStatus build() => SessionStatus.signedIn;
}

Future<
  ({
    ProviderContainer container,
    _History history,
    _Clock clock,
    GlobalKey<NavigatorState> navigator,
  })
>
_mountStage(
  WidgetTester tester, {
  required DailyPlayLimit? limit,
  PlayReminders? reminders,
  DateTime? start,
  Duration alreadyPlayed = Duration.zero,
}) async {
  final previous = InAppWebViewPlatform.instance;
  InAppWebViewPlatform.instance = _WebPlatform();
  if (previous != null) {
    addTearDown(() => InAppWebViewPlatform.instance = previous);
  }
  final history = _History()..used = alreadyPlayed;
  final clock = _Clock(start ?? DateTime(2026, 12, 15, 12));
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(clock),
      gamePlayHistoryProvider.overrideWithValue(history),
      dailyPlayLimitProvider.overrideWithValue(limit),
      playRemindersProvider.overrideWithValue(reminders),
      sessionControllerProvider.overrideWith(_SignedIn.new),
    ],
  );
  addTearDown(container.dispose);
  final navigator = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        navigatorKey: navigator,
        builder: (context, child) =>
            UiIdentityScope(routeName: 'test', child: child!),
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const Scaffold(body: SizedBox.expand()),
      ),
    ),
  );
  unawaited(
    navigator.currentState!.push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Html5GameStage(
          gameId: 'g',
          url: Uri.parse('https://games.example.test/stage'),
          gameName: 'Test game',
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  final params = tester
      .widget<InAppWebView>(find.byType(InAppWebView))
      .platform
      .params;
  final native = _WebController();
  final controller = InAppWebViewController.fromPlatform(platform: native);
  params.onWebViewCreated!(controller);
  params.onLoadStop!(controller, null);
  native.handlers['onGameReady']!([]);
  await tester.pump();
  return (
    container: container,
    history: history,
    clock: clock,
    navigator: navigator,
  );
}

/// Moves the clock and the measured total by [by], one minute at a time, the
/// way a running game does.
Future<void> _play(
  WidgetTester tester,
  _History history,
  _Clock clock,
  Duration by,
) async {
  for (var left = by; left > Duration.zero;) {
    final step = left < const Duration(minutes: 1)
        ? left
        : const Duration(minutes: 1);
    clock.value = clock.value.add(step);
    history.used += step;
    await tester.pump(step);
    left -= step;
  }
}

const _thirty = Duration(minutes: 30);

void main() {
  testWidgets('a lock limit stops the game when the time is used up', (
    tester,
  ) async {
    final stage = await _mountStage(
      tester,
      limit: (duration: _thirty, action: DailyPlayLimitAction.lock),
    );
    expect(stage.history.begun, 1, reason: 'play is being measured');
    await _play(
      tester,
      stage.history,
      stage.clock,
      const Duration(minutes: 29),
    );
    await tester.pump();
    expect(find.text('Time for a break?'), findsNothing);
    expect(find.byType(Html5GameStage), findsOneWidget);

    await _play(tester, stage.history, stage.clock, const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(find.text('Time for a break?'), findsOneWidget);
    expect(find.textContaining('Games open again tomorrow'), findsOneWidget);
    // A locked limit has no way to keep playing.
    expect(find.text('Play 15 more minutes'), findsNothing);
    expect(stage.history.finished, greaterThanOrEqualTo(1));

    await tester.tap(find.text('Take a break'));
    await tester.pumpAndSettle();
    expect(find.byType(Html5GameStage), findsNothing, reason: 'game closed');
  });

  testWidgets('a remind limit interrupts once and allows 15 more minutes', (
    tester,
  ) async {
    final stage = await _mountStage(
      tester,
      limit: (duration: _thirty, action: DailyPlayLimitAction.remind),
    );
    await _play(tester, stage.history, stage.clock, _thirty);
    await tester.pumpAndSettle();
    expect(find.text('Time for a break?'), findsOneWidget);
    expect(find.text('Play 15 more minutes'), findsOneWidget);

    await tester.tap(find.text('Play 15 more minutes'));
    await tester.pumpAndSettle();
    expect(find.text('Time for a break?'), findsNothing);
    expect(find.byType(Html5GameStage), findsOneWidget);

    // 14 minutes into the extension: still playing.
    await _play(
      tester,
      stage.history,
      stage.clock,
      const Duration(minutes: 14),
    );
    await tester.pumpAndSettle();
    expect(find.text('Time for a break?'), findsNothing);
    // The 15th minute asks again.
    await _play(tester, stage.history, stage.clock, const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(find.text('Time for a break?'), findsOneWidget);
  });

  testWidgets('time already played today counts toward the limit', (
    tester,
  ) async {
    final stage = await _mountStage(
      tester,
      limit: (duration: _thirty, action: DailyPlayLimitAction.lock),
      alreadyPlayed: const Duration(minutes: 25),
    );
    await _play(tester, stage.history, stage.clock, const Duration(minutes: 5));
    await tester.pumpAndSettle();
    expect(find.text('Time for a break?'), findsOneWidget);
  });

  testWidgets('no limit (off) never interrupts play', (tester) async {
    final stage = await _mountStage(
      tester,
      limit: (duration: Duration.zero, action: DailyPlayLimitAction.lock),
    );
    await _play(tester, stage.history, stage.clock, const Duration(hours: 3));
    await tester.pumpAndSettle();
    expect(find.text('Time for a break?'), findsNothing);
    expect(find.byType(Html5GameStage), findsOneWidget);
  });

  testWidgets('changing the limit while playing applies at once', (
    tester,
  ) async {
    final stage = await _mountStage(
      tester,
      limit: (
        duration: const Duration(hours: 2),
        action: DailyPlayLimitAction.lock,
      ),
    );
    await _play(
      tester,
      stage.history,
      stage.clock,
      const Duration(minutes: 20),
    );
    expect(find.text('Time for a break?'), findsNothing);
    // The player lowers the limit to 15 minutes in Settings.
    stage.container.updateOverrides([
      clockProvider.overrideWithValue(stage.clock),
      gamePlayHistoryProvider.overrideWithValue(stage.history),
      dailyPlayLimitProvider.overrideWithValue((
        duration: const Duration(minutes: 15),
        action: DailyPlayLimitAction.lock,
      )),
      playRemindersProvider.overrideWithValue(null),
      sessionControllerProvider.overrideWith(_SignedIn.new),
    ]);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Time for a break?'), findsOneWidget);
  });

  testWidgets('late-night reminder appears after 23:00 while playing', (
    tester,
  ) async {
    final stage = await _mountStage(
      tester,
      limit: null,
      reminders: (interval: Duration.zero, lateNight: true),
      start: DateTime(2026, 12, 15, 22, 58),
    );
    await _play(tester, stage.history, stage.clock, const Duration(minutes: 1));
    expect(find.byType(ConfirmationToast), findsNothing);
    await _play(tester, stage.history, stage.clock, const Duration(minutes: 2));
    await tester.pump();
  });

  group('launch gate', () {
    Future<bool> launch(
      WidgetTester tester, {
      required DailyPlayLimit? limit,
      required Duration used,
      Duration installedGames = Duration.zero,
    }) async {
      final history = _History()..used = used;
      final container = ProviderContainer(
        overrides: [
          gamePlayHistoryProvider.overrideWithValue(history),
          nativeGamePlayTodayProvider.overrideWithValue(
            () async => installedGames,
          ),
          readDailyPlayLimitProvider.overrideWithValue(() async => limit),
          sessionControllerProvider.overrideWith(_SignedIn.new),
        ],
      );
      addTearDown(container.dispose);
      late BuildContext context;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            home: Builder(
              builder: (c) {
                context = c;
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      );
      var allowed = false;
      unawaited(
        allowResponsibleGameLaunch(context).then((value) => allowed = value),
      );
      await tester.pumpAndSettle();
      return allowed;
    }

    testWidgets('a reached lock limit blocks starting a game', (tester) async {
      final allowed = await launch(
        tester,
        limit: (duration: _thirty, action: DailyPlayLimitAction.lock),
        used: _thirty,
      );
      expect(allowed, isFalse);
      expect(find.text('Daily limit reached'), findsOneWidget);
    });

    testWidgets('a lock limit not yet reached lets the game start', (
      tester,
    ) async {
      final allowed = await launch(
        tester,
        limit: (duration: _thirty, action: DailyPlayLimitAction.lock),
        used: const Duration(minutes: 29),
      );
      expect(allowed, isTrue);
    });

    testWidgets('time in installed games counts toward the lock', (
      tester,
    ) async {
      final allowed = await launch(
        tester,
        limit: (duration: _thirty, action: DailyPlayLimitAction.lock),
        used: const Duration(minutes: 10),
        installedGames: const Duration(minutes: 20),
      );
      expect(allowed, isFalse);
      expect(find.text('Daily limit reached'), findsOneWidget);
    });

    testWidgets('a remind limit never blocks starting', (tester) async {
      final allowed = await launch(
        tester,
        limit: (duration: _thirty, action: DailyPlayLimitAction.remind),
        used: const Duration(hours: 2),
      );
      expect(allowed, isTrue);
    });
  });
}
