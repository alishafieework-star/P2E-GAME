import 'dart:convert';

import '../../../../shared/backend/profile_avatar_media.dart';
import 'mission_fixture_content.dart';
import 'player_profile_fixture.dart';
import 'app_fixture_content.dart';
import 'invite_fixture.dart';
import 'profile_play_stats_fixture.dart';
import 'settings_privacy_address_fixture.dart';
import 'address_fixture_actions.dart';
import 'linked_authorization_fixture.dart';
import 'address_raster_fixture.dart';
import 'dev_responsible_break.dart';

/// Temporary development contract for `/v1/missions/*` (D-197).
///
/// Host `tool/fake_backend/server.dart` and the in-app loopback both call
/// [DevMissionsApi.handle]. Production does not. Sample copy and module order
/// live here, not in widgets.
final class MissionsApiRequest {
  const MissionsApiRequest({
    required this.method,
    required this.path,
    this.query = const {},
    this.headers = const {},
    this.body = '',
    this.mediaBase,
    this.accountKey,
    this.accountUsername,
    this.accountContact,
    this.accountPasswordChangedAt,
    this.verifiedIdentity = false,
    this.apiBase,
  });

  final String method;
  final String path;
  final Map<String, String> query;
  final Map<String, String> headers;
  final String body;
  final String? mediaBase;
  final String? accountKey;

  /// Trusted host metadata after authentication, never accepted from JSON.
  final String? accountUsername, accountContact;
  final String? accountPasswordChangedAt;
  final bool verifiedIdentity;
  final Uri? apiBase;
}

final class MissionsApiResponse {
  const MissionsApiResponse(
    this.status,
    this.body, {
    this.revokeSession = false,
    this.headers = const {},
  });

  final int status;
  final String body;
  final bool revokeSession;
  final Map<String, String> headers;
}

abstract final class DevMissionsApi {
  static final _accounts = <String, _Account>{};
  static int pageReads = 0;
  static int claimPosts = 0;
  static int appliedClaims = 0;

  /// Trusted mock-host side effect after a verified deletion ACK, never an HTTP
  /// operation that accepts a caller-supplied account id.
  static void eraseDeletedAccount(String accountId) =>
      _accounts.remove(accountId);

  static int savedAddressCount(String account) {
    final actor = _accounts[account];
    if (actor == null || actor.deleted) return 0;
    final rows = actor.accountMenu['addresses'];
    return rows is List ? rows.length : 0;
  }

  /// Trusted development-host bridge. Never exposed as a client-supplied body.
  static Map<String, String>? deliveryAddress(String account, String id) {
    final actor = _accounts[account];
    if (actor == null || actor.deleted) return null;
    final rows = actor.accountMenu['addresses'];
    if (rows is! List) return null;
    final matches = rows.where((row) => row is Map && row['id'] == id).toList();
    if (matches.length != 1) return null;
    final row = matches.single as Map;
    if (['address', 'plaque', 'unit', 'postalCode'].any(
      (key) => row[key] is! String || (row[key] as String).trim().isEmpty,
    )) {
      return null;
    }
    return {
      'addressId': id,
      'address': row['address'] as String,
      'plaque': row['plaque'] as String,
      'unit': row['unit'] as String,
      'postalCode': row['postalCode'] as String,
      if (row['phone'] is String) 'phone': row['phone'] as String,
    };
  }

  /// Trusted fixture configuration, never an HTTP operation or client input.
  static void configureDeviceInactivityFixture(
    String account, {
    required int months,
    required List<int> allowedMonths,
    bool writable = true,
  }) {
    final actor = _accounts[account];
    if (actor == null ||
        actor.deleted ||
        months <= 0 ||
        allowedMonths.isEmpty ||
        allowedMonths.any((value) => value <= 0) ||
        allowedMonths.toSet().length != allowedMonths.length ||
        !allowedMonths.contains(months)) {
      throw const FormatException('Invalid trusted inactivity fixture');
    }
    actor.accountMenu['inactivitySignOutMonths'] = months;
    actor.accountMenu['inactivitySignOutPolicy'] = {
      'variant': 'month_options_v1',
      'writable': writable,
      'allowedMonths': List<int>.of(allowedMonths),
    };
  }

  static void debugReset() {
    _accounts.clear();
    DevLinkedAuthorization.reset();
    DevAddressRasterFixture.reset();
    pageReads = 0;
    claimPosts = 0;
    appliedClaims = 0;
  }

