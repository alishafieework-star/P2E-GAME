import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mygame_p2e/shared/widgets/html_down_arrow.dart';
import 'package:mygame_p2e/shared/widgets/price_tag.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';

enum HomeStreakDayKind { missed, done, today, upcoming }

class HomeStreakDayView {
  const HomeStreakDayView({
    required this.label,
    required this.dateNumber,
    required this.dateSuffix,
    required this.rewardLabel,
    required this.kind,
    this.dayLabel = '',
    this.last = false,
  });

  final String label, dateNumber, dateSuffix, rewardLabel;
  final HomeStreakDayKind kind;

  /// "Day 3" in the language of the page (Figma Streak Details tiles).
  final String dayLabel;

  /// The final day of the streak, drawn with the gold frame.
  final bool last;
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
          // D-452: Master Daily Streak Card `19866:53138` is Container/Base with
          // the days body on Container/High (the pair was reversed).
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
                  // Master Price Tag (FIG-029, Coins / Medium), D-402.
                  PriceTag(
                    elementId: 'home.streak.reward',
                    amount: rewardLabel,
                    unit: rewardUnit,
                    type: PriceTagType.coins,
                  ),
                ],
              ),
              const SizedBox(height: HomeTokens.v2StreakGap),
              DecoratedBox(
                key: const ValueKey('home.streak.days'),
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
                      // Owner review: once today's reward is claimed the
                      // button is gray and inactive (the Master disabled
                      // look); its label says it was received.
                      type: claimed
                          ? AppButtonType.disabled
                          : AppButtonType.filled,
                      backgroundColor: claimed
                          ? roles.color('Surface Container/High')
                          : roles.color('Action/Accent'),
                      foregroundColor: claimed
                          ? roles.color('On Surface/Disabled')
                          : roles.color('Action/OnAccent'),
                      onPressed: claimed ? null : onClaim,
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
    // D-452: Master keeps the line unbroken into Today (the Bar before Today
    // is Primary), so a done day always connects in the accent.
    if (left == HomeStreakDayKind.done) return roles.color('Action/Accent');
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
        child: _IconWidth(
          width: HomeTokens.v2StreakIcon,
          // At large text the labels would collide, so the column keeps its
          // natural width there.
          enabled: MediaQuery.textScalerOf(context).scale(14) / 14 <= 1.3,
          child: Column(
            children: [
              SizedBox(
                height: HomeTokens.v2SponsoredImageRadius,
                child: day.kind == HomeStreakDayKind.today
                    // The slot is 12 tall; the triangle itself is 8x6 (Master
                    // `19866:53192`), so it must not stretch to the slot (D-452).
                    ? const Align(
                        alignment: AlignmentDirectional.topCenter,
                        child: HtmlDownArrow(),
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

/// Lays its child out at its natural width but reports [width], centering the
/// child. Day labels are wider than the 28 icon, so without this the bars
/// between icons stop at the label edge and the line looks cut (D-454).
class _IconWidth extends SingleChildRenderObjectWidget {
  const _IconWidth({
    required this.width,
    required this.enabled,
    required super.child,
  });

  final double width;
  final bool enabled;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderIconWidth(width, enabled);

  @override
  void updateRenderObject(BuildContext context, _RenderIconWidth renderObject) {
    renderObject
      ..width = width
      ..enabled = enabled;
  }
}

class _RenderIconWidth extends RenderShiftedBox {
  _RenderIconWidth(this._width, this._enabled) : super(null);

  double _width;
  bool _enabled;

  set width(double value) {
    if (value == _width) return;
    _width = value;
    markNeedsLayout();
  }

  set enabled(bool value) {
    if (value == _enabled) return;
    _enabled = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(
      BoxConstraints(maxHeight: constraints.maxHeight),
      parentUsesSize: true,
    );
    final reported = _enabled ? _width : child.size.width;
    size = constraints.constrain(Size(reported, child.size.height));
    (child.parentData! as BoxParentData).offset = Offset(
      (size.width - child.size.width) / 2,
      0,
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _enabled ? _width : super.computeMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _enabled ? _width : super.computeMaxIntrinsicWidth(height);
}
