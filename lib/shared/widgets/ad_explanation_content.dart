import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

/// An explanation supplied by the caller, with a decorative icon.
@immutable
class AdExplanationRow {
  const AdExplanationRow({required this.icon, required this.text});

  final AppIcon icon;
  final String text;
}

/// Presentational body for the existing sheet host.
class AdExplanationContent extends StatelessWidget {
  const AdExplanationContent({
    super.key,
    required this.elementId,
    required this.title,
    required this.rows,
    required this.confirmLabel,
    required this.onConfirm,
    this.runtimeLocator,
  });

  final String elementId;
  final String title;
  final List<AdExplanationRow> rows;
  final String confirmLabel;
  final VoidCallback? onConfirm;
  final UiRuntimeLocator? runtimeLocator;

  @override
  Widget build(BuildContext context) {
    final locator = UiIdentityScope.resolve(context, override: runtimeLocator);
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: locator,
      componentId: 'games.ad-explanation-content',
      structureRef: 'games.ad-explanation-content',
      fileKey: DesignSource.legacyGamesFileKey,
      variantId: '19474:27530',
      componentSetId: null,
      rawSetName: 'Modal',
      rawVariantName: 'Why This Ad',
      variants: const {},
      resolved: const {},
      declared: const {},
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: GamesComponentMetrics.whyAdTitleInset,
              vertical: GamesComponentMetrics.whyAdHeaderVertical,
            ),
            child: Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.start,
                style: GamesComponentText.adTitle.copyWith(
                  color: GameDetailsRoles.emphasis.resolve(context),
                ),
              ),
            ),
          ),
          if (rows.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                GamesComponentMetrics.whyAdRowsInset,
                0,
                GamesComponentMetrics.whyAdRowsInset,
                GamesComponentMetrics.whyAdRowsBottom,
              ),
              child: ClipRRect(
                borderRadius: const BorderRadiusDirectional.all(
                  Radius.circular(GameDetailsTokens.cardRadius),
                ),
                child: ColoredBox(
                  color: GameDetailsRoles.studioAction.resolve(context),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final (index, row) in rows.indexed) ...[
                        if (index > 0)
                          Divider(
                            height: GamesComponentMetrics.whyAdDivider,
                            thickness: GamesComponentMetrics.whyAdDivider,
                            color: GameDetailsRoles.card.resolve(context),
                          ),
                        Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: GamesComponentMetrics.whyAdRowsInset,
                            vertical: GamesComponentMetrics.whyAdRowVertical,
                          ),
                          child: Row(
                            children: [
                              ExcludeSemantics(
                                child: SizedBox.square(
                                  dimension: GamesComponentMetrics.whyAdIcon,
                                  child: Center(child: row.icon),
                                ),
                              ),
                              const SizedBox(width: GameDetailsTokens.cardGap),
                              Expanded(
                                child: Text(
                                  row.text,
                                  textAlign: TextAlign.start,
                                  style: GamesComponentText.adReason.copyWith(
                                    color: GameDetailsRoles.emphasis.resolve(
                                      context,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsetsDirectional.all(
              GamesComponentMetrics.whyAdRowsInset,
            ),
            child: AppButton(
              elementId: '$elementId.confirm',
              runtimeLocator: locator?.slot('confirm'),
              label: confirmLabel,
              family: AppButtonFamily.fill,
              size: AppButtonSize.medium,
              type: AppButtonType.tonal,
              onPressed: onConfirm,
            ),
          ),
        ],
      ),
    );
  }
}
