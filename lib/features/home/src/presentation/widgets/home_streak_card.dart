import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mygame_p2e/shared/widgets/html_coin_mark.dart';
import 'package:mygame_p2e/shared/widgets/html_down_arrow.dart';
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
    this.claiming = false,
    this.claimed = false,
  });

  final String title, description, rewardLabel, rewardUnit;
  final String detailsLabel, claimLabel;
  final List<HomeStreakDayView> days;
  final VoidCallback onDetails;
  final VoidCallback? onClaim;

  /// HTML `.claiming` for the 650ms icon pulse.
  final bool claiming;

  /// Today has switched from the dashed circle to the claimed flame.
  final bool claimed;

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
        key: const ValueKey('home.streak.card'),
        decoration: BoxDecoration(
          color: roles.color('Surface Container/High'),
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
                key: const ValueKey('home.streak.days'),
                decoration: BoxDecoration(
                  color: roles.color('Surface Container/Base'),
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
                  child: _Week(
                    days: days,
                    roles: roles,
                    claiming: claiming,
                    claimed: claimed,
                  ),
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
                    backgroundColor: roles.color('Surface Container/Base'),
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
        color: roles.color('Surface Container/Base'),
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
            const HtmlCoinMark(),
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
                color: roles.color('On Surface/Variant'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Week extends StatefulWidget {
  const _Week({
    required this.days,
    required this.roles,
    required this.claiming,
    required this.claimed,
  });

  final List<HomeStreakDayView> days;
  final SkinRoleValues roles;
  final bool claiming;
  final bool claimed;

  @override
  State<_Week> createState() => _WeekState();
}

class _WeekState extends State<_Week> with SingleTickerProviderStateMixin {
  late final AnimationController entrance;
  var started = false;

  @override
  void initState() {
    super.initState();
    entrance = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _entranceMs(widget.days.length)),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (started) return;
    started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      entrance.value = 1;
    } else {
      entrance.forward();
    }
  }

  @override
  void dispose() {
    entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final days = widget.days;
    final roles = widget.roles;
    return AnimatedBuilder(
      animation: entrance,
      builder: (context, _) {
        final clock = entrance.value * entrance.duration!.inMilliseconds;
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
                    child: Transform.scale(
                      scaleX: HtmlJourneyTokens.ease.transform(
                        _span(clock, HomeTokens.streakBarDelayMs, index),
                      ),
                      alignment: AlignmentDirectional.centerStart,
                      child: _ClaimBar(
                        fill:
                            days[index].kind == HomeStreakDayKind.today &&
                            (widget.claiming || widget.claimed),
                        idle: _connector(
                          roles,
                          days[index - 1].kind,
                          days[index].kind,
                        ),
                        active: roles.color('Action/Accent'),
                      ),
                    ),
                  ),
                ),
              _Day(
                day: days[index],
                roles: roles,
                index: index,
                clock: clock,
                claiming: widget.claiming,
                claimed: widget.claimed,
              ),
            ],
          ],
        );
      },
    );
  }

  /// Connector colors follow the HTML bar list: a miss stays red, two done
  /// days stay blue, and the segment into Today stays idle until the claim.
  Color _connector(
    SkinRoleValues roles,
    HomeStreakDayKind left,
    HomeStreakDayKind right,
  ) {
    if (left == HomeStreakDayKind.missed) return roles.color('Rose/500');
    final intoToday =
        left == HomeStreakDayKind.done && right == HomeStreakDayKind.today;
    if (left == HomeStreakDayKind.done && right == HomeStreakDayKind.done) {
      return roles.color('Action/Accent');
    }
    if (intoToday && (widget.claiming || widget.claimed)) {
      return roles.color('Action/Accent');
    }
    return roles
        .color('Surface Container/Highest')
        .withValues(alpha: HomeTokens.streakBarIdle);
  }
}

double _span(double clock, double delay, int index) {
  final start = delay + index * HomeTokens.streakStaggerMs;
  final t = ((clock - start) / HomeTokens.streakPopMs).clamp(0.0, 1.0);
  return t;
}

