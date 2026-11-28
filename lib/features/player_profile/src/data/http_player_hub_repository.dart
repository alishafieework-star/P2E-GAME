import 'dart:convert';

import '../../../../core/errors/app_failure.dart';
import '../../../../shared/backend/json_transport.dart';
import '../domain/player_hub_model.dart';
import '../domain/player_hub_repository.dart';

/// Development-only HTTP contract, using the shared authenticated transport.
class HttpPlayerHubRepository implements PlayerHubRepository {
  HttpPlayerHubRepository({required this.transport, required this.base});
  final JsonHttpTransport transport;
  final Uri base;
  @override
  Future<Result<PlayerHubPage>> read() => _send(JsonMethod.get);
  @override
  Future<Result<PlayerHubPage>> review({
    required String gameId,
    required String requestId,
    int? stars,
  }) => _send(
    JsonMethod.post,
    body: {'gameId': gameId, 'requestId': requestId, 'stars': stars},
  );
  Future<Result<PlayerHubPage>> _send(
    JsonMethod method, {
    Map<String, Object?>? body,
  }) async {
    try {
      final response = await transport.send(
        uri: base.resolve('v1/missions/profile'),
        method: method,
        headers: const {'accept': 'application/json'},
        body: body,
        timeout: const Duration(seconds: 8),
      );
      if (response.status == 401) return const Failure(UnauthorizedFailure());
      if (response.status != 200) return const Failure(NetworkFailure());
      return Success(_page(jsonDecode(response.body) as Map<String, dynamic>));
    } on AppFailure catch (error) {
      return Failure(error);
    } on FormatException {
      return const Failure(BusinessFailure('malformed_response'));
    } on TypeError {
      return const Failure(BusinessFailure('malformed_response'));
    } on Exception {
      return const Failure(NetworkFailure());
    }
  }
}

PlayerHubPage _page(Map<String, dynamic> json) => PlayerHubPage(
  accountId: _text(json['accountId']),
  username: _text(json['username']),
  memberSince: _text(json['memberSince']),
  playtimeGame: json['playtimeGame'] == null
      ? null
      : _item(json['playtimeGame'] as Map<String, dynamic>),
  levels: [
    for (final raw in json['levels'] as List)
      _item(raw as Map<String, dynamic>),
  ],
  sections: [
    for (final raw in json['sections'] as List)
      _section(raw as Map<String, dynamic>),
  ],
);
PlayerHubSection _section(Map<String, dynamic> json) => PlayerHubSection(
  id: _text(json['id']),
  kind: PlayerHubKind.values.firstWhere(
    (v) => v.name == json['kind'],
    orElse: () => throw const FormatException('unsupported_variant'),
  ),
  title: _text(json['title']),
  subtitle: _text(json['subtitle'] ?? ''),
  items: [
    for (final raw in json['items'] as List) _item(raw as Map<String, dynamic>),
  ],
);
PlayerHubItem _item(Map<String, dynamic> json) => PlayerHubItem(
  id: _text(json['id']),
  title: _text(json['title']),
  subtitle: _text(json['subtitle'] ?? ''),
  caption: _text(json['caption'] ?? ''),
  value: _text(json['value'] ?? ''),
  progress: ((json['progress'] ?? 0) as num).toDouble().clamp(0, 1),
  icon: json['icon'] == null ? null : Uri.parse(_text(json['icon'])),
  cover: json['cover'] == null ? null : Uri.parse(_text(json['cover'])),
  nextLabel: _text(json['nextLabel'] ?? ''),
  nextValue: _text(json['nextValue'] ?? ''),
  progressLabel: _text(json['progressLabel'] ?? ''),
  actionCaption: _text(json['actionCaption'] ?? ''),
  badge: _named(PlayerHubBadge.values, json['badge'] ?? 'medal'),
  rarity: _named(PlayerHubRarity.values, json['rarity'] ?? 'neutral'),
  rank: _rank(json['rank'] ?? 0),
  screenshots: [
    for (final raw in (json['screenshots'] ?? const []) as List)
      Uri.parse(_text(raw)),
  ],
);
String _text(Object? value) {
  if (value is! String) throw const FormatException('invalid_string');
  return value;
}

T _named<T extends Enum>(List<T> values, Object? raw) => values.firstWhere(
  (v) => v.name == raw,
  orElse: () => throw const FormatException('unsupported_variant'),
);
int _rank(Object? raw) {
  if (raw is! int || raw < 0 || raw > 12) {
    throw const FormatException('unsupported_rank');
  }
  return raw;
}
