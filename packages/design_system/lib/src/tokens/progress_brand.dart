import 'package:flutter/painting.dart';

/// Master (7P9rKyX2Qketzjwwah4peT) Progress Bar set 19882:62 + style
/// `Gradient/Brand`. Hand-written token (P4/FAM-04): the games-components
/// generator that owns ProgressBarTokens is locked by another change.
abstract final class ProgressBrandTokens {
  /// Master track and fill height (frames 306x6).
  static const double height = 6;

  /// Master Gradient/Brand stops, left to right: Action/Accent, a purple
  /// that has no palette primitive, Rose/500 at the 50% stop.
  static const List<Color> gradientColors = [
    Color(0xFF00A6F4),
    Color(0xFF8A38F5),
    Color(0xFFFF2056),
  ];
  static const List<double> gradientStops = [0, 0.5, 1];

  /// Master Value axis: 0..100 in steps of 5.
  static const int valueStep = 5;

  /// Node ids of `Value=N, Language=…` inside set 19882:62.
  static String variantId({required int percent, required bool persian}) {
    final k = (percent.clamp(0, 100) / valueStep).round();
    return persian ? '21032:${113453 + 2 * k}' : '19882:${20 + 2 * k}';
  }

  static const String setId = '19882:62';
}
