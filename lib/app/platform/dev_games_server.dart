import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'package:mygame_p2e/features/auth/auth_data.dart';

import 'dev_game_reviews.dart';

typedef DevGamesJsonLoader = Future<String?> Function(String asset);
const devGamesCompositionAsset =
    'tool/fake_backend/fixtures/games/games-composition.fixture';
const devGamesReelAsset =
    'tool/fake_backend/fixtures/games/games_motion_sample.mp4';
const devGamesReelPath = '/reels/games_motion_sample.mp4';
const _gamesDirectory = 'tool/fake_backend/fixtures/games';

bool isDevGamesPageRequest(Uri uri) {
  final path = uri.pathSegments;
  return path.length >= 3 &&
      path[0] == 'v1' &&
      path[1] == 'games' &&
      const {
        'catalog',
        'account',
        'leaderboard',
        'play-progress',
        'reviews',
        'tour-account',
      }.contains(path[2]);
}

Future<void> serveDevReel(HttpRequest request, Uint8List? bytes) async {
  final response = request.response;
  if (bytes == null ||
      bytes.isEmpty ||
      (request.method != 'GET' && request.method != 'HEAD')) {
    response.statusCode = HttpStatus.notFound;
    await response.close();
    return;
  }
  final length = bytes.length;
  final range = request.headers.value(HttpHeaders.rangeHeader);
  final match = range == null
      ? null
      : RegExp(r'^bytes=(\d*)-(\d*)$').firstMatch(range);
  final first = int.tryParse(match?.group(1) ?? '');
  final last = int.tryParse(match?.group(2) ?? '');
  final start = first ?? (last == null ? 0 : (length - last).clamp(0, length));
  final end = first == null
      ? length - 1
      : (last ?? length - 1).clamp(0, length - 1);
  if (start >= length ||
      end < start ||
      (range != null && first == null && last == null)) {
    response.statusCode = HttpStatus.requestedRangeNotSatisfiable;
    response.headers.set(HttpHeaders.contentRangeHeader, 'bytes */$length');
    await response.close();
    return;
  }
  response.headers
    ..contentType = ContentType('video', 'mp4')
    ..set(HttpHeaders.acceptRangesHeader, 'bytes')
    ..contentLength = end - start + 1;
  if (range != null) {
    response.statusCode = HttpStatus.partialContent;
    response.headers.set(
      HttpHeaders.contentRangeHeader,
      'bytes $start-$end/$length',
    );
  }
  if (request.method == 'GET') {
    response.add(Uint8List.sublistView(bytes, start, end + 1));
  }
  await response.close();
}

final _accountGames = <String, Map<String, Set<String>>>{};

String? _gamesAccount(HttpRequest request) {
  final token = request.cookies
      .where(
        (cookie) =>
            cookie.name == 'AuthToken' &&
            DevOtpApi.isValidSessionToken(cookie.value),
      )
      .firstOrNull
      ?.value;
  return token == null ? null : DevOtpApi.accountForSession(token);
}