int _entranceMs(int count) {
  final last = math.max(0, count - 1);
  final pop =
      HomeTokens.streakPopDelayMs +
      last * HomeTokens.streakStaggerMs +
      HomeTokens.streakPopMs;
  final bar =
      HomeTokens.streakBarDelayMs +
      last * HomeTokens.streakStaggerMs +
      HomeTokens.streakPopMs;
  return math.max(pop, bar).round();
}

class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.roles,
    required this.index,
    required this.clock,
    required this.claiming,
    required this.claimed,
  });

  final HomeStreakDayView day;
  final SkinRoleValues roles;
  final int index;
  final double clock;
  final bool claiming;
  final bool claimed;

  @override
  Widget build(BuildContext context) {
    final muted =
        day.kind == HomeStreakDayKind.missed ||
        day.kind == HomeStreakDayKind.upcoming;
    final ink = roles.color('On Surface/Emphasis');
    final date = roles.color('On Surface/Base');
    final suffix = roles.color('On Surface/Variant');
    final pop = HtmlJourneyTokens.spring.transform(
      _span(clock, HomeTokens.streakPopDelayMs, index),
    );
    final fade = math.min(
      1.0,
      math.max(0.0, (muted ? HomeTokens.v2StreakMuted : 1) * pop),
    );
    return Opacity(
      opacity: fade,
      child: Transform.scale(
        scale: HomeTokens.streakPopFrom + (1 - HomeTokens.streakPopFrom) * pop,
        child: Column(
          children: [
            SizedBox(
              height: HomeTokens.v2SponsoredImageRadius,
              child: day.kind == HomeStreakDayKind.today
                  ? const HtmlDownArrow()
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
            if (day.kind == HomeStreakDayKind.today && claiming)
              _TodayClaim(roles: roles)
            else
              DecoratedBox(
                decoration: BoxDecoration(
                  color: roles.color('Surface Container/Highest'),
                  borderRadius: const BorderRadiusDirectional.all(
                    Radius.circular(HomeTokens.v2StreakIconRadius),
                  ),
                ),
                child: SizedBox.square(
                  key: day.kind == HomeStreakDayKind.today && claimed
                      ? const ValueKey('home.streak.today.claimed')
                      : null,
                  dimension: HomeTokens.v2StreakIcon,
                  child: Center(child: _mark()),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _mark() {
    if (day.kind == HomeStreakDayKind.today && !claimed) return const _Dash();
    return SvgPicture.asset(
      _glyph(day.kind),
      width: HomeTokens.v2ReelIcon,
      height: HomeTokens.v2ReelIcon,
      excludeFromSemantics: true,
    );
  }

  String _glyph(HomeStreakDayKind kind) {
    if (kind == HomeStreakDayKind.today && claimed) {
      return 'assets/images/home/streak_done.svg';
    }
    return switch (kind) {
      HomeStreakDayKind.missed => 'assets/images/home/streak_missed.svg',
      HomeStreakDayKind.done => 'assets/images/home/streak_done.svg',
      HomeStreakDayKind.today => 'assets/images/home/streak_today.svg',
      HomeStreakDayKind.upcoming => 'assets/images/home/streak_upcoming.svg',
    };
  }
}

/// Connector into Today. It stays idle until claim, then grows to the accent.
class _ClaimBar extends StatefulWidget {
  const _ClaimBar({
    required this.fill,
    required this.idle,
    required this.active,
  });

  final bool fill;
  final Color idle;
  final Color active;

  @override
  State<_ClaimBar> createState() => _ClaimBarState();
}

class _ClaimBarState extends State<_ClaimBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController clock;

  @override
  void initState() {
    super.initState();
    clock = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: HomeTokens.streakBarMs.round()),
    );
    if (widget.fill) clock.value = 1;
  }

  @override
  void didUpdateWidget(_ClaimBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.fill && !oldWidget.fill) clock.forward(from: 0);
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: clock,
      builder: (context, child) {
        final scale = widget.fill
            ? HtmlJourneyTokens.ease.transform(clock.value)
            : 1.0;
        return Transform.scale(
          scaleX: scale,
          alignment: AlignmentDirectional.centerStart,
          child: child,
        );
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: widget.fill ? widget.active : widget.idle,
          borderRadius: const BorderRadiusDirectional.all(
            Radius.circular(HomeTokens.v2StreakBarRadius),
          ),
        ),
        child: const SizedBox(height: HomeTokens.v2StreakBarHeight),
      ),
    );
  }
}

/// HTML `skClaim` and `skRing` on the unclaimed Today icon.
class _TodayClaim extends StatefulWidget {
  const _TodayClaim({required this.roles});

  final SkinRoleValues roles;

  @override
  State<_TodayClaim> createState() => _TodayClaimState();
}

class _TodayClaimState extends State<_TodayClaim>
    with SingleTickerProviderStateMixin {
  late final AnimationController clock;

  @override
  void initState() {
    super.initState();
    clock = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: HomeTokens.streakClaimMs.round()),
    )..forward();
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final idle = widget.roles.color('Surface Container/Highest');
    final accent = widget.roles.color('Action/Accent');
    return AnimatedBuilder(
      animation: clock,
      builder: (context, child) {
        final t = clock.value;
        final peak = HomeTokens.streakClaimPeak;
        final rise = (t / peak).clamp(0.0, 1.0);
        final shaped = rise < 1
            ? HtmlJourneyTokens.spring.transform(rise)
            : 1 -
                  HtmlJourneyTokens.ease.transform(
                    ((t - peak) / (1 - peak)).clamp(0.0, 1.0),
                  );
        final scale = 1 + (HomeTokens.streakClaimScale - 1) * shaped;
        final turn = -HomeTokens.streakClaimTurn * math.pi / 180 * shaped;
        final ringT = Curves.easeOut.transform(t);
        final ringScale =
            HomeTokens.streakRingFrom +
            (HomeTokens.streakRingTo - HomeTokens.streakRingFrom) * ringT;
        return Transform.rotate(
          angle: turn,
          child: Transform.scale(
            scale: scale,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Opacity(
                  opacity: 1 - ringT,
                  child: Transform.scale(
                    scale: ringScale,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadiusDirectional.all(
                          Radius.circular(HomeTokens.v2StreakIconRadius),
                        ),
                        border: Border.all(
                          color: accent,
                          width: HomeTokens.streakRingBorder,
                        ),
                      ),
                      child: SizedBox.square(
                        dimension:
                            HomeTokens.v2StreakIcon +
                            HomeTokens.streakRingOut * 2,
                      ),
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color.lerp(idle, accent, rise),
                    borderRadius: const BorderRadiusDirectional.all(
                      Radius.circular(HomeTokens.v2StreakIconRadius),
                    ),
                  ),
                  child: child,
                ),
              ],
            ),
          ),
        );
      },
      child: const SizedBox.square(
        dimension: HomeTokens.v2StreakIcon,
        child: Center(child: _Dash()),
      ),
    );
  }
}

/// HTML `.stk-dash`: the unclaimed Today ring spins once every 6 seconds.
class _Dash extends StatefulWidget {
  const _Dash();

  @override
  State<_Dash> createState() => _DashState();
}

class _DashState extends State<_Dash> with SingleTickerProviderStateMixin {
  late final AnimationController clock;

  @override
  void initState() {
    super.initState();
    clock = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: HomeTokens.streakSpinMs.round()),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      clock.stop();
      clock.value = 0;
    } else if (!clock.isAnimating) {
      clock.repeat();
    }
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: clock,
      builder: (context, child) {
        return Transform.rotate(angle: clock.value * math.pi * 2, child: child);
      },
      child: SvgPicture.asset(
        'assets/images/home/streak_today.svg',
        width: HomeTokens.v2ReelIcon,
        height: HomeTokens.v2ReelIcon,
        excludeFromSemantics: true,
      ),
    );
  }
}
