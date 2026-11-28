import 'dart:async';
import 'dart:convert';

import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

import '../domain/mission_flow.dart';
import '../domain/models.dart';
import '../domain/repositories.dart';
import 'missions_codec.dart';

/// Socket client for `/v1/missions/*`. Reads are single-attempt here; the
/// page provider uses [retryTransient]. Mutations are not retried. An
/// ambiguous timeout looks up the request id before a manual retry.
final class HttpMissionsRepository implements MissionsRepository {
  HttpMissionsRepository({
    required this.transport,
    required this.base,
    this.fixture,
    this.readScenario,
    this.claimScenario,
    this.surveyOutcome,
    this.timeout = const Duration(seconds: 8),
  });

  final JsonHttpTransport transport;
  final Uri base;
  final String? fixture;
  final String? readScenario;
  final String? claimScenario;
  final String? surveyOutcome;
  final Duration timeout;

  @override
  MissionWallet? accountBalance;

  @override
  QuestBoard? accountQuests;

  @override
  int accountEpoch = 0;

  String? _accountId;
  var _pageTicket = 0;
  final _placementTickets = <String, int>{};
  final _filterTickets = <String, int>{};
  final _flights = <String, Future<dynamic>>{};

  @override
  void clearAccount() {
    accountEpoch++;
    _accountId = null;
    accountBalance = null;
    accountQuests = null;
    _pageTicket++;
    _placementTickets.clear();
    _filterTickets.clear();
    _flights.clear();
  }

  @override
  Future<Result<MissionPage>> page({String placement = 'mission'}) async {
    final generation = _pageTicket;
    final ticket = (_placementTickets[placement] ?? 0) + 1;
    _placementTickets[placement] = ticket;
    final epoch = accountEpoch;
    final JsonHttpResponse? response;
    try {
      response = await _send(
        base
            .resolve('v1/missions/page')
            .replace(queryParameters: {'placement': placement}),
        method: JsonMethod.get,
        read: true,
      );
    } on TimeoutFailure {
      return const Failure(TimeoutFailure());
    } on OfflineFailure {
      return const Failure(OfflineFailure());
    } on NetworkFailure {
      return const Failure(NetworkFailure());
    }
    if (generation != _pageTicket ||
        ticket != _placementTickets[placement] ||
        epoch != accountEpoch) {
      return const Failure(BusinessFailure('stale'));
    }
    final decoded = _decode(response, MissionCodec.page);
    if (decoded is Success<MissionPage>) {
      _remember(
        epoch: epoch,
        accountId: decoded.value.accountId,
        wallet: decoded.value.wallet,
        quests: _questsOf(response),
      );
    }
    return decoded;
  }

  @override
  Future<Result<MissionQuestDetail>> quest(String id) =>
      _get('quests/$id', MissionCodec.questDetail);

  @override
  Future<Result<MissionTaskDetail>> task(String id) =>
      _get('tasks/$id', MissionCodec.taskDetail);

  @override
  Future<Result<PartnerApp>> app(String id) =>
      _get('apps/$id', MissionCodec.partnerApp);

  @override
  Future<Result<PartnerApp>> startDownload(String id) async {
    return _safe(() async {
      final response = await _send(
        base.resolve('v1/missions/apps/$id/download'),
        method: JsonMethod.post,
        body: const <String, Object?>{},
      );
      return _decode(response, MissionCodec.partnerApp);
    });
  }

  @override
  Future<Result<PartnerApp>> cancelDownload(String id) async {
    return _safe(() async {
      final response = await _send(
        base.resolve('v1/missions/apps/$id/cancel'),
        method: JsonMethod.post,
        body: const <String, Object?>{},
      );
      return _decode(response, MissionCodec.partnerApp);
    });
  }

  @override
  Future<Result<QaDetail>> qa(String id) => _get('qa/$id', MissionCodec.qa);

  @override
  Future<Result<CampaignDetail>> campaign(String id) =>
      _get('campaigns/$id', MissionCodec.campaign);

  @override
  Future<Result<MissionFilterSchema>> filter(String surface) =>
      _get('filters/$surface', MissionCodec.filterSchema);

  @override
  Future<Result<MissionFilterResult>> applyFilter({
    required String surface,
    required Map<String, List<String>> selection,
  }) async {
    final ticket = (_filterTickets[surface] ?? 0) + 1;
    _filterTickets[surface] = ticket;
    final epoch = accountEpoch;
    return _safe(() async {
      final response = await _send(
        base.resolve('v1/missions/filters/$surface'),
        method: JsonMethod.post,
        body: {'selection': selection},
      );
      if (ticket != _filterTickets[surface] || epoch != accountEpoch) {
        return const Failure(BusinessFailure('stale'));
      }
      return _decode(response, MissionCodec.filterResult);
    });
  }

