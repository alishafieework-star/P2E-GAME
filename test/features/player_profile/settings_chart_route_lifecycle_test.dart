import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_play_rings.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_progress_track.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/storage_usage_ring.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/app/router/account_transition.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/identity_entry_surfaces.dart';
import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';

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
        AccountContentPage(
          child: UiIdentityScope(
            routeName: 'charts.lifecycle',
            child: PageScaffold(
              elementId: 'charts.lifecycle.page',
              layout: PageScaffoldLayout.viewport,
              child: SingleChildScrollView(
                child: ValueListenableBuilder(
                  valueListenable: revision,
                  builder: (_, _, _) => Column(
                    children: [
                      const IdentityIntroHero(),
                      const ProfileProgressTrack(
                        elementId: 'charts.lifecycle',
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
                          for (final slice in StorageRingSlice.values)
                            slice: .2,
                        }),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ).createRoute(navigator.currentContext!),
      );
      double track() =>
          tester.widget<AppProgressBar>(find.byType(AppProgressBar)).value!;
      StorageRingPainter storage() => tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((w) => w.painter)
          .whereType<StorageRingPainter>()
          .single;
      await tester.pump();
      await tester.pump();
      final initialStates = [
        tester.state(find.byType(ProfileProgressTrack)),
        tester.state(find.byType(ProfilePlayRings)),
        tester.state(find.byType(StorageUsageRing)),
        tester.state(find.byType(IdentityIntroHero)),
      ];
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
      expect(
        tester.state(find.byType(ProfileProgressTrack)),
        same(initialStates[0]),
      );
      expect(
        tester.state(find.byType(ProfilePlayRings)),
        same(initialStates[1]),
      );
      expect(
        tester.state(find.byType(StorageUsageRing)),
        same(initialStates[2]),
      );
      expect(
        tester.state(find.byType(IdentityIntroHero)),
        same(initialStates[3]),
      );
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
      expect(
        tester
            .widget<Opacity>(
              find.byKey(const ValueKey('account.identity.intro.card.opacity')),
            )
            .opacity,
        1,
      );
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