Future<void> serveDevGamesPage(
  HttpRequest request,
  DevGamesJsonLoader loadJson,
  String media,
) async {
  final segments = request.uri.pathSegments;
  final response = request.response;
  response.headers.contentType = ContentType.json;
  if (segments.length == 3 && segments[2] == 'leaderboard') {
    await _serveGameLeaderboard(request, loadJson);
  } else if (segments.length == 3 && segments[2] == 'play-progress') {
    await _serveGamePlayProgress(request, loadJson);
  } else if (segments.length == 3 && segments[2] == 'reviews') {
    await _submitGameReview(request, loadJson);
  } else if (segments.length == 3 && segments[2] == 'tour-account') {
    final account = _gamesAccount(request);
    if (account == null) {
      response.statusCode = HttpStatus.unauthorized;
    } else if (request.method != 'GET') {
      response.statusCode = HttpStatus.methodNotAllowed;
    } else {
      response.write(
        jsonEncode({'id': sha256.convert(utf8.encode(account)).toString()}),
      );
    }
  } else if (segments.length == 3 &&
      segments[2] == 'catalog' &&
      request.method == 'GET') {
    final language = request.headers.value('accept-language') == 'fa'
        ? 'fa'
        : 'en';
    try {
      response.write(await buildDevGamesCatalog(loadJson, media, language));
    } on FormatException {
      response.statusCode = HttpStatus.internalServerError;
    } on StateError {
      response.statusCode = HttpStatus.internalServerError;
    }
  } else if (segments.length == 4 &&
      segments[2] == 'account' &&
      const {
        'bookmarks',
        'following',
        'saved-reels',
        'perks',
        'search-history',
        'download-preferences',
      }.contains(segments.last)) {
    final account = _gamesAccount(request);
    if (account == null) {
      response.statusCode = HttpStatus.unauthorized;
    } else {
      final groups = _accountGames.putIfAbsent(account, () => {});
      final ids = segments.last == 'perks'
          ? groups
                .putIfAbsent('following', () => {})
                .where((id) => id == 'supercell')
                .toSet()
          : groups.putIfAbsent(segments.last, () => {});
      if (request.method == 'POST') {
        try {
          final body = jsonDecode(await utf8.decoder.bind(request).join());
          if (segments.last == 'search-history' &&
              body is Map &&
              body['id'] == '' &&
              body['enabled'] == false) {
            ids.clear();
          } else if (body case {'id': String id, 'enabled': bool enabled}
              when await _validMutation(loadJson, segments.last, id)) {
            if (enabled) {
              if (segments.last == 'search-history') ids.remove(id);
              ids.add(id);
              if (segments.last == 'search-history' && ids.length > 20) {
                ids.remove(ids.first);
              }
            } else {
              ids.remove(id);
            }
          } else {
            response.statusCode = HttpStatus.badRequest;
          }
        } on FormatException {
          response.statusCode = HttpStatus.badRequest;
        }
      } else if (request.method != 'GET') {
        response.statusCode = HttpStatus.methodNotAllowed;
      }
      response.write(jsonEncode({'ids': ids.toList()}));
    }
  } else {
    response.statusCode = HttpStatus.notFound;
  }
  await response.close();
}

Future<void> _submitGameReview(
  HttpRequest request,
  DevGamesJsonLoader loadJson,
) async {
  final response = request.response;
  final account = _gamesAccount(request);
  if (account == null) {
    response.statusCode = HttpStatus.unauthorized;
    return;
  }
  if (request.method != 'POST') {
    response.statusCode = HttpStatus.methodNotAllowed;
    return;
  }
  final gameId = request.uri.queryParameters['gameId'];
  if (gameId == null || !RegExp(r'^[a-z0-9_]+$').hasMatch(gameId)) {
    response.statusCode = HttpStatus.badRequest;
    return;
  }
  if (await loadJson('$_gamesDirectory/$gameId.json') == null) {
    response.statusCode = HttpStatus.notFound;
    return;
  }
  try {
    final payload = jsonDecode(await utf8.decoder.bind(request).join());
    response.statusCode =
        devGameReviews.submit(
          gameId: gameId,
          account: account,
          username: DevOtpApi.usernameForAccount(account),
          payload: payload,
          now: DateTime.now(),
        )
        ? HttpStatus.noContent
        : HttpStatus.badRequest;
  } on FormatException {
    response.statusCode = HttpStatus.badRequest;
  }
}

Future<void> _serveGamePlayProgress(
  HttpRequest request,
  DevGamesJsonLoader loadJson,
) async {
  final response = request.response;
  if (_gamesAccount(request) == null) {
    response.statusCode = HttpStatus.unauthorized;
    return;
  }
  if (request.method != 'GET') {
    response.statusCode = HttpStatus.methodNotAllowed;
    return;
  }
  final gameId = request.uri.queryParameters['gameId'];
  if (gameId == null || !RegExp(r'^[a-z0-9_]+$').hasMatch(gameId)) {
    response.statusCode = HttpStatus.badRequest;
    return;
  }
  if (await loadJson('$_gamesDirectory/$gameId.json') == null) {
    response.statusCode = HttpStatus.notFound;
    return;
  }
  response.write(
    buildDevGamePlayProgress(
      gameId,
      request.headers.value('accept-language') ?? 'en',
    ),
  );
}