  static Future<MissionsApiResponse> handle(MissionsApiRequest request) async {
    if (request.path == '/v1/missions/account-link/browser') {
      final result = DevLinkedAuthorization.browser(
        request.method,
        request.query,
        request.body,
      );
      return MissionsApiResponse(
        result.status,
        result.body,
        headers: result.headers,
      );
    }
    final token = request.accountKey;
    if (token == null || token.isEmpty) {
      return const MissionsApiResponse(401, '{"code":"unauthorized"}');
    }
    final account = _accounts.putIfAbsent(token, () => _Account(request));
    if (account.deleted) {
      return const MissionsApiResponse(401, '{"code":"unauthorized"}');
    }
    if (request.path.startsWith('/v1/missions/account-link/')) {
      final result = DevLinkedAuthorization.authenticated(
        account: token,
        menu: account.accountMenu,
        method: request.method,
        path: request.path,
        body: request.body,
        apiBase: request.apiBase ?? Uri.parse('http://127.0.0.1:8787/'),
      );
      return MissionsApiResponse(
        result.status,
        result.body,
        headers: result.headers,
      );
    }
    account.mediaBase = request.mediaBase;
    if (request.accountPasswordChangedAt case final changed?) {
      account.accountMenu['passwordChangedAt'] = changed;
    }
    if (request.accountUsername case final username?) {
      account.accountMenu['username'] = username;
    }
    if (request.accountContact case final contact?) {
      account.accountMenu['contact'] = contact;
    }
    if (request.path.startsWith('/v1/missions/address-map/')) {
      if (request.method != 'POST') {
        return const MissionsApiResponse(405, '{"code":"method"}');
      }
      Object? body;
      try {
        body = jsonDecode(request.body);
      } on FormatException {
        return const MissionsApiResponse(400, '{"code":"map_input"}');
      }
      if (body is! Map) {
        return const MissionsApiResponse(400, '{"code":"map_input"}');
      }
      final selections = account.accountMenu['addressSelections'] as List;
      if (request.path.endsWith('/tile')) {
        final tile = await DevAddressRasterFixture.tile(token, body);
        return MissionsApiResponse(tile.status, tile.body);
      }
      // Explicit fixture lookup only: arbitrary coordinates never get invented addresses.
      if (request.path.endsWith('/resolve')) {
        final lat = body['latitude'], lon = body['longitude'];
        if (body.length != 2 ||
            lat is! num ||
            lon is! num ||
            !lat.isFinite ||
            !lon.isFinite ||
            lat < -90 ||
            lat > 90 ||
            lon < -180 ||
            lon > 180) {
          return const MissionsApiResponse(400, '{"code":"map_input"}');
        }
        final matches = selections
            .where(
              (row) =>
                  (row as Map)['coordinate']['latitude'] == lat &&
                  row['coordinate']['longitude'] == lon,
            )
            .toList();
        return _ok({'selection': matches.isEmpty ? null : matches.single});
      }
      if (request.path.endsWith('/search')) {
        final query = body['query'];
        if (body.length != 1 ||
            query is! String ||
            query.trim().isEmpty ||
            query.length > 200) {
          return const MissionsApiResponse(400, '{"code":"map_input"}');
        }
        return _ok({
          'results': selections
              .where(
                (row) => (row as Map)['address']
                    .toString()
                    .toLowerCase()
                    .contains(query.trim().toLowerCase()),
              )
              .toList(),
        });
      }
      return const MissionsApiResponse(404, '{"code":"not_found"}');
    }
    if (request.path == '/v1/missions/responsible-break') {
      final now = DateTime.now();
      if (request.method == 'GET') {
        return _ok(account.responsibleBreak.read(now));
      }
      if (request.method != 'POST') {
        return const MissionsApiResponse(405, '{"code":"method"}');
      }
      try {
        final result = account.responsibleBreak.start(
          jsonDecode(request.body),
          now,
        );
        return MissionsApiResponse(result.status, jsonEncode(result.body));
      } on FormatException {
        return const MissionsApiResponse(400, '{"code":"invalid_break"}');
      }
    }
    if (request.path == '/v1/missions/account-actions' &&
        request.method == 'POST') {
      return account.accountAction(request.body, DateTime.now());
    }
    if (request.path == '/v1/missions/account-menu') {
      if (request.method == 'GET') {
        return _ok({
          ...account.accountMenuPayload,
          if (request.verifiedIdentity) 'verificationNeeded': false,
          'addressMapRendering': DevAddressRasterFixture.capability(token),
        });
      }
      if (request.method != 'POST') {
        return const MissionsApiResponse(405, '{"code":"method"}');
      }
      final response = account.updateAccountMenu(request.body);
      if (response.status != 200 || !request.verifiedIdentity) return response;
      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      return _ok({...payload, 'verificationNeeded': false});
    }
    if (request.path == '/v1/missions/profile') {
      if (request.method == 'GET') return _ok(account.profilePage());
      if (request.method == 'POST') return account.reviewProfile(request);
      return const MissionsApiResponse(405, '{"code":"method"}');
    }
    if (request.method == 'GET' &&
        request.path.startsWith('/v1/missions/launch-targets/')) {
      final id = Uri.decodeComponent(
        request.path.substring('/v1/missions/launch-targets/'.length),
      );
      if (id == 'app-web' || id == 'app-fitsteps' || id == 'app-quick-taxi') {
        return _ok({
          'id': id,
          'name': _apps[id]!['title'],
          'kind': 'web',
          'url': '${request.mediaBase}/partner-apps/$id.html',
        });
      }
      if (_apps.containsKey(id)) {
        return _ok({
          'id': id,
          'name': _apps[id]!['title'],
          'kind': 'native',
          'packageName':
              const {
                'app-installed',
                'app-pending',
                'app-downloading',
              }.contains(id)
              ? 'com.instagram.android'
              : 'dev.p2e.bookclub.reader',
        });
      }
      if (id == 'clash_native') {
        return _ok({
          'id': id,
          'name': 'Clash of Clans',
          'kind': 'native',
          'packageName': 'com.supercell.clashofclans',
        });
      }
      if (id == 'clash_royal' ||
          id == 'eight_ball_pool' ||
          id == 'railway_canyon') {
        return _ok({
          'id': id,
          'name': switch (id) {
            'app-web' => 'Music Box',
            'clash_royal' => 'Clash Royale',
            'railway_canyon' => 'Railway Canyon',
            _ => '8 Ball Pool',
          },
          'kind': 'html5',
          'url': 'asset:tool/fake_backend/fixtures/games/sample_html5.html',
        });
      }
      return const MissionsApiResponse(404, '{"code":"not_found"}');
    }
    final read = _header(request, 'x-mission-read');
    if (request.method == 'GET' && request.path == '/v1/missions/page') {
      pageReads++;
      if (read == 'slow') {
        await Future<void>.delayed(const Duration(milliseconds: 150));
      }
      if (read == 'serverError') {
        return const MissionsApiResponse(500, '{"code":"server"}');
      }
      if (read == 'offline') {
        return const MissionsApiResponse(503, '{"code":"offline"}');
      }
      final placement = request.query['placement'] ?? 'mission';
      if (read == 'empty') {
        return _ok(account.emptyPage(placement, request.mediaBase));
      }
      final body = account.page(placement, request.mediaBase);
      if (body == null) {
        return const MissionsApiResponse(404, '{"code":"not_found"}');
      }
      return _ok(body);
    }
    if (request.method == 'GET' &&
        request.path.startsWith('/v1/missions/quests/')) {
      final id = request.path.substring('/v1/missions/quests/'.length);
      final detail = account.questDetail(id, request.mediaBase);
      if (detail == null) {
        return const MissionsApiResponse(404, '{"code":"not_found"}');
      }
      return _ok(detail);
    }
    if (request.method == 'GET' &&
        request.path.startsWith('/v1/missions/invites/')) {
      final id = request.path.substring('/v1/missions/invites/'.length);
      if (id != 'invite-1') {
        return const MissionsApiResponse(404, '{"code":"not_found"}');
      }
      return _ok({
        'code': 'MILLER',
        'description': 'Invite a friend',
        'progressLabel': '1 of 3',
        'timing': '7 days',
      });
    }
    if (request.method == 'GET' &&
        request.path.startsWith('/v1/missions/tasks/')) {
      final id = request.path.substring('/v1/missions/tasks/'.length);
      final detail = account.taskDetail(id);
      if (detail == null) {
        return const MissionsApiResponse(404, '{"code":"not_found"}');
      }
      return _ok(detail);
    }
    if (request.method == 'POST' &&
        request.path.startsWith('/v1/missions/apps/') &&
        request.path.endsWith('/download')) {
      final id = request.path.substring(
        '/v1/missions/apps/'.length,
        request.path.length - '/download'.length,
      );
      final app = account.download(id);
      if (app == null) {
        return const MissionsApiResponse(404, '{"code":"not_found"}');
      }
      return _ok(app);
    }
    if (request.method == 'POST' &&
        request.path.startsWith('/v1/missions/apps/') &&
        request.path.endsWith('/cancel')) {
      final id = request.path.substring(
        '/v1/missions/apps/'.length,
        request.path.length - '/cancel'.length,
      );
      final app = account.cancelDownload(id);
      if (app == null) {
        return const MissionsApiResponse(404, '{"code":"not_found"}');
      }
      return _ok(app);
    }
    if (request.method == 'GET' &&
        request.path.startsWith('/v1/missions/apps/')) {
      final id = request.path.substring('/v1/missions/apps/'.length);
      final app = account.appView(id, detail: true);
      if (app == null) {
        return const MissionsApiResponse(404, '{"code":"not_found"}');
      }
      return _ok(app);
    }
    if (request.method == 'GET' &&
        request.path.startsWith('/v1/missions/qa/')) {
      final id = request.path.substring('/v1/missions/qa/'.length);
      final detail = _qa[id];
      if (detail == null) {
        return const MissionsApiResponse(404, '{"code":"not_found"}');
      }
      return _ok({
        ...detail,
        'presentation': missionFixtureContent(id, request.mediaBase),
      });
    }
    if (request.method == 'GET' &&
        request.path.startsWith('/v1/missions/campaigns/')) {
      final id = request.path.substring('/v1/missions/campaigns/'.length);
      if (id.endsWith('/join')) {
        return const MissionsApiResponse(405, '{"code":"method"}');
      }
      if (!_campaigns.contains(id)) {
        return const MissionsApiResponse(404, '{"code":"not_found"}');
      }
      return _ok(account.campaign(id));
    }
    if (request.method == 'GET' &&
        request.path.startsWith('/v1/missions/filters/')) {
      final surface = request.path.substring('/v1/missions/filters/'.length);
      final schema = _filters[surface];
      if (schema == null) {
        return const MissionsApiResponse(404, '{"code":"not_found"}');
      }
      return _ok(schema);
    }
    if (request.method == 'POST' &&
        request.path.startsWith('/v1/missions/filters/')) {
      final surface = request.path.substring('/v1/missions/filters/'.length);
      if (!_filters.containsKey(surface)) {
        return const MissionsApiResponse(404, '{"code":"not_found"}');
      }
      return _ok(account.applyFilter(surface, request.body));
    }
    if (request.method == 'POST' && request.path == '/v1/missions/claims') {
      claimPosts++;
      return account.claim(request);
    }
    if (request.method == 'GET' &&
        request.path.startsWith('/v1/missions/operations/')) {
      final id = request.path.substring('/v1/missions/operations/'.length);
      final stored = account.operations[id];
      if (stored == null) {
        return const MissionsApiResponse(404, '{"code":"not_found"}');
      }
      return stored.take();
    }
    if (request.method == 'POST' &&
        request.path.startsWith('/v1/missions/campaigns/') &&
        request.path.endsWith('/join')) {
      final id = request.path.substring(
        '/v1/missions/campaigns/'.length,
        request.path.length - '/join'.length,
      );
      if (!_campaigns.contains(id)) {
        return const MissionsApiResponse(404, '{"code":"not_found"}');
      }
      return account.join(id, request);
    }
    if (request.method == 'GET' &&
        request.path.startsWith('/v1/missions/surveys/attempts/')) {
      final id = request.path.substring(
        '/v1/missions/surveys/attempts/'.length,
      );
      final attempt = account.attemptView(id);
      if (attempt == null) {
        return const MissionsApiResponse(404, '{"code":"not_found"}');
      }
      return _ok(attempt);
    }
    if (request.method == 'POST' &&
        request.path.startsWith('/v1/missions/surveys/') &&
        request.path.endsWith('/start')) {
      final id = request.path.substring(
        '/v1/missions/surveys/'.length,
        request.path.length - '/start'.length,
      );
      final count = _surveyLengths[id];
      if (count == null) {
        return const MissionsApiResponse(404, '{"code":"not_found"}');
      }
      return account.startSurvey(id, count, request);
    }
    if (request.method == 'POST' &&
        request.path.startsWith('/v1/missions/surveys/') &&
        request.path.endsWith('/answers')) {
      final id = request.path.substring(
        '/v1/missions/surveys/'.length,
        request.path.length - '/answers'.length,
      );
      return account.answer(id, request);
    }
    return const MissionsApiResponse(404, '{"code":"not_found"}');
  }
}

MissionsApiResponse _ok(Object body) =>
    MissionsApiResponse(200, jsonEncode(body));

String? _header(MissionsApiRequest request, String name) {
  for (final entry in request.headers.entries) {
    if (entry.key.toLowerCase() == name) return entry.value;
  }
  return null;
}

String _accountId(String token) {
  // BigInt keeps the 64-bit hash exact on the web, where int is a double.
  final mask = (BigInt.one << 64) - BigInt.one;
  final prime = BigInt.parse('100000001b3', radix: 16);
  var hash = BigInt.parse('cbf29ce484222325', radix: 16);
  for (final unit in token.codeUnits) {
    hash = ((hash ^ BigInt.from(unit)) * prime) & mask;
  }
  return 'acc-${hash.toRadixString(16).padLeft(16, '0')}';
}

String _art(String? media, String file) {
  if (media == null || media.isEmpty) return 'home/$file';
  return '${media.replaceAll(RegExp(r'/+$'), '')}/home/$file';
}

const _campaigns = {
  'campaign-1',
  'campaign-2',
  'campaign-3',
  'campaign-4',
  'campaign-5',
};

const _surveyLengths = {
  'survey-short': 1,
  'survey-long': 5,
  'survey-review': 1,
  'survey-ideas': 3,
  'survey-mobile': 12,
};

const _apps = {
  'app-installed': {
    'id': 'app-installed',
    'title': 'Partner App',
    'state': 'installed',
  },
  'app-downloadable': {
    'id': 'app-downloadable',
    'title': 'BookClub Reader',
    'state': 'downloadable',
  },
  'app-downloading': {
    'id': 'app-downloading',
    'title': 'Partner App',
    'state': 'downloading',
    'progress': 0.42,
  },
  'app-cancelled': {
    'id': 'app-cancelled',
    'title': 'Fit Steps',
    'state': 'cancelled',
  },
  'app-failed': {'id': 'app-failed', 'title': 'Fit Steps', 'state': 'failed'},
  'app-update': {
    'id': 'app-update',
    'title': 'Fit Steps',
    'state': 'updateRequired',
  },
  'app-web': {'id': 'app-web', 'title': 'Music Box', 'state': 'web'},
  'app-pending': {
    'id': 'app-pending',
    'title': 'Partner App',
    'state': 'installed',
    'primaryAction': 'launch',
  },
  'app-quick-taxi': {
    'id': 'app-quick-taxi',
    'title': 'Quick Taxi',
    'state': 'notConfirmed',
  },
  'app-fitsteps': {
    'id': 'app-fitsteps',
    'title': 'FitSteps',
    'state': 'web',
    'primaryAction': 'launch',
  },
};

const _qa = {
  'qa-open': {
    'id': 'qa-open',
    'title': 'Grabby Crab beta · new level pack',
    'availability': 'open',
  },
  'qa-full': {
    'id': 'qa-full',
    'title': 'Railway Canyon UI refresh',
    'availability': 'full',
  },
  'qa-partner': {
    'id': 'qa-partner',
    'title': 'Partner App checkout',
    'availability': 'open',
  },
};

