import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/src/domain/account_profile_play_stats.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_play_rings.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_play_stats.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_recent_games.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

Future<AccountMenuData> _data(String id, {bool alternate = false}) async {
  final response = await DevMissionsApi.handle(
    MissionsApiRequest(
      method: 'GET',
      path: '/v1/missions/account-menu',
      accountKey: id,
      headers: alternate ? const {'x-mission-fixture': 'beta'} : const {},
    ),
  );
  expect(response.status, 200);
  return Map<String, Object?>.from(jsonDecode(response.body) as Map);
}

Widget _card(RecentProfileGame game) => GameCompactCard(
  elementId: 'profile.recently-played.game:${game.id}',
  appearance: GameCompactCardAppearance.detailed,
  image: game.image,
  name: game.title,
  creator: game.creator,
  rating: game.rating,
  ratingLabel: game.ratingLabel,
  rewardAmount: game.reward,
  rewardUnit: game.rewardUnit,
  rewardOverlay: game.rewardOverlay,
  onPressed: game.open,
);

Future<({GoRouter router, ProviderContainer container})> _mount(
  WidgetTester tester,
  Future<AccountMenuData> Function(SessionScope) load, {
  double width = 402,
  double height = 874,
  double scale = 1,
  bool persian = false,
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      accountMenuDataProvider.overrideWith(
        (ref) => load(ref.watch(sessionScopeProvider)),
      ),
      profileProvider.overrideWith(
        (_) async =>
            const Profile(displayName: 'Ardeshir', username: 'ardeshir_r'),
      ),
      balanceProvider.overrideWith(
        (_) async => const Balance(points: 12450, coins: 1450),
      ),
    ],
  );
  addTearDown(container.dispose);
  container.read(sessionScopeProvider.notifier).advance('first');
  container
      .read(sessionControllerProvider.notifier)
      .update(SessionStatus.signedIn);
  final router = GoRouter(
    initialLocation: '/profile',
    routes: [
      GoRoute(
        path: '/profile',
        builder: (_, _) => const UiIdentityScope(
          routeName: 'profile',
          child: AccountDestinationScreen(
            AccountDestination.profile,
            buildGame: _card,
          ),
        ),
      ),
      GoRoute(
        path: '/game/:id',
        builder: (_, state) =>
            Scaffold(body: Text(state.pathParameters['id']!)),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        locale: Locale(persian ? 'fa' : 'en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => RepaintBoundary(
          key: const ValueKey('profile.activity.capture'),
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
              padding: const EdgeInsets.only(top: 54, bottom: 12),
              viewPadding: const EdgeInsets.only(top: 54, bottom: 12),
            ),
            child: child!,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (router: router, container: container);
}

Finder _identity(String id) => find.byWidgetPredicate(
  (widget) => widget is ElementIdentity && widget.elementId == id,
);

void main() {
  testWidgets('source rings reveal and retarget from the displayed value', (
    tester,
  ) async {
    Widget frame(double fraction, {bool reduced = false}) => MaterialApp(
      theme: AppThemeFactory.build(
        brightness: Brightness.dark,
        skin: productSkin,
      ),
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: Center(
          child: SizedBox.square(
            dimension: SettingsProfileInstanceMetrics.playChartExtent,
            child: ProfilePlayRings(
              fractions: {ProfilePlayRing.action: fraction},
            ),
          ),
        ),
      ),
    );
    final sourceArc = find.byWidgetPredicate(
      (w) =>
          w is AccountSourceArtwork &&
          w.artwork == SettingsAccountArtwork.playArcAction,
    );
    final clip = find.descendant(
      of: find.byType(ProfilePlayRings),
      matching: find.byType(ClipPath),
    );
    await tester.pumpWidget(frame(.85));
    await tester.pump();
    expect(sourceArc, findsNothing);
    expect(clip, findsNothing);
    await tester.pump(const Duration(milliseconds: 200));
    expect(clip, findsOneWidget);
    await tester.pump(AccountMenuTokens.pagePush);
    expect(sourceArc, findsOneWidget);

    await tester.pumpWidget(frame(.1));
    expect(sourceArc, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 200));
    expect(clip, findsOneWidget);
    await tester.pumpWidget(frame(.85, reduced: true));
    expect(sourceArc, findsOneWidget);
  });

  test('server ranges and category values project without fabricating absent values', () async {
    final data = await _data('profile-play-alternate', alternate: true);
    final stats = AccountProfilePlayStats.read(data['profilePlayStats'])!;
    expect(stats.defaultRange, ProfilePlayRange.allTime);
    expect(stats.ranges.map((entry) => entry.range), [
      ProfilePlayRange.allTime,
      ProfilePlayRange.thisWeek,
    ]);
    expect(stats.ranges.first.categories.single.minutes, 45);
    expect(stats.ranges.last.gamesPlayed, 0);
    expect(stats.ranges.last.totalMinutes, isNull);
    expect(stats.ranges.first.winRate, isNull);
    for (final row in <AccountMenuData>[
      {'id': 'thisMonth'},
      {'id': 'thisWeek', 'totalMinutes': -1},
      {'id': 'thisWeek', 'winRate': double.nan},
      {
        'id': 'thisWeek',
        'categories': [
          {'id': 'casual', 'minutes': 1},
          {'id': 'casual', 'minutes': 2},
        ],
      },
    ]) {
      expect(
        () => AccountProfilePlayStats.read({
          'defaultRange': 'thisWeek',
          'ranges': [row],
        }),
        throwsFormatException,
      );
    }
  });

  for (final (width, height, scale, rtl, name) in [
    (402.0, 874.0, 1.0, false, 'profile-activity-en-402-1x'),
    (402.0, 1623.0, 1.0, false, 'profile-activity-expand-en-402-1x'),
    (320.0, 874.0, 2.0, false, 'profile-activity-en-320-2x'),
    (320.0, 874.0, 2.0, true, 'profile-activity-fa-320-2x'),
  ]) {
    testWidgets('actual Profile activity $name', (tester) async {
      final data = await _data('profile-activity-reference');
      await _mount(
        tester,
        (_) async => data,
        width: width,
        height: height,
        scale: scale,
        persian: rtl,
      );
      final recent = find.byType(ProfileRecentGames);
      final play = find.byType(ProfilePlayStats);
      expect(recent, findsOneWidget);
      expect(play, findsOneWidget);
      expect(find.byType(GameCompactCard), findsNWidgets(4));
      for (final element
          in find
              .descendant(of: recent, matching: find.byType(Image))
              .evaluate()) {
        await tester.runAsync(
          () => precacheImage((element.widget as Image).image, element),
        );
      }
      await tester.pumpAndSettle();
      if (width == 402) {
        expect(tester.getTopLeft(find.text('Recently played')).dx, 28);
        final cards = find.byType(GameCompactCard);
        expect(tester.getTopLeft(cards.first).dx, 16);
        expect(tester.getTopLeft(cards.at(1)).dx, 148);
        expect(
          tester.getSize(
            find.byKey(const ValueKey('profile.play-stats.rings-slot')),
          ),
          const Size.square(140),
        );
        expect(
          tester.getSize(_identity('profile.play-stats.category-time')).height,
          172,
        );
        expect(
          tester.getSize(_identity('profile.play-stats.highlights')).height,
          68,
        );
        expect(
          tester.getSize(_identity('profile.play-stats.range.week')).height,
          34,
        );
        expect(tester.getSize(play).height, 333);
        expect(find.text('12.5h'), findsOneWidget);
        expect(find.text('4h 45m'), findsOneWidget);
        expect(
          tester
              .widgetList<AccountSourceArtwork>(
                find.descendant(
                  of: play,
                  matching: find.byType(AccountSourceArtwork),
                ),
              )
              .map((widget) => widget.artwork),
          containsAll([
            SettingsAccountArtwork.playTrackAction,
            SettingsAccountArtwork.playArcCasual,
          ]),
        );
      } else {
        await tester.ensureVisible(play);
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('profile.activity.capture')),
        name,
        configuration: {
          'source': '23168:224267/224346',
          'textScale': scale,
          'locale': rtl ? 'fa' : 'en',
          'incomplete': ['raster', 'native chrome'],
        },
      );
    });
  }

  testWidgets(
    'server range selection and horizontal game details keep their destinations',
    (tester) async {
      final data = await _data('profile-activity-action');
      final host = await _mount(tester, (_) async => data, height: 1623);
      await tester.tap(find.text('This month'));
      await tester.pumpAndSettle();
      expect(find.text('39h'), findsOneWidget);
      expect(find.text('51%'), findsOneWidget);
      expect(
        tester
            .widget<ElementIdentity>(
              _identity('profile.play-stats.range.month'),
            )
            .variants['selected'],
        'true',
      );
      await tester.tap(find.text('All time'));
      await tester.pumpAndSettle();
      expect(find.text('92h'), findsOneWidget);
      final carousel = find.byKey(
        const PageStorageKey('profile.recently-played.carousel'),
      );
      await tester.drag(carousel, const Offset(-240, 0));
      await tester.pumpAndSettle();
      final card = find.text('Clash Royale');
      expect(card.hitTestable(), findsOneWidget);
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(host.router.state.uri.path, '/game/clash_royal');
      host.router.pop();
      await tester.pumpAndSettle();
      expect(card.hitTestable(), findsOneWidget);
      expect(find.text('92h'), findsOneWidget);
    },
  );

  testWidgets(
    'account replacement clears retained activity and selects the new account default',
    (tester) async {
      final first = await _data('profile-activity-first');
      final other = await _data('profile-activity-second', alternate: true);
      final waiting = Completer<AccountMenuData>();
      final host = await _mount(
        tester,
        (scope) =>
            scope.userId == 'first' ? Future.value(first) : waiting.future,
        height: 1623,
      );
      await tester.tap(find.text('This month'));
      await tester.pumpAndSettle();
      host.container.read(sessionScopeProvider.notifier).advance('second');
      await tester.pump();
      expect(find.text('39h'), findsNothing);
      expect(find.byType(GameCompactCard), findsNothing);
      waiting.complete({...other, 'recentlyPlayed': <Object?>[]});
      await tester.pumpAndSettle();
      final view = tester.widget<ProfilePlayStats>(
        find.byType(ProfilePlayStats),
      );
      expect(view.filters.map((f) => f.kind), [
        ProfilePlayFilterKind.allTime,
        ProfilePlayFilterKind.thisWeek,
      ]);
      expect(view.filters.first.selected, isTrue);
      expect(view.legend.single.label, 'Puzzle');
      expect(view.highlights.single.value, '2');
      expect(find.byType(GameCompactCard), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
