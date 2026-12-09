import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _T = SettingsProfileInstanceText;
typedef InviteLine = ({
  String title,
  String? detail,
  AppIcon? icon,
  Widget? trailing,
});

enum ProfileInviteGroupKind { rewards, activity }

class ProfileInviteGroup extends StatelessWidget {
  const ProfileInviteGroup({
    super.key,
    required this.kind,
    required this.heading,
    required this.items,
    required this.emptyLabel,
    this.note,
    this.seeAll,
  });

  final ProfileInviteGroupKind kind;
  final String heading, emptyLabel;
  final List<InviteLine> items;
  final String? note, seeAll;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final node = kind == ProfileInviteGroupKind.rewards
        ? '23168:225255'
        : '23168:225269';
    return accountInstanceIdentity(
      context,
      elementId: 'account.invite.${kind.name}',
      componentId: 'account.invite-group',
      sourceNode: node,
      rawName: 'Group',
      variants: {'kind': kind.name},
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _M.bioGap,
        children: [
          ProfileInviteCaption(heading),
          DecoratedBox(
            decoration: BoxDecoration(
              color: roles.surfaceContainerBase,
              borderRadius: BorderRadiusDirectional.circular(
                _M.inviteGroupRadius,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (items.isEmpty)
                  Padding(
                    padding: const EdgeInsetsDirectional.all(_M.sectionPadding),
                    child: Text(emptyLabel),
                  ),
                for (final (index, entry) in items.indexed) ...[
                  if (index != 0)
                    Divider(
                      height: AccountMenuTokens.divider,
                      thickness: AccountMenuTokens.divider,
                      color: roles.color('Outline/Variant'),
                    ),
                  _InviteLineRow(entry: entry),
                ],
                // D-246: no destination is active for the source See all row.
                if (seeAll != null) ...[
                  if (items.isNotEmpty)
                    Divider(
                      height: AccountMenuTokens.divider,
                      thickness: AccountMenuTokens.divider,
                      color: roles.color('Outline/Variant'),
                    ),
                  accountInstanceIdentity(
                    context,
                    elementId: 'account.invite.see-all',
                    componentId: 'account.invite-see-all',
                    sourceNode: '23168:225276',
                    rawName: 'See all invites',
                    variants: const {'enabled': 'false'},
                    child: Semantics(
                      button: true,
                      enabled: false,
                      child: _InviteLineRow(
                        entry: (
                          title: seeAll!,
                          detail: null,
                          icon: null,
                          trailing: AssetAppIcon(
                            AppIconId.chevronRight,
                            color: roles.onSurfaceMuted,
                            size: _M.summaryChevron,
                            decorative: true,
                          ),
                        ),
                        leading: false,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (note != null) ProfileInviteCaption(note!, note: true),
        ],
      ),
    );
  }
}

class _InviteLineRow extends StatelessWidget {
  const _InviteLineRow({required this.entry, this.leading = true});
  final InviteLine entry;
  final bool leading;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _M.summaryMinimumHeight),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: _M.preferencePaddingInline,
          vertical: _M.preferencePaddingBlock,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final stack =
                entry.trailing != null &&
                leading &&
                MediaQuery.textScalerOf(context).scale(_M.preferenceIcon) * 6 >
                    constraints.maxWidth;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _M.statGap,
              children: [
                Row(
                  spacing: _M.preferenceGap,
                  children: [
                    if (leading)
                      SizedBox.square(
                        dimension: _M.preferenceIcon,
                        child: entry.icon,
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: _M.statGap,
                        children: [
                          Text(
                            entry.title,
                            style: _T
                                .summaryLabel(persian: persian)
                                .copyWith(color: roles.onSurfaceBase),
                          ),
                          if (entry.detail != null)
                            Text(
                              entry.detail!,
                              style: _T
                                  .inviteDetail(persian: persian)
                                  .copyWith(color: roles.onSurfaceMuted),
                            ),
                        ],
                      ),
                    ),
                    if (!stack && entry.trailing != null) entry.trailing!,
                  ],
                ),
                if (stack)
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: entry.trailing,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class ProfileInviteCaption extends StatelessWidget {
  const ProfileInviteCaption(this.label, {super.key, this.note = false});
  final String label;
  final bool note;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: _M.inviteLabelInset,
      ),
      child: Text(
        label,
        style: note
            ? _T
                  .inviteNote(persian: persian)
                  .copyWith(color: roles.onSurfaceMuted)
            : _T
                  .inviteSection(persian: persian)
                  .copyWith(color: roles.onSurfaceVariant),
      ),
    );
  }
}

class ProfileInviteStats extends StatelessWidget {
  const ProfileInviteStats({super.key, required this.stats});
  final List<({String label, String value, Widget? artwork})> stats;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: 'account.invite.stats',
      componentId: 'account.invite-stats',
      sourceNode: '23168:225243',
      rawName: 'Stats',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final children = [
            for (final stat in stats)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: roles.surfaceContainerBase,
                  borderRadius: BorderRadiusDirectional.circular(
                    _M.preferenceRadius,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(_M.inviteStatsPad),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: _M.statGap,
                    children: [
                      stat.artwork ??
                          Text(
                            stat.value,
                            textAlign: TextAlign.center,
                            style: _T
                                .inviteStat(persian: persian)
                                .copyWith(color: roles.onSurfaceEmphasis),
                          ),
                      Text(
                        stat.label,
                        textAlign: TextAlign.center,
                        style: _T
                            .inviteDetail(persian: persian)
                            .copyWith(color: roles.onSurfaceMuted),
                      ),
                    ],
                  ),
                ),
              ),
          ];
          if (MediaQuery.textScalerOf(context).scale(_M.preferenceIcon) * 9 >
              constraints.maxWidth) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _M.inviteStatsGap,
              children: children,
            );
          }
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _M.inviteStatsGap,
              children: [for (final child in children) Expanded(child: child)],
            ),
          );
        },
      ),
    );
  }
}

