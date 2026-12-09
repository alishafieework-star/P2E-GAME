import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/missions/src/presentation/widgets/mission_sponsored_quest.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  for (final brightness in Brightness.values) {
    for (final locale in ['en', 'fa']) {
      for (final scale in [1.0, 2.0]) {
        for (final width in [402.0, 700.0, 900.0]) {
          for (final reduced in [false, true]) {
            testWidgets(
              'Sponsored layout $brightness $locale ${scale}x width=$width reduced=$reduced',
              (tester) async {
                tester.view.physicalSize = Size(width, 874);
                tester.view.devicePixelRatio = 1;
                addTearDown(tester.view.resetPhysicalSize);
                addTearDown(tester.view.resetDevicePixelRatio);
                var started = 0, explained = 0;
                await tester.pumpWidget(
                  MaterialApp(
                    theme: AppThemeFactory.build(
                      brightness: brightness,
                      skin: productSkin,
                    ),
                    locale: Locale(locale),
                    localizationsDelegates:
                        AppLocalizations.localizationsDelegates,
                    supportedLocales: AppLocalizations.supportedLocales,
                    home: UiIdentityScope(
                      routeName: 'test.sponsored',
                      child: Builder(
                        builder: (context) {
                          final strings = AppLocalizations.of(context);
                          return MediaQuery(
                            data: MediaQuery.of(context).copyWith(
                              textScaler: TextScaler.linear(scale),
                              disableAnimations: reduced,
                            ),
                            child: Scaffold(
                              body: SingleChildScrollView(
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.all(
                                    MissionMetrics.pageInset,
                                  ),
                                  child: MissionSponsoredQuest(
                                    elementId: 'test.sponsored',
                                    sectionTitle: locale == 'fa'
                                        ? 'مأموریت با حمایت ناشر'
                                        : 'Sponsored quest',
                                    adLabel: strings.missionAdLabel,
                                    whyLabel: strings.missionWhyAd,
                                    sponsoredLabel: strings.missionSponsored,
                                    title: '8 Ball Pool',
                                    subtitle: 'Miniclip.com ®',
                                    icon: null,
                                    stepTitle: locale == 'fa'
                                        ? 'سه دور بازی کنید'
                                        : 'Play 3 rounds',
                                    description: locale == 'fa'
                                        ? 'سرور هر دور را تأیید می‌کند؛ پاداش یک‌بار پرداخت می‌شود.'
                                        : 'Server confirms each round · reward paid once',
                                    progress: .5,
                                    note: locale == 'fa' ? '۱ از ۳' : '1 of 3',
                                    rewards: [
                                      SponsoredQuestReward(
                                        amount: locale == 'fa' ? '+۵' : '+5',
                                        unit: strings.missionTokenUnit,
                                        token: true,
                                      ),
                                      SponsoredQuestReward(
                                        amount: locale == 'fa' ? '+۸۰' : '+80',
                                        unit: strings.homePointsUnit,
                                        token: false,
                                      ),
                                    ],
                                    startLabel: strings.homeQuestStart,
                                    onStart: () => started++,
                                    onWhy: () => explained++,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                );
                await tester.pumpAndSettle();
                expect(tester.takeException(), isNull);
                final start = find.byWidgetPredicate(
                  (widget) =>
                      widget is AppButton &&
                      widget.elementId == 'test.sponsored.start',
                );
                await tester.ensureVisible(start);
                await tester.pumpAndSettle();
                await tester.tap(start);
                await tester.pumpAndSettle();
                final why = find.text(
                  locale == 'fa' ? 'چرا این تبلیغ؟' : 'Why this ad?',
                );
                await tester.ensureVisible(why);
                await tester.pumpAndSettle();
                await tester.tap(why);
                expect(started, 1);
                expect(explained, 1);
                expect(tester.takeException(), isNull);
              },
            );
          }
        }
      }
    }
  }
}
