import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import '../details/widgets/game_surface.dart';
import 'games_component_identity.dart';
import 'games_item_parts.dart';

import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';

enum DownloadGameRowState { downloading, update, installed }

class DownloadGameRow extends StatelessWidget {
  const DownloadGameRow({
    super.key,
    required this.elementId,
    required this.state,
    required this.image,
    required this.title,
    required this.detail,
    this.actionLabel,
    this.onAction,
    this.transferActions,
    this.transferProgress,
  });

  final String elementId, title, detail;
  final DownloadGameRowState state;
  final ImageProvider image;
  final String? actionLabel;
  final VoidCallback? onAction;
  final ({double value, String label})? transferProgress;
  final ({
    bool paused,
    String toggleLabel,
    VoidCallback onToggle,
    String cancelLabel,
    VoidCallback onCancel,
  })?
  transferActions;

  @override
  Widget build(BuildContext context) => gamesComponentIdentity(
    context,
    elementId: elementId,
    componentId: 'games.download-game-row',
    sourceNode: switch (state) {
      DownloadGameRowState.downloading => '23115:51199',
      DownloadGameRowState.update => '23115:51224',
      DownloadGameRowState.installed => '23115:51235',
    },
    sourceName: 'Game List Row',
    variants: {'state': state.name},
    child: GameSurface(
      radius: MissionMetrics.cardRadius,
      padding: const EdgeInsetsDirectional.all(GameDetailsTokens.cardGap),
      child: Row(
        spacing: GameDetailsTokens.eventBodyPadding,
        children: [
          GamesItemImage(
            image: image,
            extent: HomeTokens.infoFeaturedIcon,
            radius: GameDetailsTokens.studioLogoRadius,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: GameDetailsTokens.statsGap,
              children: [
                GamesItemText(
                  title: title,
                  detail: detail,
                  titleStyle: GamesComponentText.studioTitle,
                  detailStyle: GameDetailsText.labelSmall,
                ),
                if (transferProgress case final progress?)
                  Semantics(
                    value: progress.label,
                    child: AppProgressBar(
                      elementId: '$elementId.progress',
                      value: progress.value,
                      height: AppProgressHeight.sm,
                      animated: false,
                    ),
                  ),
              ],
            ),
          ),
          if (actionLabel case final label?)
            AppButton(
              elementId: '$elementId.action',
              label: label,
              size: AppButtonSize.small,
              type: AppButtonType.tonal,
              onPressed: onAction,
            ),
          if (transferActions case final controls?) ...[
            AppButton(
              elementId: '$elementId.pause-resume',
              label: controls.toggleLabel,
              family: AppButtonFamily.icon,
              size: AppButtonSize.small,
              type: AppButtonType.tonal,
              iconMode: ButtonIconMode.outline,
              icon: AssetAppIcon(
                controls.paused ? AppIconId.playCircle : AppIconId.pauseCircle,
              ),
              onPressed: controls.onToggle,
            ),
            AppButton(
              elementId: '$elementId.cancel',
              label: controls.cancelLabel,
              family: AppButtonFamily.icon,
              size: AppButtonSize.small,
              type: AppButtonType.tonal,
              iconMode: ButtonIconMode.outline,
              icon: const AssetAppIcon(AppIconId.close),
              onPressed: controls.onCancel,
            ),
          ],
        ],
      ),
    ),
  );
}