String buildDevGamePlayProgress(String gameId, String language) {
  final persian = language == 'fa';
  return jsonEncode({
    'gameId': gameId,
    'minutesPlayed': 59,
    'achievements': {'earned': 11, 'total': 44},
    'milestones': [
      for (final (id, english, farsi, minutes) in const [
        ('on-your-way', 'On your way', 'در آغاز راه', 0),
        ('rookie', 'Rookie', 'تازه‌کار', 60),
        ('dabbler', 'Dabbler', 'آشنا', 180),
        ('hobbyist', 'Hobbyist', 'علاقه‌مند', 600),
        ('enthusiast', 'Enthusiast', 'مشتاق', 1200),
      ])
        {'id': id, 'title': persian ? farsi : english, 'minutes': minutes},
    ],
  });
}

Future<void> _serveGameLeaderboard(
  HttpRequest request,
  DevGamesJsonLoader loadJson,
) async {
  final response = request.response;
  final account = _gamesAccount(request);
  if (account == null) {
    response.statusCode = HttpStatus.unauthorized;
    return;
  }
  if (request.method != 'GET') {
    response.statusCode = HttpStatus.methodNotAllowed;
    return;
  }
  final gameId = request.uri.queryParameters['gameId'];
  final selected = request.uri.queryParameters['filter'];
  if (gameId == null || selected == null) {
    response.statusCode = HttpStatus.badRequest;
    return;
  }
  try {
    response.write(
      await buildDevGameLeaderboard(
        loadJson,
        gameId: gameId,
        filter: selected,
        language: request.headers.value('accept-language') ?? 'en',
      ),
    );
  } on ArgumentError {
    response.statusCode = HttpStatus.notFound;
  } on FormatException {
    response.statusCode = HttpStatus.internalServerError;
  } on StateError {
    response.statusCode = HttpStatus.internalServerError;
  }
}

Future<String> buildDevGameLeaderboard(
  DevGamesJsonLoader loadJson, {
  required String gameId,
  required String filter,
  required String language,
}) async {
  final persian = language == 'fa';
  final records = await _loadGameRecords(
    loadJson,
    await _composition(loadJson),
  );
  final labels = {for (final record in records) record['id']: record['name']};
  if (!labels.containsKey(gameId)) {
    throw ArgumentError.value(gameId, 'gameId');
  }
  final filters = {
    'overall': persian ? 'کلی' : 'Overall',
    for (final id in {gameId, 'chess', 'hokm', 'clash_royal'})
      if (labels[id] is String) id: labels[id],
  };
  if (!filters.containsKey(filter)) {
    throw ArgumentError.value(filter, 'filter');
  }
  final variation = filter == 'overall' ? 600 : 0;
  Map<String, Object> player(int rank, String name) => {
    'id': 'sample-$rank',
    'name': name,
    'rank': rank,
    'points': 1600 - rank * 30 + variation,
    'avatarTheme': rank % 6,
  };
  const names = [
    'Sara',
    'Arman',
    'Nika',
    'Kian',
    'Leila',
    'Rayan',
    'Mina',
    'Navid',
  ];
  final current = {
    ...player(12, persian ? 'شما' : 'You'),
    'id': 'current-player',
  };
  return jsonEncode({
    'filters': [
      for (final entry in filters.entries)
        {'id': entry.key, 'label': entry.value},
    ],
    'selectedFilter': filter,
    'rows': [
      for (final (index, name) in names.indexed) player(index + 1, name),
    ],
    'position': {
      'player': current,
      'pointsToNextRank': 30,
      'nearby': [
        player(10, 'Omid'),
        player(11, 'Ida'),
        current,
        player(13, 'Yasmin'),
        player(14, 'Reza'),
      ],
    },
  });
}

