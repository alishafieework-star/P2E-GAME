import 'dart:convert';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/app/platform/http_responsible_break_gateway.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/missions/src/data/dev_responsible_break.dart';
import 'package:mygame_p2e/features/missions/src/data/missions_api.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/src/data/http_account_menu_gateway.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/navigation/daily_limit_reached_sheet.dart';
import 'package:mygame_p2e/shared/platform/responsible_break.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';
import '../../support/settings_capture.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

class _Transport implements JsonHttpTransport {
  _Transport(this.account);
  final String? account;
  final posts = <Object?>[];
  bool dropNextBreakAck = false;
  bool dropNextReminderAck = false;
  Completer<void>? delayNextWarning;

  @override
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function() abort)? attachAbort,
  }) async {
    if (body is Map && body['operation'] == 'playWarnings') {
      final pending = delayNextWarning;
      delayNextWarning = null;
      await pending?.future;
    }
    final reply = await DevMissionsApi.handle(
      MissionsApiRequest(
        method: method.name.toUpperCase(),
        path: uri.path,
        accountKey: account,
        body: body == null ? '' : jsonEncode(body),
      ),
    );
    if (method == JsonMethod.post && uri.path.endsWith('responsible-break')) {
      posts.add(body);
      if (dropNextBreakAck) {
        dropNextBreakAck = false;
        throw StateError('Simulated response loss after server commit');
      }
    }
    if (dropNextReminderAck &&
        body is Map &&
        body['operation'] == 'playReminders') {
      dropNextReminderAck = false;
      throw StateError('Simulated reminder response loss after commit');
    }
    return JsonHttpResponse(status: reply.status, body: reply.body);
  }
}

Finder _button(String id) => find.byWidgetPredicate(
  (widget) => widget is AppButton && widget.elementId == id,
);

