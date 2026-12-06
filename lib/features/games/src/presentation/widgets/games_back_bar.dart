import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

class GamesBackBar extends StatelessWidget {
  const GamesBackBar({
    super.key,
    required this.elementId,
    required this.backLabel,
    required this.helpLabel,
    required this.onBack,
    this.trailingArtwork,
  });

  final String elementId;
  final String backLabel;
  final String helpLabel;
  final VoidCallback onBack;
  final AppIcon? trailingArtwork;

  @override
  Widget build(BuildContext context) {
    // D-175: defer the missing Back Light variant until Figma supplies it.
    if (AppBarSpec.lookup(AppBarCategory.back, Theme.of(context).brightness) ==
        null) {
      return const SizedBox.shrink();
    }
    return AppBarContent(
      elementId: elementId,
      configuration: BackAppBar(
        back: AppBarAction(label: backLabel, onPressed: onBack),
        help: AppBarAction(label: helpLabel, onPressed: null),
        trailingArtwork: trailingArtwork,
      ),
    );
  }
}
