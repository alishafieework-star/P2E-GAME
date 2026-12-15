import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/core/storage/memory_json_store.dart';
import 'package:mygame_p2e/features/home/home_data.dart';

import '../../support/scripted_api.dart';

const _guid = '3f2504e0-4f89-11d3-9a0c-0305e82c3301';

String _ok(Object? data) => jsonEncode({'status': 200, 'data': data});

Map<String, Object?> _section(
  String source,
  String request, {
  String? layout,
  String? card,
  Object? viewAll,
}) => {
  'key': 'k-$source-${card ?? ''}',
  'source': source,
  'request': request,
  'layout': layout,
  'card': card,
  'viewAll': viewAll,
  'skeleton': {'shape': 'row', 'count': 4},
};

void main() {
  final codec = HomeCodec(scriptedApi({}));

  test('the captured default layout keeps the server order', () {
    final layout = codec.layout(
      (jsonDecode(fixtureReply('layout').$2) as Map)['data'],
    )!;
    expect(layout.sections.map((s) => s.source.name), [
      'stories',
      'banners',
      'eventReels',
      'dailyStreak',
      'missionQuest',
    ]);
  });

  test('unknown source, path, card and action drop only their section', () {
    final layout = codec.layout({
      'version': 3,
      'sections': [
        _section('stories', '/api/apps/player/studio-story/Row'),
        _section('newThing', '/api/apps/player/x/Y'),
        _section('banners', 'https://evil.test/list'),
        _section('banners', '/api/apps/admin/home-banner/List'),
        _section(
          'tagBlock',
          '/api/apps/player/home-section/Items?id=1',
          layout: 'row',
          card: 'hologram',
        ),
        _section(
          'dailyStreak',
          '/api/campaigns/player/streak/State',
          viewAll: {'action': 'openWebsite'},
        ),
        _section('missionQuest', '/api/missions/player/mission/Quests?page=1'),
      ],
    })!;
    expect(layout.sections.map((s) => s.source.name), [
      'stories',
      'missionQuest',
    ]);
  });

  test('an info sheet keeps valid colours only', () {
    final layout = codec.layout({
      'version': 1,
      'sections': [
        _section(
          'tagBlock',
          '/api/apps/player/home-section/Items?id=1',
          layout: 'row',
          card: 'sponsored',
          viewAll: {
            'action': 'infoSheet',
            'title': 'Why this ad?',
            'items': [
              {'icon': 'star', 'color': '#FF8800', 'text': 'a'},
              {'icon': 'star', 'color': 'red', 'text': 'b'},
            ],
          },
        ),
      ],
    })!;
    final sheet = layout.sections.single.viewAll! as HomeInfoSheet;
    expect(sheet.items.first.color, 0xFFFF8800);
    expect(sheet.items.last.color, isNull);
  });

  test('a banner without a usable link is not tappable', () {
    final data = codec.section(HomeSource.banners, [
      {'id': 1, 'image': _guid, 'linkKind': 1, 'linkUrl': 'http://x.test'},
      {'id': 2, 'image': _guid, 'linkKind': 1, 'linkUrl': 'https://x.test/a'},
      {'id': 3, 'image': 'not-a-guid'},
    ], DateTime(2026)) as HomeBannersData;
    expect(data.banners, hasLength(2));
    expect(data.banners.first.linkKind, HomeLinkKind.none);
    expect(data.banners.last.url, isNotNull);
  });

  test('a quest without secondsLeft has no end; completed steps lead', () {
    final quest = codec.section(HomeSource.missionQuest, {
      'items': [
        {
          'idQuest': 4,
          'title': 'Q',
          'state': 1,
          'finalRewardPoints': 100,
          'steps': [
            {'stepOrder': 2, 'rewardPoints': 20, 'state': 1},
            {'stepOrder': 1, 'rewardPoints': 10, 'state': 3},
            {'stepOrder': 3, 'rewardPoints': 30, 'state': 3},
          ],
        },
      ],
    }, DateTime(2026)) as HomeQuestData;
    expect(quest.completedSteps, 1);
    expect(quest.endsAt, isNull);
    expect(quest.totalPoints, 100);
  });

  test('the captured streak has seven days with today first', () {
    final streak = codec.section(
      HomeSource.dailyStreak,
      (jsonDecode(fixtureReply('section-dailyStreak-dailyStreak').$2)
          as Map)['data'],
      DateTime(2026),
    ) as HomeStreakData;
    expect(streak.days, hasLength(7));
    expect(streak.days.first.state, HomeStreakState.today);
    expect(streak.canClaim, isTrue);
    expect(streak.showPopup, isTrue);
  });

  test(
    'an omitted optional label stays null so the ARB default applies (D-498)',
    () {
      final raw = Map<String, Object?>.from(
        (jsonDecode(fixtureReply('section-dailyStreak-dailyStreak').$2)
                as Map)['data']
            as Map,
      );
      for (final blank in [null, '', '   ']) {
        final streak = codec.section(HomeSource.dailyStreak, {
          ...raw,
          'title': blank,
        }, DateTime(2026)) as HomeStreakData;
        expect(streak.title, isNull);
      }
      final named = codec.section(HomeSource.dailyStreak, {
        ...raw,
        'title': 'ورود روزانه',
      }, DateTime(2026)) as HomeStreakData;
      expect(named.title, 'ورود روزانه');
    },
  );

  test('the layout is revalidated with its ETag and 304 reuses it', () async {
    final store = MemoryJsonStore();
    final api = scriptedApi({
      ApiHomeRepository.layoutPath: (
        200,
        _ok({
          'version': 2,
          'sections': [
            _section('stories', '/api/apps/player/studio-story/Row'),
          ],
        }),
      ),
    });
    final transport = api.transport as ScriptedTransport;
    final first = await ApiHomeRepository(api, store).layout();
    expect(first, isA<Success<HomeLayout>>());

    transport.replies = {ApiHomeRepository.layoutPath: (304, '')};
    final again = await ApiHomeRepository(api, store).layout();
    expect((again as Success<HomeLayout>).value.version, 2);
    expect((await ApiHomeRepository(api, store).cachedLayout())!.version, 2);

    transport.replies = {ApiHomeRepository.layoutPath: (502, 'service down')};
    expect(
      await ApiHomeRepository(api, store).layout(),
      isA<Failure<HomeLayout>>(),
    );
  });

  test('yesterday streak and quest are never replayed from disk', () async {
    final store = MemoryJsonStore();
    const section = HomeSection(
      key: 'dailyStreak',
      source: HomeSource.dailyStreak,
      request: '/api/campaigns/player/streak/State',
      skeleton: HomeSkeletonSpec(SkeletonShape.streak),
    );
    final repository = ApiHomeRepository(
      scriptedApi({
        section.request: fixtureReply('section-dailyStreak-dailyStreak'),
      }),
      store,
    );
    expect(await repository.section(section), isA<Success<HomeSectionData>>());
    expect(await repository.cachedSection(section), isNull);
  });
}
