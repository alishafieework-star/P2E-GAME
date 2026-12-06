import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/games/games_data.dart';
import 'package:mygame_p2e/features/games/src/domain/games_catalog.dart';
import 'package:mygame_p2e/features/games/src/domain/models.dart';
import 'package:mygame_p2e/features/games/src/presentation/games_navigation.dart';
import 'package:mygame_p2e/shared/navigation/app_locations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../tool/fake_backend/games_page.dart';

void main() {
  test('server keys stay valid element ids', () {
    final ids = [
      gamesElement('games.instant', 'clash_royal'),
      gamesElement('games.reels', 'reel-sifu_combo'),
      gamesElement('games.featuredStudios'),
      gamesSlot(
        gamesElement('games.studio', 'chess_com'),
        'section',
        'live_events',
      ),
      gamesSlot('games.top', 'filter', '0'),
      '${gamesElement('games.instant', 'eight_ball_pool')}.reward',
    ];
    for (final id in ids) {
      expect(() => UiIdentitySyntax.element(id), returnsNormally, reason: id);
    }
  });

  test('Games header and module actions resolve the seven destinations', () {
    final cover = Uri.parse('https://example.com/cover');
    final game = GameSummary(
      id: 'clash_royal',
      name: 'Clash',
      creator: 'Supercell',
      cover: cover,
      rating: 4,
      rewardPoints: 10,
      access: GameAccess.freeToPlay,
    );
    final catalog = (
      modules: <GamesModule>[],
      games: {
        game.id: (
          game: game,
          action: _action('game', game.id),
          instant: true,
          actionCaption: null,
          installSizeBytes: null,
          chartCategory: null,
          sampleInstalled: false,
          androidPackage: null,
        ),
      },
      studios: {
        'supercell': (
          id: 'supercell',
          name: 'Supercell',
          tagline: 'Studio',
          logo: game.cover,
          cover: game.cover,
          wallpaper: null,
          summary: null,
          verified: false,
          games: [game.id],
          action: _action('studio', 'supercell'),
          stats: <({String label, String value, String? icon})>[],
          perk: null,
          features: <StudioFeatureItem>[],
          sections: <StudioCatalogSection>[],
        ),
      },
      reels: {
        'sifu_combo': (
          id: 'sifu_combo',
          gameId: game.id,
          title: null,
          caption: 'Combo',
          description: null,
          poster: game.cover,
          media: game.cover,
          views: 1,
          likes: null,
          comments: null,
          action: _action('reel', 'sifu_combo'),
          gameAction: null,
        ),
      },
      chrome: {
        'bookmark': _action('bookmarks', 'saved'),
        'search': _action('search', 'discover'),
      },
      charts: [
        (
          id: 'popular',
          title: 'Popular',
          items: [game.id],
          preview: [game.id],
          ranks: {game.id: 1},
        ),
      ],
      chartsDescription: '',
      search: (
        sponsored: null,
        suggestions: <({String id, String gameId, int rank})>[],
        categories:
            <
              ({
                String id,
                String title,
                List<String> items,
                String? icon,
                String? palette,
              })
            >[],
        sponsoredResults: <String>{},
      ),
      adLabel: 'AD',
      adExplanations: <String, GamesAdExplanation>{},
    );
    String? route(GamesAction action) => gamesRouteFor(
      origin: AppLocations.games,
      catalog: catalog,
      action: action,
    );

    expect(route(_action('bookmarks', 'saved')), AppLocations.gamesBookmarks);
    expect(route(_action('downloads', 'manage')), AppLocations.gamesDownloads);
    expect(route(_action('downloads', 'unknown')), isNull);
    expect(route(_action('search', 'discover')), AppLocations.gamesSearch);
    expect(
      route(_action('charts', 'popular')),
      '${AppLocations.gamesCharts}?filter=popular',
    );
    expect(route(_action('game', game.id)), isNotNull);
    expect(route(_action('studio', 'supercell')), contains('studio/supercell'));
    expect(
      route(_action('reel', 'sifu_combo')),
      AppLocations.gamesReel('sifu_combo'),
    );
    expect(route(_action('disabled', 'reels')), isNull);
    expect(route(_action('whyAd', 'discover')), isNull);
  });

  test('the Games fixture opens the seven tab destinations', () async {
    final raw = await buildGamesCatalog(
      Directory('tool/fake_backend/fixtures/games'),
      'http://127.0.0.1:8788',
      'en',
    );
    final catalog = decodeGamesCatalog(jsonDecode(raw) as Map<String, dynamic>);

    expect(
      _route(catalog, catalog.chrome['bookmark']!),
      AppLocations.gamesBookmarks,
    );
    expect(
      _route(catalog, catalog.chrome['search']!),
      AppLocations.gamesSearch,
    );

    final ad = catalog.modules.firstWhere(
      (module) => module.kind == GamesModuleKind.sponsored,
    );
    expect(_route(catalog, ad.action!), isNull);
    expect(gamesAdExplanation(catalog, ad.action), isNotNull);

    final reels = catalog.modules.firstWhere(
      (module) => module.kind == GamesModuleKind.reels,
    );
    expect(gamesModuleHeaderAction(reels), isNull);
    expect(_route(catalog, reels.action!), isNull);
    final reel = catalog.reels[reels.items.first]!;
    expect(_route(catalog, reel.action), AppLocations.gamesReel(reel.id));

    final charts = catalog.modules.firstWhere(
      (module) => module.kind == GamesModuleKind.charts,
    );
    expect(
      _route(catalog, charts.action!),
      '${AppLocations.gamesCharts}?filter=${charts.action!.id}',
    );

    final play = catalog.games.values.firstWhere((item) => item.instant);
    expect(
      _route(catalog, play.action),
      AppLocations.gameFrom(AppLocations.games, play.game.id),
    );

    final slider = catalog.modules.firstWhere(
      (module) => module.kind == GamesModuleKind.studios,
    );
    final studio = catalog.studios[slider.items.first]!;
    expect(
      _route(catalog, studio.action),
      AppLocations.studioOn(AppLocations.games, studio.id),
    );

    for (final module in catalog.modules) {
      final scope = gamesElement('games.${module.id}');
      _expectElement(scope);
      for (final item in module.items) {
        _expectElement(gamesElement(scope, item));
      }
    }
    for (final studio in catalog.studios.values) {
      final page = gamesElement('games.studio', studio.id);
      _expectElement(page);
      for (final section in studio.sections) {
        final sectionId = gamesSlot(page, 'section', section.id);
        _expectElement(sectionId);
        for (final item in section.items) {
          _expectElement(gamesSlot(sectionId, 'item', item));
        }
      }
    }
  });
}

GamesAction _action(String kind, String id) =>
    (kind: kind, id: id, label: kind);

String? _route(GamesCatalog catalog, GamesAction action) =>
    gamesRouteFor(origin: AppLocations.games, catalog: catalog, action: action);

void _expectElement(String id) {
  expect(() => UiIdentitySyntax.element(id), returnsNormally, reason: id);
}
