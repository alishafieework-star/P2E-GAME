import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:mygame_p2e/features/missions/src/presentation/widgets/mission_heading.dart';
import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

// P6 missions Before/After: MissionHeading (Before replicated) vs Master Page Header.

class BeforeMissionHeading extends StatelessWidget {
  const BeforeMissionHeading({
    super.key,
    required this.title,
    this.subtitle = '',
    this.action,
    this.spacing = MissionHeadingSpacing.content,
  });
  final String title, subtitle;
  final Widget? action;
  final MissionHeadingSpacing spacing;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        MissionMetrics.headingPadding - MissionMetrics.pageInset,
        MissionMetrics.ticketNotch,
        0,
        MissionMetrics.ticketNotch +
            (spacing == MissionHeadingSpacing.content
                ? MissionMetrics.pageInset
                : 0),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: ShopText.page),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: HomeTokens.rewardAmountUnitGap),
                  Text(
                    subtitle,
                    style: MissionText.subtitle.copyWith(
                      color: roles.color('On Surface/Base'),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (action != null) ...[
            const SizedBox(width: MissionMetrics.gap),
            action!,
          ],
        ],
      ),
    );
  }
}

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('heading-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 520);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      final title = fa ? 'ماموریت‌ها' : 'Missions';
      final sub = fa ? 'ماموریت‌های فعال' : 'Active missions';
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          supportedLocales: const [Locale('en'), Locale('fa')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          home: Directionality(
            textDirection: fa ? TextDirection.rtl : TextDirection.ltr,
            child: Scaffold(
              body: UiIdentityScope(
                routeName: 'capture',
                child: RepaintBoundary(
                  key: const ValueKey('capture'),
                  child: ColoredBox(
                    color: productSkin
                        .valuesFor(Brightness.dark)
                        .color('Surface/Base'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BeforeMissionHeading(title: title, subtitle: sub),
                        const Divider(),
                        MissionHeading(title: title, subtitle: sub),
                        const Divider(),
                        BeforeMissionHeading(
                          title: title,
                          subtitle: sub,
                          action: const Icon(Icons.tune),
                        ),
                        const Divider(),
                        MissionHeading(
                          title: title,
                          subtitle: sub,
                          action: const Icon(Icons.tune),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-missions-heading-before-after-$locale',
        configuration: {'locale': locale},
      );
    });
  }
}
