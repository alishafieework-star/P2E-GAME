import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

enum MissionRewardButtonAdornment { none, gift }

/// Detached Mission gradient CTA, source19007:33691. Shared button press
/// physics apply to the complete surface, and long labels grow at2.0x.
class MissionRewardButton extends StatelessWidget {
  const MissionRewardButton({
    super.key,
    required this.elementId,
    required this.label,
    this.onPressed,
    this.claimed = false,
    this.adornment = MissionRewardButtonAdornment.none,
    this.artwork,
  });
  final String elementId, label;
  final VoidCallback? onPressed;
  final bool claimed;
  final MissionRewardButtonAdornment adornment;
  final AppIcon? artwork;
  @override
  Widget build(BuildContext context) {
    if (onPressed == null) {
      return MissionInactiveAction(label: label, completed: claimed);
    }
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(context),
      componentId: 'mission.reward-button',
      structureRef: 'mission.reward-button',
      fileKey: DesignSource.legacyMissionFileKey,
      variantId: '19007:33691',
      componentSetId: null,
      rawSetName: 'Small Fill Button - Dark Mode',
      rawVariantName: 'Reward',
      variants: {'presentation': 'reward', 'adornment': adornment.name},
      resolved: const {},
      declared: const {},
      child: PressAction(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusDirectional.circular(
              MissionMetrics.actionRadius,
            ),
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadiusDirectional.circular(
              MissionMetrics.actionRadius,
            ),
            gradient: LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: [
                ShopPaints.plusHeroStart.resolve(context),
                ShopPaints.plusHeroMiddle.resolve(context),
                ShopPaints.plusHeroEnd.resolve(context),
              ],
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: MissionMetrics.actionHeight,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: MissionMetrics.gap,
                vertical: MissionMetrics.innerGap,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.max,
                children: [
                  if (adornment == MissionRewardButtonAdornment.gift) ...[
                    // Keep the source slot; original gift SVG is still pending.
                    SizedBox.square(
                      dimension: MissionMetrics.rewardCtaIcon,
                      child: artwork,
                    ),
                    const SizedBox(width: MissionMetrics.rewardCtaIconGap),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: ShopText.bodyStrong.copyWith(
                        color: SkinTheme.of(context)
                            .valuesFor(Theme.of(context).brightness)
                            .color('On Surface/Emphasis'),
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

/// Source HTML pending/claimed surface remains visible while non-interactive.
class MissionInactiveAction extends StatelessWidget {
  const MissionInactiveAction({
    super.key,
    required this.label,
    this.completed = false,
  });
  final String label;
  final bool completed;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return Semantics(
      button: true,
      enabled: false,
      label: label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: HomeRoles.questPanel.resolve(context),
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
              horizontal: MissionMetrics.gap,
              vertical: MissionMetrics.innerGap,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (completed) ...[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: roles.color('On Surface/Disabled'),
                    ),
                    child: SizedBox.square(
                      dimension: MissionMetrics.rewardIcon,
                      child: Center(
                        child: AssetAppIcon(
                          AppIconId.check,
                          size: MissionMetrics.gap,
                          color: HomeRoles.questPanel.resolve(context),
                          decorative: true,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: MissionMetrics.innerGap),
                ],
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: ShopText.bodyStrong.copyWith(
                      color: roles.color('On Surface/Disabled'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
