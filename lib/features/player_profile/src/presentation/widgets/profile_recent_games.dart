import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';

import 'profile_invite_groups.dart'
    show ProfileInviteReward, ProfileInviteRewardKind;

import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;

class ProfileRecentGames extends StatelessWidget {
  const ProfileRecentGames({
    super.key,
    required this.title,
    required this.emptyLabel,
    required this.cards,
  });

  final String title, emptyLabel;
  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Brightness.dark);
    return accountInstanceIdentity(
      context,
      elementId: 'profile.recently-played',
      componentId: 'account.profile-recent-games',
      sourceNode: '23168:224387',
      rawName: 'Recently played',
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          vertical: _M.sectionPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _M.bioGap,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: _M.sectionPadding + _M.recentTitleInset,
              ),
              child: Text(
                title,
                style: SettingsProfileInstanceText.recentTitle(
                  persian: Directionality.of(context) == TextDirection.rtl,
                ).copyWith(color: roles.onSurfaceEmphasis),
              ),
            ),
            if (cards.isEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: _M.sectionPadding,
                ),
                child: Text(emptyLabel),
              )
            else
              SingleChildScrollView(
                key: const PageStorageKey('profile.recently-played.carousel'),
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: _M.sectionPadding,
                ),
                child: Row(
                  spacing: _M.bioGap,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: cards,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// This source Price Tag uses a16px plate. The default game-card reward stays
/// on its existing variant for Home, Games and Light Profile.
class ProfileRecentReward extends StatelessWidget {
  const ProfileRecentReward({
    super.key,
    required this.amount,
    required this.unit,
  });
  final String amount, unit;

  @override
  Widget build(BuildContext context) => PositionedDirectional(
    top: _M.recentRewardTop,
    start: _M.bioLabelPadding,
    end: 0,
    child: Align(
      alignment: AlignmentDirectional.topEnd,
      child: ProfileInviteReward(
        kind: ProfileInviteRewardKind.points,
        amount: amount,
        unit: unit,
      ),
    ),
  );
}
