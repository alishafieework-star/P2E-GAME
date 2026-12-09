import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/tour/src/presentation/widgets/games_tour_message.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  for (final language in ['en', 'fa']) {
    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 2.0]) {
        for (final width in [320.0, 402.0]) {
          testWidgets(
            'Tour last message fits $language $brightness $scale at $width',
            (tester) async {
              tester.view.devicePixelRatio = 1;
              tester.view.physicalSize = Size(width, 874);
              addTearDown(tester.view.reset);
              final strings = lookupAppLocalizations(Locale(language));
              var finished = false;
              await tester.pumpWidget(
                MaterialApp(
                  theme: AppThemeFactory.build(
                    skin: productSkin,
                    brightness: brightness,
                  ),
                  home: MediaQuery(
                    data: MediaQueryData(
                      size: Size(width, 874),
                      textScaler: TextScaler.linear(scale),
                    ),
                    child: Directionality(
                      textDirection: language == 'fa'
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      child: UiIdentityScope(
                        routeName: 'test.tour-message',
                        child: Scaffold(
                          body: Center(
                            child: SizedBox(
                              width: width - 32,
                              child: GamesTourMessage(
                                title: strings.gamesTour1Step13Title,
                                body: strings.gamesTour1Step13Body,
                                step: 12,
                                count: 13,
                                progressSize: GamesTourProgressSize.compact,
                                skipLabel: strings.onboardingSkip,
                                nextLabel: strings.tourGotIt,
                                onSkip: () {},
                                onNext: () => finished = true,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
              final progress = tester.getRect(
                find.byKey(const ValueKey('tour.games.progress')),
              );
              final actions = tester.getRect(
                find.byKey(const ValueKey('tour.games.actions')),
              );
              expect(progress.overlaps(actions), isFalse);
              if (language == 'en' && width == 402 && scale == 1) {
                // Master Tour Step Dot Compact: 12 + 12x4 + 12 gaps of 6 (D-403).
                expect(progress.size, const Size(132, 4));
                expect(progress.center.dy, closeTo(actions.center.dy, .01));
                final message = tester.getRect(find.byType(GamesTourMessage));
                expect(message.size, const Size(370, 136));
                expect(progress.left - message.left, 12);
                expect(message.right - actions.right, 12);
              }
              final buttons = tester.widgetList<AppButton>(
                find.byType(AppButton),
              );
              expect(buttons.length, 2);
              final finish = find.byWidgetPredicate(
                (w) => w is AppButton && w.elementId == 'tour.games.next',
              );
              await tester.ensureVisible(finish);
              await tester.tap(finish);
              expect(finished, isTrue);
              expect(tester.takeException(), isNull);
            },
          );
        }
      }
    }
  }
}
