import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:p2e_design_system/design_system.dart';

enum HomeStreakDayKind { missed, done, today, upcoming }

class HomeStreakDayView {
  const HomeStreakDayView({
    required this.label,
    required this.dateNumber,
    required this.dateSuffix,
    required this.rewardLabel,
    required this.kind,
  });

  final String label, dateNumber, dateSuffix, rewardLabel;
  final HomeStreakDayKind kind;
}

class HomeStreakCard extends StatelessWidget {
  const HomeStreakCard({
    super.key,
    required this.title,
    required this.description,
    required this.rewardLabel,
    required this.rewardUnit,
    required this.days,
    required this.detailsLabel,
    required this.claimLabel,
    required this.onDetails,
    required this.onClaim,
  });

  final String title, description, rewardLabel, rewardUnit;
  final String detailsLabel, claimLabel;
  final List<HomeStreakDayView> days;
  final VoidCallback onDetails;
  final VoidCallback? onClaim;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final ink = roles.color('On Surface/Emphasis');
    final support = roles.color('On Surface/Base');
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: HomeTokens.v2PageInset,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: roles.color('Surface Container/Base'),
          borderRadius: const BorderRadiusDirectional.all(
            Radius.circular(HomeTokens.v2StreakRadius),
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(HomeTokens.v2StreakPad),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: HomeTokens.v2StreakCtaGap,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: HomeText.countdownDigit.copyWith(color: ink),
                          ),
                          Text(
                            description,
                            style: HomeText.rewardAmount.copyWith(
                              color: support,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _CoinTag(amount: rewardLabel, unit: rewardUnit, roles: roles),
                ],
              ),
              const SizedBox(height: HomeTokens.v2StreakGap),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: roles.color('Surface Container/High'),
                  borderRadius: const BorderRadiusDirectional.all(
                    Radius.circular(HomeTokens.v2StreakBodyRadius),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    HomeTokens.v2StreakBodyPadH,
                    HomeTokens.v2StreakPad,
                    HomeTokens.v2StreakBodyPadH,
                    HomeTokens.v2StreakBodyPadBottom,
                  ),
                  child: _Week(days: days, roles: roles),
                ),
              ),
              const SizedBox(height: HomeTokens.v2StreakGap),
              Row(
                children: [
                  AppButton(
                    elementId: 'home.streak.details',
                    label: detailsLabel,
                    family: AppButtonFamily.hug,
                    size: AppButtonSize.small,
                    type: AppButtonType.tonal,
                    backgroundColor: roles.color('Surface Container/High'),
                    foregroundColor: support,
                    onPressed: onDetails,
                  ),
                  const SizedBox(width: HomeTokens.v2StreakCtaGap),
                  Expanded(
                    child: AppButton(
                      elementId: 'home.streak.claim',
                      label: claimLabel,
                      family: AppButtonFamily.fill,
                      size: AppButtonSize.small,
                      backgroundColor: roles.color('Action/Accent'),
                      foregroundColor: roles.color('Action/OnAccent'),
                      onPressed: onClaim,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CoinTag extends StatelessWidget {
  const _CoinTag({
    required this.amount,
    required this.unit,
    required this.roles,
  });

  final String amount, unit;
  final SkinRoleValues roles;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: roles.color('Surface Container/Highest'),
        borderRadius: const BorderRadiusDirectional.all(
          Radius.circular(HomeTokens.v2StreakPillRadius),
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          HomeTokens.rewardOverlayPadStart,
          HomeTokens.rewardOverlayPadTop,
          HomeTokens.rewardOverlayPadEnd,
          HomeTokens.rewardOverlayPadBottom,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: roles.color('Countainer/Emerald'),
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(
                dimension: HomeTokens.v2StreakCoin,
                child: Center(
                  child: AssetAppIcon(
                    AppIconId.pokerChip,
                    style: AppIconStyle.fill,
                    size: HomeTokens.v2ReelIcon,
                    color: roles.color('On Surface/Emphasis'),
                  ),
                ),
              ),
            ),
            const SizedBox(width: HomeTokens.rewardOverlayGap),
            Text(
              amount,
              style: HomeText.rewardTotal.copyWith(
                color: roles.color('On Surface/Emphasis'),
              ),
            ),
            const SizedBox(width: HomeTokens.rewardAmountUnitGap),
            Text(
              unit,
              style: HomeText.creator.copyWith(
                color: roles.color('On Surface/Base'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Week extends StatelessWidget {
  const _Week({required this.days, required this.roles});

  final List<HomeStreakDayView> days;
  final SkinRoleValues roles;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var index = 0; index < days.length; index++) ...[
          if (index > 0)
            Expanded(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  bottom:
                      HomeTokens.v2StreakIcon / 2 -
                      HomeTokens.v2StreakBarHeight / 2,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _bar(days[index - 1].kind),
                    borderRadius: const BorderRadiusDirectional.all(
                      Radius.circular(HomeTokens.v2StreakBarRadius),
                    ),
                  ),
                  child: const SizedBox(height: HomeTokens.v2StreakBarHeight),
                ),
              ),
            ),
          _Day(day: days[index], roles: roles),
        ],
      ],
    );
  }

  Color _bar(HomeStreakDayKind kind) => switch (kind) {
    HomeStreakDayKind.missed => roles.color('Rose/500'),
    HomeStreakDayKind.done => roles.color('Action/Accent'),
    HomeStreakDayKind.today ||
    HomeStreakDayKind.upcoming => roles.color('Surface Container/Highest'),
  };
}

class _Day extends StatelessWidget {
  const _Day({required this.day, required this.roles});

  final HomeStreakDayView day;
  final SkinRoleValues roles;

  @override
  Widget build(BuildContext context) {
    final muted =
        day.kind == HomeStreakDayKind.missed ||
        day.kind == HomeStreakDayKind.upcoming;
    final ink = roles.color('On Surface/Emphasis');
    final date = roles.color('On Surface/Base');
    final suffix = roles.color('On Surface/Variant');
    return Opacity(
      opacity: muted ? HomeTokens.v2StreakMuted : 1,
      child: Column(
        children: [
          SizedBox(
            height: HomeTokens.v2SponsoredImageRadius,
            child: day.kind == HomeStreakDayKind.today
                ? SvgPicture.asset(
                    'assets/images/home/streak_arrow.svg',
                    excludeFromSemantics: true,
                  )
                : null,
          ),
          Text(
            day.label,
            style:
                (day.kind == HomeStreakDayKind.today
                        ? HomeText.rewardTotal
                        : HomeText.rewardUnit)
                    .copyWith(color: ink),
          ),
          Text.rich(
            TextSpan(
              text: day.dateNumber,
              style: HomeText.rewardAmount.copyWith(color: date),
              children: [
                TextSpan(
                  text: day.dateSuffix,
                  style: HomeText.rewardAmount.copyWith(color: suffix),
                ),
              ],
            ),
          ),
          const SizedBox(height: HomeTokens.v2StreakCtaGap),
          DecoratedBox(
            decoration: BoxDecoration(
              color: roles.color('Surface Container/Highest'),
              borderRadius: const BorderRadiusDirectional.all(
                Radius.circular(HomeTokens.v2StreakIconRadius),
              ),
            ),
            child: SizedBox.square(
              dimension: HomeTokens.v2StreakIcon,
              child: Center(
                child: SvgPicture.asset(
                  _glyph(day.kind),
                  width: HomeTokens.v2ReelIcon,
                  height: HomeTokens.v2ReelIcon,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _glyph(HomeStreakDayKind kind) => switch (kind) {
    HomeStreakDayKind.missed => 'assets/images/home/streak_missed.svg',
    HomeStreakDayKind.done => 'assets/images/home/streak_done.svg',
    HomeStreakDayKind.today => 'assets/images/home/streak_today.svg',
    HomeStreakDayKind.upcoming => 'assets/images/home/streak_upcoming.svg',
  };
}
