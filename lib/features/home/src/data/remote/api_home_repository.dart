import 'dart:convert';

import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/core/storage/json_store.dart';
import 'package:mygame_p2e/shared/backend/api_client.dart';
import 'package:mygame_p2e/shared/backend/json_values.dart';

import '../../domain/home_feed_repository.dart';
import '../../domain/home_layout.dart';
import 'home_codec.dart';

/// `apps/player/home-layout/Get` and each section's own request (D-495).
/// The last good answers are kept per account in [store].
final class ApiHomeRepository implements HomeFeedRepository {
  ApiHomeRepository(
    this.client,
    this.store, {
    DateTime Function()? now,
    this._language,
  }) : _codec = HomeCodec(client),
       _now = now ?? DateTime.now;

  static const layoutPath = '/api/apps/player/home-layout/Get';
  static const claimPath = '/api/campaigns/player/streak/Claim';
  static const popupPath = '/api/campaigns/player/streak/PopupShown';
  static const openedPath = '/api/apps/player/studio-story/Opened';
  static const tappedPath = '/api/apps/player/studio-story/Tapped';
  static const _layoutKey = 'home-layout';

  final ApiClient client;
  final JsonStore store;
  final HomeCodec _codec;
  final DateTime Function() _now;

  /// R15: server text is in the request language, so each language keeps its
  /// own copy (and its own ETag). Absent in tests that need one language.
  final String Function()? _language;

  String _scoped(String key) {
    final language = _language?.call();
    return language == null || language.isEmpty ? key : '$key-$language';
  }

  Future<Json?> _saved(String key) async {
    try {
      final raw = await store.read(key);
      return raw == null ? null : jsonMap(jsonDecode(raw));
    } on Exception {
      return null;
    }
  }

  Future<void> _save(String key, Map<String, Object?> value) async {
    try {
      await store.write(key, jsonEncode(value));
    } on Exception {
      // A full or broken disk never fails a read.
    }
  }

  @override
  Future<HomeLayout?> cachedLayout() async =>
      _codec.layout((await _saved(_scoped(_layoutKey)))?['data']);

  @override
  Future<Result<HomeLayout>> layout() async {
    try {
      final saved = await _saved(_scoped(_layoutKey));
      final etag = jsonText(saved?['etag']);
      var response = await client.get(
        layoutPath,
        etag: etag,
        timeout: const Duration(seconds: 15),
      );
      if (response.notModified) {
        final kept = _codec.layout(saved?['data']);
        if (kept != null) return Success(kept);
        response = await client.get(
          layoutPath,
          timeout: const Duration(seconds: 15),
        );
      }
      final parsed = _codec.layout(response.data);
      if (parsed == null) return const Failure(ServerFailure());
      await _save(_scoped(_layoutKey), {
        'etag': response.etag,
        'data': response.data,
      });
      return Success(parsed);
    } on AppFailure catch (failure) {
      return Failure(failure);
    }
  }

  /// Store keys are lower case; a server key never shapes a path.
  String _key(HomeSection section) =>
      'home-section-'
              '${section.source.name}-${section.key}'
          .toLowerCase()
          .replaceAll(RegExp('[^a-z0-9_-]'), '_');

  @override
  Future<HomeSectionData?> cachedSection(HomeSection section) async {
    // A countdown from an old answer would be wrong: quests are not restored.
    if (section.source == HomeSource.missionQuest) return null;
    final saved = await _saved(_scoped(_key(section)));
    if (saved == null) return null;
    final data = _codec.section(section.source, saved['data'], _now());
    // A claim or popup answered yesterday must not be replayed.
    if (data is HomeStreakData) return null;
    return data;
  }

  @override
  Future<Result<HomeSectionData>> section(HomeSection section) async {
    try {
      final response = await client.get(section.request);
      final parsed = _codec.section(section.source, response.data, _now());
      if (parsed == null) return const Failure(ServerFailure());
      await _save(_scoped(_key(section)), {'data': response.data});
      return Success(parsed);
    } on AppFailure catch (failure) {
      return Failure(failure);
    }
  }

  @override
  Future<Result<HomeClaimResult>> claimStreak() async {
    try {
      final data = jsonMap((await client.post(claimPath)).data);
      if (data == null) return const Failure(ServerFailure());
      return Success(
        HomeClaimResult(
          coins: jsonInt(data['points']) ?? 0,
          title: jsonText(data['title']) ?? '',
          line: jsonText(data['line']) ?? '',
          replayed: jsonBool(data['replayed']),
        ),
      );
    } on AppFailure catch (failure) {
      return Failure(failure);
    }
  }

  Future<void> _quiet(String path, [Object? body]) async {
    try {
      await client.post(path, body: body);
    } on AppFailure {
      // Fire and forget: the next read shows the server's state.
    }
  }

  @override
  Future<void> streakPopupShown() => _quiet(popupPath);

  @override
  Future<void> storyOpened(int storyId) => _quiet(openedPath, {'id': storyId});

  @override
  Future<void> storyTapped(int storyId) => _quiet(tappedPath, {'id': storyId});
}
