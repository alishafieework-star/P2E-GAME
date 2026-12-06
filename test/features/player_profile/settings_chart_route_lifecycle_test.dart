import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_play_rings.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_progress_track.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/storage_usage_ring.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  testWidgets(
    'all Settings charts wait for route entrance and never replay on rebuild or child return',
    (tester) async {
      final navigator = GlobalKey<NavigatorState>();
      final revision = ValueNotifier(0);
      addTearDown(revision.dispose);
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigator,
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          home: const Scaffold(),
        ),
      );
      navigator.currentState!.push<void>(
        PageRouteBuilder<void>(
          transitionDuration: AccountMenuTokens.pagePush,
          reverseTransitionDuration: AccountMenuTokens.pagePop,
          pageBuilder: (_, _, _) => UiIdentityScope(
            routeName: 'charts.lifecycle',
            child: Scaffold(
              body: ValueListenableBuilder(
                valueListenable: revision,
                builder: (_, _, _) => Column(
                  children: [
                    const ProfileProgressTrack(
                      elementId: 'charts.lifecycle',
                      kind: ProfileProgressKind.aggregate,
                      value: .25,
                      label: 'Progress',
                      valueLabel: '25%',
                    ),
                    ProfilePlayRings(
                      fractions: {
                        for (final ring in ProfilePlayRing.values) ring: .6,
                      },
                    ),
                    StorageUsageRing(
                      values: StorageRingValues({
                        for (final slice in StorageRingSlice.values) slice: .2,
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      double track() => tester
          .widget<FractionallySizedBox>(
            find.byKey(const ValueKey('charts.lifecycle.fill')),
          )
          .widthFactor!;
      StorageRingPainter storage() => tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((w) => w.painter)
          .whereType<StorageRingPainter>()
          .single;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(track(), 0);
      expect(storage().visible.values, everyElement(0));
      expect(find.byType(ClipPath), findsNothing);
      revision.value++;
      await tester.pump();
      expect(track(), 0);
      await tester.pump(AccountMenuTokens.pagePush);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(track(), inExclusiveRange(0, .25));
      expect(storage().visible[StorageRingSlice.gamesData], greaterThan(0));
      expect(find.byType(ClipPath), findsNWidgets(4));
      await tester.pumpAndSettle();
      final states = [
        tester.state(find.byType(ProfileProgressTrack)),
        tester.state(find.byType(ProfilePlayRings)),
        tester.state(find.byType(StorageUsageRing)),
      ];
      revision.value++;
      await tester.pump();
      expect(track(), .25);
      expect(storage().visible.values, everyElement(.2));
      navigator.currentState!.push<void>(
        MaterialPageRoute(builder: (_) => const Scaffold()),
      );
      await tester.pumpAndSettle();
      navigator.currentState!.pop();
      await tester.pumpAndSettle();
      expect(track(), .25);
      expect(storage().visible.values, everyElement(.2));
      expect(tester.state(find.byType(ProfileProgressTrack)), same(states[0]));
      expect(tester.state(find.byType(ProfilePlayRings)), same(states[1]));
      expect(tester.state(find.byType(StorageUsageRing)), same(states[2]));
      expect(tester.takeException(), isNull);
    },
  );
}
