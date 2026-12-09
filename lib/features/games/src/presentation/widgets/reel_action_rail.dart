import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import 'games_component_identity.dart';

@immutable
class ReelRailAction {
  const ReelRailAction({
    required this.semanticLabel,
    required this.icon,
    this.caption,
    this.onPressed,
  });
  final String semanticLabel;
  final AppIcon icon;
  final String? caption;
  final VoidCallback? onPressed;
}

class ReelActionRail extends StatelessWidget {
  const ReelActionRail({
    super.key,
    required this.elementId,
    required this.like,
    required this.comment,
    required this.save,
    required this.share,
    required this.isSaved,
    this.runtimeLocator,
  });

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final ReelRailAction like, comment, save, share;
  final bool isSaved;

  @override
  Widget build(BuildContext context) {
    final actions = [
      ('like', like),
      ('comment', comment),
      ('save', save),
      ('share', share),
    ];
    final black = const ThemedRole(
      dark: 'Alpha/Black',
      light: 'Alpha/Black',
    ).resolve(context);
    final ink = const ThemedRole(
      dark: 'Alpha/White',
      light: 'Alpha/White',
    ).resolve(context);
    return gamesComponentIdentity(
      context,
      elementId: elementId,
      componentId: 'games.reel-action-rail',
      sourceNode: '19347:23861',
      sourceName: 'Reel Actions',
      locator: runtimeLocator,
      variants: {'saved': isSaved.toString()},
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: GamesComponentMetrics.reelRailGap,
        children: [
          for (final (role, action) in actions)
            Semantics(
              label: action.semanticLabel,
              button: true,
              enabled: action.onPressed != null,
              selected: role == 'save' ? isSaved : null,
              excludeSemantics: true,
              onTap: action.onPressed,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PressAction(
                    key: ValueKey('$elementId.$role'),
                    onPressed: action.onPressed,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(
                        GamesComponentMetrics.reelRailTarget,
                        GamesComponentMetrics.reelRailCircle,
                      ),
                      padding: EdgeInsetsDirectional.zero,
                    ),
                    child: Container(
                      width: GamesComponentMetrics.reelRailCircle,
                      height: GamesComponentMetrics.reelRailCircle,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: black.withValues(
                          alpha: GamesComponentMetrics.reelRailOpacity,
                        ),
                      ),
                      alignment: AlignmentDirectional.center,
                      child: IconTheme.merge(
                        data: IconThemeData(
                          size: GamesComponentMetrics.reelRailIcon,
                          color: ink,
                        ),
                        child:
                            (role == 'save' && isSaved
                                    ? const AssetAppIcon(
                                        AppIconId.bookmarkAdded,
                                      )
                                    : action.icon)
                                .forControl(AppIconStyle.fill),
                      ),
                    ),
                  ),
                  if (action.caption case final String caption) ...[
                    const SizedBox(
                      height: GamesComponentMetrics.reelRailLabelGap,
                    ),
                    Text(
                      caption,
                      style: GamesComponentText.reelRailCaption.copyWith(
                        color: ink,
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
