import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/home/src/presentation/widgets/home_streak_card.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 Daily Streak coin tag After (D-402): the reward pill is the L2 PriceTag
// (Master FIG-029 Coins / Medium). Before PNGs stay in
// evidence/p6-streak-coin-tag-before-after.
void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('after-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 500);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      await tester.pumpWidget(
        MaterialApp(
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
                child: _Surface(
                  child: HomeStreakCard(
                    title: fa ? 'استریک روزانه' : 'Daily Streak',
                    description: fa ? 'هر روز سر بزن' : 'Check in every day',
                    rewardLabel: fa ? '+۱۰' : '+10',
                    rewardUnit: fa ? 'سکه' : 'Coins',
                    days: [
                      HomeStreakDayView(
                        label: fa ? 'امروز' : 'Today',
                        dateNumber: fa ? '۱۰' : '10',
                        dateSuffix: fa ? '' : 'th',
                        rewardLabel: fa ? '+۱۰' : '+10',
                        kind: HomeStreakDayKind.today,
                      ),
                    ],
                    detailsLabel: fa ? 'جزئیات' : 'Details',
                    claimLabel: fa ? 'دریافت جایزه' : 'Claim Reward',
                    onDetails: () {},
                    onClaim: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-streak-coin-tag-after-$locale',
        configuration: {'locale': locale, 'state': 'after'},
      );
    });
  }
}

class _Surface extends StatelessWidget {
  const _Surface({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: SkinTheme.of(context)
        .valuesFor(Brightness.dark)
        .color('Surface/Base'),
    child: child,
  );
}