Future<String> buildDevGamesCatalog(
  DevGamesJsonLoader loadJson,
  String media,
  String language,
) async {
  final payload = await _composition(loadJson);
  final composition = payload[language] as Map<String, dynamic>;
  final chartCategories =
      composition['chartCategories'] as Map<String, dynamic>? ?? const {};
  final catalogGameMetadata =
      payload['catalogGameMetadata'] as Map<String, dynamic>? ?? const {};
  final otherStudioCards =
      (composition['otherStudioCards'] as List? ?? const []).cast<Map>();
  final games = <Map<String, Object?>>[];
  final studios = <String, Map<String, Object?>>{};
  for (final game in await _loadGameRecords(loadJson, payload)) {
    final id = game['id'];
    final studio = game['studio'];
    if (id is! String || studio is! Map || studio['id'] is! String) continue;
    final metadata = catalogGameMetadata[id] as Map? ?? const {};
    final studioId = studio['id'] as String;
    final instant = const {
      'backgammon',
      'chess',
      'eight_ball_pool',
      'hokm',
      'poker',
    }.contains(id);
    final actionLabel = language == 'fa'
        ? (instant ? 'بازی' : 'دریافت')
        : (instant ? 'Play' : 'Get');
    final logo = studio['logo'] as Map?;
    final cover = studio['cover'] as Map?;
    final icon = game['icon'] as Map;
    final banner =
        (game['banner'] as Map?) ??
        (game['media'] as List? ?? const [])
            .whereType<Map>()
            .map((media) => media['image'])
            .whereType<Map>()
            .where(
              (image) =>
                  image['width'] is num &&
                  image['height'] is num &&
                  (image['width'] as num) > (image['height'] as num),
            )
            .firstOrNull;
    final entry = studios.putIfAbsent(
      studioId,
      () => {
        'id': studioId,
        'name': studio['name'],
        'tagline': studio['tagline'] ?? '',
        'logo': logo?['url'] ?? icon['url'],
        'cover': cover?['url'] ?? icon['url'],
        'verified': studio['registeredMark'] == true,
        'games': <String>[],
        'action': {
          'kind': 'studio',
          'id': studioId,
          'label': language == 'fa' ? 'نمایش استودیو' : 'View studio',
        },
      },
    );
    (entry['games'] as List<String>).add(id);
    games.add({
      'id': id,
      'name': metadata['name'] ?? game['name'],
      'creator': studio['name'],
      'cover': icon['url'],
      'icon': icon['url'],
      if (banner != null) 'banner': banner['url'],
      if (id == 'monopoly') 'banner': '$media/home/monopoly_banner.jpg',
      if (!instant)
        'installSizeBytes':
            metadata['installSizeBytes'] ?? game['installSizeBytes'],
      if (game['androidRelease'] case final Map release
          when release['packageName'] is String &&
              release['versionCode'] is int)
        'androidPackage': {
          'name': release['packageName'],
          'versionCode': release['versionCode'],
          if (release['fileSize'] case final int bytes when bytes > 0)
            'fileSize': bytes,
        },
      if (chartCategories[id] case final String category)
        'chartCategory': category,
      'rating': metadata['rating'] ?? (game['rating'] as Map?)?['average'] ?? 0,
      'rewardPoints': 0,
      'registeredMark': studio['registeredMark'] ?? false,
      'access': game['access'],
      'instant': instant,
      'action': {'kind': 'game', 'id': id, 'label': actionLabel},
    });
  }
  final supercell = studios['supercell'];
  if (supercell != null) {
    final fa = language == 'fa';
    supercell['stats'] = [
      {
        'label': fa ? 'بازی‌ها' : 'Games',
        'value': (supercell['games'] as List).length.toString(),
        'icon': 'sportsEsports',
      },
    ];
    supercell['wallpaper'] = supercell['cover'];
    supercell['perk'] = {
      'title': fa ? 'مزیت دنبال‌کننده' : 'Follower perk',
      'description': fa
          ? 'با دنبال کردن استودیو فعال می‌شود'
          : 'Available to followers of this studio',
    };
    supercell['features'] = [
      {
        'id': 'community',
        'kind': 'event',
        'title': fa ? 'رویداد انجمن' : 'Community event',
        'gameId': 'clash_of_clans',
        'timing': fa ? 'این هفته' : 'This week',
        'tag': fa ? 'زنده' : 'Live',
        'artwork': '$media/home/hero_background.jpg',
        'action': {
          'kind': 'game',
          'id': 'clash_of_clans',
          'label': fa ? 'نمایش بازی' : 'View game',
        },
      },
      {
        'id': 'studio_update',
        'kind': 'news',
        'title': fa ? 'تازه‌های استودیو' : 'Studio update',
        'timing': fa ? 'امروز' : 'Today',
        'tag': fa ? 'خبر' : 'News',
        'artwork': '$media/home/featured_icon.png',
      },
      {
        'id': 'new_release',
        'kind': 'comingSoon',
        'title': fa ? 'انتشار بعدی' : 'Upcoming release',
        'timing': fa ? 'به‌زودی' : 'Coming soon',
        'artwork': '$media/home/hero_background.jpg',
        'action': {
          'kind': 'disabled',
          'id': 'new_release',
          'label': fa ? 'پیش‌ثبت‌نام' : 'Pre-register',
        },
      },
    ];
  }
  final fa = language == 'fa';
  for (final studio in studios.values) {
    final gameIds = (studio['games'] as List<String>);
    final features = (studio['features'] as List? ?? const []).cast<Map>();
    List<String> featureIds(String kind) => features
        .where((item) => item['kind'] == kind)
        .map((item) => item['id'] as String)
        .toList();
    Map<String, Object?> section(
      String kind,
      String? title,
      Iterable<String> ids,
    ) => {'id': kind, 'kind': kind, 'title': title, 'items': ids.toList()};
    studio['sections'] = [
      section(
        'events',
        fa ? 'رویدادهای زنده' : 'Live events',
        featureIds('event'),
      ),
      if (studio['perk'] != null) section('perk', null, const []),
      section('games', fa ? 'بازی‌ها' : 'Games', gameIds),
      section('news', fa ? 'خبرها' : 'News', featureIds('news')),
      section(
        'comingSoon',
        fa ? 'به‌زودی' : 'Coming soon',
        featureIds('comingSoon'),
      ),
      section(
        'popular',
        fa ? 'محبوب‌ترین‌ها' : 'Most popular',
        gameIds.take(4),
      ),
      {
        ...section(
          'otherStudios',
          fa ? 'استودیوهای دیگر' : 'Other studios',
          const [],
        ),
        'studioCards': [
          for (final card in otherStudioCards)
            if (card['studioId'] != studio['id']) card,
        ],
      },
    ];
  }
  return jsonEncode({
    ...composition,
    'modules': [
      for (final module in (composition['modules'] as List).cast<Map>())
        {
          ...module,
          if (module['id'] == 'hero')
            'artwork': {
              'background': '$media/home/hero_background.jpg',
              'foreground': '$media/home/hero_object.png',
              'box': {'left': 106, 'top': 121, 'width': 246, 'height': 248},
            },
        },
    ],
    'games': games,
    'studios': studios.values.toList(),
    'reels': [
      for (final reel in (composition['reels'] as List).cast<Map>())
        {
          ...reel,
          'media': '$media$devGamesReelPath',
          'action': {'kind': 'reel', 'id': reel['id'], 'label': reel['title']},
        },
    ],
  }).replaceAll('{{media}}', media);
}

