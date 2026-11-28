import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/app_navigator.dart';
import 'package:mygame_p2e/app/platform/mission_launch_adapter.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:mygame_p2e/features/missions/src/presentation/mission_actions.dart';

void main() {
  testWidgets('a repeated launch stays single-flight until the stage returns', (
    tester,
  ) async {
    final port = _PendingLaunch();
    late WidgetRef reference;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [missionLaunchPortProvider.overrideWithValue(port)],
        child: MaterialApp(
          home: Consumer(
            builder: (context, ref, _) {
              reference = ref;
              return const Text('Launch probe');
            },
          ),
        ),
      ),
    );
    final context = tester.element(find.text('Launch probe'));
    final first = launchMissionTarget(
      context,
      reference,
      targetId: 'railway_canyon',
      kind: 'html5',
    );
    final second = launchMissionTarget(
      context,
      reference,
      targetId: 'railway_canyon',
      kind: 'html5',
    );
    await second;
    expect(port.calls, 1);
    port.pending.complete();
    await first;
  });
  for (final logout in [false, true]) {
    testWidgets(
      'a resolved launch cannot cross an account change logout=$logout',
      (tester) async {
        final previous = AppNavigator.root;
        final key = GlobalKey<NavigatorState>();
        AppNavigator.root = key;
        addTearDown(() => AppNavigator.root = previous);
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              navigatorKey: key,
              home: const Text('Signed in'),
            ),
          ),
        );
        final resolver = _PendingResolver();
        var epoch = 1;
        var signedIn = true;
        final port = Html5MissionLaunch(
          resolver: resolver,
          accountEpoch: () => epoch,
          isSignedIn: () => signedIn,
        );
        final result = port.launch(targetId: 'railway_canyon', kind: 'html5');
        epoch++;
        if (logout) signedIn = false;
        resolver.pending.complete(
          Success(
            MissionLaunchTarget(
              id: 'railway_canyon',
              name: 'Railway Canyon',
              kind: MissionLaunchKind.html5,
              url: Uri.parse('https://game.test/'),
            ),
          ),
        );
        await result;
        await tester.pump();
        expect(find.byType(Html5GameStage), findsNothing);
        expect(find.text('Signed in'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

final class _PendingLaunch implements MissionLaunchPort {
  var calls = 0;
  final pending = Completer<void>();
  @override
  Future<void> launch({required String targetId, required String kind}) {
    calls++;
    return pending.future;
  }
}

final class _PendingResolver implements MissionLaunchResolver {
  final pending = Completer<Result<MissionLaunchTarget>>();
  @override
  Future<Result<MissionLaunchTarget>> resolve(String id) => pending.future;
}