const _filters = {
  'apps': {
    'surface': 'apps',
    'groups': [
      {
        'id': 'state',
        'title': 'Status',
        'mode': 'multiple',
        'defaultOptionIds': <String>[],
        'options': [
          {'id': 'installed', 'title': 'Installed'},
          {'id': 'available', 'title': 'Available'},
          {'id': 'web', 'title': 'Web apps'},
        ],
      },
    ],
  },
  'games': {
    'surface': 'games',
    'groups': [
      {
        'id': 'type',
        'title': 'Mission Type',
        'mode': 'multiple',
        'defaultOptionIds': <String>[],
        'options': [
          {'id': 'all_types', 'title': 'All Types', 'resetsGroup': true},
          {'id': 'daily', 'title': 'Daily'},
          {'id': 'weekly', 'title': 'Weekly'},
          {'id': 'one_time', 'title': 'One-time'},
          {'id': 'quest', 'title': 'Quest'},
        ],
      },
      {
        'id': 'status',
        'title': 'Status',
        'mode': 'multiple',
        'defaultOptionIds': <String>[],
        'options': [
          {'id': 'all_status', 'title': 'All', 'resetsGroup': true},
          {'id': 'ready', 'title': 'Ready to claim'},
          {'id': 'in_progress', 'title': 'In progress'},
          {'id': 'new', 'title': 'New'},
        ],
      },
      {
        'id': 'reward',
        'title': 'Reward',
        'mode': 'single',
        'defaultOptionIds': <String>[],
        'options': [
          {'id': 'all_rewards', 'title': 'All Rewards', 'resetsGroup': true},
          {'id': 'points', 'title': 'Points', 'icon': 'crown'},
          {'id': 'tokens', 'title': 'Tokens'},
        ],
      },
    ],
  },
  'platform': {
    'surface': 'platform',
    'groups': [
      {
        'id': 'action',
        'title': 'Action',
        'mode': 'multiple',
        'defaultOptionIds': <String>[],
        'options': [
          {'id': 'play', 'title': 'Play'},
          {'id': 'invite', 'title': 'Invite'},
        ],
      },
    ],
  },
};

const _filterItems = {
  'task-ready': {'type': 'quest', 'status': 'ready', 'reward': 'points'},
  'task-letter': {'type': 'quest', 'status': 'ready', 'reward': 'points'},
  'task-railway': {
    'type': 'quest',
    'status': 'in_progress',
    'reward': 'points',
  },
  'task-offer': {'type': 'daily', 'status': 'new', 'reward': 'tokens'},
  'backgammon': {'type': 'daily', 'status': 'in_progress', 'reward': 'points'},
  'chess': {'type': 'weekly', 'status': 'in_progress', 'reward': 'points'},
  'grabby_crab': {
    'type': 'one_time',
    'status': 'in_progress',
    'reward': 'points',
  },
  'letter_burp': {'type': 'quest', 'status': 'ready', 'reward': 'points'},
  'oh_snack': {'type': 'quest', 'status': 'in_progress', 'reward': 'points'},
  'poker': {'type': 'quest', 'status': 'in_progress', 'reward': 'points'},
  'railway_canyon': {
    'type': 'quest',
    'status': 'in_progress',
    'reward': 'points',
  },
  'eight_ball_pool': {'type': 'one_time', 'status': 'new', 'reward': 'tokens'},
  'task-play': {'action': 'play'},
  'task-invite': {'action': 'invite'},
};

enum _Fixture { expand, beta }

final class _Stored {
  _Stored(this.status, this.body);

  final int status;
  String body;
  var delivered = false;

  /// The first read keeps `fresh`. Later reads of the same request id do not.
  MissionsApiResponse take() {
    if (!delivered) {
      delivered = true;
      return MissionsApiResponse(status, body);
    }
    final decoded = jsonDecode(body);
    if (decoded is Map && decoded['fresh'] == true) {
      decoded['fresh'] = false;
      body = jsonEncode(decoded);
    }
    return MissionsApiResponse(status, body);
  }
}

final class _Attempt {
  _Attempt(this.id, this.surveyId, this.count);

  final String id;
  final String surveyId;
  final int count;
  int index = 0;
  String? outcome;
  final answers = <int, String>{};
}

List<Map<String, Object?>> _walletActivity() {
  final now = DateTime.now();
  String daysAgo(int days) => DateTime(
    now.year,
    now.month,
    now.day - days,
  ).toIso8601String().split('T').first;
  return [
    {'kind': 'topup', 'method': 'card', 'minor': 1000, 'date': daysAgo(2)},
    {
      'kind': 'purchase',
      'method': 'store',
      'minor': -1500,
      'coinCount': 220,
      'date': daysAgo(5),
    },
    {
      'kind': 'seasonReward',
      'method': 'rewardsPass',
      'minor': 200,
      'date': daysAgo(7),
    },
    {'kind': 'topup', 'method': 'mobile', 'minor': 500, 'date': daysAgo(14)},
  ];
}

final class _Account {
  _Account(MissionsApiRequest request)
    : id = _accountId(request.accountKey!),
      fixture = _header(request, 'x-mission-fixture') == 'beta'
          ? _Fixture.beta
          : _Fixture.expand,
      points = _header(request, 'x-mission-fixture') == 'beta' ? 800 : 5325,
      coins = _header(request, 'x-mission-fixture') == 'beta' ? 20 : 150 {
    for (final device in accountMenu['devices'] as List<Map<String, Object?>>) {
      device['id'] = '$id.device.${device['kind']}';
    }
    if (request.accountUsername case final username?) {
      accountMenu['username'] = username;
      accountMenu['displayName'] = username;
    }
    if (request.accountContact case final contact?) {
      accountMenu['contact'] = contact;
    }
    if (_header(request, 'x-mission-fixture') == 'settings-edit-reference') {
      accountMenu['displayName'] = 'Ardeshir Rashidi';
      accountMenu['favouriteOptions'] = [
        '8 Ball Pool',
        'Chess',
        'Clash Royale',
        'Hokm',
        'Clash of Clans',
        'Backgammon',
      ];
      accountMenu['favourites'] = ['8 Ball Pool'];
    }
  }