class ProfileInviteInstructions extends StatelessWidget {
  const ProfileInviteInstructions({
    super.key,
    required this.heading,
    required this.steps,
    this.note,
  });
  final String heading;
  final String? note;
  final List<({String number, String title, String detail})> steps;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: 'account.invite.instructions',
      componentId: 'account.invite-instructions',
      sourceNode: '23168:225279',
      rawName: 'How it works',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _M.bioGap,
        children: [
          ProfileInviteCaption(heading),
          DecoratedBox(
            decoration: BoxDecoration(
              color: roles.surfaceContainerBase,
              borderRadius: BorderRadiusDirectional.circular(
                _M.inviteCardPadding,
              ),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(_M.sectionPadding),
              child: Column(
                spacing: _M.inviteStepGap,
                children: [
                  for (final step in steps)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: _M.bioGap,
                      children: [
                        Container(
                          constraints: const BoxConstraints(
                            minWidth: _M.inviteStepPlate,
                            minHeight: _M.inviteStepPlate,
                          ),
                          alignment: AlignmentDirectional.center,
                          decoration: const BoxDecoration(
                            color: SettingsProfileInstanceColors
                                .inviteStepContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            step.number,
                            style: _T
                                .inviteStepNumber(persian: persian)
                                .copyWith(
                                  color: SettingsAccountInstanceColors.primary,
                                ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: _M.statGap,
                            children: [
                              Text(
                                step.title,
                                style: _T
                                    .inviteStepTitle(persian: persian)
                                    .copyWith(color: roles.onSurfaceEmphasis),
                              ),
                              Text(
                                step.detail,
                                style: _T
                                    .inviteDetail(persian: persian)
                                    .copyWith(color: roles.onSurfaceMuted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          if (note != null) ProfileInviteCaption(note!, note: true),
        ],
      ),
    );
  }
}

enum ProfileInviteRewardKind { points, coins, total }

class ProfileInviteReward extends StatelessWidget {
  const ProfileInviteReward({
    super.key,
    required this.kind,
    required this.amount,
    required this.unit,
  });
  final ProfileInviteRewardKind kind;
  final String amount, unit;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final coins = kind == ProfileInviteRewardKind.coins;
    final total = kind == ProfileInviteRewardKind.total;
    final medium = coins || total;
    final plate = DecoratedBox(
      decoration: BoxDecoration(
        color: coins
            ? SettingsAccountInstanceColors.coinsContainer
            : SettingsAccountInstanceColors.pointsContainer,
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(
        dimension: medium ? _M.inviteLinkIcon : _M.achievementRewardPlate,
        child: Center(
          child: AssetAppIcon(
            coins ? AppIconId.pokerChip : AppIconId.crown,
            size: medium ? _M.inviteRewardIcon : _M.achievementRewardIcon,
            color: coins
                ? SettingsAccountInstanceColors.coinsInk
                : SettingsAccountInstanceColors.pointsInk,
            decorative: true,
          ),
        ),
      ),
    );
    final text = Wrap(
      spacing: _M.statGap,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          amount,
          style:
              (medium
                      ? _T.inviteRewardMedium(persian: persian)
                      : _T.achievementRewardAmount(persian: persian))
                  .copyWith(color: roles.onSurfaceEmphasis),
        ),
        Text(
          unit,
          style:
              (medium
                      ? _T.inviteLink(persian: persian)
                      : _T.achievementRewardUnit(persian: persian))
                  .copyWith(color: roles.onSurfaceBase),
        ),
      ],
    );
    final content = Wrap(
      alignment: WrapAlignment.center,
      spacing: _M.achievementRewardGap,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [plate, text],
    );
    if (total) return content;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: roles.surfaceContainerHighest,
        borderRadius: BorderRadiusDirectional.circular(
          coins ? _M.inviteLinkRadius : _M.achievementRewardRadius,
        ),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          _M.achievementRewardStart,
          _M.achievementRewardBlock,
          coins ? _M.inviteStatsGap : _M.achievementRewardEnd,
          _M.achievementRewardBlock,
        ),
        child: content,
      ),
    );
  }
}
