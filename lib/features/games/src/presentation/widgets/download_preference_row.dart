import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import 'games_component_identity.dart';

/// Downloads-only composition. Original Wi-Fi artwork is caller-supplied.
class DownloadPreferenceRow extends StatelessWidget {
  const DownloadPreferenceRow({
    super.key,
    required this.elementId,
    required this.label,
    required this.description,
    required this.value,
    required this.onChanged,
    this.icon,
  });

  final String elementId, label, description;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final AppIcon? icon;

  @override
  Widget build(BuildContext context) => gamesComponentIdentity(
    context,
    elementId: elementId,
    componentId: 'games.download-preference',
    sourceNode: '23115:71540',
    sourceName: 'Auto Update',
    variants: {
      'value': '$value',
      'artwork': icon == null ? 'pending' : 'source',
    },
    child: Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        GameDetailsTokens.pagePadding,
        GamesComponentMetrics.downloadPreferenceTop,
        GameDetailsTokens.pagePadding,
        GamesComponentMetrics.downloadPreferenceBottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              border: BorderDirectional(
                bottom: BorderSide(
                  width: GamesComponentMetrics.downloadPreferenceDivider,
                  color: GameDetailsRoles.reviewDivider.resolve(context),
                ),
              ),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: GamesComponentMetrics.downloadPreferencePadding,
                vertical: GamesComponentMetrics.downloadPreferenceVerticalInset,
              ),
              child: Row(
                spacing: GamesComponentMetrics.downloadPreferenceGap,
                children: [
                  Container(
                    width: GamesComponentMetrics.downloadPreferenceIcon,
                    height: GamesComponentMetrics.downloadPreferenceIcon,
                    decoration: BoxDecoration(
                      color: GameDetailsRoles.studioAction.resolve(context),
                      borderRadius: BorderRadiusDirectional.circular(
                        GamesComponentMetrics.downloadPreferenceIconRadius,
                      ),
                    ),
                    child: Center(child: icon),
                  ),
                  Expanded(
                    child: Text(
                      label,
                      style: GamesComponentText.downloadPreferenceTitle
                          .copyWith(
                            color: GameDetailsRoles.emphasis.resolve(context),
                          ),
                    ),
                  ),
                  AppSwitch(
                    elementId: '$elementId.switch',
                    label: label,
                    state: value ? AppSwitchState.on : AppSwitchState.off,
                    onChanged: onChanged == null
                        ? null
                        : (state) => onChanged!(state == AppSwitchState.on),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(
            height: GamesComponentMetrics.downloadPreferenceDescriptionGap,
          ),
          Text(
            description,
            style: GameDetailsText.labelSmall.copyWith(
              color: GameDetailsRoles.variant.resolve(context),
            ),
          ),
        ],
      ),
    ),
  );
}
