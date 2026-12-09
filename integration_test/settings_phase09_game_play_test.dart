import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/platform/account_game_play_history.dart';
import 'package:mygame_p2e/app/platform/dev_fake_stack.dart';
import 'package:mygame_p2e/app/platform/game_audio_support.dart';
import 'package:mygame_p2e/app/platform/game_details_store.dart';
import 'package:mygame_p2e/app/platform/game_play_history_store.dart';
import 'package:mygame_p2e/app/platform/http_responsible_break_gateway.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/app/router/account_transition.dart';
import 'package:mygame_p2e/core/storage/account_json_store.dart';
import 'package:mygame_p2e/core/storage/file_json_store.dart';
import 'package:mygame_p2e/core/time/clock.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/games/src/stage/game_bridge_controller.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_responsible_usage.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/platform/game_play_history.dart';
import 'package:mygame_p2e/shared/platform/daily_play_limit.dart';
import 'package:mygame_p2e/shared/platform/play_reminders.dart';
import 'package:mygame_p2e/shared/platform/play_warnings.dart';
import 'package:mygame_p2e/shared/platform/responsible_break.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

class _ObservedHistory implements GamePlayHistory {
  _ObservedHistory(this.history);
  final GamePlayHistory history;
  int begins = 0;
  bool supplyWarningBaseline = false;

  @override
  ActiveGamePlay? begin(String gameId) {
    begins++;
    return history.begin(gameId);
  }

  @override
  Future<List<GamePlayDay>> readRecent() async {
    final days = await history.readRecent();
    if (!supplyWarningBaseline) return days;
    final today = days.last;
    return [
      for (var offset = 3; offset > 0; offset--)
        (
          date: today.date.subtract(Duration(days: offset)),
          games: const {'game-probe': Duration(milliseconds: 500)},
        ),
      today,
    ];
  }
}

class _AdjustableClock implements Clock {
  DateTime? localNow;

