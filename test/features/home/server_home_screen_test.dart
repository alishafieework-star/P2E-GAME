import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/core/storage/memory_json_store.dart';
import 'package:mygame_p2e/core/time/clock.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/home/home.dart';
import 'package:mygame_p2e/features/home/home_data.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/balance/fake_balance.dart';
import 'package:mygame_p2e/shared/profile/fake_profile.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:mygame_p2e/shared/widgets/sponsored_game_card.dart';
import 'package:mygame_p2e/shared/widgets/reel_card.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/scripted_api.dart';

final _now = DateTime.utc(2026, 12, 14, 12);

final class _FixedClock implements Clock {
  const _FixedClock(this.value);
  final DateTime value;
  @override
  DateTime now() => value;
}

String _ok(Object? data) => jsonEncode({'status': 200, 'data': data});

const _streak = '/api/campaigns/player/streak/State';
const _layout = ApiHomeRepository.layoutPath;

Map<String, Object?> _tag(int id, String layout, String card) => {
  'key': 's$id',
  'source': 'tagBlock',
  'request': '/api/apps/player/home-section/Items?id=$id',
  'layout': layout,
  'card': card,
  'title': 'Block $layout $card',
  'skeleton': {'shape': layout, 'count': 2},
};

Map<String, (int, String)> _games(int id) => {
  '/api/apps/player/home-section/Items?id=$id': (
    200,
    _ok({
      'items': [
        {
          'idGame': 1,
          'title': 'Chess $id',
          'studioName': 'Studio',
          'ratingAverage': 4.3,
          'sortOrder': 1,
        },
        {'idGame': 2, 'title': 'Go $id', 'ratingAverage': 0, 'sortOrder': 2},
      ],
    }),
  ),
};

Map<String, (int, String)> _withLayout(List<Map<String, Object?>> sections) => {
  _layout: (200, _ok({'version': 7, 'sections': sections})),
};

Future<ScriptedTransport> _pump(
  WidgetTester tester,
  Map<String, (int, String)> replies,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(402, 6000);
  addTearDown(tester.view.reset);
  final api = scriptedApi(replies);
  final repository = ApiHomeRepository(api, MemoryJsonStore(), now: () => _now);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(_FixedClock(_now)),
        secondTickerProvider.overrideWith((_) => const Stream.empty()),
        homeFeedRepositoryProvider.overrideWithValue(repository),
        balanceRepositoryProvider.overrideWithValue(
          const FakeBalanceRepository(),
        ),
        profileRepositoryProvider.overrideWithValue(
          const FakeProfileRepository(),
        ),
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
          routeName: 'home',
          child: Scaffold(body: HomeScreen()),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 100));
  return api.transport as ScriptedTransport;
}

void main() {
  testWidgets('an empty layout shows the empty Home', (tester) async {
    await _pump(tester, _withLayout([]));
    expect(find.text('Nothing to show yet'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('every server card and layout pair draws its card', (
    tester,
  ) async {
    var id = 0;
    final sections = <Map<String, Object?>>[];
    final replies = <String, (int, String)>{};
    for (final layout in ['row', 'carousel', 'ranked']) {
      for (final card in ['game', 'sponsored', 'expand', 'reel', 'rank']) {
        id++;
        sections.add(_tag(id, layout, card));
        replies.addAll(_games(id));
      }
    }
    tester.view.physicalSize = const Size(402, 20000);
    await _pump(tester, {..._withLayout(sections), ...replies});
    tester.view.physicalSize = const Size(402, 20000);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    for (final section in sections) {
      expect(
        find.text(section['title']! as String, skipOffstage: false),
        findsOneWidget,
      );
    }
    expect(find.byType(GameExpandCard, skipOffstage: false), findsWidgets);
    expect(find.byType(GameCompactCard, skipOffstage: false), findsWidgets);
    expect(find.byType(SponsoredGameCard, skipOffstage: false), findsWidgets);
    expect(find.byType(ReelCard, skipOffstage: false), findsWidgets);
    expect(find.byType(GameActionRow, skipOffstage: false), findsWidgets);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('sections follow the server order and hide when empty', (
    tester,
  ) async {
    await _pump(tester, {
      ..._withLayout([
        _tag(2, 'row', 'game'),
        _tag(1, 'row', 'game'),
        _tag(3, 'row', 'game'),
      ]),
      ..._games(1),
      ..._games(2),
      '/api/apps/player/home-section/Items?id=3': (200, _ok({'items': []})),
    });
    final titles = tester
        .widgetList<Text>(find.textContaining('Block row game'))
        .toList();
    expect(titles, hasLength(2));
    expect(
      tester.getTopLeft(find.text('Chess 2')).dy,
      lessThan(tester.getTopLeft(find.text('Chess 1')).dy),
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('one failing section keeps the others and can retry', (
    tester,
  ) async {
    await _pump(tester, {
      ..._withLayout([_tag(1, 'row', 'game'), _tag(2, 'row', 'game')]),
      ..._games(2),
    });
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('Chess 2'), findsOneWidget);
    expect(find.text('Try again'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 20));
  });

  testWidgets('the streak popup waits for the tour and claims once', (
    tester,
  ) async {
    final state = jsonDecode(
      fixtureReply('section-dailyStreak-dailyStreak').$2,
    );
    final transport = await _pump(tester, {
      ..._withLayout([
        {
          'key': 'dailyStreak',
          'source': 'dailyStreak',
          'request': _streak,
          'skeleton': {'shape': 'streak', 'count': 7},
        },
      ]),
      _streak: (200, jsonEncode(state)),
      ApiHomeRepository.popupPath: (200, _ok(null)),
      ApiHomeRepository.claimPath: (
        200,
        _ok({'points': 10, 'title': 't', 'line': 'l', 'replayed': false}),
      ),
    });
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Later'), findsOneWidget);
    expect(transport.asked, contains(ApiHomeRepository.popupPath));
    await tester.tap(find.text('Claim Reward').last);
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(
      transport.asked.where((path) => path == ApiHomeRepository.claimPath),
      hasLength(1),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(days: 1));
  });
}