  final String id;
  final _Fixture fixture;
  final responsibleBreak = DevResponsibleBreak();
  static int _inviteSerial = 0;
  late final Map<String, Object?> invite = inviteFixture(
    'MG-${(++_inviteSerial).toRadixString(36).padLeft(6, '0')}',
    alternate: fixture == _Fixture.beta,
  );
  Map<String, Object?> get accountMenuPayload => {
    ...accountMenu,
    ...invite,
    'activeDeviceCount': (accountMenu['devices'] as List).length,
    'savedAddressCount': (accountMenu['addresses'] as List).length,
    'linkedAccountCount': (accountMenu['linkedAccounts'] as List)
        .where((value) => value['connected'] == true)
        .length,
    'profilePlayStats': profilePlayStatsFixture(
      alternate: fixture == _Fixture.beta,
    ),
  };
  final accountMenu = <String, Object?>{
    ...settingsPrivacyAddressFixture(),
    'settingsSections': const [
      {
        'kind': 'preferences',
        'rows': ['notifications', 'sound', 'appearance', 'language'],
      },
      {
        'kind': 'play',
        'rows': ['responsiblePlay', 'tours'],
      },
      {
        'kind': 'privacyAndSecurity',
        'rows': ['security', 'twoStep', 'devices', 'privacy', 'linkedAccounts'],
      },
      {
        'kind': 'data',
        'rows': ['storage'],
      },
      {
        'kind': 'about',
        'rows': ['support', 'legal', 'about'],
      },
    ],
    'securitySections': const [
      {
        'kind': 'password',
        'rows': ['changePassword'],
      },
      {
        'kind': 'protection',
        'rows': ['twoStep', 'signInAlerts'],
      },
      {
        'kind': 'sessions',
        'rows': ['devices'],
      },
    ],
    'notificationsEnabled': true,
    'soundPreset': 'custom',
    'settingsVersion': '2.0.0',
    'supportHours': {'start': '9:00', 'end': '21:00'},
    'displayName': 'Ardeshir Rashidi',
    'username': 'ardeshir_r2',
    'contact': '+98 935 111 2233',
    'linkedAccountsLabel': 'Google · PlayStation · Xbox',
    'releaseLabel': 'Version 2.0.0 (prototype)',
    'bio': '',
    'avatarTheme': 0,
    'level': 11,
    'walletMinor': 1200,
    'walletCurrency': 'USD',
    'savedAddressCount': 2,
    'activeInventoryCount': 3,
    'verificationNeeded': true,
    'paymentMethods': [
      {'kind': 'card', 'identifier': '•••• 9393', 'primary': true},
      {'kind': 'mobile', 'identifier': '0935 111 2233'},
    ],
    'walletActivity': _walletActivity(),
    'inviteJoined': 4,
    'invited': 7,
    'invitePlayed': 2,
    'inviteEarned': 1000,
    'inviteRewardCoins': 500,
    'librarySections': ['installed', 'bookmarked'],
    'installed': [
      {
        'id': 'clash_of_clans',
        'title': 'Clash of Clans',
        'category': 'Strategy',
        'artwork': 'assets/images/account_menu/clash_of_clans.jpeg',
        'sizeMb': 573,
        'rating': 4.5,
        'launchKind': 'native',
        'launchTarget': 'clash_native',
        'packageName': 'com.supercell.clashofclans',
      },
    ],
    'bookmarked': [],
    'favouriteOptions': [
      '8 Ball Pool',
      'Chess',
      'Clash Royale',
      'Hokm',
      'Clash of Clans',
      'MONOPOLY',
      'Backgammon',
      'Poker',
    ],
    'favouriteArtwork': {
      '8 Ball Pool': 'assets/images/missions/pool.png',
      'Chess': 'assets/images/missions/chess.png',
      'Clash Royale': 'assets/images/account_menu/clash_royale.jpeg',
      'Hokm': 'assets/images/onboarding/cards/hokm.jpg',
      'Clash of Clans': 'assets/images/account_menu/clash_of_clans.jpeg',
      'MONOPOLY': 'assets/images/account_menu/monopoly.jpeg',
      'Backgammon': 'assets/images/missions/backgammon.png',
      'Poker': 'assets/images/missions/poker.png',
    },
    'favourites': ['8 Ball Pool', 'Chess'],
    'plusBenefits': [
      {'kind': 'quest-points', 'label': '2× points on every quest'},
      {'kind': 'season', 'label': 'Premium season rewards'},
      {'kind': 'coins', 'label': '500 bonus coins every month'},
      {'kind': 'avatars', 'label': 'Exclusive avatars and frames'},
      {'kind': 'no-ads', 'label': 'No ads between games'},
    ],
    'plusCurrency': 'IRR',
    'monthlyMinor': 1000000,
    'yearlyMinor': 8000000,
    'inviteMilestones': [
      {'target': 3, 'progress': 3, 'reward': '+1,000 bonus coins'},
      {'target': 5, 'progress': 4, 'reward': '1 month of My Game Plus'},
      {'target': 10, 'progress': 4, 'reward': '5,000 coins + Ambassador badge'},
    ],
    'inviteActivity': [
      {'name': 'Demo player', 'state': 'First game · +500'},
    ],
    'ambassadorTitle': 'Become an Ambassador at 10 successful invites',
    'ambassadorDescription':
        'Ambassadors earn 5% of their invitees’ coin purchases for a year.',
    'ambassadorProgress': 4,
    'ambassadorTarget': 10,
    'leaderboard': true,
    'online': true,
    'discoverableByUsername': true,
    'usernameVerified': true,
    'memberSince': '2026-10-01',
    'profileAchievementRows': ['earned', 'next'],
    'profileAccountRows': ['games', 'wallet', 'privacy', 'settings'],
    'installedGameCount': 1,
    'profileSections': [
      'identity',
      'stats',
      'edit',
      'recent',
      'playStats',
      'achievements',
      'account',
    ],
    'recentlyPlayed': [
      {
        'id': 'monopoly',
        'title': 'MONOPOLY',
        'artwork': 'assets/images/account_menu/monopoly.jpeg',
        'creator': 'Marmalade Game',
        'rating': 4.2,
        'rewardPoints': 250,
      },
      {
        'id': 'eight_ball_pool',
        'title': '8 Ball Pool',
        'artwork': 'assets/images/missions/pool.png',
        'creator': 'Miniclip.com',
        'rating': 4.6,
        'rewardPoints': 250,
      },
      {
        'id': 'chess',
        'title': 'Chess',
        'artwork': 'assets/images/missions/chess.png',
        'creator': 'Chess.com',
        'rating': 4.9,
        'rewardPoints': 250,
      },
      {
        'id': 'clash_royal',
        'title': 'Clash Royale',
        'artwork': 'assets/images/account_menu/clash_royale.jpeg',
        'creator': 'Supercell',
        'rating': 4.7,
        'rewardPoints': 250,
      },
    ],
    'achievementGame': '8 Ball Pool',
    'hasUnreadNotifications': true,
    'achievementCount': 11,
    'achievementTotal': 44,
    'achievementLockedCount': 33,
    'achievementSections': ['progress', 'earned', 'locked'],
    'achievementProgress': 11 / 44,
    'nextAchievement': 'Score 2000 in 8 Ball Pool',
    'achievementItems': [
      {
        'id': 'score-1000',
        'title': 'Score 1,000',
        'points': 2000,
        'earnedDateLabel': 'Nov 12',
        'earnedTimeLabel': '22:05',
        'detail': 'Score at least 1000 points',
        'earned': true,
        'rarity': 'Uncommon',
      },
      {
        'title': 'Leap 100m',
        'id': 'leap-100',
        'points': 2000,
        'earnedDateLabel': 'Nov 12',
        'earnedTimeLabel': '22:05',
        'detail': 'Leap at least 100m',
        'earned': true,
        'rarity': 'Rare',
      },
      {
        'title': 'Score 750',
        'id': 'score-750',
        'points': 2000,
        'earnedDateLabel': 'Nov 12',
        'earnedTimeLabel': '22:05',
        'detail': 'Score at least 750 points',
        'earned': true,
        'rarity': 'Uncommon',
      },
      {
        'title': 'Phase 5',
        'id': 'phase-5',
        'points': 2000,
        'earnedDateLabel': 'Nov 12',
        'earnedTimeLabel': '22:05',
        'detail': 'Reach Phase 5',
        'earned': true,
        'rarity': 'Uncommon',
      },
      {
        'title': 'Score 2000',
        'id': 'score-2000',
        'points': 2000,
        'current': 1200,
        'target': 2000,
        'progress': 1200 / 2000,
        'detail': 'Score 2000 points in one run',
        'earned': false,
      },
      {
        'id': 'leap-200',
        'progressUnit': 'm',
        'title': 'Leap 200m',
        'detail': 'Leap at least 200m',
        'earned': false,
        'points': 2000,
        'current': 120,
        'target': 200,
        'progress': 120 / 200,
      },
    ],
    'topUpAmounts': [1000, 2000, 5000, 10000],
    'devices': [
      <String, Object?>{
        'label': 'Galaxy A71',
        'kind': 'phone',
        'detail': 'My Game Android 2.0.0 · Stockholm',
        'current': true,
      },
      <String, Object?>{
        'label': 'Chrome on Windows',
        'kind': 'desktop',
        'detail': 'Web 2.3 · Tehran · today 13:06',
      },
      <String, Object?>{
        'label': 'iPad Air',
        'kind': 'tablet',
        'detail': 'My Game iOS 2.0.0 · Isfahan · yesterday',
      },
    ],
    'inactivitySignOutMonths': 6,
    'inactivitySignOutPolicy': {
      'variant': 'month_options_v1',
      'writable': true,
      'allowedMonths': [1, 3, 6, 12],
    },
    'linkedAccounts': [
      {
        'id': 'google',
        'name': 'Google',
        'connected': true,
        'artwork': 'link',
        'accountLabel': 'a••••@gmail.com',
        'detail': '',
      },
      {
        'id': 'xbox',
        'name': 'Xbox',
        'connected': true,
        'artwork': 'xbox',
        'accountLabel': 'ardeshir_r',
        'detail': '',
      },
      {
        'id': 'playstation',
        'name': 'PlayStation',
        'connected': true,
        'artwork': 'controller',
        'accountLabel': 'ardeshir_r',
        'detail': '',
      },
      {
        'id': 'steam',
        'name': 'Steam',
        'connected': false,
        'artwork': 'controller',
        'accountLabel': '',
        'detail': 'Library, playtime and friends',
      },
      {
        'id': 'epic',
        'name': 'Epic Games',
        'connected': false,
        'artwork': 'controller',
        'accountLabel': '',
        'detail': 'Library and achievements',
      },
      {
        'id': 'discord',
        'name': 'Discord',
        'connected': false,
        'artwork': 'controller',
        'accountLabel': '',
        'detail': 'Friends and voice status',
      },
      {
        'id': 'battlenet',
        'name': 'Battle.net',
        'connected': false,
        'artwork': 'controller',
        'accountLabel': '',
        'detail': 'Progress in Blizzard games',
      },
    ],
    'signInAlerts': true,
    'twoStepVerification': true,
    'twoStepRecoveryEmailDisplay': 'a•••r@gmail.com',
    'twoStepHasHint': true,
    'playLimits': [0, 1, 2, 3, 4],
    'dailyPlayLimit': <String, Object?>{
      'minutes': 0,
      'action': 'remind',
      'minimumMinutes': 15,
      'maximumMinutes': 720,
      'stepMinutes': 15,
      'quickMinutes': [60, 120, 180, 240, 0],
      'revision': 0,
    },
    'spendingLimits': [0, 100000, 250000, 500000],
    'playReminders': <String, Object?>{
      'minutes': 0,
      'lateNight': false,
      'options': [0, 30, 45, 60, 90],
      'revision': 0,
    },
    'playWarnings': <String, Object?>{
      'longSession': false,
      'unusual': false,
      'longMinutes': 120,
      'unusualPercent': 50,
      'revision': 0,
    },
    'breakDurations': [1, 7, 30],
    'playLimit': 0,
    'spendingLimit': 0,
    'breakReminders': false,
    'nightMode': false,
    'supportMessages': <String>[],
    'missionAlerts': true,
    'newQuests': true,
    'friendMessages': true,
    'offers': false,
  };

  MissionsApiResponse updateAccountMenu(String body) {
    const editable = {
      'displayName',
      'bio',
      'avatarTheme',
      'avatarPhoto',
      'favourites',
      'leaderboard',
      'online',
      'discoverableByUsername',
      'signInAlerts',
      'twoStepVerification',
      'missionAlerts',
      'newQuests',
      'friendMessages',
      'offers',
    };
    try {
      final values = jsonDecode(body);
      if (values is! Map<String, dynamic> ||
          values.isEmpty ||
          values.entries.any((entry) {
            final value = entry.value;
            return !editable.contains(entry.key) ||
                switch (entry.key) {
                  'displayName' =>
                    value is! String ||
                        value.trim().isEmpty ||
                        value.length > 80,
                  'bio' => value is! String || value.length > 120,
                  'avatarTheme' => value is! int || value < 0 || value > 4,
                  'avatarPhoto' => !_validProfileAvatar(value),
                  'favourites' =>
                    value is! List ||
                        value.any(
                          (item) => !(accountMenu['favouriteOptions'] as List)
                              .contains(item),
                        ),
                  _ => value is! bool,
                };
          })) {
        return const MissionsApiResponse(
          400,
          '{"code":"invalid_account_menu"}',
        );
      }
      accountMenu.addAll(values);
      return _ok(accountMenuPayload);
    } on FormatException {
      return const MissionsApiResponse(400, '{"code":"invalid_account_menu"}');
    }
  }

  bool deleted = false;
  final _revokedDeviceIds = <String>{};
  final _addressActions = AddressFixtureActions();

