import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/missions/src/presentation/widgets/mission_card_badge.dart';
import 'package:mygame_p2e/features/missions/src/presentation/widgets/mission_source_tag.dart';
import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

// P6 missions Before/After (D-398): status badge and source tag -> Master
// Badge Large Tonal, Cyan tone. Before replicated.

class BeforeCardBadge extends StatelessWidget {
  const BeforeCardBadge({
    super.key,
    required this.label,
    this.artwork = MissionBadgeArtwork.timer,
  });
  final String label;
  final MissionBadgeArtwork artwork;
  @override
  Widget build(BuildContext context) {
    final color = MissionPaints.statusInfo.resolve(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: MissionMetrics.statusOpacity),
        borderRadius: BorderRadiusDirectional.circular(
          MissionMetrics.actionRadius,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: MissionMetrics.actionHeight,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: MissionMetrics.statusPadding,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                'assets/images/missions/status_${artwork.name}.svg',
                width: MissionMetrics.rewardIcon,
                height: MissionMetrics.rewardIcon,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: MissionMetrics.rewardPadding),
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: MissionMetrics.statusLabelPadding,
                ),
                child: Text(
                  label,
                  style: ShopText.bodyStrong.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BeforeSourceTag extends StatelessWidget {
  const BeforeSourceTag({super.key, required this.label, this.artwork});
  final String label;
  final AppIcon? artwork;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: ShopPaints.badgeCyan.resolve(context),
      borderRadius: BorderRadiusDirectional.circular(
        MissionMetrics.sponsoredBadgeRadius,
      ),
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MissionMetrics.statusPadding,
        vertical: MissionMetrics.rewardPadding,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
            dimension: MissionMetrics.sponsoredBadgeIcon,
            child: artwork,
          ),
          const SizedBox(width: MissionMetrics.rewardPadding),
          Text(
            label,
            style: MissionText.sponsoredBadge.copyWith(
              color: ShopPaints.badgeCyanInk.resolve(context),
            ),
          ),
        ],
      ),
    ),
  );
}

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('badges-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 300);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      final left = fa ? '۲ روز مانده' : '2 days left';
      final full = fa ? 'تکمیل ظرفیت' : 'Full';
      final apps = fa ? 'اپلیکیشن' : 'Apps';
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
          home: Material(
            type: MaterialType.transparency,
            child: UiIdentityScope(
              routeName: 'capture',
              child: RepaintBoundary(
                key: const ValueKey('capture'),
                child: Builder(
                  builder: (context) => ColoredBox(
                    color: SkinTheme.of(context)
                        .valuesFor(Brightness.dark)
                        .color('Surface Container/Base'),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10,
                        children: [
                          label('Before'),
                          Wrap(
                            spacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              BeforeCardBadge(label: left),
                              BeforeCardBadge(
                                label: full,
                                artwork: MissionBadgeArtwork.full,
                              ),
                              BeforeSourceTag(label: apps),
                            ],
                          ),
                          label('After'),
                          Wrap(
                            spacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              MissionCardBadge(label: left),
                              MissionCardBadge(
                                label: full,
                                artwork: MissionBadgeArtwork.full,
                              ),
                              MissionSourceTag(label: apps),
                            ],
                          ),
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
        'p6-missions-badges-before-after-$locale',
        configuration: {'locale': locale},
      );
    });
  }
}
