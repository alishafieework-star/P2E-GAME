import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// One countdown unit, display-ready: localized digits and a localized label.
@immutable
class CountdownUnit {
  const CountdownUnit({required this.digits, required this.label})
    : assert(digits != '' && label != '');
  final String digits, label;
}

/// L2 Master Timer (FIG-063, set `21032:113452`; EN `20119:704`, FA
/// `21032:113410`), shown on the Home and Mission quest cards (D-426). One
/// plate per digit, units separated by two dots, centered as a group. The
/// caller formats the remaining time from a server deadline (D-102).
class Countdown extends StatelessWidget {
  const Countdown({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required this.units,
    required this.semanticLabel,
  }) : assert(units.length > 0);

  /// Identity contract v1.1 identifier.
  final String elementId;

  /// Optional route identity scope override.
  final UiRuntimeLocator? runtimeLocator;

  final List<CountdownUnit> units;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final value = HomeRoles.countdownValue.resolve(context);
    final surface = HomeRoles.countdownSurface.resolve(context);
    final digitStyle = HomeText.countdownDigit.copyWith(color: value);
    final labelStyle = HomeText.countdownLabel.copyWith(color: value);
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final digitWidth = _digitBoxWidth(scaler.scale(digitStyle.fontSize!));
    final separatorWidth =
        HomeTokens.countdownGap * 2 + HomeTokens.countdownDot;
    final labelPainter = TextPainter(
      textDirection: direction,
      textScaler: scaler,
      locale: Localizations.maybeLocaleOf(context),
    );
    var rowWidth = separatorWidth * (units.length - 1);
    final unitWidgets = <Widget>[];
    for (final unit in units) {
      final digits = unit.digits.characters;
      labelPainter.text = TextSpan(text: unit.label, style: labelStyle);
      labelPainter.layout();
      rowWidth += math.max(
        digits.length * digitWidth +
            (digits.length - 1) * HomeTokens.countdownDigitGap,
        labelPainter.width + HomeTokens.countdownLabelPadHorizontal * 2,
      );
      unitWidgets.add(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              // PHYSICAL: clock digits read in fixed order in both directions.
              textDirection: TextDirection.ltr,
              children: [
                for (final (index, digit) in digits.indexed) ...[
                  if (index > 0)
                    const SizedBox(width: HomeTokens.countdownDigitGap),
                  RepaintBoundary(
                    child: _FlipDigit(
                      digit: digit,
                      style: digitStyle,
                      value: value,
                      surface: surface,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: HomeTokens.countdownUnitGap),
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: HomeTokens.countdownLabelPadHorizontal,
              ),
              child: Text(
                unit.label,
                textAlign: TextAlign.center,
                style: labelStyle,
              ),
            ),
          ],
        ),
      );
    }
    labelPainter.dispose();
    final persian = Localizations.maybeLocaleOf(context)?.languageCode == 'fa';
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'timer.countdown',
      structureRef: 'timer.countdown',
      fileKey: DesignSource.masterFileKey,
      variantId: persian ? '21032:113410' : '20119:704',
      componentSetId: '21032:113452',
      rawSetName: 'Timer',
      rawVariantName: 'Language=${persian ? 'FA' : 'EN'}',
      variants: {'units': units.length.toString()},
      declared: const {},
      resolved: const {},
      child: Semantics(
        container: true,
        excludeSemantics: true,
        label: semanticLabel,
        child: Center(
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (rowWidth > constraints.maxWidth) {
                return Wrap(
                  // PHYSICAL: Master Timer FA 21032:113410 keeps Day…Second
                  // left to right, like a clock, in both languages (D-426).
                  textDirection: TextDirection.ltr,
                  alignment: WrapAlignment.center,
                  spacing: separatorWidth,
                  runSpacing: HomeTokens.countdownGap,
                  children: unitWidgets,
                );
              }
              return IntrinsicHeight(
                child: Row(
                  // PHYSICAL: Master Timer FA 21032:113410 keeps Day…Second
                  // left to right, like a clock, in both languages (D-426).
                  textDirection: TextDirection.ltr,
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (index, unit) in unitWidgets.indexed) ...[
                      if (index > 0) ...[
                        const SizedBox(width: HomeTokens.countdownGap),
                        _Dots(color: value),
                        const SizedBox(width: HomeTokens.countdownGap),
                      ],
                      unit,
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

double _digitBoxWidth(double scaledFontSize) =>
    math.max(HomeTokens.countdownDigitWidth, scaledFontSize);

class _Dots extends StatelessWidget {
  const _Dots({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    final dot = DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: const SizedBox.square(dimension: HomeTokens.countdownDot),
    );
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        bottom: HomeTokens.countdownDotInsetBottom,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          dot,
          // Master Timer 20119:704 divider gap is 4 (Home snapshot read 5).
          const SizedBox(height: HomeTokens.countdownDigitGap),
          dot,
        ],
      ),
    );
  }
}

/// Changed digits own their animation; neither the card nor other digits tick.
class _FlipDigit extends StatefulWidget {
  const _FlipDigit({
    required this.digit,
    required this.style,
    required this.value,
    required this.surface,
  });
  final String digit;
  final TextStyle style;
  final Color value, surface;
  @override
  State<_FlipDigit> createState() => _FlipDigitState();
}

class _FlipDigitState extends State<_FlipDigit>
    with SingleTickerProviderStateMixin {
  late String _old = widget.digit;
  late final _clock = AnimationController(
    vsync: this,
    duration: ShopMotion.duration(
      ShopMetrics.missionFlapTopMs + ShopMetrics.missionFlapBottomMs,
    ),
    value: 1,
  );
  @override
  void didUpdateWidget(_FlipDigit oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.digit == widget.digit) return;
    _old = oldWidget.digit;
    if (MediaQuery.disableAnimationsOf(context)) {
      _clock.value = 1;
    } else {
      _clock.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fontSize = MediaQuery.textScalerOf(context)
        .scale(widget.style.fontSize!);
    final height =
        fontSize * widget.style.height! + HomeTokens.countdownDigitPadding * 2;
    final width = _digitBoxWidth(fontSize);
    Widget half(String digit, bool top, {double brightness = 1}) =>
        ColorFiltered(
          colorFilter: ColorFilter.matrix([
            brightness,
            0,
            0,
            0,
            0,
            0,
            brightness,
            0,
            0,
            0,
            0,
            0,
            brightness,
            0,
            0,
            0,
            0,
            0,
            1,
            0,
          ]),
          child: SizedBox(
            width: width,
            height: height / 2,
            child: ClipRect(
              child: OverflowBox(
                alignment: top ? Alignment.topCenter : Alignment.bottomCenter,
                minHeight: height,
                maxHeight: height,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: widget.surface,
                    borderRadius: BorderRadiusDirectional.all(
                      Radius.circular(HomeTokens.countdownDigitRadius),
                    ),
                  ),
                  child: SizedBox(
                    width: width,
                    height: height,
                    child: Center(child: Text(digit, style: widget.style)),
                  ),
                ),
              ),
            ),
          ),
        );
    return SizedBox(
      width: width,
      height: height,
      child: AnimatedBuilder(
        animation: _clock,
        builder: (context, _) {
          if (_clock.isCompleted) {
            return DecoratedBox(
              decoration: BoxDecoration(
                color: widget.surface,
                borderRadius: BorderRadiusDirectional.all(
                  Radius.circular(HomeTokens.countdownDigitRadius),
                ),
              ),
              child: Center(child: Text(widget.digit, style: widget.style)),
            );
          }
          final ms =
              _clock.value *
              (ShopMetrics.missionFlapTopMs + ShopMetrics.missionFlapBottomMs);
          final top = ShopMotion.flapTop.transform(
            (ms / ShopMetrics.missionFlapTopMs).clamp(0.0, 1.0),
          );
          final bottom = ShopMotion.flapBottom.transform(
            ((ms - ShopMetrics.missionFlapTopMs) /
                    ShopMetrics.missionFlapBottomMs)
                .clamp(0.0, 1.0),
          );
          return Stack(
            children: [
              PositionedDirectional(
                top: 0,
                start: 0,
                child: half(widget.digit, true),
              ),
              PositionedDirectional(
                bottom: 0,
                start: 0,
                child: half(_old, false),
              ),
              if (ms < ShopMetrics.missionFlapTopMs)
                PositionedDirectional(
                  top: 0,
                  start: 0,
                  child: Transform(
                    alignment: Alignment.bottomCenter,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, ShopMetrics.missionPerspective)
                      ..rotateX(-math.pi / 2 * top),
                    child: half(
                      _old,
                      true,
                      brightness: 1 - ShopMetrics.missionFlapDark * top,
                    ),
                  ),
                ),
              if (ms >= ShopMetrics.missionFlapTopMs)
                PositionedDirectional(
                  bottom: 0,
                  start: 0,
                  child: Transform(
                    alignment: Alignment.topCenter,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, ShopMetrics.missionPerspective)
                      ..rotateX(math.pi / 2 * (1 - bottom)),
                    child: half(
                      widget.digit,
                      false,
                      brightness:
                          1 + ShopMetrics.missionFlapLight * (1 - bottom),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
