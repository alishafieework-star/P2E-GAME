import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Source campaign hero: artwork first, then dynamic title and description.
class MissionStoryCard extends StatelessWidget {
  const MissionStoryCard({
    super.key,
    required this.title,
    this.description = '',
    this.image,
  });
  final String title, description;
  final ImageProvider? image;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return ClipRRect(
      borderRadius: BorderRadiusDirectional.circular(
        MissionMetrics.panelRadius,
      ),
      child: ColoredBox(
        color: roles.color('Surface Container/Base'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (image != null)
              Image(
                image: image!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            Padding(
              padding: const EdgeInsetsDirectional.all(
                MissionMetrics.pageInset,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(title, style: ShopText.sheet),
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: MissionMetrics.innerGap),
                    Text(
                      description,
                      style: ShopText.body.copyWith(
                        color: roles.color('On Surface/Base'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MissionPanelCard extends StatelessWidget {
  const MissionPanelCard({
    super.key,
    required this.child,
    this.campaignStep = false,
  });
  final Widget child;
  final bool campaignStep;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: SkinTheme.of(context)
          .valuesFor(Theme.of(context).brightness)
          .color('Surface Container/High'),
      borderRadius: BorderRadiusDirectional.circular(
        MissionMetrics.panelRadius,
      ),
    ),
    child: Padding(
      padding: campaignStep
          ? const EdgeInsetsDirectional.symmetric(
              horizontal: MissionMetrics.pageInset,
              vertical: MissionMetrics.gap,
            )
          : const EdgeInsetsDirectional.all(MissionMetrics.pageInset),
      child: child,
    ),
  );
}
