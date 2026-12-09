// Generates Mission motion tokens from design/engineering/mission_motion.json (D-198).
import 'dart:convert';
import 'dart:io';

void main() {
  const source = 'design/engineering/mission_motion.json';
  final data =
      jsonDecode(File(source).readAsStringSync()) as Map<String, dynamic>;
  if (data['decisionId'] != 'D-198') {
    throw StateError('Mission motion must cite D-198');
  }
  final confetti = data['confetti'] as Map<String, dynamic>;
  final side = confetti['sideCount'] as int;
  final top = confetti['topCount'] as int;
  final colors = (confetti['colors'] as List).cast<String>();
  if (colors.length != 7) {
    throw StateError('The line 7029 palette has 7 colors');
  }
  final curve = (data['dialogCurve'] as List).cast<num>();
  final text =
      '''
// GENERATED – do not edit
// Source: $source. Origin: HTML prototype, NOT Figma (${data['decisionId']}).
// Snapshot: engineering file (D-198)
// Layer: L2 (lib/shared)
import 'package:flutter/animation.dart';

abstract final class MissionMotion {
  static const pageSlide = Duration(milliseconds: ${data['pageSlideMilliseconds']});
  static const gamesTabCrossfade = Duration(milliseconds: ${data['gamesTabCrossfadeMilliseconds']});
  static const gamesPageEnter = Duration(milliseconds: ${data['gamesPageEnterMilliseconds']});
  static const sheetEnter = Duration(milliseconds: ${data['sheetEnterMilliseconds']});
  static const sheetExit = Duration(milliseconds: ${data['sheetExitMilliseconds']});
  static const dialogEnter = Duration(milliseconds: ${data['dialogEnterMilliseconds']});
  static const dialogExit = Duration(milliseconds: ${data['dialogExitMilliseconds']});
  static const dialogScaleFrom = ${data['dialogScaleFrom']};
  static const dialogRise = ${data['dialogRisePixels']}.0;
  static const dialogCurve = Cubic(${curve.join(', ')});
  static const dialogMaxWidth = ${data['dialogMaxWidth']}.0;
  static const dialogRadius = ${data['dialogRadius']}.0;
  static const dialogPaddingTop = ${data['dialogPaddingTop']}.0;
  static const dialogPaddingHorizontal = ${data['dialogPaddingHorizontal']}.0;
  static const dialogPaddingBottom = ${data['dialogPaddingBottom']}.0;
  static const dialogGap = ${data['dialogGap']}.0;
  static const toastRise = Duration(milliseconds: ${data['toastRiseMilliseconds']});
  static const toastHold = Duration(milliseconds: ${data['toastHoldMilliseconds']});
  static const toastFade = Duration(milliseconds: ${data['toastFadeMilliseconds']});
  static const toastRisePixels = ${data['toastRisePixels']}.0;
  static const toastHorizontalInset = ${data['toastHorizontalInset']}.0;
  static const toastBottomInset = ${data['toastBottomInset']}.0;
  static const toastGap = ${data['toastGap']}.0;
  static const toastPaddingHorizontal = ${data['toastPaddingHorizontal']}.0;
  static const toastPaddingVertical = ${data['toastPaddingVertical']}.0;
  static const toastRadius = ${data['toastRadius']}.0;
  static const confettiSideCount = $side;
  static const confettiTopCount = $top;
  static const confettiParticleCount = ${side * 2 + top};
  static const confettiDuration = Duration(milliseconds: ${confetti['durationMilliseconds']});
  static const confettiFade = Duration(milliseconds: ${confetti['fadeMilliseconds']});
  static const confettiCullMargin = ${confetti['cullMarginPixels']}.0;
  static const confettiSideOriginY = ${confetti['sideOriginY']};
  static const confettiTopOriginY = ${confetti['topOriginY']};
  static const confettiAngleBase = ${confetti['angleBaseDegrees']}.0;
  static const confettiAngleSpreadMin = ${confetti['angleSpreadMinDegrees']}.0;
  static const confettiAngleSpreadRandom = ${confetti['angleSpreadRandomDegrees']}.0;
  static const confettiSpeedMin = ${confetti['speedMin']}.0;
  static const confettiSpeedRandom = ${confetti['speedRandom']}.0;
  static const confettiTopScaleX = ${confetti['topVelocityScaleX']};
  static const confettiTopScaleY = ${confetti['topVelocityScaleY']};
  static const confettiGravity = ${confetti['gravity']};
  static const confettiMaxFallBase = ${confetti['maxFallBase']};
  static const confettiMaxFallHeightScale = ${confetti['maxFallHeightScale']};
  static const confettiDrag = ${confetti['drag']};
  static const confettiSway = ${confetti['swayAmplitude']};
  static const confettiWidthMin = ${confetti['widthMin']}.0;
  static const confettiWidthRandom = ${confetti['widthRandom']}.0;
  static const confettiHeightMin = ${confetti['heightMin']}.0;
  static const confettiHeightRandom = ${confetti['heightRandom']}.0;
  static const confettiSpinRandom = ${confetti['spinRandom']};
  static const confettiFlipSpeedMin = ${confetti['flipSpeedMin']};
  static const confettiFlipSpeedRandom = ${confetti['flipSpeedRandom']};
  static const confettiRoundChance = ${confetti['roundChance']};
  static const confettiFlipScale = ${confetti['flipScale']};
  static const confettiFlipScaleFloor = ${confetti['flipScaleFloor']};
  static const confettiRoundRadiusScale = ${confetti['roundRadiusScale']};
  static const confettiColors = <Color>[
    ${colors.map(_color).join(',\n    ')},
  ];
}
''';
  File('lib/shared/tokens/generated/mission_motion.g.dart')
      .writeAsStringSync(text);
  final dialog =
      '''
// GENERATED – do not edit
// Source: $source. Origin: HTML prototype, NOT Figma (${data['decisionId']}).
// Snapshot: engineering file; values identical to MissionMotion dialog values (ADR-DS-03).
// Layer: component (L1)
import 'package:flutter/animation.dart';

abstract final class DialogTokens {
  static const enter = Duration(milliseconds: ${data['dialogEnterMilliseconds']});
  static const exit = Duration(milliseconds: ${data['dialogExitMilliseconds']});
  static const scaleFrom = ${data['dialogScaleFrom']};
  static const rise = ${data['dialogRisePixels']}.0;
  static const curve = Cubic(${curve.join(', ')});
  static const maxWidth = ${data['dialogMaxWidth']}.0;
  static const radius = ${data['dialogRadius']}.0;
  static const paddingTop = ${data['dialogPaddingTop']}.0;
  static const paddingHorizontal = ${data['dialogPaddingHorizontal']}.0;
  static const paddingBottom = ${data['dialogPaddingBottom']}.0;
  static const gap = ${data['dialogGap']}.0;
}
''';
  final dir = Directory(
    'packages/design_system/lib/src/tokens/generated/components',
  )..createSync(recursive: true);
  File('${dir.path}/dialog_tokens.g.dart').writeAsStringSync(dialog);
}

String _color(String hex) {
  final raw = hex.replaceFirst('#', '');
  return 'Color(0xFF${raw.toUpperCase()})';
}
