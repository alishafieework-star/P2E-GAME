import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Compact All Games row19167:21846, independent of the mission card layout.
class MissionGameRow extends StatelessWidget {
  const MissionGameRow({
    super.key,
    required this.title,
    this.icon,
    this.onPressed,
  });
  final String title;
  final ImageProvider? icon;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => PressAction(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      padding: const EdgeInsetsDirectional.all(MissionMetrics.gap),
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    child: Row(
      children: [
        SizedBox.square(
          dimension: MissionMetrics.stepIcon,
          child: icon == null
              ? null
              : ClipRRect(
                  borderRadius: BorderRadiusDirectional.circular(
                    MissionMetrics.actionRadius,
                  ),
                  child: Image(
                    image: icon!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
        ),
        const SizedBox(width: MissionMetrics.pageInset),
        Expanded(
          child: Text(
            title,
            style: ShopText.bodyStrong.copyWith(
              color: SkinTheme.of(context)
                  .valuesFor(Theme.of(context).brightness)
                  .color('On Surface/Emphasis'),
            ),
          ),
        ),
        const SizedBox(width: MissionMetrics.pageInset),
        const SizedBox.square(
          dimension: MissionMetrics.stepIcon,
          child: Center(
            child: SizedBox.square(
              dimension: MissionMetrics.categoryIconGlyph,
              child: AssetAppIcon(AppIconId.chevronRight, decorative: true),
            ),
          ),
        ),
      ],
    ),
  );
}
