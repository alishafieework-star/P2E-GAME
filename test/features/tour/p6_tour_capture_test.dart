import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/tour/src/presentation/home_tour.dart';
import 'package:mygame_p2e/features/tour/src/presentation/widgets/games_tour_message.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/preferences/device_preferences.dart';
import 'package:mygame_p2e/shared/tour/tour_target.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 tour After (D-403): Home tour step 1 on a slot page, and the Games
// focus ring with its three message dot sizes. The shared Master focus ring
// and AppPageIndicator Tour Step Dots. Before PNGs (old painters) are kept in
// evidence/p6-tour-before-after.
const _state = 'after';

class _Slots extends StatelessWidget {
  const _Slots();
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Brightness.dark);
    Widget box(String id, double h) => Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 20,
        vertical: 12,
      ),
      child: TourTarget(
        id: id,
        child: Container(
          height: h,
          decoration: BoxDecoration(
            color: roles.color('Surface Container/High'),
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
    return ColoredBox(
      color: roles.color('Surface/Base'),
      child: Stack(
        children: [
          ListView(
            children: [
              box('stories', 80),
              box('events', 80),
              box('sponsored', 80),
              box('score', 160),
              box('reels', 80),
              box('featured', 200),
              box('competition', 80),
              box('streak', 80),
              box('quests', 120),
              const SizedBox(height: 900),
            ],
          ),
          const HomeTour(),
        ],
      ),
    );
  }
}

Widget _app(String locale, Widget child) => MaterialApp(
  locale: Locale(locale),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: AppThemeFactory.build(brightness: Brightness.dark, skin: productSkin),
  home: Scaffold(
    body: UiIdentityScope(
      routeName: 'capture',
      child: RepaintBoundary(key: const ValueKey('capture'), child: child),
    ),
  ),
);

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('home-$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 874);
      addTearDown(tester.view.reset);
      addTearDown(TourTarget.contexts.clear);
      final prefs = EphemeralDevicePreferences()
        ..value = DevicePreferences(
          onboardingSeen: true,
          homeTourPending: true,
        );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            devicePreferencesRepositoryProvider.overrideWithValue(prefs),
          ],
          child: _app(locale, const _Slots()),
        ),
      );
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.takeException(), isNull);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-tour-home-$_state-$locale',
        configuration: {'locale': locale, 'state': _state},
      );
    });

    testWidgets('games-$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 874);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      Widget message(GamesTourProgressSize size) => Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        child: GamesTourMessage(
          title: fa ? 'بازی‌ها' : 'Games',
          body: fa ? 'اینجا بازی‌ها را پیدا کن' : 'Find your games here',
          step: 1,
          count: 5,
          progressSize: size,
          skipLabel: fa ? 'رد کردن' : 'Skip',
          nextLabel: fa ? 'بعدی' : 'Next',
          onSkip: () {},
          onNext: () {},
        ),
      );
      await tester.pumpWidget(
        _app(
          locale,
          Builder(
            builder: (context) {
              final roles = SkinTheme.of(context).valuesFor(Brightness.dark);
              return ColoredBox(
                color: roles.color('Surface/Base'),
                child: Stack(
                  children: [
                    PositionedDirectional(
                      start: 24,
                      top: 40,
                      width: 354,
                      height: 120,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: roles.color('Surface Container/High'),
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                    // Same outer bounds as Before; the grey frame is 4 inside.
                    const Positioned.fill(
                      child: TourSpotlight(
                        hole: Rect.fromLTRB(19.5, 35.5, 382.5, 164.5),
                        radius: 25.5,
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 200,
                      child: Column(
                        children: [
                          for (final size in GamesTourProgressSize.values)
                            message(size),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-tour-games-$_state-$locale',
        configuration: {'locale': locale, 'state': _state},
      );
    });
  }
}
