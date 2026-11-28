import 'dart:convert';

import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

import '../domain/game_details_repository.dart';

final class HttpGamesAccount implements ServerGameBookmarkStore {
  const HttpGamesAccount(this.transport, this.base);

  final JsonHttpTransport transport;
  final Uri base;

  Future<String?> tourAccountId() async {
    final response = await transport.send(
      uri: base.resolve('v1/games/tour-account'),
      method: JsonMethod.get,
      timeout: const Duration(seconds: 8),
    );
    if (response.status != 200) return null;
    final value = jsonDecode(response.body);
    return switch (value) {
      {'id': String id} when id.isNotEmpty => id,
      _ => throw const FormatException('Invalid tour account'),
    };
  }

  Future<Set<String>> ids(String group, {String? id, bool? enabled}) async {
    final response = await transport.send(
      uri: base.resolve('v1/games/account/$group'),
      method: id == null ? JsonMethod.get : JsonMethod.post,
      body: id == null ? null : {'id': id, 'enabled': enabled},
      timeout: const Duration(seconds: 8),
    );
    if (response.status != 200) {
      throw BusinessFailure('games_account_unavailable');
    }
    final value = jsonDecode(response.body) as Map<String, dynamic>;
    return Set<String>.unmodifiable((value['ids'] as List).cast<String>());
  }

  @override
  Future<Set<String>> read() => ids('bookmarks');

  @override
  Future<Set<String>> setBookmarked(String id, bool bookmarked) =>
      ids('bookmarks', id: id, enabled: bookmarked);

  @override
  Future<void> clear() async {}

  @override
  Future<void> write(Set<String> ids) =>
      throw UnsupportedError('Set an individual game bookmark');
}

/// The development wire contract is unavailable on the production backend.
final class UnconfiguredGameBookmarks implements ServerGameBookmarkStore {
  const UnconfiguredGameBookmarks();

  @override
  Future<Set<String>> read() async => const {};

  @override
  Future<Set<String>> setBookmarked(String id, bool bookmarked) async =>
      throw BusinessFailure('not_configured');

  @override
  Future<void> write(Set<String> ids) async =>
      throw BusinessFailure('not_configured');

  @override
  Future<void> clear() async {}
}
