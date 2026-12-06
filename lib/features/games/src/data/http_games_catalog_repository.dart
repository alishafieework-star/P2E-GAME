import 'dart:convert';

import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

import '../domain/games_catalog.dart';
import '../domain/models.dart';

final class HttpGamesCatalogRepository implements GamesCatalogRepository {
  const HttpGamesCatalogRepository(this.transport, this.base);

  final JsonHttpTransport transport;
  final Uri base;

  @override
  Future<GamesCatalog> load(String language) async {
    final response = await transport.send(
      uri: base.resolve('v1/games/catalog'),
      method: JsonMethod.get,
      headers: {'accept-language': language},
      timeout: const Duration(seconds: 8),
    );
    if (response.status != 200) {
      throw BusinessFailure('games_catalog_unavailable');
    }
    return decodeGamesCatalog(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }
}

GamesCatalog decodeGamesCatalog(Map<String, dynamic> payload) {
  final explanations =
      (payload['adExplanations'] as Map<String, dynamic>?) ?? const {};
  final search = payload['search'] as Map<String, dynamic>? ?? const {};
  Iterable<Map<String, dynamic>> records(String key) =>
      (payload[key] as List<Object?>).cast<Map<String, dynamic>>();
  return (
    modules: [
      for (final item in records('modules'))
        if (GamesModuleKind.values.any((kind) => kind.name == item['kind']))
          _module(item),
    ],
    games: {
      for (final item in records('games'))
        item['id'] as String: (
          game: GameSummary(
            id: item['id'] as String,
            name: item['name'] as String,
            creator: item['creator'] as String,
            cover: Uri.parse(item['cover'] as String),
            icon: _uri(item['icon']),
            banner: _uri(item['banner']),
            rating: (item['rating'] as num).toDouble(),
            rewardPoints: item['rewardPoints'] as int,
            access: GameAccess.values.byName(item['access'] as String),
            registeredMark: item['registeredMark'] as bool,
          ),
          action: _action(item['action']),
          instant: item['instant'] as bool,
          actionCaption: item['actionCaption'] as String?,
          installSizeBytes: item['installSizeBytes'] as int?,
          chartCategory: item['chartCategory'] as String?,
          sampleInstalled: item['sampleInstalled'] == true,
          androidPackage: switch (item['androidPackage']) {
            {'name': String name, 'versionCode': int versionCode} &&
                    final Map package
                when name.isNotEmpty && versionCode > 0 =>
              (
                name: name,
                versionCode: versionCode,
                fileSize: switch (package['fileSize']) {
                  final int bytes when bytes > 0 => bytes,
                  _ => null,
                },
              ),
            _ => null,
          },
        ),
    },
    studios: {
      for (final item in records('studios'))
        item['id'] as String: (
          id: item['id'] as String,
          name: item['name'] as String,
          tagline: item['tagline'] as String,
          logo: Uri.parse(item['logo'] as String),
          cover: Uri.parse(item['cover'] as String),
          wallpaper: _uri(item['wallpaper']),
          summary: item['summary'] as String?,
          verified: item['verified'] == true,
          games: _ids(item['games']),
          action: _action(item['action']),
          stats: [
            for (final stat in (item['stats'] as List? ?? const []).cast<Map>())
              (
                label: stat['label'] as String,
                value: stat['value'] as String,
                icon: stat['icon'] as String?,
              ),
          ],
          sections: [
            for (final section
                in (item['sections'] as List? ?? const []).cast<Map>())
              if (StudioSectionKind.values.any(
                (kind) => kind.name == section['kind'],
              ))
                (
                  id: section['id'] as String,
                  kind: StudioSectionKind.values.byName(
                    section['kind'] as String,
                  ),
                  title: section['title'] as String?,
                  items: _ids(section['items']),
                  studioCards: _studioCards(section['studioCards']),
                ),
          ],
          perk: switch (item['perk']) {
            {'title': String title, 'description': String description} => (
              title: title,
              description: description,
              activeDescription:
                  (item['perk'] as Map)['activeDescription'] as String?,
            ),
            _ => null,
          },
          features: [
            for (final feature
                in (item['features'] as List? ?? const []).cast<Map>())
              if (StudioFeatureKind.values.any(
                (kind) => kind.name == feature['kind'],
              ))
                (
                  id: feature['id'] as String,
                  kind: StudioFeatureKind.values.byName(
                    feature['kind'] as String,
                  ),
                  title: feature['title'] as String,
                  timing: feature['timing'] as String,
                  tag: feature['tag'] as String?,
                  tagTone: feature['tagTone'] as String?,
                  titleNote: feature['titleNote'] as String?,
                  rewardDetail: feature['rewardDetail'] as String?,
                  live: feature['live'] == true,
                  gameId: feature['gameId'] as String?,
                  artwork: Uri.parse(feature['artwork'] as String),
                  reward: (feature['reward'] as int?) ?? 0,
                  action: feature['action'] == null
                      ? null
                      : _action(feature['action']),
                ),
          ],
        ),
    },
    reels: {
      for (final item in records('reels'))
        item['id'] as String: (
          id: item['id'] as String,
          gameId: item['gameId'] as String,
          title: item['title'] as String?,
          caption: item['caption'] as String,
          description: item['description'] as String?,
          poster: Uri.parse(item['poster'] as String),
          media: Uri.parse(item['media'] as String),
          views: item['views'] as int,
          likes: item['likes'] as int?,
          comments: item['comments'] as int?,
          action: _action(item['action']),
          gameAction: item['gameAction'] == null
              ? null
              : _action(item['gameAction']),
        ),
    },
    chrome: (payload['chrome'] as Map<String, dynamic>).map(
      (key, value) => MapEntry(key, _action(value)),
    ),
    charts: [
      for (final item in records('charts'))
        (
          id: item['id'] as String,
          title: item['title'] as String,
          items: _ids(item['items']),
          preview: item['preview'] == null ? null : _ids(item['preview']),
          ranks: _ranks(item['ranks']),
        ),
    ],
    search: (
      sponsored: switch (search['sponsored']) {
        Map<String, dynamic> item when item['kind'] == 'sponsored' => _module(
          item,
        ),
        _ => null,
      },
      suggestions: [
        for (final suggestion in _records(search['suggestions']))
          (
            id: suggestion['id'] as String,
            gameId: suggestion['gameId'] as String,
            rank: suggestion['rank'] as int,
          ),
      ],
      categories: [
        for (final category in _records(search['categories']))
          (
            id: category['id'] as String,
            title: category['title'] as String,
            items: _ids(category['items']),
            icon: category['icon'] as String?,
            palette: category['palette'] as String?,
          ),
      ],
      sponsoredResults: _ids(search['sponsoredResults']).toSet(),
    ),
    chartsDescription: payload['chartsDescription'] as String? ?? '',
    adLabel: payload['adLabel'] as String,
    adExplanations: explanations.map((id, value) {
      final ad = value as Map<String, dynamic>;
      return MapEntry(id, (
        title: ad['title'] as String,
        label: ad['label'] as String,
        confirm: ad['confirm'] as String,
        reasons: _ids(ad['reasons']),
      ));
    }),
  );
}

GamesModule _module(Map<String, dynamic> item) => (
  id: item['id'] as String,
  kind: GamesModuleKind.values.byName(item['kind'] as String),
  title: item['title'] as String,
  items: _ids(item['items']),
  ads: [
    for (final ad in _records(item['ads']))
      (
        id: ad['id'] as String,
        gameId: ad['gameId'] as String,
        image: Uri.parse(ad['image'] as String),
        title: ad['title'] as String,
        detail: ad['detail'] as String,
        badgeLabel: ad['badgeLabel'] as String?,
        badgeIcon: ad['badgeIcon'] as String?,
        action: ad['action'] == null ? null : _action(ad['action']),
      ),
  ],
  studioCards: _studioCards(item['studioCards']),
  ranks: _ranks(item['ranks']),
  action: item['action'] == null ? null : _action(item['action']),
  artwork: _heroArtwork(item['artwork']),
);

List<CatalogStudioCard> _studioCards(Object? value) => [
  for (final card in _records(value))
    for (final variant in CatalogStudioVariant.values)
      if (variant.name == card['variant'])
        (
          id: card['id'] as String,
          studioId: card['studioId'] as String,
          variant: variant,
          cover: _uri(card['cover']),
          badgeIcon: card['badgeIcon'] as String?,
          games: _ids(card['games']),
          action: card['action'] == null ? null : _action(card['action']),
        ),
];

Iterable<Map<String, dynamic>> _records(Object? value) =>
    (value as List<Object?>? ?? const []).cast<Map<String, dynamic>>();

Uri? _uri(Object? value) => value is String ? Uri.tryParse(value) : null;

List<String> _ids(Object? value) =>
    (value as List<Object?>? ?? const []).cast<String>();
Map<String, int> _ranks(Object? value) =>
    value is Map<String, dynamic> ? value.cast<String, int>() : const {};

GamesAction _action(dynamic value) {
  final action = value as Map<String, dynamic>;
  return (
    kind: action['kind'] as String,
    id: action['id'] as String,
    label: action['label'] as String,
  );
}

({Uri background, Uri? foreground, ArtworkBox? box})? _heroArtwork(
  Object? value,
) {
  if (value is! Map<String, dynamic>) return null;
  final foreground = value['foreground'] as String?;
  final rect = value['box'] as Map<String, dynamic>?;
  return (
    background: Uri.parse(value['background'] as String),
    foreground: foreground == null || rect == null
        ? null
        : Uri.parse(foreground),
    box: foreground == null || rect == null
        ? null
        : ArtworkBox(
            left: (rect['left'] as num).toDouble(),
            top: (rect['top'] as num).toDouble(),
            width: (rect['width'] as num).toDouble(),
            height: (rect['height'] as num).toDouble(),
          ),
  );
}