  MissionsApiResponse accountAction(String body, DateTime now) {
    const invalid = MissionsApiResponse(
      400,
      '{"code":"invalid_account_action"}',
    );
    final Object? payload;
    try {
      payload = jsonDecode(body);
    } on FormatException {
      return invalid;
    }
    if (payload is! Map || payload['values'] is! Map) return invalid;
    final values = payload['values'] as Map;
    switch (payload['operation']) {
      case 'topUp':
        final amount = values['amount'];
        final method = values['method'];
        if (amount is! int ||
            !(accountMenu['topUpAmounts'] as List).contains(amount) ||
            !(accountMenu['paymentMethods'] as List).any(
              (row) => row['kind'] == method,
            )) {
          return invalid;
        }
        accountMenu['walletMinor'] =
            (accountMenu['walletMinor'] as int) + amount;
        (accountMenu['walletActivity'] as List).insert(0, {
          'kind': 'topup',
          'method': method,
          'minor': amount,
          'date': now.toIso8601String(),
        });
      case 'changePassword':
        final current = values['current'];
        final next = values['next'];
        if (current is! String ||
            current.isEmpty ||
            next is! String ||
            next.length < 8 ||
            next == current) {
          return invalid;
        }
        accountMenu['passwordChangedAt'] = now.toIso8601String();
      case 'signOutOtherDevices':
        (accountMenu['devices'] as List<Map<String, Object?>>).removeWhere((
          device,
        ) {
          if (device['current'] == true) return false;
          _revokedDeviceIds.add(device['id'] as String);
          return true;
        });
      case 'signOutDevice':
        final id = values['id'];
        if (id is! String || id.isEmpty) return invalid;
        if (!_revokedDeviceIds.contains(id)) {
          final devices = accountMenu['devices'] as List<Map<String, Object?>>;
          final index = devices.indexWhere(
            (device) => device['id'] == id && device['current'] != true,
          );
          if (index < 0) return invalid;
          devices.removeAt(index);
          _revokedDeviceIds.add(id);
        }
      case 'setDeviceInactivity':
        final policy = accountMenu['inactivitySignOutPolicy'];
        final months = values['months'];
        if (values.length != 1 ||
            months is! int ||
            months <= 0 ||
            policy is! Map ||
            policy['variant'] != 'month_options_v1' ||
            policy['writable'] != true ||
            policy['allowedMonths'] is! List ||
            !(policy['allowedMonths'] as List).contains(months)) {
          return invalid;
        }
        accountMenu['inactivitySignOutMonths'] = months;
      case 'disableTwoStep':
        if (values.isNotEmpty) return invalid;
        accountMenu['twoStepVerification'] = false;
      case 'updatePrivacy':
        if (values.length != 2) return invalid;
        final field = values['field'];
        final value = values['value'];
        const audiences = {
          'photo',
          'points',
          'activity',
          'online',
          'clan',
          'friendRequests',
          'challenges',
          'clanInvites',
        };
        const toggles = {'publicLeaderboards', 'realName', 'clanRank'};
        final valid = audiences.contains(field)
            ? {
                'everybody',
                'friends',
                'nobody',
                if (field == 'clanInvites') 'friendsOfFriends',
              }.contains(value)
            : toggles.contains(field) && value is bool;
        if (!valid) return invalid;
        (accountMenu['profilePrivacy'] as Map<String, Object?>)[field
                as String] =
            value;
      case 'saveAddress':
        if (values.length != 2 || !_addressActions.save(accountMenu, values)) {
          return invalid;
        }
      case 'linkedAccount':
        // D-274: legacy implicit connection toggles are no longer accepted.
        return invalid;
      case 'disconnectLinkedAccount':
        final accounts = accountMenu['linkedAccounts'] as List;
        final index = accounts.indexWhere((row) => row['id'] == values['id']);
        if (values.length != 1 || index < 0) return invalid;
        final row = accounts[index] as Map<String, Object?>;
        row['connected'] = false;
      case 'responsiblePlay':
        final key = values['key'];
        final value = values['value'];
        final valid = switch (key) {
          'playLimit' => (accountMenu['playLimits'] as List).contains(value),
          'spendingLimit' => (accountMenu['spendingLimits'] as List).contains(
            value,
          ),
          'breakReminders' || 'nightMode' => value is bool,
          _ => false,
        };
        if (!valid) return invalid;
        accountMenu[key as String] = value;
        if (key == 'playLimit') {
          final daily = accountMenu['dailyPlayLimit'] as Map<String, Object?>;
          final minutes = (value as int) * Duration.minutesPerHour;
          if (daily['minutes'] != minutes) {
            daily['minutes'] = minutes;
            daily['revision'] = (daily['revision'] as int) + 1;
          }
        }
        if (key == 'breakReminders' || key == 'nightMode') {
          final reminders =
              accountMenu['playReminders'] as Map<String, Object?>;
          final field = key == 'breakReminders' ? 'minutes' : 'lateNight';
          final next = field == 'minutes' ? (value == true ? 45 : 0) : value;
          if (reminders[field] != next) {
            reminders[field] = next;
            reminders['revision'] = (reminders['revision'] as int) + 1;
          }
        }
      case 'playReminders':
        final minutes = values['minutes'];
        final night = values['lateNight'];
        final revision = values['revision'];
        final reminders = accountMenu['playReminders'] as Map<String, Object?>;
        if (values.length != 3 ||
            minutes is! int ||
            night is! bool ||
            revision is! int ||
            !(reminders['options'] as List).contains(minutes)) {
          return invalid;
        }
        if (reminders['minutes'] == minutes &&
            reminders['lateNight'] == night) {
          break;
        }
        if (reminders['revision'] != revision) {
          return const MissionsApiResponse(
            409,
            '{"code":"play_reminders_changed"}',
          );
        }
        reminders['minutes'] = minutes;
        reminders['lateNight'] = night;
        reminders['revision'] = revision + 1;
        accountMenu['breakReminders'] = minutes > 0;
        accountMenu['nightMode'] = night;
      case 'playWarnings':
        final long = values['longSession'];
        final unusual = values['unusual'];
        final revision = values['revision'];
        final warnings = accountMenu['playWarnings'] as Map<String, Object?>;
        if (values.length != 3 ||
            long is! bool ||
            unusual is! bool ||
            revision is! int) {
          return invalid;
        }
        if (warnings['longSession'] == long && warnings['unusual'] == unusual) {
          break;
        }
        if (warnings['revision'] != revision) {
          return const MissionsApiResponse(
            409,
            '{"code":"play_warnings_changed"}',
          );
        }
        warnings['longSession'] = long;
        warnings['unusual'] = unusual;
        warnings['revision'] = revision + 1;
      case 'dailyPlayLimit':
        final minutes = values['minutes'];
        final action = values['action'];
        final revision = values['revision'];
        final daily = accountMenu['dailyPlayLimit'] as Map<String, Object?>;
        final minimum = daily['minimumMinutes'] as int;
        final maximum = daily['maximumMinutes'] as int;
        final step = daily['stepMinutes'] as int;
        if (values.length != 3 ||
            minutes is! int ||
            revision is! int ||
            (action != 'remind' && action != 'lock') ||
            (minutes != 0 &&
                (minutes < minimum ||
                    minutes > maximum ||
                    (minutes - minimum).remainder(step) != 0))) {
          return invalid;
        }
        if (daily['minutes'] == minutes && daily['action'] == action) break;
        if (daily['revision'] != revision) {
          return const MissionsApiResponse(
            409,
            '{"code":"daily_limit_changed"}',
          );
        }
        daily['minutes'] = minutes;
        daily['action'] = action;
        daily['revision'] = revision + 1;
        accountMenu['playLimit'] = minutes ~/ Duration.minutesPerHour;
      case 'takeBreak':
        final days = values['days'];
        if (days is! int ||
            !(accountMenu['breakDurations'] as List).contains(days)) {
          return invalid;
        }
        accountMenu['breakUntil'] = responsibleBreak
            .startLegacy(days, now)
            .toIso8601String();
      case 'deleteAccount':
        return const MissionsApiResponse(
          409,
          '{"code":"verification_required"}',
        );
      case 'supportMessage':
        final message = values['message'];
        if (message is! String ||
            message.trim().isEmpty ||
            message.length > 2000) {
          return invalid;
        }
        (accountMenu['supportMessages'] as List<String>).add(message.trim());
      default:
        return invalid;
    }
    return _ok({'confirmed': true});
  }

  int points;
  int coins;
  int walletRevision = 0;
  String? mediaBase;
  final Set<String> claimed = {};
  final Set<String> joined = {};
  final Map<String, Map<String, Object?>> appOverrides = {};
  final Map<String, DateTime> downloadStarts = {};
  int? profileStars;
  bool profileReviewDismissed = false;
  final profileReviewRequests = <String, Map<String, Object?>>{};
  Map<String, Object?> profilePage() => playerProfileFixture(
    accountId: id,
    coins: coins,
    media: mediaBase,
    stars: profileStars,
    dismissed: profileReviewDismissed,
  );
  MissionsApiResponse reviewProfile(MissionsApiRequest request) {
    final body = _json(request.body);
    final requestId = body?['requestId'];
    final stars = body?['stars'];
    if (requestId is! String ||
        requestId.isEmpty ||
        body?['gameId'] != 'nine_kings' ||
        (stars != null && (stars is! int || stars < 1 || stars > 5))) {
      return const MissionsApiResponse(400, '{"code":"invalid"}');
    }
    final existing = profileReviewRequests[requestId];
    if (existing != null) return _ok(existing);
    profileStars = stars as int?;
    profileReviewDismissed = stars == null;
    final page = profilePage();
    profileReviewRequests[requestId] = page;
    return _ok(page);
  }

  final operations = <String, _Stored>{};
  final attempts = <String, _Attempt>{};
  final attemptByRequest = <String, Map<String, Object?>>{};
  var surveySerial = 0;

  Map<String, Object?> emptyPage(String placement, String? media) => {
    'accountId': id,
    'placement': placement,
    'wallet': _wallet(),
    'modules': <Object?>[],
    'quests': _board(media),
  };

  Map<String, Object?>? page(String placement, String? media) {
    final modules = _modules(placement, media);
    if (modules == null) return null;
    return {
      'accountId': id,
      'placement': placement,
      'wallet': _wallet(),
      'title': switch (placement) {
        'games' || 'games-all' => 'Games',
        'apps' => 'Apps',
        'qa' => 'QA Testing',
        'surveys' => 'Surveys',
        'platform' => 'Platform',
        _ => '',
      },
      'subtitle': switch (placement) {
        'games' => '12 missions · 2 quests',
        'games-all' => '8 games have missions now',
        'apps' => '4 apps · 11 steps',
        'qa' => '3 tests open',
        'surveys' => '5 surveys',
        'platform' => 'MyGame missions and quests',
        'ready' => 'Finished quests. Collect your rewards.',
        'waiting' => 'Partners are confirming these missions.',
        _ => '',
      },
      'modules': modules,
      'quests': _board(media),
    };
  }

  Map<String, Object?>? questDetail(String questId, String? media) {
    if (questId == 'railway_canyon' || questId == 'railway_canyon-completed') {
      final done = questId.endsWith('-completed');
      final rewardId = done ? 'reward-railway-completed' : 'reward-railway';
      return {
        'quest': _quest(
          id: 'railway_canyon',
          name: 'Railway Canyon',
          creator: 'Darkmatter®',
          icon: '${media ?? ''}/missions/railway.png',
          started: true,
          steps: [
            {'rewardPoints': 100, 'completed': true},
            {'rewardPoints': 150, 'completed': true},
            {'rewardPoints': 300, 'completed': done},
          ],
        ),
        'state': done ? 'completed' : 'active',
        'rewardId': rewardId,
        'rewardClaimed': claimed.contains(rewardId),
        'presentation': {
          'heading': 'Railway Canyon Master',
          'subtitle': 'Quest · Railway Canyon · ends in 10h',
          'rewardPoints': 300,
          if (done)
            'rows': [
              {'label': 'Quest', 'value': 'Railway Canyon Master'},
              {'label': 'Steps', 'value': '5 / 5'},
              {'label': 'Tokens', 'value': '+80 T'},
              {'label': 'Completed', 'value': '17 Nov 2026 · 18:20'},
            ],
        },
        'checklist': [
          for (final (index, title) in [
            'Play Railway Canyon once',
            'Score 300 in one game',
            'Score 1,000 in one game',
            'Play 5 games in one day',
            'Finish in the top 100 this week',
          ].indexed)
            {'title': title, 'done': done || index < 2},
        ],
      };
    }
    final board = _board(media);
    final quests = board['quests']! as List<Object?>;
    for (final raw in quests) {
      final quest = raw! as Map<String, Object?>;
      if (quest['id'] != questId) continue;
      final steps = quest['steps']! as List<Object?>;
      final done = steps.every((step) => (step! as Map)['completed'] == true);
      final name = (quest['game']! as Map)['name']! as String;
      final title = '$name Master';
      final total = steps.fold<int>(
        0,
        (sum, step) => sum + ((step! as Map)['rewardPoints']! as int),
      );
      return {
        'quest': quest,
        'presentation': {
          'heading': title,
          'subtitle': 'Quest · $name · ends in 10h',
          'rewardPoints': total,
          if (done)
            'rows': [
              {'label': 'Quest', 'value': title},
              {'label': 'Steps', 'value': '${steps.length} / ${steps.length}'},
              {'label': 'Tokens', 'value': '+80 T'},
              {'label': 'Completed', 'value': '17 Nov 2026 · 18:20'},
            ],
        },
        'checklist': [
          for (final (index, raw) in steps.indexed)
            {
              'title': index == 0
                  ? 'Play $name once'
                  : 'Complete $name milestone ${index + 1}',
              'done': (raw! as Map)['completed'],
            },
        ],
        'state': done ? 'completed' : 'active',
        'rewardClaimed':
            (questId == 'clash_royal' && claimed.contains('reward-clash')) ||
            (questId == 'beta_quest' && claimed.contains('reward-beta')),
        'rewardId': switch (questId) {
          'clash_royal' => 'reward-clash',
          'beta_quest' => 'reward-beta',
          _ => null,
        },
      };
    }
    return null;
  }

