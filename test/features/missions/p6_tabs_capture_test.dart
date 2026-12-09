import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/missions/src/presentation/widgets/mission_games_tabs.dart';
import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

// P6 missions Before/After (D-395): Games tabs -> Master Chip. Before replicated.

class BeforeMissionGamesTabs extends StatelessWidget {
  const BeforeMissionGamesTabs({
    super.key,
    required this.selected,
    required this.forYouLabel,
    required this.allLabel,
    required this.onChanged,
  });
  final MissionGamesTab selected;
  final String forYouLabel, allLabel;
  final ValueChanged<MissionGamesTab> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.symmetric(
      vertical: MissionMetrics.innerGap,
    ),
    child: Wrap(
      spacing: MissionMetrics.innerGap,
      runSpacing: MissionMetrics.innerGap,
      children: [for (final tab in MissionGamesTab.values) _tab(context, tab)],
    ),
  );

  Widget _tab(BuildContext context, MissionGamesTab tab) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final active = selected == tab;
    return Semantics(
      selected: active,
      button: true,
      child: PressAction(
        onPressed: () => onChanged(tab),
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: active ? roles.color('Surface Container/Highest') : null,
            border: active
                ? null
                : Border.all(
                    color: roles.color('Outline/Variant'),
                    width: MissionMetrics.choiceStroke,
                  ),
            borderRadius: BorderRadiusDirectional.circular(
              MissionMetrics.categoryIconRadius,
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: MissionMetrics.actionHeight,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: MissionMetrics.ticketNotch,
                vertical: MissionMetrics.innerGap,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (active) ...[
                    SvgPicture.asset(
                      'assets/images/missions/tab_${tab == MissionGamesTab.forYou ? 'for_you' : 'all'}.svg',
                      width:
                          MissionMetrics.categoryTitleHeight -
                          MissionMetrics.rewardPadding,
                      height:
                          MissionMetrics.categoryTitleHeight -
                          MissionMetrics.rewardPadding,
                      excludeFromSemantics: true,
                    ),
                    const SizedBox(width: MissionMetrics.rewardPadding),
                  ],
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: HomeTokens.infoQuestTextGap,
                    ),
                    child: Text(
                      tab == MissionGamesTab.forYou ? forYouLabel : allLabel,
                      style: ShopText.body.copyWith(
                        color: roles.color(
                          active ? 'On Surface/Emphasis' : 'On Surface/Variant',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('tabs-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 300);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      final forYou = fa ? 'برای شما' : 'For You';
      final all = fa ? 'همه بازی‌ها' : 'All Games';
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
                        .color('Surface/Base'),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 8,
                        children: [
                          label('Before'),
                          BeforeMissionGamesTabs(
                            selected: MissionGamesTab.forYou,
                            forYouLabel: forYou,
                            allLabel: all,
                            onChanged: (_) {},
                          ),
                          label('After'),
                          MissionGamesTabs(
                            selected: MissionGamesTab.forYou,
                            forYouLabel: forYou,
                            allLabel: all,
                            onChanged: (_) {},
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
        'p6-missions-tabs-before-after-$locale',
        configuration: {'locale': locale},
      );
    });
  }
}
