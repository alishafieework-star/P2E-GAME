import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_motion.g.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Campaign slide. The image and title come from the server.
class MissionCampaignBanner extends StatelessWidget {
  const MissionCampaignBanner({
    super.key,
    required this.elementId,
    required this.title,
    this.image,
    this.caption = '',
    this.description = '',
    this.onPressed,
  });

  final String elementId;
  final String title;
  final ImageProvider? image;
  final String caption, description;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final radius = BorderRadius.circular(HomeTokens.expandRadius);
    return Material(
      color: SkinTheme.of(context)
          .valuesFor(Theme.of(context).brightness)
          .color('Surface Container/Base'),
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: PressAction(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: SizedBox(
          height:
              MissionMetrics.bannerHeight *
              MediaQuery.textScalerOf(context).scale(1).clamp(1, 2),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (image != null)
                Image(
                  key: ValueKey('$elementId.image'),
                  image: image!,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              Align(
                alignment: AlignmentDirectional.bottomStart,
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(
                    MissionMotion.dialogGap,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (caption.isNotEmpty)
                        Text(
                          caption,
                          style: ShopText.inventoryCaption.copyWith(
                            fontWeight: FontWeight.w400,
                            color: roles.color('On Surface/Base'),
                          ),
                        ),
                      const SizedBox(height: MissionMetrics.innerGap),
                      if (title.isNotEmpty)
                        Text(
                          title,
                          style: ShopText.sheet.copyWith(
                            color: roles.color('On Surface/Emphasis'),
                          ),
                        ),
                      if (description.isNotEmpty) ...[
                        const SizedBox(height: MissionMetrics.innerGap),
                        Text(
                          description,
                          style: ShopText.bodyRegular.copyWith(
                            color: roles.color('On Surface/Base'),
                          ),
                        ),
                      ],
                    ],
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
