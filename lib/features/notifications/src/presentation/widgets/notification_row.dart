import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

import '../notification_tokens.dart';

typedef _T = SettingsProfileInstanceText;
typedef _K = NotificationInboxTokens;

/// Icon-frame fill of an inbox row (Master `Container/*` roles).
enum NotificationRowTone { pink, cyan, teal, emerald }

/// One inbox item (Master `20433:181660`): icon frame, title with time and an
/// unread dot, a meta line and optional actions. Presentational: the screen
/// passes display-ready text and callbacks.
class NotificationRow extends StatelessWidget {
  const NotificationRow({
    super.key,
    required this.elementId,
    required this.title,
    required this.time,
    required this.glyph,
    required this.tone,
    required this.unread,
    this.unreadLabel,
    this.meta,
    this.actions = const [],
    this.onPressed,
  });

  final String elementId;
  final String title, time;
  final String? meta, unreadLabel;
  final AppIcon glyph;
  final NotificationRowTone tone;
  final bool unread;
  final List<Widget> actions;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final frame = switch (tone) {
      NotificationRowTone.pink => _K.framePink,
      NotificationRowTone.cyan => _K.frameCyan,
      NotificationRowTone.teal => _K.frameTeal,
      NotificationRowTone.emerald => _K.frameEmerald,
    };
    final content = Padding(
      padding: const EdgeInsetsDirectional.all(_K.rowPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _K.rowGap,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: frame,
              borderRadius: BorderRadiusDirectional.circular(_K.frameRadius),
            ),
            child: SizedBox.square(
              dimension: _K.frameSize,
              child: Center(
                child: SizedBox.square(dimension: _K.glyphSize, child: glyph),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: _K.contentGap,
              children: [
                Row(
                  spacing: _K.topGap,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: _T
                            .gameTitle(persian: persian)
                            .copyWith(color: roles.onSurfaceEmphasis),
                      ),
                    ),
                    Text(
                      time,
                      style: _T
                          .bioOptional(persian: persian)
                          .copyWith(color: roles.onSurfaceMuted),
                    ),
                    if (unread)
                      Semantics(
                        label: unreadLabel,
                        child: DecoratedBox(
                          decoration: const BoxDecoration(
                            color: SettingsAccountInstanceColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const SizedBox.square(dimension: _K.unreadDot),
                        ),
                      ),
                  ],
                ),
                if (meta != null)
                  Text(
                    meta!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: _T
                        .gameMeta(persian: persian)
                        .copyWith(color: roles.onSurfaceVariant),
                  ),
                if (actions.isNotEmpty)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      top: _K.actionsTop,
                    ),
                    child: Wrap(
                      spacing: _K.actionsGap,
                      runSpacing: _K.actionsGap,
                      children: actions,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    return onPressed == null
        ? content
        : InkWell(onTap: onPressed, child: content);
  }
}
