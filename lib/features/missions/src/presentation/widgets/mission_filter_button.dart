import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Source-sized filter entry, shared by Mission category headers.
class MissionFilterButton extends StatelessWidget {
  const MissionFilterButton({
    super.key,
    required this.elementId,
    required this.label,
    this.onPressed,
  });
  final String elementId, label;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => AppButton(
    elementId: elementId,
    label: label,
    size: AppButtonSize.small,
    type: AppButtonType.tonal,
    icon: const MissionFilterArtwork(),
    iconMode: ButtonIconMode.fill,
    onPressed: onPressed,
  );
}

class MissionFilterArtwork extends AppIcon {
  const MissionFilterArtwork({super.key});
  @override
  String get iconId => 'source.mission-filter';
  @override
  AppIcon withStyle(AppIconStyle style) => this;
  @override
  AppIcon forControl(AppIconStyle style) => this;
  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/images/missions/filter.svg',
    excludeFromSemantics: true,
  );
}
