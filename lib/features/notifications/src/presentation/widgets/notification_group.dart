import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _T = SettingsProfileInstanceText;

/// Page column of the Notification settings groups (padding 14, gap 12).
class NotificationGroupsLayout extends StatelessWidget {
  const NotificationGroupsLayout({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(
      _M.invitePageInline,
      0,
      _M.invitePageInline,
      _M.invitePageBottom,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _M.bioGap,
      children: children,
    ),
  );
}

/// Group title plus a rounded card of rows separated by hairlines.
class NotificationGroup extends StatelessWidget {
  const NotificationGroup({super.key, required this.title, required this.rows});
  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _M.bioGap,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: _M.inviteLabelInset,
          ),
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: _T
                  .inviteSection(persian: persian)
                  .copyWith(color: roles.onSurfaceVariant),
            ),
          ),
        ),
        Material(
          color: roles.surfaceContainerBase,
          borderRadius: BorderRadiusDirectional.circular(_M.inviteGroupRadius),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (index, row) in rows.indexed) ...[
                if (index > 0)
                  Divider(
                    height: SettingsAccountInstanceMetrics.dividerExtent,
                    thickness: SettingsAccountInstanceMetrics.dividerExtent,
                    color: roles.color('Outline/Variant'),
                  ),
                row,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class NotificationNote extends StatelessWidget {
  const NotificationNote(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: _M.inviteLabelInset,
      ),
      child: Text(
        text,
        style: _T
            .inviteNote(
              persian: Directionality.of(context) == TextDirection.rtl,
            )
            .copyWith(color: roles.onSurfaceMuted),
      ),
    );
  }
}
