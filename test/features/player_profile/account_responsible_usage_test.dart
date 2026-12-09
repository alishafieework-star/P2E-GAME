import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/app/router/account_transition.dart';
import 'package:mygame_p2e/core/time/clock.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_responsible_usage.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/platform/game_play_history.dart';
import 'package:mygame_p2e/shared/platform/responsible_usage.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';

class _SignedIn extends SessionController {
  @override
  SessionStatus build() => SessionStatus.signedIn;
}

class _TestClock implements Clock {
  _TestClock(int date) : _date = DateTime(2026, 12, date, 12);

  final DateTime _date;

  @override
  DateTime now() => _date;
}

class _Usage implements ResponsibleUsagePort {
  bool allowed = false;
  int launches = 0;

  @override
  Future<bool> openSettings() async {
    launches++;
    return true;
  }

  @override
  Future<ResponsibleUsageWeek> readWeek() async {
    if (!allowed) {
      return ResponsibleUsageWeek(ResponsibleUsageStatus.accessRequired);
    }
    return ResponsibleUsageWeek(ResponsibleUsageStatus.ready, [
      for (final (index, minutes) in [95, 140, 80, 120, 60, 150, 102].indexed)
        (
          date: DateTime.utc(2026, 11, 28 + index),
          foreground: Duration(minutes: minutes),
        ),
    ]);
  }
}

class _PolicyService implements AccountMenuGateway, AccountOperations {
  int hours = 3;
  int writes = 0;
  Completer<void>? saveGate;

  @override
  Future<AccountMenuData> load() async => {
    'playLimit': hours,
    'playLimits': [0, 1, 2, 3, 4],
    'settingsSections': [
      {
        'kind': 'play',
        'rows': ['responsiblePlay'],
      },
    ],
  };

  @override
  Future<AccountMenuData> save(AccountMenuData values) =>
      throw UnimplementedError();

  @override
  Future<void> submit(
    AccountOperation operation,
    AccountMenuData values,
  ) async {
    expect(operation, AccountOperation.responsiblePlay);
    expect(values['key'], 'playLimit');
    writes++;
    await saveGate?.future;
    hours = values['value']! as int;
  }
}

class _RecordedPlay implements GamePlayHistory {
  Completer<void>? readGate;
  List<GamePlayDay>? days;

  @override
  ActiveGamePlay? begin(String gameId) => null;

  @override
  Future<List<GamePlayDay>> readRecent() async {
    await readGate?.future;
    return days ??
        [
          for (var offset = 13; offset >= 1; offset--)
            (
              date: DateTime.utc(2026, 12, 7 - offset),
              games: offset == 1
                  ? const {'runner': Duration(minutes: 15)}
                  : const {},
            ),
          (
            date: DateTime.utc(2026, 12, 7),
            games: {
              'runner': const Duration(minutes: 20),
              'racing': const Duration(minutes: 10),
            },
          ),
        ];
  }
}

Finder _button(String id) => find.byWidgetPredicate(
  (widget) => widget is AppButton && widget.elementId == id,
);