  Map<String, Object?>? taskDetail(String taskId) {
    final ready = _readyTask();
    if (taskId == ready['id']) {
      return {
        ...ready,
        'rows': [
          {'label': 'Progress', 'value': '5 / 5 levels'},
          {'label': 'Type', 'value': 'Weekly'},
          {'label': 'Claim before', 'value': 'Mon 00:00 · 3d 6h left'},
          {'label': 'Counts', 'value': 'Crown quests finished in MyGame'},
        ],
        'steps': <Object?>[],
      };
    }
    if (taskId == 'task-wait') {
      return {
        'id': 'task-wait',
        'title': 'Install Partner App',
        'state': claimed.contains('reward-wait') ? 'claimed' : 'waiting',
        'rewardId': 'reward-wait',
        'rewardPoints': 60,
        'rows': [
          {'label': 'Usually', 'value': 'A few minutes'},
          {'label': 'At most', 'value': '48 hours'},
        ],
        'steps': [
          {'title': 'Installed through MyGame · 30 Oct', 'done': true},
          {'title': 'Waiting for Partner App to confirm', 'done': false},
          {'title': 'We will notify you when it is confirmed', 'done': false},
        ],
      };
    }
    return null;
  }

  Map<String, Object?> campaign(String campaignId) => {
    'id': campaignId,
    'title': 'Hero Electro Wizard & Evolved Electro Giant',
    'joined': joined.contains(campaignId),
    'launchTargetId': 'clash_native',
    'presentation': missionFixtureContent('campaign', mediaBase),
  };

  Map<String, Object?> applyFilter(String surface, String raw) {
    Map<String, List<String>> selection = const {};
    try {
      final body = jsonDecode(raw);
      if (body is Map && body['selection'] is Map) {
        selection = {
          for (final entry in (body['selection'] as Map).entries)
            entry.key.toString(): [
              for (final id in entry.value as List) id.toString(),
            ],
        };
      }
    } on FormatException {
      selection = const {};
    }
    if (surface == 'apps') {
      return {
        'surface': surface,
        'selection': selection,
        'itemIds': [
          for (final id in _apps.keys)
            if ((selection['state'] ?? const []).isEmpty ||
                selection['state']!.contains(
                  id == 'app-web'
                      ? 'web'
                      : appView(id)?['state'] == 'installed'
                      ? 'installed'
                      : 'available',
                ))
              id,
        ],
      };
    }
    final ids = <String>[];
    for (final entry in _filterItems.entries) {
      final tags = entry.value;
      final surfaceMatch = surface == 'platform'
          ? tags.containsKey('action')
          : tags.containsKey('type');
      if (!surfaceMatch) continue;
      final matches = selection.entries.every((group) {
        final selected = [
          for (final id in group.value)
            if (!id.startsWith('all')) id,
        ];
        if (selected.isEmpty) return true;
        final tag = tags[group.key];
        return tag != null && selected.contains(tag);
      });
      if (matches) ids.add(entry.key);
    }
    return {'surface': surface, 'selection': selection, 'itemIds': ids};
  }

  MissionsApiResponse claim(MissionsApiRequest request) {
    final body = _json(request.body);
    final requestId = body?['requestId'];
    final rewardId = body?['rewardId'];
    if (requestId is! String || requestId.isEmpty || rewardId is! String) {
      return const MissionsApiResponse(400, '{"code":"invalid"}');
    }
    final stored = operations[requestId];
    if (stored != null) return stored.take();
    final mode = _header(request, 'x-mission-claim');
    if (mode == 'timeout-before') {
      return const MissionsApiResponse(504, '{"code":"timeout"}');
    }
    if (mode == 'server-error') {
      return const MissionsApiResponse(500, '{"code":"server"}');
    }
    final response = _settleClaim(rewardId, requestId, request.mediaBase);
    final saved = _Stored(response.status, response.body);
    operations[requestId] = saved;
    if (mode == 'timeout-after') {
      return const MissionsApiResponse(504, '{"code":"timeout"}');
    }
    return saved.take();
  }

  MissionsApiResponse join(String campaignId, MissionsApiRequest request) {
    final body = _json(request.body);
    final requestId = body?['requestId'];
    if (requestId is! String || requestId.isEmpty) {
      return const MissionsApiResponse(400, '{"code":"invalid"}');
    }
    final stored = operations[requestId];
    if (stored != null) return stored.take();
    final fresh = joined.add(campaignId);
    final saved = _Stored(
      200,
      jsonEncode(
        _operation(
          requestId: requestId,
          status: 'succeeded',
          fresh: fresh,
          rewardPoints: 0,
          media: request.mediaBase,
        ),
      ),
    );
    operations[requestId] = saved;
    return saved.take();
  }

  MissionsApiResponse startSurvey(
    String surveyId,
    int count,
    MissionsApiRequest request,
  ) {
    final body = _json(request.body);
    final requestId = body?['requestId'];
    if (requestId is! String || requestId.isEmpty) {
      return const MissionsApiResponse(400, '{"code":"invalid"}');
    }
    final existing = attemptByRequest[requestId];
    if (existing != null) {
      return _ok({...existing, 'fresh': false});
    }
    final attempt = _Attempt('attempt-${++surveySerial}', surveyId, count);
    attempts[attempt.id] = attempt;
    final payload = _attemptJson(attempt, fresh: true);
    attemptByRequest[requestId] = payload;
    operations[requestId] = _Stored(200, jsonEncode(payload));
    return _ok(payload);
  }

  MissionsApiResponse answer(String attemptId, MissionsApiRequest request) {
    final attempt = attempts[attemptId];
    if (attempt == null) {
      return const MissionsApiResponse(404, '{"code":"not_found"}');
    }
    final body = _json(request.body);
    final requestId = body?['requestId'];
    final questionId = body?['questionId'];
    final optionId = body?['optionId'];
    if (requestId is! String ||
        requestId.isEmpty ||
        questionId is! String ||
        optionId is! String) {
      return const MissionsApiResponse(400, '{"code":"invalid"}');
    }
    final stored = operations[requestId];
    if (stored != null) return stored.take();
    final answerIndex = int.tryParse(questionId.replaceFirst('q-', ''));
    if (attempt.outcome != null ||
        answerIndex == null ||
        answerIndex < 1 ||
        answerIndex > attempt.index + 1) {
      return const MissionsApiResponse(409, '{"code":"conflict"}');
    }
    if (optionId != 'a' && optionId != 'b') {
      return const MissionsApiResponse(400, '{"code":"invalid"}');
    }
    attempt.answers.removeWhere((index, _) => index >= answerIndex);
    attempt.answers[answerIndex] = optionId;
    attempt.index = answerIndex - 1;
    final forced = _header(request, 'x-mission-outcome');
    if (forced == 'screenedOut' ||
        forced == 'completed' ||
        forced == 'review') {
      attempt.outcome = forced;
      attempt.index++;
    } else if (optionId != 'a' && optionId != 'b') {
      return const MissionsApiResponse(400, '{"code":"invalid"}');
    } else if (attempt.index + 1 >= attempt.count) {
      attempt.outcome = 'completed';
      attempt.index++;
    } else {
      attempt.index++;
    }
    final saved = _Stored(200, jsonEncode(_attemptJson(attempt, fresh: true)));
    operations[requestId] = saved;
    return saved.take();
  }

  MissionsApiResponse _settleClaim(
    String rewardId,
    String requestId,
    String? media,
  ) {
    final expected = fixture == _Fixture.beta ? 'reward-beta' : 'reward-clash';
    if (rewardId == 'reward-wait' ||
        rewardId == 'reward-railway' ||
        rewardId == 'reward-pool') {
      return MissionsApiResponse(
        409,
        jsonEncode({'code': 'pending', 'requestId': requestId}),
      );
    }
    if (rewardId == 'reward-railway-completed' ||
        rewardId == 'reward-letter' ||
        rewardId == 'reward-platform' ||
        rewardId == 'reward-app' ||
        rewardId == 'reward-pool') {
      if (!claimed.add(rewardId)) {
        return MissionsApiResponse(
          409,
          jsonEncode({'code': 'already_claimed', 'requestId': requestId}),
        );
      }
      final reward = rewardId == 'reward-railway-completed'
          ? 300
          : rewardId == 'reward-letter'
          ? 60
          : rewardId == 'reward-app'
          ? 20
          : rewardId == 'reward-pool'
          ? 250
          : 20;
      points += reward;
      walletRevision++;
      DevMissionsApi.appliedClaims++;
      return _ok(
        _operation(
          requestId: requestId,
          status: 'succeeded',
          fresh: true,
          rewardPoints: reward,
          media: media,
        ),
      );
    }
    if (rewardId != expected) {
      return const MissionsApiResponse(404, '{"code":"not_found"}');
    }
    if (!claimed.add(rewardId)) {
      return MissionsApiResponse(
        409,
        jsonEncode({'code': 'already_claimed', 'requestId': requestId}),
      );
    }
    final reward = fixture == _Fixture.beta ? 50 : 1750;
    points += reward;
    walletRevision++;
    DevMissionsApi.appliedClaims++;
    return _ok(
      _operation(
        requestId: requestId,
        status: 'succeeded',
        fresh: true,
        rewardPoints: reward,
        media: media,
      ),
    );
  }

