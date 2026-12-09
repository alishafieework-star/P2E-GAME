import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/widgets/quest_progress.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W2 row 23: quest track against Master Quest Node 19882:108 and Quest
// Segment 19882:118, as used by Mission Item Type=Quest 19882:242
// (+250 / +500 done, 1,000 upcoming). Home and Mission presentations.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 200);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      String n(String en, String persian) => fa ? persian : en;
      final rewards = [
        QuestStepReward(amount: n('+250', '+۲۵۰'), unit: n('pts', 'امتیاز')),
        QuestStepReward(amount: n('+500', '+۵۰۰'), unit: n('pts', 'امتیاز')),
        QuestStepReward(amount: n('1,000', '۱٬۰۰۰'), unit: n('pts', 'امتیاز')),
      ];
      Widget track(String id, QuestProgressPresentation p) => QuestProgress(
        elementId: 'capture.$id',
        rewards: rewards,
        completed: 2,
        started: true,
        semanticLabel: 'capture',
        presentation: p,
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
                    color: productSkin
                        .valuesFor(Brightness.dark)
                        .color('Surface Container/Base'),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(16),
                      child: Column(
                        spacing: 24,
                        children: [
                          track('home', QuestProgressPresentation.home),
                          track('mission', QuestProgressPresentation.mission),
                        ],
                      ),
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
        'p6-quest-progress-$_state-$locale',
        configuration: {'locale': locale, 'theme': 'dark', 'state': _state},
      );
    });
  }
}