  @override
  DateTime now() => localNow ?? DateTime.now();
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Native Android Stage records only foreground HTML5 play', (
    tester,
  ) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    DevOtpApi.debugReset();
    final api = await bindDevApiServer(
      port: 0,
      loadAsset: (_) async => null,
      mediaBase: 'http://127.0.0.1:${server.port}',
    );
    addTearDown(() => api.close(force: true));
    final apiBase = Uri.parse('http://127.0.0.1:${api.port}/');
    final transport = IoJsonTransport(cookies: MemorySessionCookieStore());
    addTearDown(transport.close);
    final login = await transport.send(
      uri: apiBase.resolve('auth/phone/password'),
      method: JsonMethod.post,
      body: {'phone': '+989120001111', 'password': DevOtpApi.phonePassword},
    );
    expect(login.status, 200);
    final actor = await HttpDevSessionClient(transport, apiBase).current();
    final breaks = HttpResponsibleBreakGateway(transport, apiBase);
    final root = await Directory.systemTemp.createTemp('p2e-game-play-probe-');
    addTearDown(() => root.delete(recursive: true));
    final disposable = Directory('${root.path}/cache');
    final durable = Directory('${root.path}/support');
    server.listen((request) async {
      request.response.headers.contentType = ContentType.html;
      request.response.write('''
<!doctype html><html><body><button id="probe">Game test fixture</button>
<script>
  window.addEventListener('flutterInAppWebViewPlatformReady', () => {
    window.flutter_inappwebview.callHandler('onScore', 911);
  });
</script>
</body></html>
''');
      await request.response.close();
    });

    final canLoad = await supportsGameAudioDocumentStart();
    expect(canLoad, isTrue);
    DailyPlayLimit? configuredLimit;
    PlayReminders? configuredReminders;
    PlayWarnings? configuredWarnings;
    final clock = _AdjustableClock();
    final container = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(clock),
        gameDetailsCacheStoreProvider.overrideWithValue(
          FileJsonStore(Future.value(disposable)),
        ),
        gamePlayHistoryStoreProvider.overrideWithValue(
          FileJsonStore(Future.value(durable)),
        ),
        gamePlayHistoryProvider.overrideWith(
          (ref) => _ObservedHistory(ref.watch(accountGamePlayHistoryProvider)!),
        ),
        gameAudioDocumentStartProvider.overrideWith((_) async => canLoad),
        responsibleBreakGatewayProvider.overrideWithValue(breaks),
        dailyPlayLimitProvider.overrideWith((_) => configuredLimit),
        playRemindersProvider.overrideWith((_) => configuredReminders),
        playWarningsProvider.overrideWith((_) => configuredWarnings),
        readDailyPlayLimitProvider.overrideWithValue(
          () async => configuredLimit,
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(sessionScopeProvider.notifier).advance(actor.id);
    container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedIn);
    final history =
        container.read(gamePlayHistoryProvider)! as _ObservedHistory;
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          navigatorKey: navigator,
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: SizedBox.expand()),
        ),
      ),
    );
    Future<void> openGame() => Html5GameStage.open(
      navigator.currentContext!,
      gameId: 'game-probe',
      url: Uri.parse('http://127.0.0.1:${server.port}/game'),
      gameName: 'Play verification',
    );
    Future<void> readyAfter(int lastStage) async {
      final wait = Stopwatch()..start();
      while (wait.elapsed < const Duration(seconds: 55)) {
        await tester.pump(const Duration(milliseconds: 100));
        final state = container.read(gameBridgeProvider);
        if (state.isReady && state.score == 911 && history.begins > lastStage) {
          return;
        }
        expect(state.loadFailed, isFalse);
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      fail('Game did not become active. Lifecycle: ${binding.lifecycleState}');
    }

    final finished = openGame();
    await readyAfter(0);
    debugPrint('GAME_PLAY_PROBE_WEBVIEW_READY begins=${history.begins}');

    Future<Duration?> observed(GamePlayHistory source) async =>
        (await source.readRecent()).last.games['game-probe'];
    await Future<void>.delayed(const Duration(milliseconds: 800));
    await tester.tap(find.bySemanticsLabel('Pause game'));
    await tester.pumpAndSettle();
    expect(container.read(gameBridgeProvider).isPaused, isTrue);
    final first = (await observed(history))!;
    expect(first, greaterThan(Duration.zero));
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    expect(await observed(history), first);

    await tester.tap(find.bySemanticsLabel('Resume game'));
    await tester.pumpAndSettle();
    expect(container.read(gameBridgeProvider).isPaused, isFalse);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    final overlay = navigator.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('Test cover')),
      ),
    );
    await tester.pumpAndSettle();
    final covered = (await observed(history))!;
    final secondSegment = covered - first;
    expect(secondSegment, greaterThan(Duration.zero));
    expect(secondSegment, lessThan(const Duration(seconds: 2)));
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    expect(await observed(history), covered);
    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    await overlay;

    await Future<void>.delayed(const Duration(milliseconds: 800));
    await tester.tap(find.bySemanticsLabel('Exit game'));
    await tester.pumpAndSettle();
    await finished;
    final persisted = (await observed(history))!;
    final thirdSegment = persisted - covered;
    expect(thirdSegment, greaterThan(Duration.zero));
    expect(thirdSegment, lessThan(const Duration(seconds: 2)));
    final monotonic = Stopwatch()..start();
    final reopened = AccountGamePlayHistory(
      AccountJsonStore(FileJsonStore(Future.value(durable)), actor.id),
      clock: const SystemClock(),
      elapsed: () => monotonic.elapsed,
      current: () => true,
    );
    expect(await observed(reopened), persisted);

    const chartLimit = Duration(minutes: 15);
    final usagePage = const AccountContentPage(
      child: UiIdentityScope(
        routeName: 'account.responsible-play',
        child: Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              child: AccountResponsibleUsage(limit: chartLimit),
            ),
          ),
        ),
      ),
    ).createRoute(navigator.currentContext!);
    final usageClosed = navigator.currentState!.push(usagePage);
    final todayIndex =
        (DateTime.now().weekday - DateTime.saturday) % DateTime.daysPerWeek;
    final weeklyBar = find.byKey(ValueKey('responsible.week.bar.$todayIndex'));
    final todayFill = find.byKey(const ValueKey('responsible.today.fill'));
    final chartWait = Stopwatch()..start();
    final measured = find.text('Recorded HTML5 play on this device.');
    while (measured.evaluate().isEmpty &&
        chartWait.elapsed < const Duration(seconds: 5)) {
      await tester.pump(const Duration(milliseconds: 16));
      await Future<void>.delayed(const Duration(milliseconds: 16));
    }
    expect(measured, findsOneWidget);
    await tester.pumpAndSettle();
    final chartTime = persisted.inMilliseconds / chartLimit.inMilliseconds;
    final weeklyHeight = tester.getSize(weeklyBar).height;
    final todayWidth = tester.getSize(todayFill).width;
    expect(
      weeklyHeight,
      closeTo(
        chartTime *
            (SettingsProfileInstanceMetrics.responsiblePlotHeight -
                SettingsProfileInstanceMetrics.responsibleGuideInset),
        0.0001,
      ),
    );
    final track = find.ancestor(
      of: todayFill,
      matching: find.byType(ClipRRect),
    );
    expect(
      todayWidth,
      closeTo(chartTime * tester.getSize(track.first).width, 0.0001),
    );
    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    await usageClosed;

    Finder action(String id) => find.byWidgetPredicate(
      (widget) => widget is AppButton && widget.elementId == id,
    );
    Future<void> waitForAction(Finder finder) async {
      final elapsed = Stopwatch()..start();
      while (elapsed.elapsed < const Duration(seconds: 12)) {
        await tester.pump(const Duration(milliseconds: 100));
        if (finder.evaluate().isNotEmpty) {
          await tester.pumpAndSettle();
          return;
        }
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      fail('Expected daily limit action did not appear');
    }

    final beforeReminder = history.begins;
    configuredLimit = (
      duration: persisted + const Duration(seconds: 2),
      action: DailyPlayLimitAction.remind,
    );
    container.invalidate(dailyPlayLimitProvider);
    final limited = openGame();
    await readyAfter(beforeReminder);
    await waitForAction(action('game.daily-limit.extend'));
    expect(container.read(gameBridgeProvider).isPaused, isTrue);
    final reminderCup = find.byWidgetPredicate(
      (widget) =>
          widget is AccountSourceArtwork &&
          widget.artwork == SettingsAccountArtwork.responsibleBreakCup,
    );
    expect(tester.getSize(reminderCup), const Size(28, 28));
    await tester.tap(action('game.daily-limit.extend'));
    await tester.pumpAndSettle();
    expect(container.read(gameBridgeProvider).isPaused, isFalse);
    expect(action('game.daily-limit.extend'), findsNothing);
    configuredLimit = (duration: persisted, action: DailyPlayLimitAction.lock);
    container.invalidate(dailyPlayLimitProvider);
    await waitForAction(action('game.daily-limit.break'));
    expect(action('game.daily-limit.extend'), findsNothing);
    await tester.tap(action('game.daily-limit.break'));
    await tester.pumpAndSettle();
    await limited;
    final blockedByDailyLimit = openGame();
    await waitForAction(action('game.responsible-break.close'));
    expect(find.text('Daily limit reached'), findsOneWidget);
    expect(find.byType(Html5GameStage), findsNothing);
    await tester.tap(action('game.responsible-break.close'));
    await tester.pumpAndSettle();
    await blockedByDailyLimit;
    configuredLimit = null;
    container.invalidate(dailyPlayLimitProvider);
    final previousStage = history.begins;
    final retiring = openGame();
    await readyAfter(previousStage);
    configuredReminders = (
      interval: const Duration(seconds: 2),
      lateNight: false,
    );
    container.invalidate(playRemindersProvider);
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Pause game'));
    await tester.pumpAndSettle();
    final intervalNotice = find.text('Time for a short break?');
    await Future<void>.delayed(const Duration(milliseconds: 2200));
    await tester.pump();
    expect(intervalNotice, findsNothing);
    await tester.tap(find.bySemanticsLabel('Resume game'));
    await waitForAction(intervalNotice);
    expect(container.read(gameBridgeProvider).isPaused, isFalse);

    final now = DateTime.now();
    clock.localNow = DateTime(now.year, now.month, now.day, 23, 1);
    configuredReminders = (interval: Duration.zero, lateNight: true);
    container.invalidate(playRemindersProvider);
    final nightNotice = find.text(
      'It’s after 23:00. Consider taking a break for the night.',
    );
    await waitForAction(nightNotice);
    expect(container.read(gameBridgeProvider).isPaused, isFalse);
    expect(intervalNotice, findsNothing);
    configuredReminders = null;
    container.invalidate(playRemindersProvider);
    configuredWarnings = (
      longSession: const Duration(seconds: 1),
      unusualPercent: null,
    );
    container.invalidate(playWarningsProvider);
    final long = find.text('You’ve been playing for a while without a break.');
    await waitForAction(long);
    expect(container.read(gameBridgeProvider).isPaused, isFalse);
    history.supplyWarningBaseline = true;
    configuredWarnings = (longSession: null, unusualPercent: 50);
    container.invalidate(playWarningsProvider);
    await waitForAction(find.text('You’ve played more than usual today.'));
    expect(container.read(gameBridgeProvider).isPaused, isFalse);
    final result = await breaks.start(
      hours: 1,
      requestId: 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
    );
    final until = result.activeUntil;
    expect(until, isNotNull);
    container.read(responsibleBreakStartedProvider.notifier).publish(until!);
    await tester.pumpAndSettle();
    await retiring;
    expect(find.byType(Html5GameStage), findsNothing);
    final blocked = openGame();
    await tester.pumpAndSettle();
    expect(find.text('Your break is active'), findsOneWidget);
    expect(find.byType(Html5GameStage), findsNothing);
    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is AppButton &&
            widget.elementId == 'game.responsible-break.close',
      ),
    );
    await tester.pumpAndSettle();
    await blocked;
    expect(tester.takeException(), isNull);
    final beforeRetirement = await observed(history);
    await container.read(accountGamePlayHistoryProvider)!.flushForSessionEnd();
    container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedOut);
    container.read(sessionScopeProvider.notifier).advance(null);
    await tester.pump();
    await expectLater(history.readRecent(), throwsStateError);
    if (await disposable.exists()) await disposable.delete(recursive: true);
    container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedIn);
    container.read(sessionScopeProvider.notifier).advance('another-account');
    final otherHistory = container.read(gamePlayHistoryProvider)!;
    expect(
      (await otherHistory.readRecent()).every((day) => day.games.isEmpty),
      isTrue,
    );
    container.read(sessionScopeProvider.notifier).advance(actor.id);
    expect(
      await observed(container.read(gamePlayHistoryProvider)!),
      beforeRetirement,
    );
    final evidence = {
      'firstMilliseconds': first.inMilliseconds,
      'resumedMilliseconds': secondSegment.inMilliseconds,
      'afterCoverMilliseconds': thirdSegment.inMilliseconds,
      'persistedMilliseconds': persisted.inMilliseconds,
      'weeklyHeightFromRecordedPlay': weeklyHeight,
      'todayWidthFromRecordedPlay': todayWidth,
      'pauseAndCoverExcluded': true,
      'authenticatedBreakRetiredNativeStage': true,
      'activeBreakBlockedReentry': true,
      'dailyReminderAndGrace': true,
      'originalReminderCupVisible': true,
      'dailyLockRetiredStageAndBlockedReentry': true,
      'intervalReminderExcludesPause': true,
      'lateNightReminderIsNonmodal': true,
      'longSessionAndUnusualWarningsAreNonmodal': true,
      'durableHistorySurvivesCacheEvictionAndScopeReentry': true,
      'retiredHistoryRejectedAndOtherAccountIsEmpty': true,
    };
    binding.reportData = evidence;
    debugPrint('GAME_PLAY_PROBE_FINISHED ${jsonEncode(evidence)}');
  });
}