  @override
  Future<Result<MissionOperation>> claim({
    required String rewardId,
    required String requestId,
  }) => _single(
    requestId,
    () => _mutate(
      'claims',
      requestId: requestId,
      body: {'rewardId': rewardId, 'requestId': requestId},
      claim: true,
    ),
  );

  @override
  Future<Result<MissionOperation>> joinCampaign({
    required String campaignId,
    required String requestId,
  }) => _single(
    requestId,
    () => _mutate(
      'campaigns/$campaignId/join',
      requestId: requestId,
      body: {'requestId': requestId},
    ),
  );

  @override
  Future<Result<SurveyAttempt>> startSurvey({
    required String surveyId,
    required String requestId,
  }) => _single(
    requestId,
    () => _safe(() async {
      JsonHttpResponse? response;
      try {
        response = await _post(
          base.resolve('v1/missions/surveys/$surveyId/start'),
          {'requestId': requestId},
          const {},
        );
      } on TimeoutFailure {
        response = await _lookup(requestId);
      }
      if (response == null) {
        return Failure(TimeoutFailure(reference: requestId));
      }
      return _decode(response, MissionCodec.attempt);
    }),
  );

  @override
  Future<Result<SurveyAttempt>> answerSurvey({
    required String attemptId,
    required String questionId,
    required String optionId,
    required String requestId,
  }) => _single(requestId, () async {
    final epoch = accountEpoch;
    JsonHttpResponse? response;
    try {
      response = await _post(
        base.resolve('v1/missions/surveys/$attemptId/answers'),
        {
          'requestId': requestId,
          'questionId': questionId,
          'optionId': optionId,
        },
        const {},
      );
    } on TimeoutFailure {
      response = await _lookup(requestId);
    }
    if (epoch != accountEpoch) return const Failure(BusinessFailure('stale'));
    if (response == null) return Failure(TimeoutFailure(reference: requestId));
    if (response.status == 504) {
      final looked = await _lookup(requestId);
      if (looked == null || looked.status == 404) {
        return Failure(TimeoutFailure(reference: requestId));
      }
      response = looked;
    }
    return _decode(response, MissionCodec.attempt);
  });

  @override
  Future<Result<InviteDetail>> invite(String id) =>
      _get('invites/$id', MissionCodec.invite);

  @override
  Future<Result<SurveyAttempt>> surveyAttempt(String id) =>
      _get('surveys/attempts/$id', MissionCodec.attempt);

  Future<Result<T>> _get<T>(
    String path,
    T Function(Map<String, dynamic>) decode,
  ) async {
    return _safe(() async {
      final response = await _send(
        base.resolve('v1/missions/$path'),
        method: JsonMethod.get,
      );
      return _decode(response, decode);
    });
  }

  Future<Result<T>> _safe<T>(Future<Result<T>> Function() run) async {
    final epoch = accountEpoch;
    try {
      final result = await run();
      if (epoch != accountEpoch) return const Failure(BusinessFailure('stale'));
      return result;
    } on AppFailure catch (error) {
      return Failure(error);
    } on Exception {
      return const Failure(NetworkFailure());
    }
  }

  Future<Result<MissionOperation>> _mutate(
    String path, {
    required String requestId,
    required Map<String, Object?> body,
    bool claim = false,
  }) async {
    final epoch = accountEpoch;
    _pageTicket++;
    JsonHttpResponse? response;
    try {
      response = await _post(
        base.resolve('v1/missions/$path'),
        body,
        claim && claimScenario != null
            ? {'x-mission-claim': claimScenario!}
            : const {},
      );
    } on TimeoutFailure {
      response = null;
    } on OfflineFailure {
      return const Failure(OfflineFailure());
    } on NetworkFailure {
      return const Failure(NetworkFailure());
    }
    if (epoch != accountEpoch) return const Failure(BusinessFailure('stale'));
    if (response == null || response.status == 504) {
      final looked = await _lookup(requestId);
      if (epoch != accountEpoch) return const Failure(BusinessFailure('stale'));
      if (looked == null || looked.status == 404) {
        return Failure(TimeoutFailure(reference: requestId));
      }
      response = looked;
    }
    final decoded = _decode(response, MissionCodec.operation);
    if (decoded is Success<MissionOperation>) {
      _pageTicket++;
      _remember(
        epoch: epoch,
        accountId: _accountOf(response) ?? _accountId ?? '',
        wallet: decoded.value.wallet,
        quests: _questsOf(response),
      );
    }
    return decoded;
  }