void main() {
  final base = Uri.parse('http://localhost:8787/');
  const firstId = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
  const secondId = 'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb';
  setUp(DevMissionsApi.debugReset);

  testWidgets('limit reached displays the continuation only in reminder mode', (
    tester,
  ) async {
    const evidence = ValueKey('limit-reached-evidence');
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late BuildContext host;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => RepaintBoundary(key: evidence, child: child),
        home: UiIdentityScope(
          routeName: 'game.stage',
          child: Builder(
            builder: (context) {
              host = context;
              return const Scaffold();
            },
          ),
        ),
      ),
    );
    final reminder = showDailyLimitReached(
      host,
      limit: const Duration(hours: 3),
      canContinue: true,
    );
    await tester.pumpAndSettle();
    expect(find.text('Time for a break?'), findsOneWidget);
    final artwork = find.byWidgetPredicate(
      (widget) =>
          widget is AccountSourceArtwork &&
          widget.artwork == SettingsAccountArtwork.responsibleBreakCup,
    );
    expect(tester.getSize(artwork), const Size(28, 28));
    final exit = tester.getRect(_button('game.daily-limit.break'));
    final extend = tester.getRect(_button('game.daily-limit.extend'));
    expect(extend.top - exit.bottom, 8);
    await captureProductEvidence(
      tester,
      find.byKey(evidence),
      'phase09-limit-reached-d341',
      configuration: {
        'source': '23168:228996',
        'scope': 'Isolated source-aligned reminder sheet',
      },
    );
    await tester.tap(_button('game.daily-limit.extend'));
    await tester.pumpAndSettle();
    expect(await reminder, isTrue);
    final lock = showDailyLimitReached(
      host,
      limit: const Duration(hours: 3),
      canContinue: false,
    );
    await tester.pumpAndSettle();
    expect(_button('game.daily-limit.extend'), findsNothing);
    await tester.tap(_button('game.daily-limit.break'));
    await tester.pumpAndSettle();
    expect(await lock, isFalse);
  });

  test(
    'server enforces expiry, rejects collisions and never extends on retry',
    () {
      final now = DateTime.utc(2026, 12, 5, 10);
      final server = DevResponsibleBreak();
      final first = {'hours': 1, 'requestId': firstId};
      expect(server.start(first, now).status, 200);
      final ends = now.add(const Duration(hours: 1));
      expect(server.read(now)['activeUntil'], ends.toIso8601String());
      expect(
        server.start({'hours': 24, 'requestId': secondId}, now).status,
        409,
      );
      expect(
        server.start({'hours': 72, 'requestId': firstId}, now).status,
        409,
      );
      expect(
        server.start({'hours': 48, 'requestId': secondId}, now).status,
        400,
      );
      final retry = server.start(first, now.add(const Duration(minutes: 25)));
      expect(retry.body['activeUntil'], ends.toIso8601String());
      expect(server.read(ends)['activeUntil'], isNull);
      expect(server.start(first, ends).body['activeUntil'], isNull);
      expect(
        server.start({'hours': 24, 'requestId': secondId}, ends).status,
        200,
      );
    },
  );

  test('authenticated endpoint isolates the deadline and rejects a signed-out read', () async {
    final a = HttpResponsibleBreakGateway(_Transport('account-a'), base);
    final b = HttpResponsibleBreakGateway(_Transport('account-b'), base);
    expect((await a.read()).optionsHours, [1, 24, 72, 168]);
    final accepted = await a.start(hours: 1, requestId: firstId);
    expect(accepted.activeUntil, isNotNull);
    expect((await a.read()).activeUntil, accepted.activeUntil);
    expect((await b.read()).activeUntil, isNull);
    expect(
      HttpResponsibleBreakGateway(_Transport(null), base).read(),
      throwsStateError,
    );
  });

  test(
    'daily policy validates the step and rejects stale differing revisions',
    () async {
      final service = HttpAccountMenuGateway(_Transport('limit-owner'), base);
      final other = HttpAccountMenuGateway(
        _Transport('other-limit-owner'),
        base,
      );
      const request = {'minutes': 75, 'action': 'lock', 'revision': 0};
      await service.submit(AccountOperation.dailyPlayLimit, request);
      await service.submit(AccountOperation.dailyPlayLimit, request);
      final updated = (await service.load())['dailyPlayLimit']! as Map;
      expect(updated['minutes'], 75);
      expect(updated['action'], 'lock');
      expect(updated['revision'], 1);
      await expectLater(
        service.submit(AccountOperation.dailyPlayLimit, {
          ...request,
          'minutes': 90,
        }),
        throwsStateError,
      );
      await expectLater(
        service.submit(AccountOperation.dailyPlayLimit, {
          ...request,
          'minutes': 80,
          'revision': 1,
        }),
        throwsStateError,
      );
      expect(((await other.load())['dailyPlayLimit']! as Map)['minutes'], 0);
    },
  );

  testWidgets(
    'Settings break sheet cancels, retries and blocks actual HTML5 entry',
    (tester) async {
      const evidence = ValueKey('break-evidence');
      tester.view.physicalSize = const Size(402, 874);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final adapter = _Transport('account-a');
      final service = HttpResponsibleBreakGateway(adapter, base);
      final router = GoRouter(
        initialLocation: '/account/responsible-play',
        routes: [
          for (final destination in [
            AccountDestination.responsible,
            AccountDestination.takeBreak,
          ])
            GoRoute(
              path: '/account/${destination.slug}',
              pageBuilder: (_, state) => CustomTransitionPage<void>(
                key: state.pageKey,
                opaque: !destination.sheet,
                barrierColor: destination.sheet
                    ? SettingsProfileInstanceColors.inviteSheetScrim
                    : null,
                child: UiIdentityScope(
                  routeName: 'account.${destination.slug}',
                  child: AccountDestinationScreen(destination),
                ),
                transitionsBuilder: (context, animation, _, child) =>
                    destination.sheet
                    ? AppSheet.routeTransition(context, animation, child)
                    : child,
              ),
            ),
        ],
      );
      addTearDown(router.dispose);
      final container = ProviderContainer(
        overrides: [
          accountMenuGatewayProvider.overrideWithValue(
            HttpAccountMenuGateway(adapter, base),
          ),
          accountOperationsProvider.overrideWithValue(
            HttpAccountMenuGateway(adapter, base),
          ),
          responsibleBreakGatewayProvider.overrideWithValue(service),
        ],
      );
      addTearDown(container.dispose);
      container.read(sessionScopeProvider.notifier).advance('account-a');
      container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedIn);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) =>
                RepaintBoundary(key: evidence, child: child),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final page = find.byType(AccountDestinationScreen);
      final daily = find.text('Daily play limit');
      await tester.ensureVisible(daily);
      await tester.tap(daily);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(
          const ValueKey('account.responsible-play.daily-limit.option:180'),
        ),
      );
      await tester.pumpAndSettle();
      await captureProductEvidence(
        tester,
        find.byKey(evidence),
        'phase09-daily-limit-d338',
        configuration: {
          'source': '23168:228878',
          'scope': 'Live development account Daily limit sheet',
        },
      );
      await tester.tap(
        find.byKey(const ValueKey('account.responsible-play.daily-limit.up')),
      );
      await tester.pumpAndSettle();
      expect(find.text('3h 15m'), findsOneWidget);
      await tester.tap(find.text('Lock games until tomorrow'));
      await tester.pumpAndSettle();
      await tester.tap(_button('account.responsible-play.daily-limit.save'));
      await tester.pumpAndSettle();
      final account = await HttpAccountMenuGateway(adapter, base).load();
      final limit = account['dailyPlayLimit']! as Map;
      expect(limit['minutes'], 195);
      expect(limit['action'], 'lock');
      expect(limit['revision'], 1);
      expect(find.text('3h 15m'), findsOneWidget);

      final reminders = find.text('Break reminders');
      const reminder = 'account.responsible-play.break-reminders';
      await tester.ensureVisible(reminders);
      await tester.tap(reminders);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Every 45 min'));
      await tester.tap(_button('$reminder.cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Every 45 min'), findsNothing);
      await tester.tap(reminders);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Every 45 min'));
      await tester.pump();
      adapter.dropNextReminderAck = true;
      await tester.tap(_button('$reminder.save'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<AppButton>(_button('$reminder.save')).label,
        'Try again',
      );
      await tester.tap(_button('$reminder.save'));
      await tester.pumpAndSettle();
      expect(_button('$reminder.save'), findsNothing);
      expect(find.text('Every 45 min'), findsOneWidget);
      final night = find.byWidgetPredicate(
        (widget) =>
            widget is AppSwitch &&
            widget.elementId == 'account.responsible-play.late-night.switch',
      );
      await tester.ensureVisible(night);
      await tester.tap(night);
      await tester.pumpAndSettle();
      final withReminders =
          (await HttpAccountMenuGateway(adapter, base).load())['playReminders']!
              as Map;
      expect(withReminders['minutes'], 45);
      expect(withReminders['lateNight'], true);
      expect(withReminders['revision'], 2);
      Finder warning(String id) => find.byWidgetPredicate(
        (widget) =>
            widget is AppSwitch &&
            widget.elementId == 'account.responsible-play.$id.switch',
      );
      final pendingWarning = Completer<void>();
      adapter.delayNextWarning = pendingWarning;
      final untouchedNight = tester.widget<AppSwitch>(night).state;
      for (final id in ['long-session', 'unusual-play']) {
        await tester.ensureVisible(warning(id));
        await tester.tap(warning(id));
        await tester.pump();
        expect(
          tester.widget<AppSwitch>(warning('long-session')).onChanged,
          isNotNull,
        );
        expect(
          tester.widget<AppSwitch>(warning('unusual-play')).onChanged,
          isNotNull,
        );
        expect(tester.widget<AppSwitch>(night).state, untouchedNight);
      }
      pendingWarning.complete();
      await tester.pumpAndSettle();
      for (final id in ['long-session', 'unusual-play']) {
        expect(tester.widget<AppSwitch>(warning(id)).state, AppSwitchState.on);
      }
      expect(
        tester.widget<AppSwitch>(warning('weekly-report')).onChanged,
        isNull,
      );
      final warnings =
          (await HttpAccountMenuGateway(adapter, base).load())['playWarnings']!
              as Map;
      expect(warnings['longSession'], true);
      expect(warnings['unusual'], true);
      expect(warnings['revision'], 2);
      await captureProductEvidence(
        tester,
        find.byKey(evidence),
        'phase09-responsible-warnings-d343',
        configuration: {
          'source': '23168:228777',
          'scope': 'Confirmed development settings',
        },
      );
      await captureProductEvidence(
        tester,
        find.byKey(evidence),
        'phase09-responsible-reminders-d342',
        configuration: {
          'source': '23168:228767 and 228772–228774',
          'scope': 'Confirmed development-account limits and reminders group',
        },
      );

      final takeBreak = find.text('Take a break');
      Future<void> open() async {
        await tester.ensureVisible(takeBreak);
        await tester.tap(takeBreak);
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '/account/take-a-break');
      }

      await open();
      expect(find.text('Start a 1-day break'), findsOneWidget);
      expect(find.text('3 days'), findsOneWidget);
      await captureProductEvidence(
        tester,
        find.byKey(evidence),
        'phase09-take-break-d337',
        configuration: {
          'source': '23168:229090',
          'scope': 'Routed sheet with server options',
        },
      );
      await tester.tap(_button('account.take-a-break.cancel'));
      await tester.pumpAndSettle();
      expect(adapter.posts, isEmpty);

      await open();
      await tester.tap(find.text('1 hour'));
      await tester.pump();
      adapter.dropNextBreakAck = true;
      await tester.tap(_button('account.take-a-break.start'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/take-a-break');
      expect(
        find.text('Break status is unavailable. Try again.'),
        findsOneWidget,
      );
      final deadline = (await service.read()).activeUntil;
      expect(deadline, isNotNull);
      await tester.tap(_button('account.take-a-break.start'));
      await tester.pumpAndSettle();
      expect(adapter.posts, hasLength(2));
      expect(adapter.posts.first, adapter.posts.last);
      expect((await service.read()).activeUntil, deadline);
      expect(router.state.uri.path, '/account/responsible-play');
      expect(find.text('Your break is active'), findsOneWidget);

      final denied = Html5GameStage.open(
        tester.element(page),
        gameId: 'instant-game',
        url: Uri.parse('https://example.test/game'),
        gameName: 'Game',
      );
      await tester.pumpAndSettle();
      expect(find.byType(Html5GameStage), findsNothing);
      expect(find.text('Your break is active'), findsNWidgets(2));
      await tester.tap(_button('game.responsible-break.close'));
      await tester.pumpAndSettle();
      await denied;
      expect(tester.takeException(), isNull);
    },
  );

  if (const bool.fromEnvironment('CAPTURE_SETTINGS')) {
    testWidgets('fa capture responsible play, daily limit and break sheet', (
      tester,
    ) async {
      const evidence = ValueKey('break-evidence');
      tester.view.physicalSize = const Size(402, 874);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final adapter = _Transport('account-a');
      final service = HttpResponsibleBreakGateway(adapter, base);
      final router = GoRouter(
        initialLocation: '/account/responsible-play',
        routes: [
          for (final destination in [
            AccountDestination.responsible,
            AccountDestination.takeBreak,
          ])
            GoRoute(
              path: '/account/${destination.slug}',
              pageBuilder: (_, state) => CustomTransitionPage<void>(
                key: state.pageKey,
                opaque: !destination.sheet,
                barrierColor: destination.sheet
                    ? SettingsProfileInstanceColors.inviteSheetScrim
                    : null,
                child: UiIdentityScope(
                  routeName: 'account.${destination.slug}',
                  child: AccountDestinationScreen(destination),
                ),
                transitionsBuilder: (context, animation, _, child) =>
                    destination.sheet
                    ? AppSheet.routeTransition(context, animation, child)
                    : child,
              ),
            ),
        ],
      );
      addTearDown(router.dispose);
      final container = ProviderContainer(
        overrides: [
          accountMenuGatewayProvider.overrideWithValue(
            HttpAccountMenuGateway(adapter, base),
          ),
          accountOperationsProvider.overrideWithValue(
            HttpAccountMenuGateway(adapter, base),
          ),
          responsibleBreakGatewayProvider.overrideWithValue(service),
        ],
      );
      addTearDown(container.dispose);
      container.read(sessionScopeProvider.notifier).advance('account-a');
      container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedIn);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: router,
            locale: const Locale('fa'),
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) =>
                RepaintBoundary(key: evidence, child: child),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await captureSettings(tester, 'p4-responsible-data-fa');
      await tester.tap(find.text('سقف بازی روزانه'));
      await tester.pumpAndSettle();
      await captureSettings(tester, 'p4-daily-limit-fa');
      router.go('/account/take-a-break');
      await tester.pumpAndSettle();
      await captureSettings(tester, 'p4-take-break-data-fa');
    });
  }
}
