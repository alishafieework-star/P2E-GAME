import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import '../notification_tokens.dart';

typedef _K = NotificationTokens;

/// "Notifications are on" card: bell tile, title, detail and the master switch.
class NotificationSummaryCard extends StatelessWidget {
  const NotificationSummaryCard({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
    required this.on,
    required this.onChanged,
    this.onDetailTap,
  });

  final AppIcon icon;
  final String title, detail;
  final bool on;
  final ValueChanged<bool>? onChanged;

  /// Set when the detail is an actionable state (phone blocks notifications).
  final VoidCallback? onDetailTap;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    TextStyle text(double size, double line, FontWeight weight, Color color) =>
        BundledTypography.resolve(
          TextStyle(
            fontFamily: BundledTypography.family(persian: persian),
            fontFamilyFallback: BundledTypography.fallbackFor(persian: persian),
            fontSize: size,
            height: line / size,
            fontWeight: weight,
            color: color,
            decoration: TextDecoration.none,
          ),
        );
    final detailText = Text(
      detail,
      style: text(
        _K.summaryDetailSize,
        _K.summaryDetailLine,
        FontWeight.w400,
        onDetailTap == null ? roles.onSurfaceMuted : roles.actionAccent,
      ),
    );
    return Material(
      color: roles.surfaceContainerBase,
      borderRadius: BorderRadiusDirectional.circular(_K.summaryRadius),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(_K.summaryPadding),
        child: Row(
          spacing: _K.summaryGap,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: roles.palettePrimaryContainer,
                borderRadius: BorderRadiusDirectional.circular(_K.tileRadius),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.all(_K.tilePadding),
                child: icon,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: _K.metaGap,
                children: [
                  Text(
                    title,
                    style: text(
                      _K.summaryTitleSize,
                      _K.summaryTitleLine,
                      FontWeight.w500,
                      roles.onSurfaceEmphasis,
                    ),
                  ),
                  if (onDetailTap == null)
                    detailText
                  else
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onDetailTap,
                      child: detailText,
                    ),
                ],
              ),
            ),
            AppSwitch(
              elementId: 'notifications.settings.master',
              label: title,
              state: on ? AppSwitchState.on : AppSwitchState.off,
              onChanged: onChanged == null
                  ? null
                  : (next) => onChanged!(next == AppSwitchState.on),
            ),
          ],
        ),
      ),
    );
  }
}