void main() {
  for (final hasPreviousWeek in [false, true]) {
    testWidgets(
      hasPreviousWeek
          ? 'Saturday starts a new empty week despite Friday history'
          : 'first-time player sees an empty week with the chosen limit',
      (tester) async {
        tester.view.physicalSize = const Size(402, 874);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        const capture = ValueKey('responsible.empty.capture');
        final recorded = _RecordedPlay()
          ..days = [
            if (hasPreviousWeek)
              (
                date: DateTime.utc(2026, 12, 4),
                games: const {'runner': Duration(hours: 2)},
              ),
          ];
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              clockProvider.overrideWithValue(_TestClock(5)),
              gamePlayHistoryProvider.overrideWithValue(recorded),
              accountResponsibleGameNamesProvider.overrideWith(
                (_, _) async => {'runner': 'Runner from catalog'},
              ),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppThemeFactory.build(
                brightness: Brightness.dark,
                skin: productSkin,
              ),
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const RepaintBoundary(
                key: capture,
                child: UiIdentityScope(
                  routeName: 'account.responsible-play',
                  child: Scaffold(
                    body: SingleChildScrollView(
                      child: Column(
                        children: [
                          AccountResponsibleUsage(limit: Duration(hours: 3)),
                          AccountResponsibleGameRows(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final today = find.byKey(const ValueKey('responsible.today.fill'));
        Finder bar(int index) =>
            find.byKey(ValueKey('responsible.week.bar.$index'));
        final labels = ['Sa', 'Su', 'Mo', 'Tu', 'We', 'Th', 'Fr'];
        for (final (index, label) in labels.indexed) {
          expect(find.text(label), findsOneWidget);
          expect(tester.getSize(bar(index)).height, 0);
        }
        expect(tester.getSize(today).width, 0);
        expect(find.text('No game time recorded this week.'), findsOneWidget);
        expect(find.text('Limit 3h'), findsOneWidget);
        expect(find.text('Most played this week'), findsNothing);
        expect(find.text('Avg'), findsNothing);

        if (hasPreviousWeek) {
          await captureProductEvidence(
            tester,
            find.byKey(capture),
            'phase09-responsible-empty-week-d340',
            configuration: {
              'source': '23168:228799',
              'input': 'Saturday with only previous-Friday measurements',
              'visualStatus': 'provisional empty state',
            },
          );
        }

        recorded.days = [
          ...recorded.days!,
          (
            date: DateTime.utc(2026, 12, 5),
            games: const {'runner': Duration(minutes: 30)},
          ),
        ];
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pump();
        await tester.pump();
        expect(tester.getSize(bar(0)).height, 0);
        expect(tester.getSize(today).width, 0);
        await tester.pumpAndSettle();
        expect(tester.getSize(bar(0)).height, greaterThan(0));
        expect(tester.getSize(today).width, greaterThan(0));
        expect(tester.getSize(bar(6)).height, 0);
        expect(find.text('30m of 3h'), findsOneWidget);
        expect(find.text('Runner from catalog'), findsOneWidget);
        expect(find.text('No game time recorded this week.'), findsNothing);
      },
    );
  }

  testWidgets('tracks gameplay independently of the Android foreground value', (
    tester,
  ) async {
    final usage = _Usage()..allowed = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(_TestClock(7)),
          gamePlayHistoryProvider.overrideWithValue(_RecordedPlay()),
          accountResponsibleUsagePortProvider.overrideWithValue(usage),
        ],
        child: MaterialApp(
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const UiIdentityScope(
            routeName: 'account.responsible-play',
            child: Scaffold(
              body: SingleChildScrollView(
                child: AccountResponsibleUsage(limit: Duration(hours: 3)),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('30m of 3h'), findsOneWidget);
    expect(
      find.text('MyGame foreground activity today · 1h 42m'),
      findsOneWidget,
    );
    expect(find.text('1h 42m of 3h'), findsNothing);
    usage.allowed = false;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('30m of 3h'), findsOneWidget);
    expect(find.text('Open usage settings'), findsOneWidget);
    expect(
      find.text('MyGame foreground activity today · 1h 42m'),
      findsNothing,
    );
  });

  testWidgets(
    'Settings push reveals synchronized fills and preserves confirmed inputs',
    (tester) async {
      const capture = ValueKey('responsible.route.capture');
      tester.view.physicalSize = const Size(402, 874);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final usage = _Usage();
      final recorded = _RecordedPlay();
      final policy = _PolicyService();
      final router = GoRouter(
        initialLocation: '/account/settings',
        routes: [
          for (final page in [
            AccountDestination.settings,
            AccountDestination.responsible,
          ])
            GoRoute(
              path: '/account/${page.slug}',
              pageBuilder: (_, state) => AccountContentPage(
                key: state.pageKey,
                child: UiIdentityScope(
                  routeName: 'account.${page.slug}',
                  child: AccountDestinationScreen(page),
                ),
              ),
            ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            clockProvider.overrideWithValue(_TestClock(7)),
            sessionControllerProvider.overrideWith(_SignedIn.new),
            accountMenuGatewayProvider.overrideWithValue(policy),
            accountOperationsProvider.overrideWithValue(policy),
            accountResponsibleUsagePortProvider.overrideWithValue(usage),
            gamePlayHistoryProvider.overrideWithValue(recorded),
            accountResponsibleGameNamesProvider.overrideWith(
              (_, _) async => {
                'runner': 'Runner from catalog',
                'racing': 'Racing from catalog',
              },
            ),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            debugShowCheckedModeBanner: false,
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => RepaintBoundary(
              key: capture,
              child: MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(padding: const EdgeInsets.fromLTRB(0, 54, 0, 12)),
                child: child!,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final bar = find.byKey(const ValueKey('responsible.week.bar.1'));
      final today = find.byKey(const ValueKey('responsible.today.fill'));
      double height() => tester.getSize(bar).height;
      double width() => tester.getSize(today).width;

      Future<void> finishPagePush() async {
        final entrance = ModalRoute.of(tester.element(today))!.animation!;
        const frame = Duration(milliseconds: 16);
        for (
          var elapsed = Duration.zero;
          !entrance.isCompleted &&
              elapsed <= AccountMenuTokens.pagePush + frame;
          elapsed += frame
        ) {
          await tester.pump(frame);
        }
        expect(entrance.isCompleted, isTrue);
        await tester.pump();
      }

      await tester.tap(find.text('Responsible play'));
      await tester.pump();
      await tester.pump();
      await tester.pump(AccountMenuTokens.pagePush ~/ 2);
      expect(height(), 0);
      expect(width(), 0);
      await finishPagePush();
      expect(height(), 0);
      expect(width(), 0);

      Future<void> captureMotion(String stage) => captureProductEvidence(
        tester,
        find.byKey(capture),
        'phase09-responsible-route-$stage-d339',
        configuration: {
          'source': '23168:228799',
          'stage': stage,
          'input': 'native-stage history and account limit test doubles',
          'weeklyBarHeight': height(),
          'todayFillWidth': width(),
        },
      );

      await captureMotion('zero');
      await tester.pump(AccountMenuTokens.pagePush ~/ 4);
      final heightDuring = height();
      final widthDuring = width();
      expect(heightDuring, greaterThan(0));
      expect(widthDuring, greaterThan(0));
      await captureMotion('animating');
      await tester.pumpAndSettle();
      final settledHeight = height();
      final settledWidth = width();
      expect(settledHeight, greaterThan(heightDuring));
      expect(settledWidth, greaterThan(widthDuring));
      expect(
        heightDuring / settledHeight,
        closeTo(widthDuring / settledWidth, 0.0001),
      );
      await captureMotion('settled');
      expect(router.state.uri.path, '/account/responsible-play');
      expect(find.text('Open usage settings'), findsOneWidget);
      await tester.tap(_button('account.responsible-play.usage-access'));
      await tester.pumpAndSettle();
      expect(usage.launches, 1);
      expect(find.text('Open usage settings'), findsOneWidget);

      Future<void> returnFromSettings() async {
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
      }

      usage.allowed = true;
      await returnFromSettings();
      expect(find.text('30m of 3h'), findsOneWidget);

      recorded.readGate = Completer<void>();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(height(), settledHeight);
      expect(width(), settledWidth);
      recorded.readGate!.complete();
      await tester.pumpAndSettle();
      expect(height(), settledHeight);
      expect(width(), settledWidth);

      expect(
        find.text('MyGame foreground activity today · 1h 42m'),
        findsOneWidget,
      );
      await captureProductEvidence(
        tester,
        find.byKey(capture),
        'phase09-responsible-gameplay-route',
        configuration: {
          'source': '23168:228799',
          'scope': 'Settings route with explicit gameplay, OS usage and policy test doubles',
        },
      );

      final limitRow = find.text('Daily play limit');
      final choice = find.widgetWithText(AppFilterChip, '2h');
      await tester.ensureVisible(limitRow);
      await tester.tap(limitRow);
      await tester.pumpAndSettle();
      await tester.tap(choice);
      await tester.tap(_button('account.responsible-play.daily-limit.cancel'));
      await tester.pumpAndSettle();
      expect(policy.writes, 0);
      expect(find.text('30m of 3h'), findsOneWidget);

      await tester.tap(limitRow);
      await tester.pumpAndSettle();
      await tester.tap(choice);
      await tester.pump();
      policy.saveGate = Completer<void>();
      await tester.tap(_button('account.responsible-play.daily-limit.save'));
      await tester.pumpAndSettle();
      expect(policy.writes, 1);
      expect(find.text('30m of 3h'), findsOneWidget);
      policy.saveGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('30m of 2h'), findsOneWidget);

      usage.allowed = false;
      await returnFromSettings();
      expect(find.text('30m of 2h'), findsOneWidget);
      expect(
        find.text('MyGame foreground activity today · 1h 42m'),
        findsNothing,
      );
      expect(find.text('Open usage settings'), findsOneWidget);
      final first = find.text('Runner from catalog');
      final second = find.text('Racing from catalog');
      await tester.ensureVisible(second);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(first).dy,
        lessThan(tester.getTopLeft(second).dy),
      );
      await captureProductEvidence(
        tester,
        find.byKey(capture),
        'phase09-responsible-most-played',
        configuration: {
          'source': '23168:228785',
          'scope': 'Scrolled route with two measured game rows and supplied catalog names',
        },
      );
      expect(tester.takeException(), isNull);

      router.pop();
      await tester.pumpAndSettle();
      recorded.readGate = Completer<void>();
      await tester.tap(find.text('Responsible play'));
      await tester.pump();
      await tester.pump();
      await finishPagePush();
      expect(height(), 0);
      expect(width(), 0);
      recorded.readGate!.complete();
      await tester.pump();
      await tester.pump();
      expect(height(), 0);
      expect(width(), 0);
      await tester.pumpAndSettle();
      expect(height(), greaterThan(0));
      expect(width(), greaterThan(0));

      final currentWeek = (await recorded.readRecent())
          .where((day) => !day.date.isBefore(DateTime.utc(2026, 12, 5)))
          .toList();
      final arrow = find.byWidgetPredicate(
        (widget) =>
            widget is AccountSourceArtwork &&
            widget.artwork == SettingsAccountArtwork.responsibleTrendDown,
      );
      for (final (priorMinutes, label) in [
        (17, '12% less than last week'),
        (15, 'About the same as last week'),
        (10, '50% more than last week'),
        (null, null),
      ]) {
        recorded.days = [
          if (priorMinutes != null)
            (
              date: DateTime.utc(2026, 11, 29),
              games: {'runner': Duration(minutes: priorMinutes)},
            ),
          // Neither an unmatched prior Saturday nor today's incomplete
          // Monday should influence the prior-Sunday comparison.
          (
            date: DateTime.utc(2026, 11, 28),
            games: const {'runner': Duration(hours: 9)},
          ),
          (
            date: DateTime.utc(2026, 11, 30),
            games: const {'runner': Duration(hours: 6)},
          ),
          ...currentWeek,
        ];
        await returnFromSettings();
        expect(
          find.text(label ?? 'Recorded HTML5 play on this device.'),
          findsOneWidget,
        );
        if (priorMinutes == 17) {
          expect(tester.getSize(arrow), const Size(16, 16));
          await captureProductEvidence(
            tester,
            find.byKey(capture),
            'phase09-responsible-week-trend-d341',
            configuration: {
              'source': '23168:228733–228735',
              'input': '15 measured minutes on Sunday vs 17 the week before',
            },
          );
        } else {
          expect(arrow, findsNothing);
        }
        expect(find.text('30m of 2h'), findsOneWidget);
      }
    },
  );
}