Future<Map<String, dynamic>> _composition(DevGamesJsonLoader loadJson) async {
  final raw = await loadJson(devGamesCompositionAsset);
  if (raw == null) throw StateError('Missing development Games composition');
  return jsonDecode(raw) as Map<String, dynamic>;
}

Future<List<Map<String, dynamic>>> _loadGameRecords(
  DevGamesJsonLoader loadJson,
  Map<String, dynamic> payload,
) async {
  final ids = (payload['gameIds'] as List).cast<String>();
  final files = await Future.wait(
    ids.map((id) => loadJson('$_gamesDirectory/$id.json')),
  );
  return files.nonNulls
      .map((raw) => jsonDecode(raw) as Map<String, dynamic>)
      .toList();
}

Future<bool> _validMutation(
  DevGamesJsonLoader loadJson,
  String group,
  String id,
) async {
  if (group == 'download-preferences') return id == 'auto_update_wifi';
  if (group == 'search-history') {
    return id.isNotEmpty && id.length <= 120 && id.trim() == id;
  }
  if (!RegExp(r'^[a-z0-9_]+$').hasMatch(id)) return false;
  if (group == 'perks') return false;
  if (group == 'bookmarks') {
    return await loadJson('$_gamesDirectory/$id.json') != null;
  }
  final payload = await _composition(loadJson);
  if (group == 'saved-reels') {
    return ['en', 'fa'].any((locale) {
      final composition = payload[locale] as Map;
      return (composition['reels'] as List).any((reel) => reel['id'] == id);
    });
  }
  final records = await _loadGameRecords(loadJson, payload);
  return records.any((game) => (game['studio'] as Map?)?['id'] == id);
}
