import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

void main() {
  test('concurrent placements do not invalidate one another', () async {
    final http = _ControlledTransport();
    final repo = HttpMissionsRepository(
      transport: http,
      base: Uri.parse('https://test/'),
    );
    final games = repo.page(placement: 'games');
    final apps = repo.page(placement: 'apps');
    http.pending[1].complete(_page('apps', 20));
    http.pending[0].complete(_page('games', 20));
    expect(await games, isA<Success<MissionPage>>());
    expect(await apps, isA<Success<MissionPage>>());
  });

  test('the newest read of one placement owns its snapshot', () async {
    final http = _ControlledTransport();
    final repo = HttpMissionsRepository(
      transport: http,
      base: Uri.parse('https://test/'),
    );
    final old = repo.page();
    final current = repo.page();
    http.pending[1].complete(_page('mission', 20));
    expect(await current, isA<Success<MissionPage>>());
    http.pending[0].complete(_page('mission', 10));
    expect(await old, isA<Failure<MissionPage>>());
    expect(repo.accountBalance?.points, 20);
  });

  test('account clear rejects an in-flight detail response', () async {
    final http = _ControlledTransport();
    final repo = HttpMissionsRepository(
      transport: http,
      base: Uri.parse('https://test/'),
    );
    final detail = repo.app('app-installed');
    repo.clearAccount();
    http.pending.single.complete(
      const JsonHttpResponse(
        status: 200,
        body:
            '{"id":"app-installed","title":"Partner App","state":"installed"}',
      ),
    );
    expect(
      await detail,
      isA<Failure<PartnerApp>>().having(
        (x) => x.error,
        'failure',
        isA<BusinessFailure>().having((x) => x.code, 'code', 'stale'),
      ),
    );
  });

  test('out-of-order claim snapshots cannot roll the wallet back', () async {
    final http = _ControlledTransport();
    final repo = HttpMissionsRepository(
      transport: http,
      base: Uri.parse('https://test/'),
    );
    final older = repo.claim(rewardId: 'first', requestId: 'first');
    final newer = repo.claim(rewardId: 'second', requestId: 'second');
    http.pending[1].complete(_operation('second', 120, 2));
    expect(await newer, isA<Success<MissionOperation>>());
    http.pending[0].complete(_operation('first', 110, 1));
    expect(await older, isA<Success<MissionOperation>>());
    expect(repo.accountBalance?.points, 120);
    expect(repo.accountBalance?.revision, 2);
  });

  test(
    'a read started during a claim cannot overwrite its acknowledgment',
    () async {
      final http = _ControlledTransport();
      final repo = HttpMissionsRepository(
        transport: http,
        base: Uri.parse('https://test/'),
      );
      final claim = repo.claim(rewardId: 'r', requestId: 'r');
      final read = repo.page();
      http.pending[0].complete(_operation('r', 110, 1));
      expect(await claim, isA<Success<MissionOperation>>());
      http.pending[1].complete(_page('mission', 100));
      expect(await read, isA<Failure<MissionPage>>());
      expect(repo.accountBalance?.points, 110);
    },
  );

  test(
    'transport failure resolves a mutation and releases single-flight',
    () async {
      final http = _ControlledTransport();
      final repo = HttpMissionsRepository(
        transport: http,
        base: Uri.parse('https://test/'),
      );
      final first = repo.claim(rewardId: 'r', requestId: 'stable');
      final duplicate = repo.claim(rewardId: 'r', requestId: 'stable');
      expect(http.pending, hasLength(1));
      http.pending.single.completeError(const NetworkFailure());
      expect(await first, isA<Failure<MissionOperation>>());
      expect(await duplicate, isA<Failure<MissionOperation>>());
      final retry = repo.claim(rewardId: 'r', requestId: 'stable');
      expect(http.pending, hasLength(2));
      http.pending.last.completeError(const OfflineFailure());
      expect(await retry, isA<Failure<MissionOperation>>());
    },
  );
}

JsonHttpResponse _operation(String id, int points, int revision) =>
    JsonHttpResponse(
      status: 200,
      body: jsonEncode({
        'accountId': 'account-a',
        'requestId': id,
        'status': 'succeeded',
        'fresh': true,
        'rewardPoints': 10,
        'wallet': {'points': points, 'coins': 2, 'revision': revision},
      }),
    );

JsonHttpResponse _page(String placement, int points) => JsonHttpResponse(
  status: 200,
  body: jsonEncode({
    'accountId': 'account-a',
    'placement': placement,
    'wallet': {'points': points, 'coins': 2},
    'modules': [],
  }),
);

final class _ControlledTransport implements JsonHttpTransport {
  final pending = <Completer<JsonHttpResponse>>[];
  @override
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function() abort)? attachAbort,
  }) {
    final next = Completer<JsonHttpResponse>();
    pending.add(next);
    return next.future;
  }
}
