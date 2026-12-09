import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/missions/src/presentation/widgets/mission_header_artwork.dart';
import 'package:mygame_p2e/features/missions/src/presentation/widgets/mission_panel.dart';
import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_motion.g.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

// P6 missions Before/After (D-395): reward pills -> Master Price Tag Small,
// progress line -> Master AppProgressBar Small Brand. Before is replicated.

class BeforeRewardPill extends StatelessWidget {
  const BeforeRewardPill(
    this.text,
    this.artwork, {
    super.key,
    required this.campaign,
  });
  final String text, artwork;
  final bool campaign;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final split = text.lastIndexOf(' ');
    final amount = split < 0 ? text : text.substring(0, split);
    final unit = split < 0 ? '' : text.substring(split + 1);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: roles.color('Surface Container/Highest'),
        borderRadius: BorderRadiusDirectional.circular(
          MissionMetrics.sponsoredRewardRadius,
        ),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          campaign ? MissionMetrics.innerGap : MissionMetrics.rewardPadding,
          MissionMetrics.rewardPadding,
          campaign
              ? MissionMetrics.innerGap
              : MissionMetrics.sponsoredRewardEndInset,
          MissionMetrics.rewardPadding,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: MissionMetrics.rewardIcon,
              child: MissionRewardArtwork(token: artwork == 'token'),
            ),
            const SizedBox(width: MissionMetrics.rewardPadding),
            Flexible(
              child: Text(
                amount,
                textDirection: TextDirection.ltr,
                style: HomeText.rewardAmount.copyWith(
                  color: roles.color('On Surface/Emphasis'),
                ),
              ),
            ),
            if (unit.isNotEmpty) ...[
              const SizedBox(width: MissionMetrics.sponsoredRewardUnitGap),
              Text(
                unit,
                style: MissionText.rewardUnit.copyWith(
                  color: roles.color('On Surface/Base'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class BeforeProgressLine extends StatelessWidget {
  const BeforeProgressLine({
    super.key,
    required this.value,
    this.platform = false,
  });
  final double value;
  final bool platform;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0, 1)),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : MissionMotion.gamesTabCrossfade,
      curve: Curves.easeOutCubic,
      builder: (_, fraction, _) => ClipRRect(
        borderRadius: BorderRadiusDirectional.circular(
          MissionMetrics.trackHeight,
        ),
        child: SizedBox(
          width: double.infinity,
          height: MissionMetrics.trackHeight,
          child: Stack(
            children: [
              Positioned.fill(
                child: ColoredBox(
                  color: roles.color('Surface Container/Highest'),
                ),
              ),
              FractionallySizedBox(
                widthFactor: fraction,
                heightFactor: 1,
                alignment: AlignmentDirectional.centerStart,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadiusDirectional.circular(
                      MissionMetrics.trackHeight,
                    ),
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.centerStart,
                      end: AlignmentDirectional.centerEnd,
                      stops: platform
                          ? [0, MissionMetrics.platformProgressMiddleStop, 1]
                          : null,
                      colors: platform
                          ? [
                              MissionPaints.platformProgressStart.resolve(
                                context,
                              ),
                              MissionPaints.platformProgressMiddle.resolve(
                                context,
                              ),
                              MissionPaints.platformProgressEnd.resolve(
                                context,
                              ),
                            ]
                          : [
                              ShopPaints.plusHeroStart.resolve(context),
                              ShopPaints.plusHeroMiddle.resolve(context),
                              ShopPaints.plusHeroEnd.resolve(context),
                            ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('reward-progress-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 300);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      final points = fa ? '+۶۴۰ امتیاز' : '+640 Points';
      final tokens = fa ? '+۱٬۰۰۰ T' : '+1,000 T';
      Widget label(String t) =>
          Text(t, style: HomeText.rewardAmount.copyWith(color: Colors.grey));
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          supportedLocales: const [Locale('en'), Locale('fa')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: Builder(
            builder: (context) => Material(
              type: MaterialType.transparency,
              child: ColoredBox(
                color: SkinTheme.of(context)
                    .valuesFor(Brightness.dark)
                    .color('Surface/Base'),
                child: UiIdentityScope(
                  routeName: 'capture',
                  child: RepaintBoundary(
                    key: const ValueKey('capture'),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 12,
                        children: [
                          label('Before'),
                          Wrap(
                            spacing: MissionMetrics.innerGap,
                            children: [
                              BeforeRewardPill(
                                tokens,
                                'token',
                                campaign: false,
                              ),
                              BeforeRewardPill(
                                points,
                                'points',
                                campaign: false,
                              ),
                            ],
                          ),
                          const BeforeProgressLine(value: 0.42),
                          const BeforeProgressLine(value: 0.42, platform: true),
                          label('After'),
                          MissionRewardRow(points: points, tokens: tokens),
                          const MissionProgressLine(value: 0.42),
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
      expect(tester.takeException(), isNull);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-missions-reward-progress-before-after-$locale',
        configuration: {'locale': locale},
      );
    });
  }
}