  Map<String, Object?> _operation({
    required String requestId,
    required String status,
    required bool fresh,
    required int rewardPoints,
    required String? media,
  }) => {
    'accountId': id,
    'requestId': requestId,
    'status': status,
    'fresh': fresh,
    'rewardPoints': rewardPoints,
    'wallet': _wallet(),
    'quests': _board(media),
  };

  Map<String, Object?> _wallet() => {
    'points': points,
    'coins': coins,
    'revision': walletRevision,
  };

  Map<String, Object?> _board(String? media) {
    if (fixture == _Fixture.beta) {
      final done = claimed.contains('reward-beta');
      return {
        'attentionCount': done ? 0 : 1,
        'quests': [
          _quest(
            id: 'beta_quest',
            name: 'Beta Quest',
            creator: 'Beta Studio',
            icon: _art(media, 'quest_icon_2.png'),
            started: done,
            steps: [
              {'rewardPoints': 50, 'completed': done},
            ],
          ),
        ],
      };
    }
    final done = claimed.contains('reward-clash');
    return {
      'attentionCount': done ? 0 : 1,
      'quests': [
        _quest(
          id: 'clash_royal',
          name: 'Clash Royal',
          creator: 'Supercell',
          icon: _art(media, 'quest_icon_1.png'),
          banner: _art(media, 'hero_background.jpg'),
          offerTitle: 'Win the Crown',
          offerSummary:
              'Finish the remaining battles and claim the crown reward.',
          started: true,
          steps: [
            {'rewardPoints': 250, 'completed': true},
            {'rewardPoints': 500, 'completed': true},
            {'rewardPoints': 1000, 'completed': true},
          ],
        ),
        _quest(
          id: 'eight_ball_pool',
          name: '8 Ball Pool',
          creator: 'Miniclip.com',
          icon: _art(media, 'quest_icon_2.png'),
          banner: _art(media, 'poker.jpg'),
          offerTitle: 'Clear the table',
          offerSummary: 'Win a match of 8 Ball Pool before the timer ends.',
          started: false,
          steps: [
            {'rewardPoints': 250, 'completed': false},
            {'rewardPoints': 500, 'completed': false},
            {'rewardPoints': 1000, 'completed': false},
          ],
        ),
      ],
    };
  }

  Map<String, Object?> _quest({
    required String id,
    required String name,
    required String creator,
    required String icon,
    required bool started,
    required List<Map<String, Object?>> steps,
    String? banner,
    String? offerTitle,
    String? offerSummary,
  }) => {
    'id': id,
    'started': started,
    'deadline': '2026-12-31T00:00:00.000Z',
    'game': {
      'gameId': id,
      'name': name,
      'creator': creator,
      'icon': icon,
      'banner': ?banner,
      'offerTitle': ?offerTitle,
      'offerSummary': ?offerSummary,
      'access': 'freeToPlay',
    },
    'steps': steps,
  };

  List<Object?>? _modules(String placement, String? media) {
    final ready = _taskModule('ready', _readyTask());
    final waiting = _taskModule('waiting', {
      'id': 'task-wait',
      'title': 'Instagram',
      'presentation': missionFixtureContent('task-wait', media),
      'state': claimed.contains('reward-wait') ? 'claimed' : 'waiting',
      'rewardId': 'reward-wait',
      'rewardPoints': 30,
      'progress': 1,
    });
    if (placement == 'games-all') {
      return [
        _tasks('all-games', [
          for (final row in [
            ('backgammon', 'Backgammon · 3 missions', 'backgammon'),
            ('chess', 'Chess · 1 mission, not started', 'chess'),
            ('grabby_crab', 'Grabby Crab · 1 starter mission', 'crab'),
            ('letter_burp', 'Letter Burp · 1 ready to claim', 'letter_burp'),
            ('oh_snack', 'Oh, Snack! · 1 mission', 'snack'),
            ('poker', 'Poker · 2 missions', 'poker'),
            ('railway_canyon', 'Railway Canyon · 2 in progress', 'railway'),
            ('eight_ball_pool', '8 Ball Pool · new this week', 'pool'),
          ])
            {
              'id': row.$1,
              'title': row.$2,
              'gameId': row.$1,
              'state': 'active',
              'rewardId': 'none',
              'rewardPoints': 0,
              'progress': 0,
              'presentation': {
                'iconUrl': '${media ?? ''}/missions/${row.$3}.png',
              },
            },
        ], variant: 'compact'),
      ];
    }
    if (placement == 'games') {
      final tasks = [
        for (final task in _gameTasks())
          {
            ...task,
            'presentation': missionFixtureContent(task['id']! as String, media),
          },
      ];
      return [_promo('games'), _tasks('quests', tasks, title: 'Your games')];
    }
    if (placement == 'ready') return [ready];
    if (placement == 'waiting') return [waiting];
    if (placement == 'apps') return _appModules();
    if (placement == 'qa') return _qaModules(media);
    if (placement == 'surveys') return _surveyModules();
    if (placement == 'platform') return _platformModules();
    if (placement != 'mission') return null;
    final slider = _slider(media);
    final categories = _categoryModule();
    final modules = [
      slider,
      _sponsoredQuest(media),
      categories,
      ready,
      waiting,
    ];
    if (fixture == _Fixture.beta) return modules.reversed.toList();
    return modules;
  }

  Map<String, Object?> _sponsoredQuest(String? media) => {
    'id': 'sponsored',
    'kind': 'sponsoredQuest',
    'variant': 'hero',
    'title': 'Sponsored quest',
    'gameId': 'eight_ball_pool',
    'action': {'intent': 'launch', 'targetId': 'eight_ball_pool'},
    'presentation': {
      'heading': '8 Ball Pool',
      'subtitle': 'Miniclip.com',
      'subtitleMark': '®',
      'iconUrl': '${media ?? ''}/missions/pool.png',
      'description': 'Play 3 rounds',
      'note': '0 of 3',
      'progress': 0,
      'panels': [
        {'title': 'Server confirms each round · reward paid once'},
      ],
    },
    'rewards': [
      {'kind': 'tokens', 'amount': 5},
      {'kind': 'tokens', 'amount': 5},
    ],
    'explanation': {
      'title': 'Why this ad?',
      'reasons': [
        'This quest is a paid placement from the game publisher.',
        'The game server confirms progress. Starting the game does not grant a reward.',
      ],
    },
  };

  Map<String, Object?> _promo(String placement) {
    final copy = switch (placement) {
      'apps' => (
        'Autumn Boost',
        'Campaign · ends 7 Nov',
        '+50% Points on every Partner App step',
      ),
      'qa' => (
        'Bug Hunt week',
        'Campaign · 4 days left',
        'Critical bugs pay at least +100 pts this week',
      ),
      'surveys' => (
        'Your voice counts',
        'Campaign · 2 days left',
        'Finish 3 surveys, get +5 platform Tokens extra',
      ),
      'platform' => (
        'Autumn Cup',
        'Campaign · ends 10 Nov',
        'Buy any Coin pack or invite a friend, get double platform Tokens',
      ),
      _ => (
        'Double Points weekend',
        'Campaign · 1d 6h left',
        '2× Points on Railway Canyon and Oh, Snack! missions',
      ),
    };
    return {
      'id': 'slider',
      'kind': 'slider',
      'variant': 'hero',
      'slides': [
        {
          'id': 'campaign-1',
          'title': copy.$1,
          'caption': copy.$2,
          'description': copy.$3,
          'imageUrl': '',
          'action': {'intent': 'open', 'targetId': 'campaign-1'},
        },
      ],
    };
  }

  List<Object?> _appModules() => [
    _promo('apps'),
    if (!claimed.contains('reward-app'))
      {
        'id': 'ready-apps',
        'kind': 'apps',
        'variant': 'hero',
        'title': 'Ready to claim',
        'apps': [appView('app-installed')],
      },
    {
      'id': 'your-apps',
      'kind': 'apps',
      'variant': 'hero',
      'title': 'Your apps',
      'apps': [appView('app-pending'), appView('app-quick-taxi')],
    },
    {
      'id': 'new-apps',
      'kind': 'apps',
      'variant': 'hero',
      'title': 'New apps',
      'apps': [appView('app-downloadable'), appView('app-fitsteps')],
    },
    {
      'id': 'already-installed',
      'kind': 'apps',
      'variant': 'hero',
      'title': 'Already installed',
      'apps': [appView('app-web')],
    },
  ];

  Map<String, Object?>? appView(String id, {bool detail = false}) {
    final seed = _apps[id];
    if (seed == null) return null;
    if (id == 'app-downloading' &&
        !appOverrides.containsKey(id) &&
        !downloadStarts.containsKey(id)) {
      downloadStarts[id] = DateTime.now().subtract(
        const Duration(milliseconds: 3360),
      );
    }
    final started = downloadStarts[id];
    if (started != null) {
      final progress =
          (DateTime.now().difference(started).inMilliseconds / 8000).clamp(
            0.0,
            1.0,
          );
      appOverrides[id] = {
        'state': progress >= 1 ? 'installed' : 'downloading',
        'progress': progress,
      };
      if (progress >= 1) downloadStarts.remove(id);
    }
    final view = <String, Object?>{
      ...seed,
      ...?appOverrides[id],
      'presentation': appFixtureContent(
        id,
        mediaBase,
        detail: detail,
        state: (appOverrides[id]?['state'] ?? seed['state'])! as String,
      ),
    };
    if (view['state'] == 'downloading') {
      final content = Map<String, Object?>.from(view['presentation']! as Map);
      final panels = List<Map<String, Object?>>.from(
        (content['panels']! as List).map(
          (p) => Map<String, Object?>.from(p as Map),
        ),
      );
      if (panels.isNotEmpty) {
        panels[0] = {
          ...panels[0],
          'description':
              'Downloading · ${((view['progress']! as num) * 38).round()} / 38 MB',
          'note': 'Keep MyGame open',
          'progress': view['progress'],
        };
      }
      content['panels'] = panels;
      view['presentation'] = content;
    }
    if (id == 'app-installed') {
      view['rewardId'] = 'reward-app';
      view['primaryAction'] = claimed.contains('reward-app')
          ? 'launch'
          : 'claim';
      view['rewardPoints'] = 20;
      view['rewardClaimed'] = claimed.contains('reward-app');
    }
    return view;
  }

  Map<String, Object?>? download(String id) {
    if (_apps[id] == null) return null;
    downloadStarts[id] = DateTime.now();
    appOverrides[id] = {'state': 'downloading', 'progress': 0};
    return appView(id);
  }

  Map<String, Object?>? cancelDownload(String id) {
    if (_apps[id] == null) return null;
    downloadStarts.remove(id);
    appOverrides[id] = {'state': 'cancelled', 'progress': null};
    return appView(id);
  }

