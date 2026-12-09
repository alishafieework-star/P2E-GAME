import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_progress_track.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W1 player_profile Progress Bar capture (D-413): the Achievements
// aggregate track and a row track at 25% and 60%, reduced motion so the
// final value shows. Before: Local ProfileProgressTrack paint with a directional
// gradient (reversed in FA). After: AppProgressBar Brand (Master 19882:62),
// gradient left to right in both languages.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 120);
      addTearDown(tester.view.reset);
      final roles = productSkin.valuesFor(Brightness.dark);
      Widget track(String id, double value) => Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 32,
          vertical: 12,
        ),
        child: ProfileProgressTrack(
          elementId: 'capture.$id',
          value: value,
          label: id,
          valueLabel: '$value',
        ),
      );
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            locale: Locale(locale),
            supportedLocales: const [Locale('en'), Locale('fa')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            home: Scaffold(
              body: UiIdentityScope(
                routeName: 'capture',
                child: RepaintBoundary(
                  key: const ValueKey('capture'),
                  child: ColoredBox(
                    color: roles.color('Surface Container/High'),
                    child: Column(
                      children: [track('aggregate', .25), track('row', .6)],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-progress-$_state-$locale',
        configuration: {'locale': locale, 'theme': 'dark', 'state': _state},
      );
    });
  }
}
