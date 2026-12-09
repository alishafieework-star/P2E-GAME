import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

enum ProfileSummaryKind { earned, next, games, wallet, privacy, settings }

typedef ProfileSummaryEntry = ({
  ProfileSummaryKind kind,
  String label,
  String? detail,
  AppIcon? icon,
  VoidCallback? onPressed,
});

class ProfileSummaryGroup extends StatelessWidget {
  const ProfileSummaryGroup({
    super.key,
    required this.elementId,
    required this.heading,
    required this.emptyLabel,
    required this.rows,
    required this.achievements,
  });

  final String elementId, heading, emptyLabel;
  final List<ProfileSummaryEntry> rows;
  final bool achievements;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.profile-summary-group',
      sourceNode: achievements ? '23168:224447' : '23168:224459',
      rawName: achievements ? 'Achievements' : 'Account',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SettingsProfileInstanceMetrics.bioGap,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: SettingsProfileInstanceMetrics.bioLabelPadding,
            ),
            child: Text(
              heading,
              style: SettingsProfileInstanceText.bioLabel(persian: persian)
                  .copyWith(color: roles.onSurfaceEmphasis),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: roles.surfaceContainerBase,
              borderRadius: BorderRadiusDirectional.circular(
                SettingsProfileInstanceMetrics.preferenceRadius,
              ),
            ),
            child: rows.isEmpty
                ? Padding(
                    padding: const EdgeInsetsDirectional.all(
                      SettingsProfileInstanceMetrics.sectionPadding,
                    ),
                    child: Text(emptyLabel),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final row in rows)
                        ProfileSummaryRow(
                          key: ValueKey('$elementId.${row.kind.name}'),
                          elementId: '$elementId.${row.kind.name}',
                          entry: row,
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class ProfileSummaryRow extends StatelessWidget {
  const ProfileSummaryRow({
    super.key,
    required this.elementId,
    required this.entry,
  });
  final String elementId;
  final ProfileSummaryEntry entry;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.profile-summary-row',
      sourceNode: switch (entry.kind) {
        ProfileSummaryKind.earned => '23168:224457',
        ProfileSummaryKind.next => '23168:224458',
        ProfileSummaryKind.games => '23168:224469',
        ProfileSummaryKind.wallet => '23168:224470',
        ProfileSummaryKind.privacy => '23168:224471',
        ProfileSummaryKind.settings => '23168:224472',
      },
      rawName: 'Settings Row',
      variants: {
        'kind': entry.kind.name,
        'enabled': (entry.onPressed != null).toString(),
        'hasOriginalArtwork': (entry.icon != null).toString(),
      },
      child: Semantics(
        button: true,
        enabled: entry.onPressed != null,
        label: [entry.label, entry.detail].whereType<String>().join(', '),
        onTap: entry.onPressed,
        child: ExcludeSemantics(
          child: PressAction(
            onPressed: entry.onPressed,
            pressedScale: ButtonMotion.rowPressedScale,
            style: const ButtonStyle(
              padding: WidgetStatePropertyAll(EdgeInsets.zero),
              minimumSize: WidgetStatePropertyAll(Size.zero),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: SettingsProfileInstanceMetrics.summaryMinimumHeight,
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal:
                      SettingsProfileInstanceMetrics.preferencePaddingInline,
                  vertical:
                      SettingsProfileInstanceMetrics.preferencePaddingBlock,
                ),
                child: Row(
                  spacing: SettingsProfileInstanceMetrics.preferenceGap,
                  children: [
                    SizedBox.square(
                      dimension: SettingsProfileInstanceMetrics.preferenceIcon,
                      child: entry.icon == null
                          ? null
                          : IconTheme.merge(
                              data: IconThemeData(
                                size: SettingsProfileInstanceMetrics
                                    .preferenceIcon,
                                color: roles.onSurfaceBase,
                              ),
                              child: entry.icon!.forControl(AppIconStyle.fill),
                            ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: SettingsProfileInstanceMetrics.statGap,
                        children: [
                          Text(
                            entry.label,
                            style: SettingsProfileInstanceText.summaryLabel(
                              persian: persian,
                            ).copyWith(color: roles.onSurfaceBase),
                          ),
                          if (entry.detail != null)
                            Text(
                              entry.detail!,
                              style: SettingsProfileInstanceText.summaryDetail(
                                persian: persian,
                              ).copyWith(color: roles.onSurfaceMuted),
                            ),
                        ],
                      ),
                    ),
                    AssetAppIcon(
                      AppIconId.chevronRight,
                      size: SettingsProfileInstanceMetrics.summaryChevron,
                      color: roles.onSurfaceBase,
                      decorative: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