  Map<String, Object?>? attemptView(String id) {
    final attempt = attempts[id];
    if (attempt == null) return null;
    return _attemptJson(attempt, fresh: false);
  }

  List<Object?> _qaModules(String? media) => [
    _promo('qa'),
    {
      'id': 'qa',
      'kind': 'qa',
      'variant': 'hero',
      'title': 'Open tests',
      'items': [
        {
          'id': 'qa-open',
          'title': 'Grabby Crab beta',
          'availability': 'open',
          'presentation': missionFixtureContent('qa-open', media),
        },
        {
          'id': 'qa-partner',
          'title': 'Partner App checkout',
          'availability': 'open',
          'actionAppearance': 'tonal',
          'presentation': missionFixtureContent('qa-partner', media),
        },
        {
          'id': 'qa-full',
          'title': 'Railway Canyon UI',
          'availability': 'full',
          'presentation': missionFixtureContent('qa-full', media),
        },
      ],
    },
    {
      'id': 'your-tests',
      'kind': 'qa',
      'variant': 'hero',
      'title': 'Your tests',
      'items': [
        {
          'id': 'qa-ended',
          'title': 'Dome Keeper playtest',
          'availability': 'ended',
          'presentation': missionFixtureContent('qa-ended', media),
        },
      ],
    },
  ];

  List<Object?> _surveyModules() => [
    _promo('surveys'),
    {
      'id': 'in-progress',
      'kind': 'surveys',
      'variant': 'hero',
      'title': 'In progress',
      'items': [
        {
          'id': 'survey-long',
          'title': 'Gaming habits',
          'listing': 'inProgress',
          'presentation': missionFixtureContent('survey-long', mediaBase),
        },
      ],
    },
    {
      'id': 'review',
      'kind': 'surveys',
      'variant': 'hero',
      'title': 'Waiting for review',
      'items': [
        {
          'id': 'survey-review',
          'title': 'Shop experience',
          'listing': 'review',
          'presentation': missionFixtureContent('survey-review', mediaBase),
        },
      ],
    },
    {
      'id': 'fresh',
      'kind': 'surveys',
      'variant': 'hero',
      'title': 'New for you',
      'items': [
        {
          'id': 'survey-short',
          'title': 'Puzzle games',
          'listing': 'fresh',
          'presentation': missionFixtureContent('survey-short', mediaBase),
        },
        for (final row in [
          ('survey-ideas', 'New game ideas'),
          ('survey-mobile', 'Mobile data habits'),
        ])
          {
            'id': row.$1,
            'title': row.$2,
            'listing': 'fresh',
            'actionAppearance': 'tonal',
            'presentation': missionFixtureContent(row.$1, mediaBase),
          },
      ],
    },
    {
      'id': 'full',
      'kind': 'surveys',
      'variant': 'hero',
      'title': 'Full',
      'items': [
        {
          'id': 'survey-full',
          'title': 'New games feedback',
          'listing': 'full',
          'presentation': missionFixtureContent('survey-full', mediaBase),
        },
      ],
    },
  ];

  List<Object?> _platformModules() => [
    _promo('platform'),
    for (final group in [
      (
        'quest',
        'Quest',
        'task-quest',
        'Claim Step Reward',
        'open',
        'quest:railway_canyon',
      ),
      (
        'daily',
        'Daily · resets in 9 h',
        'task-claim',
        claimed.contains('reward-platform') ? 'Reward claimed' : 'Claim Reward',
        claimed.contains('reward-platform') ? 'open' : 'claim',
        claimed.contains('reward-platform') ? 'claimed' : 'reward-platform',
      ),
      (
        'weekly',
        'Weekly · resets Monday',
        'task-streak',
        'View Streak',
        'open',
        'deferred',
      ),
      (
        'once',
        'One-time',
        'task-invite',
        'Invite Friends',
        'invite',
        'invite-1',
      ),
      (
        'claimed',
        'Claimed today',
        'task-claimed',
        'Reward claimed',
        'open',
        'deferred',
      ),
    ])
      {
        'id': group.$1,
        'kind': 'platform',
        'variant': 'hero',
        'title': group.$2,
        'entries': [
          {
            'id': group.$3,
            'title': group.$4,
            'intent': group.$5,
            'targetId': group.$6,
            'presentation': missionFixtureContent(group.$3, mediaBase),
            if (group.$1 == 'quest')
              'quest': _quest(
                id: 'platform_journey',
                name: 'New player journey',
                creator: '3 steps · ends in 12 days',
                icon: '${mediaBase ?? ''}/missions/partner.png',
                started: true,
                steps: [
                  {'rewardPoints': 20, 'completed': true},
                  {'rewardPoints': 50, 'completed': true},
                  {'rewardPoints': 200, 'completed': false},
                ],
              ),
          },
        ],
      },
  ];

  Map<String, Object?> _slider(String? media) {
    final count = fixture == _Fixture.beta ? 5 : 3;
    return {
      'id': 'slider',
      'kind': 'slider',
      'variant': 'hero',
      'slides': [
        for (var i = 1; i <= count; i++)
          {
            'id': 'slide-$i',
            'title': '',
            'imageUrl': '',
            'action': {'intent': 'open', 'targetId': 'campaign-$i'},
          },
      ],
    };
  }

  Map<String, Object?> _categoryModule() => {
    'id': 'categories',
    'kind': 'categories',
    'variant': 'hero',
    'categories': [
      {
        'id': 'games',
        'title': 'Games',
        'badge': 4,
        'progress': 65 / 155,
        'summary': '12 missions • 2 quest',
        'rewardPoints': 640,
        'rewardTokens': 120,
      },
      {
        'id': 'apps',
        'title': 'Apps',
        'badge': 0,
        'progress': 135 / 155,
        'summary': '11 apps • 4 steps',
        'rewardPoints': 600,
        'rewardTokens': 95,
      },
      {
        'id': 'platform',
        'title': 'Platform',
        'badge': 0,
        'progress': 86 / 346,
        'summary': '32 missions • 8 quest',
        'rewardPoints': 330,
        'rewardTokens': 40,
        'wide': true,
      },
      {
        'id': 'qa',
        'title': 'QA Testing',
        'badge': 0,
        'progress': 95 / 155,
        'summary': '1 out of 3',
        'completedCount': 1,
        'totalCount': 3,
        'rewardPoints': 850,
        'rewardTokens': 15,
      },
      {
        'id': 'surveys',
        'title': 'Surveys',
        'badge': 2,
        'progress': 25 / 155,
        'summary': '11 out of 58',
        'completedCount': 11,
        'totalCount': 58,
        'rewardPoints': 235,
        'rewardTokens': 30,
      },
    ],
  };

  Map<String, Object?> _readyTask() {
    final reward = fixture == _Fixture.beta ? 'reward-beta' : 'reward-clash';
    final points = fixture == _Fixture.beta ? 50 : 1750;
    return {
      'id': 'task-ready',
      'title': 'Finish the crown quest',
      'state': claimed.contains(reward) ? 'claimed' : 'ready',
      'rewardId': reward,
      'rewardPoints': points,
      'progress': 1,
      'questId': fixture == _Fixture.beta ? 'beta_quest' : 'clash_royal',
      if (fixture != _Fixture.beta)
        'presentation': {
          'note': 'Completed 2 of 3',
          'stepRewardFormats': ['gain', 'gain', 'count'],
        },
    };
  }

  Map<String, Object?> _tasks(
    String id,
    List<Map<String, Object?>> tasks, {
    String variant = 'hero',
    String title = '',
  }) => {
    'id': id,
    'kind': 'tasks',
    'variant': variant,
    'title': title,
    'tasks': tasks,
  };

  List<Map<String, Object?>> _gameTasks() => [
    {
      'id': 'task-railway',
      'title': 'Railway Canyon',
      'state': 'active',
      'rewardId': 'reward-railway',
      'rewardPoints': 300,
      'progress': .4,
      'questId': 'railway_canyon',
      'gameId': 'railway_canyon',
    },
    {
      'id': 'task-letter',
      'title': 'Letter Burp',
      'state': claimed.contains('reward-letter') ? 'claimed' : 'ready',
      'rewardId': 'reward-letter',
      'rewardPoints': 60,
      'progress': 1,
      'gameId': 'letter_burp',
    },
    {
      'id': 'task-offer',
      'title': 'Clear the table',
      'state': 'active',
      'rewardId': 'reward-pool',
      'rewardPoints': 250,
      'progress': 0.2,
      'questId': 'eight_ball_pool',
      'gameId': 'eight_ball_pool',
    },
  ];

  Map<String, Object?> _taskModule(
    String id,
    Map<String, Object?> task, {
    String variant = 'hero',
  }) => {
    'id': id,
    'kind': 'tasks',
    'variant': variant,
    'tasks': [task],
  };

  Map<String, Object?> _attemptJson(
    _Attempt attempt, {
    required bool fresh,
  }) => {
    'id': attempt.id,
    'surveyId': attempt.surveyId,
    'questionCount': attempt.count,
    'index': attempt.index,
    'fresh': fresh,
    'outcome': ?attempt.outcome,
    'answers': [
      for (final entry in attempt.answers.entries)
        {'question': _surveyQuestion(entry.key), 'optionId': entry.value},
    ],
    'presentation': {
      'rewardPoints': attempt.outcome == 'screenedOut' ? 10 : 40,
      'rows': [
        {
          'label': 'Survey',
          'value': attempt.surveyId == 'survey-long'
              ? 'Gaming habits'
              : 'Puzzle games',
        },
        {
          'label': attempt.outcome == 'screenedOut' ? 'Answered' : 'Questions',
          'value': '${attempt.index} / ${attempt.count}',
        },
        if (attempt.outcome == 'screenedOut')
          {'label': 'Why', 'value': 'The partner needs other players'}
        else ...[
          {'label': 'Time', 'value': '4 min'},
          {'label': 'Tokens', 'value': '+5 T'},
        ],
      ],
    },
    'question': attempt.outcome == null
        ? _surveyQuestion(attempt.index + 1)
        : null,
  };

  Map<String, Object?> _surveyQuestion(int index) => {
    'id': 'q-$index',
    'kind': 'single',
    'title': 'How often do you play puzzle games?',
    'subtitle': 'Gaming habits · about 2 min left',
    'options': [
      {'id': 'a', 'title': 'Often'},
      {'id': 'b', 'title': 'Rarely'},
    ],
  };
}

bool _validProfileAvatar(Object? value) {
  try {
    return ProfileAvatarMedia.fromJson(value).isSingleImage();
  } on Object {
    return false;
  }
}

Map<String, dynamic>? _json(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) return Map<String, dynamic>.from(decoded);
  } on FormatException {
    return null;
  }
  return null;
}
