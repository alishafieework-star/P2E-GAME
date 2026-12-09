import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';
import 'package:mygame_p2e/shared/widgets/price_tag.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 Before/After (D-396): RewardBadge pill/overlay (Before, replicated) vs
// Master PriceTag Small Pill/Glass (After), on a media-like backdrop.

enum BeforeAppearance { pill, overlay }

class BeforeRewardBadge extends StatelessWidget {
  const BeforeRewardBadge({
    super.key,
    required this.appearance,
    required this.amount,
    required this.unit,
  });
  final BeforeAppearance appearance;
  final String amount, unit;
  @override
  Widget build(BuildContext context) =>
      appearance == BeforeAppearance.pill ? _pill(context) : _overlay(context);

  static const _radius = BorderRadius.all(
    Radius.circular(HomeTokens.rewardRadius),
  );

  Widget _pill(BuildContext context) {
    final surface = SkinTheme.of(context)
        .valuesFor(Theme.of(context).brightness)
        .color('Surface Container/Highest');
    return DecoratedBox(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: const BorderRadius.all(
          Radius.circular(HomeTokens.rewardPillRadius),
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          HomeTokens.rewardOverlayPadStart,
          HomeTokens.rewardOverlayPadTop,
          HomeTokens.rewardOverlayPadEnd,
          HomeTokens.rewardOverlayPadBottom,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _BeforeCrown(
              plate: HomeRoles.overlayPlate,
              artwork: HomeRoles.overlayArtwork,
            ),
            const SizedBox(width: HomeTokens.rewardOverlayGap),
            _number(
              amount,
              HomeText.rewardAmount,
              HomeRoles.overlayAmount,
              context,
            ),
            const SizedBox(width: HomeTokens.rewardAmountUnitGap),
            Text(
              unit,
              style: HomeText.rewardUnit.copyWith(
                color: HomeRoles.overlayUnit.resolve(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Scrim only. The source blur is not applied while the badge scrolls (E-120).
  Widget _overlay(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: HomePaints.overlayScrim.resolve(context),
      borderRadius: _radius,
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        HomeTokens.rewardOverlayPadStart,
        HomeTokens.rewardOverlayPadTop,
        HomeTokens.rewardOverlayPadEnd,
        HomeTokens.rewardOverlayPadBottom,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _BeforeCrown(
            plate: HomeRoles.overlayPlate,
            artwork: HomeRoles.overlayArtwork,
          ),
          const SizedBox(width: HomeTokens.rewardOverlayGap),
          _number(
            amount,
            HomeText.rewardAmount,
            HomeRoles.overlayAmount,
            context,
          ),
          const SizedBox(width: HomeTokens.rewardAmountUnitGap),
          Text(
            unit,
            style: HomeText.rewardUnit.copyWith(
              color: HomeRoles.overlayUnit.resolve(context),
            ),
          ),
        ],
      ),
    ),
  );

  /// Numeric runs keep left-to-right digit order inside right-to-left text.
  Widget _number(
    String value,
    TextStyle style,
    ThemedRole role,
    BuildContext context,
  ) => Text(
    value,
    textDirection: TextDirection.ltr,
    style: style.copyWith(color: role.resolve(context)),
  );
}

class _BeforeCrown extends StatelessWidget {
  const _BeforeCrown({required this.plate, required this.artwork});
  final ThemedRole plate, artwork;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: plate.resolve(context),
      shape: BoxShape.circle,
    ),
    child: SizedBox.square(
      dimension: HomeTokens.rewardPlate,
      child: Center(
        child: AssetAppIcon(
          AppIconId.crown,
          style: AppIconStyle.fill,
          size: HomeTokens.rewardArtwork,
          color: artwork.resolve(context),
        ),
      ),
    ),
  );
}

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('reward-badge-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 260);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      final amount = fa ? '+۲۵۰' : '+250';
      final unit = fa ? 'امتیاز' : 'pts';
      Widget label(String t) =>
          Text(t, style: HomeText.rewardAmount.copyWith(color: Colors.white));
      Widget media(Widget child) => DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF2E7D32), Color(0xFFF9A825), Color(0xFF1565C0)],
          ),
        ),
        child: Padding(padding: const EdgeInsets.all(10), child: child),
      );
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
          home: Material(
            type: MaterialType.transparency,
            child: UiIdentityScope(
              routeName: 'capture',
              child: RepaintBoundary(
                key: const ValueKey('capture'),
                child: ColoredBox(
                  color: const Color(0xFF0A0A0A),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 10,
                      children: [
                        label('Before: pill | overlay'),
                        media(
                          Row(
                            spacing: 12,
                            children: [
                              BeforeRewardBadge(
                                appearance: BeforeAppearance.pill,
                                amount: amount,
                                unit: unit,
                              ),
                              BeforeRewardBadge(
                                appearance: BeforeAppearance.overlay,
                                amount: amount,
                                unit: unit,
                              ),
                            ],
                          ),
                        ),
                        label('After: Pill | Glass'),
                        media(
                          Row(
                            spacing: 12,
                            children: [
                              PriceTag(
                                elementId: 'capture.pill',
                                amount: amount,
                                unit: unit,
                                size: PriceTagSize.small,
                              ),
                              PriceTag(
                                elementId: 'capture.glass',
                                amount: amount,
                                unit: unit,
                                size: PriceTagSize.small,
                                style: PriceTagStyle.glass,
                              ),
                            ],
                          ),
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
        'p6-reward-badge-before-after-$locale',
        configuration: {'locale': locale},
      );
    });
  }
}