  Future<Result<T>> _single<T>(
    String requestId,
    Future<Result<T>> Function() run,
  ) {
    final existing = _flights[requestId];
    if (existing != null) return existing.then((value) => value as Result<T>);
    final done = Completer<Result<T>>();
    _flights[requestId] = done.future;
    Future<void> complete() async {
      try {
        done.complete(await run());
      } on AppFailure catch (error) {
        done.complete(Failure<T>(error));
      } on Exception {
        done.complete(Failure<T>(const NetworkFailure()));
      } catch (error, stack) {
        done.completeError(error, stack);
      } finally {
        if (identical(_flights[requestId], done.future)) {
          _flights.remove(requestId);
        }
      }
    }

    unawaited(complete());
    return done.future;
  }

  Future<JsonHttpResponse?> _lookup(String requestId) async {
    try {
      return await _post(
        base.resolve('v1/missions/operations/$requestId'),
        null,
        const {},
        method: JsonMethod.get,
      );
    } on TimeoutFailure {
      return null;
    }
  }

  Future<JsonHttpResponse?> _send(
    Uri uri, {
    required JsonMethod method,
    Map<String, Object?>? body,
    bool read = false,
  }) async {
    try {
      return await transport.send(
        uri: uri,
        method: method,
        headers: {
          'accept': 'application/json',
          'x-mission-fixture': ?fixture,
          if (read) 'x-mission-read': ?readScenario,
        },
        body: body,
        timeout: timeout,
      );
    } on TimeoutFailure {
      rethrow;
    } on OfflineFailure {
      rethrow;
    } on NetworkFailure {
      rethrow;
    }
  }

  Future<JsonHttpResponse> _post(
    Uri uri,
    Map<String, Object?>? body,
    Map<String, String> extra, {
    JsonMethod method = JsonMethod.post,
  }) {
    return transport.send(
      uri: uri,
      method: method,
      headers: {
        'accept': 'application/json',
        'x-mission-fixture': ?fixture,
        if (uri.path.endsWith('/answers')) 'x-mission-outcome': ?surveyOutcome,
        ...extra,
      },
      body: body,
      timeout: timeout,
    );
  }

  Result<T> _decode<T>(
    JsonHttpResponse? response,
    T Function(Map<String, dynamic>) read,
  ) {
    if (response == null) return const Failure(NetworkFailure());
    if (response.status == 401) return const Failure(UnauthorizedFailure());
    if (response.status == 404) return const Failure(NotFoundFailure());
    if (response.status == 503 && response.body.contains('offline')) {
      return const Failure(OfflineFailure());
    }
    if (response.status >= 500) return const Failure(ServerFailure());
    Map<String, dynamic> json;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map) return const Failure(UnknownFailure());
      json = Map<String, dynamic>.from(decoded);
    } on FormatException {
      return const Failure(UnknownFailure());
    }
    if (response.status == 409) {
      final code = json['code'];
      return Failure(BusinessFailure(code is String ? code : 'rejected'));
    }
    if (response.status >= 400) {
      return Failure(ValidationFailure(const <String, String>{}));
    }
    try {
      return Success(read(json));
    } on FormatException catch (error) {
      final code = error.message;
      if (code == 'unsupported_variant' || code == 'unsupported_state') {
        return Failure(BusinessFailure(code));
      }
      return const Failure(UnknownFailure());
    } on TypeError {
      return const Failure(UnknownFailure());
    }
  }

  void _remember({
    required int epoch,
    required String accountId,
    required MissionWallet wallet,
    QuestBoard? quests,
  }) {
    if (epoch != accountEpoch || accountId.isEmpty) return;
    if (_accountId != null && _accountId != accountId) {
      accountBalance = null;
      accountQuests = null;
    }
    if (accountBalance?.revision case final previous?
        when wallet.revision != null && wallet.revision! < previous) {
      return;
    }
    _accountId = accountId;
    accountBalance = wallet;
    if (quests != null) accountQuests = quests;
  }

  QuestBoard? _questsOf(JsonHttpResponse? response) {
    if (response == null || response.body.isEmpty) return null;
    try {
      final json = jsonDecode(response.body);
      if (json is Map && json['quests'] != null) {
        return MissionCodec.board(json['quests']);
      }
    } on Object {
      return null;
    }
    return null;
  }

  String? _accountOf(JsonHttpResponse? response) {
    if (response == null || response.body.isEmpty) return null;
    try {
      final json = jsonDecode(response.body);
      final id = json is Map ? json['accountId'] : null;
      return id is String ? id : null;
    } on Object {
      return null;
    }
  }
}
