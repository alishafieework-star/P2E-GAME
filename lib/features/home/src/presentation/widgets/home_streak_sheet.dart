import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'home_streak_card.dart';

import 'package:mygame_p2e/shared/tokens/generated/auth_entry_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/journey_figma_tokens.dart';

/// The Daily Streak popup (D-492). Provisional: Figma has no frame yet.
class HomeStreakPopupContent extends StatelessWidget {
  const HomeStreakPopupContent({
    super.key,
    required this.title,
    required this.message,
    required this.claimLabel,
    required this.laterLabel,
    required this.onClaim,
    required this.onLater,
  });

  final String title, message, claimLabel, laterLabel;
  final VoidCallback onClaim, onLater;

  @override
  Widget build(BuildContext context) {
    final ink = HomeRoles.cardName.resolve(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CollectionTokens.sectionContentGap,
      children: [
        Text(title, style: HomeText.cardName.copyWith(color: ink)),
        Text(message, style: HomeText.creator.copyWith(color: ink)),
        AppButton(
          elementId: 'home.streak.popup.claim',
          label: claimLabel,
          onPressed: onClaim,
        ),
        AppButton(
          elementId: 'home.streak.popup.later',
          label: laterLabel,
          type: AppButtonType.tonal,
          onPressed: onLater,
        ),
      ],
    );
  }
}

class HomeStreakSheet extends StatelessWidget {
  const HomeStreakSheet({
    super.key,
    required this.title,
    required this.explanation,
    required this.days,
    required this.confirmLabel,
    required this.onConfirm,
  });

  final String title, explanation, confirmLabel;
  final List<HomeStreakDayView> days;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final ink = roles.color('On Surface/Emphasis');
    final support = roles.color('On Surface/Base');
    // Figma Streak Details `20433:182199`: tiles in rows of four, then the
    // rest, 8px apart; the title and text sit above them.
    final rows = <List<HomeStreakDayView>>[
      if (days.isNotEmpty) days.take(4).toList(),
      if (days.length > 4) days.skip(4).toList(),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Figma: Title-Medium 20/26 and Body-Large 16/20 above the tiles.
        Text(
          title,
          style: AuthTextTokens.byName['English/Variant/Title-Small']!.copyWith(
            color: ink,
            fontSize: JourneyFigmaTokens.streakTitle,
            height:
                JourneyFigmaTokens.streakTitleLine /
                JourneyFigmaTokens.streakTitle,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: JourneyFigmaTokens.streakTextGap),
        Text(
          explanation,
          style: AuthTextTokens.byName['English/Baseline/Label-Medium']!
              .copyWith(
                color: support,
                fontSize: JourneyFigmaTokens.streakBody,
                height:
                    JourneyFigmaTokens.streakBodyLine /
                    JourneyFigmaTokens.streakBody,
                fontWeight: FontWeight.w500,
              ),
        ),
        const SizedBox(height: JourneyFigmaTokens.streakGridGap * 2),
        for (final (r, row) in rows.indexed) ...[
          if (r > 0) const SizedBox(height: JourneyFigmaTokens.streakRowGap),
          Row(
            spacing: JourneyFigmaTokens.streakGridGap,
            children: [
              for (final day in row)
                Expanded(
                  child: _StreakTile(day: day, roles: roles),
                ),
            ],
          ),
        ],
        const SizedBox(height: JourneyFigmaTokens.streakGridGap * 2),
        AppButton(
          elementId: 'home.streak.sheet.confirm',
          family: AppButtonFamily.fill,
          type: AppButtonType.tonal,
          label: confirmLabel,
          onPressed: onConfirm,
        ),
      ],
    );
  }
}

class _StreakTile extends StatelessWidget {
  const _StreakTile({required this.day, required this.roles});
  final HomeStreakDayView day;
  final SkinRoleValues roles;

  @override
  Widget build(BuildContext context) {
    final today = day.kind == HomeStreakDayKind.today;
    final done = day.kind == HomeStreakDayKind.done;
    final border = day.last
        ? roles.color('Status/Warning')
        : today
        ? roles.color('Action/Accent')
        : null;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: day.last
            ? roles.color('Surface Container/Highest')
            : roles.color('Surface Container/High'),
        borderRadius: const BorderRadiusDirectional.all(
          Radius.circular(JourneyFigmaTokens.streakTileRadius),
        ),
        border: border == null
            ? null
            : Border.all(
                color: border,
                width: JourneyFigmaTokens.streakTileBorder,
              ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          vertical: JourneyFigmaTokens.streakTilePadV,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: JourneyFigmaTokens.streakTileGap,
          children: [
            Text(
              day.dayLabel,
              style: HomeText.rewardUnit.copyWith(
                color: roles.color('On Surface/Variant'),
              ),
            ),
            // Figma 21061:6689: a claimed day is the Check Circle (Fill)
            // icon in Palette/Primary; other days keep the coin disc.
            if (done)
              AssetAppIcon(
                AppIconId.checkCircle,
                style: AppIconStyle.fill,
                size: JourneyFigmaTokens.streakGlyph,
                color: roles.color('Palette/Primary'),
              )
            else
              SizedBox.square(
                dimension: JourneyFigmaTokens.streakGlyph,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: roles.color('Countainer/Emerald'),
                  ),
                  child: Center(
                    child: AssetAppIcon(
                      AppIconId.pokerChip,
                      style: AppIconStyle.fill,
                      size: JourneyFigmaTokens.streakGlyphInner,
                      color: roles.color('Primary/Emerald'),
                    ),
                  ),
                ),
              ),
            Text(
              day.rewardLabel,
              style: HomeText.rewardAmount.copyWith(
                color: roles.color('On Surface/Emphasis'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
