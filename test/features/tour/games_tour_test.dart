import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/tour/tour.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('all seven plans preserve Figma step counts', () {
    final strings = lookupAppLocalizations(const Locale('en'));
    expect(
      GamesTourPage.values.map((page) => gamesTourStops(page, strings).length),
      [13, 5, 4, 6, 8, 4, 3],
    );
  });

  testWidgets('skip persists for one account and does not suppress another', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedIn);
    container
        .read(profileSelectionProvider.notifier)
        .apply(const Profile(displayName: 'A', username: 'tour_a'));
    Widget host(int visit) => UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: GamesTour(
            key: ValueKey(visit),
            page: GamesTourPage.about,
            child: const Align(
              alignment: AlignmentDirectional.topCenter,
              child: Text('Target', key: ValueKey('game.about.introduction')),
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(host(1));
    await tester.pumpAndSettle();
    expect(find.text('About this game'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('About this game'), findsNothing);
    await tester.pumpWidget(host(2));
    await tester.pumpAndSettle();
    expect(find.text('About this game'), findsNothing);
    container
        .read(profileSelectionProvider.notifier)
        .apply(const Profile(displayName: 'B', username: 'tour_b'));
    await tester.pumpAndSettle();
    expect(find.text('About this game'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('About this game'), findsNothing);
    await tester.pumpWidget(host(3));
    await tester.pumpAndSettle();
    expect(find.text('About this game'), findsNothing);
  });
}
