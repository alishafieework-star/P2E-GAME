import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/games/games_data.dart';
import 'package:mygame_p2e/features/games/src/domain/games_catalog.dart';
import 'package:mygame_p2e/features/games/src/presentation/games_navigation.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

import '../../../tool/fake_backend/games_page.dart';

class _Transport implements JsonHttpTransport {
  late Uri lastUri;
  late JsonMethod lastMethod;
  late Map<String, String> lastHeaders;
  Object? lastBody;
  late String response;

  @override
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function() abort)? attachAbort,
  }) async {
    lastUri = uri;
    lastMethod = method;
    lastHeaders = headers;
    lastBody = body;
    return JsonHttpResponse(status: 200, body: response);
  }
}

void main() {
  final origin = Uri.parse('http://127.0.0.1:8787');
  test(
    'reference catalog metadata and ordered ranks agree in both locales',
    () async {
      for (final language in ['en', 'fa']) {
        final transport = _Transport()
          ..response = await buildGamesCatalog(
            Directory('tool/fake_backend/fixtures/games'),
            'http://10.0.2.2:8788',
            language,
          );
        final catalog = await HttpGamesCatalogRepository(
          transport,
          origin,
        ).load(language);
        final popular = catalog.charts.singleWhere(
          (chart) => chart.id == 'popular',
        );
        expect(popular.items[4], 'clash_of_clans');
        expect(popular.items[6], 'hokm');
        for (final (index, id) in popular.items.indexed) {
          expect(popular.ranks[id], index + 1);
        }
        expect(catalog.games['backgammon']!.game.rating, 5.0);
        expect(catalog.games['clash_royal']!.game.name, 'Clash Royale');
        expect(catalog.games['sifu']!.game.rating, 4.4);
        expect(catalog.games['sifu']!.installSizeBytes, 1240 * 1024 * 1024);
        expect(
          catalog.games['brawl_stars']!.installSizeBytes,
          524 * 1024 * 1024,
        );
        expect(
          catalog.games['clash_of_clans']!.action.label,
          language == 'fa' ? 'باز کردن' : 'Open',
        );
        expect(
          catalog.games['hay_day']!.action.label,
          language == 'fa' ? 'نصب' : 'Install',
        );
        expect(catalog.studios['supercell']!.games, [
          'clash_of_clans',
          'clash_royal',
          'brawl_stars',
          'hay_day',
          'boom_beach',
        ]);
        expect(catalog.search.suggestions.first.gameId, 'clash_of_clans');
        expect(catalog.search.suggestions.last.gameId, 'hokm');
        expect(catalog.games['chess']!.game.cover.host, '10.0.2.2');
        expect(catalog.adLabel, language == 'en' ? 'AD' : 'تبلیغ');
        expect(
          catalog.search.sponsored!.ads.first.badgeLabel,
          language == 'en' ? 'Sponsored' : 'تبلیغ حمایت‌شده',
        );
      }
    },
  );
  test(
    'placement actions preserve optional server badge copy and legacy fallback',
    () async {
      final raw = jsonDecode(
        await buildGamesCatalog(
          Directory('tool/fake_backend/fixtures/games'),
          'http://10.0.2.2:8788',
          'en',
        ),
      ) as Map<String, dynamic>;
      final search = raw['search'] as Map<String, dynamic>;
      final ads = (search['sponsored'] as Map<String, dynamic>)['ads'] as List;
      (ads.first as Map<String, dynamic>)['badgeLabel'] = 'Partner';
      (ads.last as Map<String, dynamic>).remove('badgeLabel');
      final decoded = decodeGamesCatalog(raw);
      expect(decoded.search.sponsored!.ads.first.badgeLabel, 'Partner');
      expect(decoded.search.sponsored!.ads.last.badgeLabel, isNull);
      expect(decoded.adLabel, 'AD');
    },
  );
  test(
    'development catalog resolves real game, studio and Reel fixtures',
    () async {
      final transport = _Transport()
        ..response = await buildGamesCatalog(
          Directory('tool/fake_backend/fixtures/games'),
          'http://127.0.0.1:8788',
          'en',
        );
      final catalog = await HttpGamesCatalogRepository(
        transport,
        origin,
      ).load('en');
      expect(catalog.modules.length, 10);
      expect(catalog.games['chess']?.instant, true);
      expect(
        catalog.games['clash_of_clans']?.game.banner?.path,
        '/games/media_2.jpg',
      );
      expect(catalog.games['clash_of_clans']?.game.icon, isNotNull);
      expect(catalog.games['sifu']?.installSizeBytes, 1240 * 1024 * 1024);
      expect(catalog.games['chess']?.game.rating, 4.9);
      expect(catalog.games['clash_royal']?.game.name, 'Clash Royale');
      expect(catalog.studios['supercell']?.features.length, 7);
      expect(catalog.studios['supercell']?.perk?.title, contains('Supercell'));
      expect(
        catalog.studios['supercell']?.features
            .where((item) => item.kind.name == 'event' && item.live)
            .single
            .title,
        'Clan War Weekend',
      );
      expect(catalog.games['clash_of_clans']?.sampleInstalled, isTrue);
      expect(catalog.games['clash_of_clans']?.chartCategory, 'Strategy');
      expect(catalog.studios['miniclip']?.summary, '1 game · 8 Ball Pool');
      expect(
        catalog.studios['supercell']?.sections.map(
          (section) => section.kind.name,
        ),
        [
          'events',
          'perk',
          'games',
          'news',
          'comingSoon',
          'popular',
          'otherStudios',
        ],
      );
      expect(catalog.reels['sifu_combo']?.gameId, 'sifu');
      expect(catalog.reels['sifu_combo']?.title, 'SIFU');
      expect(catalog.reels.length, greaterThan(1));
      expect(catalog.modules.first.artwork?.foreground?.host, '127.0.0.1');
      expect(
        catalog.modules.singleWhere((m) => m.id == 'reels').action?.kind,
        'disabled',
      );
      expect(
        catalog.reels['sifu_combo']?.media.path,
        '/reels/games_motion_sample.mp4',
      );
    },
  );
  test(
    'placement actions, variants and search survive independent composition',
    () async {
      final payload = jsonDecode(
        await buildGamesCatalog(
          Directory('tool/fake_backend/fixtures/games'),
          'http://127.0.0.1:8788',
          'en',
        ),
      ) as Map<String, dynamic>;
      final search = payload['search'] as Map<String, dynamic>;
      final searchAd =
          ((search['sponsored'] as Map)['ads'] as List).first as Map;
      searchAd['action'] = {
        'kind': 'game',
        'id': 'backgammon',
        'label': 'Play',
      };
      final catalog = decodeGamesCatalog(payload);
      final discover = catalog.modules.singleWhere(
        (module) => module.id == 'discover',
      );
      final firstAd = discover.ads.first;
      final secondAd = catalog.search.sponsored!.ads.first;
      expect(secondAd.gameId, firstAd.gameId);
      expect(secondAd.id, isNot(firstAd.id));
      expect(catalog.search.sponsored!.ads.map((ad) => ad.gameId), [
        'chess',
        'eight_ball_pool',
      ]);
      String? destination(GamesAction action) =>
          gamesRouteFor(origin: '/games', catalog: catalog, action: action);
      expect(destination(firstAd.action!), '/games/game/chess');
      expect(destination(secondAd.action!), '/games/game/backgammon');
      expect(catalog.search.suggestions.map((item) => item.gameId), [
        'clash_of_clans',
        'chess',
        'eight_ball_pool',
        'brawl_stars',
        'hokm',
      ]);
      final popular = catalog.charts.first;
      expect(popular.items, [
        'backgammon',
        'chess',
        'clash_royal',
        'eight_ball_pool',
        'clash_of_clans',
        'sifu',
        'hokm',
        'brawl_stars',
        'dome_keeper',
      ]);
      expect(popular.preview, popular.items.take(5));
      expect(
        catalog.modules.singleWhere((module) => module.id == 'top').items,
        popular.preview,
      );
      expect(catalog.charts.map((chart) => chart.preview!.length), [5, 3, 3]);
      final slider = catalog.modules.singleWhere(
        (module) => module.id == 'studios',
      );
      final other = catalog.studios['kepler']!.sections.singleWhere(
        (section) => section.kind == StudioSectionKind.otherStudios,
      );
      expect(
        slider.studioCards.first.studioId,
        other.studioCards.first.studioId,
      );
      expect(slider.studioCards.first.variant, CatalogStudioVariant.iconRow);
      expect(other.studioCards.first.variant, CatalogStudioVariant.labeledRow);
    },
  );
  test(
    'ad copy is keyed by placement and Reel headers reject valid destinations',
    () async {
      final payload = jsonDecode(
        await buildGamesCatalog(
          Directory('tool/fake_backend/fixtures/games'),
          'http://127.0.0.1:8788',
          'en',
        ),
      ) as Map<String, dynamic>;
      final modules = (payload['modules'] as List).cast<Map<String, dynamic>>();
      modules.singleWhere((item) => item['id'] == 'reels')['action'] = {
        'kind': 'charts',
        'id': 'popular',
        'label': 'View All',
      };
      final catalog = decodeGamesCatalog(payload);
      expect(
        gamesModuleHeaderAction(
          catalog.modules.singleWhere((m) => m.id == 'reels'),
        ),
        isNull,
      );
      final discover = catalog.modules.singleWhere((m) => m.id == 'discover');
      final studios = catalog.modules.singleWhere(
        (m) => m.id == 'featuredStudios',
      );
      expect(gamesAdExplanation(catalog, discover.action)?.reasons, [
        'This placement is sponsored.',
      ]);
      expect(gamesAdExplanation(catalog, studios.action)?.reasons, [
        'This placement introduces a sponsoring studio.',
      ]);
      expect(
        gamesAdExplanation(catalog, (
          kind: 'whyAd',
          id: 'missing',
          label: 'Unknown',
        )),
        isNull,
      );
      final topPayload = modules.singleWhere((module) => module['id'] == 'top');
      expect(
        catalog.modules.singleWhere((m) => m.id == 'top').ranks,
        topPayload['ranks'],
      );
    },
  );
  test(
    'card actions follow the server destination and reject unknown IDs',
    () async {
      final payload = jsonDecode(
        await buildGamesCatalog(
          Directory('tool/fake_backend/fixtures/games'),
          'http://127.0.0.1:8788',
          'en',
        ),
      ) as Map<String, dynamic>;
      final game = (payload['games'] as List)
          .cast<Map<String, dynamic>>()
          .singleWhere((item) => item['id'] == 'chess');
      for (final (id, expected) in [
        ('chess', '/games/game/chess'),
        ('backgammon', '/games/game/backgammon'),
        ('missing', null),
      ]) {
        game['action'] = {'kind': 'game', 'id': id, 'label': 'Play'};
        final catalog = decodeGamesCatalog(payload);
        expect(
          gamesRouteFor(
            origin: '/games/search',
            catalog: catalog,
            action: catalog.games['chess']!.action,
          ),
          expected,
        );
      }
    },
  );
  test(
    'loads locale and preserves supported module ordering and intents',
    () async {
      final fixture = jsonDecode(
        File('tool/fake_backend/fixtures/games/games-composition.fixture')
            .readAsStringSync(),
      ) as Map<String, dynamic>;
      final locale = fixture['fa'] as Map<String, dynamic>;
      final modules = locale['modules'] as List;
      final transport = _Transport()
        ..response = jsonEncode({
          ...locale,
          'modules': [
            modules.last,
            {'kind': 'unsupported'},
            modules.first,
          ],
          'games': [],
          'studios': [],
          'reels': [],
        });
      final catalog = await HttpGamesCatalogRepository(
        transport,
        origin,
      ).load('fa');

      expect(transport.lastUri.path, '/v1/games/catalog');
      expect(transport.lastHeaders['accept-language'], 'fa');
      expect(catalog.modules.map((module) => module.id), ['studios', 'hero']);
      expect(catalog.chrome['search']?.kind, 'search');
    },
  );

  test(
    'writes only the addressed bookmark and leaves it intact on logout',
    () async {
      final transport = _Transport()..response = '{"ids":["chess"]}';
      final account = HttpGamesAccount(transport, origin);
      expect(await account.setBookmarked('chess', true), {'chess'});
      expect(transport.lastUri.path, '/v1/games/account/bookmarks');
      expect(transport.lastMethod, JsonMethod.post);
      expect(transport.lastBody, {'id': 'chess', 'enabled': true});
      await account.clear();
      expect(transport.lastUri.path, '/v1/games/account/bookmarks');
      await account.ids('saved-reels', id: 'sifu_combo', enabled: true);
      expect(transport.lastUri.path, '/v1/games/account/saved-reels');
      expect(transport.lastBody, {'id': 'sifu_combo', 'enabled': true});
    },
  );
}
