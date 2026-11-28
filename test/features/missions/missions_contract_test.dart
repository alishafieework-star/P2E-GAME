import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

void main() {
  test('unknown module variant and state are rejected', () {
    expect(
      () => MissionCodec.page({
        'accountId': 'acc-1',
        'placement': 'mission',
        'wallet': {'points': 1, 'coins': 2},
        'modules': [
          {
            'id': 'slider',
            'kind': 'slider',
            'variant': 'mystery',
            'slides': <Object?>[],
          },
        ],
      }),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          'unsupported_variant',
        ),
      ),
    );
    expect(
      () => MissionCodec.partnerApp({
        'id': 'app-1',
        'title': 'Soon',
        'state': 'soon',
      }),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          'unsupported_state',
        ),
      ),
    );
  });

  test('module order follows the payload', () {
    final page = MissionCodec.page({
      'accountId': 'acc-1',
      'placement': 'mission',
      'wallet': {'points': 1, 'coins': 2},
      'modules': [
        {
          'id': 'waiting',
          'kind': 'tasks',
          'variant': 'compact',
          'tasks': [
            {
              'id': 'task-wait',
              'title': 'Wait',
              'state': 'waiting',
              'rewardId': 'reward-wait',
              'rewardPoints': 60,
              'progress': 0.5,
            },
          ],
        },
        {
          'id': 'slider',
          'kind': 'slider',
          'variant': 'hero',
          'slides': [
            {
              'id': 'slide-1',
              'title': 'One',
              'imageUrl': 'https://media.example/home/hero_background.jpg',
              'action': {'intent': 'open', 'targetId': 'campaign-1'},
            },
          ],
        },
      ],
    });
    expect(page.modules.map((module) => module.id), ['waiting', 'slider']);
    expect(page.modules.first.variant, 'compact');
  });

  test(
    'a newer filter response wins over an older in-flight response',
    () async {
      final transport = _GateTransport();
      final repo = HttpMissionsRepository(
        transport: transport,
        base: Uri.parse('http://127.0.0.1/'),
      );
      final first = repo.applyFilter(
        surface: 'games',
        selection: const {
          'type': ['offer'],
        },
      );
      final second = repo.applyFilter(
        surface: 'games',
        selection: const {
          'type': ['quest'],
        },
      );
      expect(transport.gates, hasLength(2));
      transport.gates[1].complete(
        _json({
          'surface': 'games',
          'selection': {
            'type': ['quest'],
          },
          'itemIds': ['task-ready'],
        }),
      );
      transport.gates[0].complete(
        _json({
          'surface': 'games',
          'selection': {
            'type': ['offer'],
          },
          'itemIds': ['task-offer'],
        }),
      );
      expect((await first).errorOrNull, isA<BusinessFailure>());
      final applied = await second;
      expect(applied, isA<Success<MissionFilterResult>>());
      expect((applied as Success<MissionFilterResult>).value.itemIds, [
        'task-ready',
      ]);
    },
  );
}

JsonHttpResponse _json(Object body) =>
    JsonHttpResponse(status: 200, body: jsonEncode(body));

extension on Result<Object?> {
  AppFailure? get errorOrNull => switch (this) {
    Success() => null,
    Failure(:final error) => error,
  };
}

final class _GateTransport implements JsonHttpTransport {
  final gates = <Completer<JsonHttpResponse>>[];

  @override
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function() abort)? attachAbort,
  }) {
    final gate = Completer<JsonHttpResponse>();
    gates.add(gate);
    return gate.future;
  }
}
