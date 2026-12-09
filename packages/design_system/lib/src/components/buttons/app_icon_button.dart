import 'package:flutter/widgets.dart';

import '../../icons/app_icon.dart';
import '../../identity/element_identity.dart';
import 'app_button.dart';

/// Icon-only Button (FAM-02, CR-01). A thin facade over [AppButton] with
/// `family: icon`: it builds no appearance of its own, so geometry, paints,
/// states, press motion and the Master identity all come from the Icon Button
/// sets (FIG-007..009). It exists to make the two things an icon-only control
/// must never omit explicit: the accessible label and the Fill/Outline mode.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required this.semanticLabel,
    required this.icon,
    required this.onPressed,
    this.iconMode = ButtonIconMode.fill,
    this.size = AppButtonSize.medium,
    this.type = AppButtonType.filled,
    this.tone = AppButtonTone.source,
    this.loading = false,
    this.loadingSemanticsLabel,
  }) : assert(
         iconMode != ButtonIconMode.none,
         'An icon-only Button needs an explicit fill/outline icon mode',
       );

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;

  /// Required: an icon-only control has no visible label to fall back on.
  final String semanticLabel;
  final AppIcon icon;
  final VoidCallback? onPressed;
  final ButtonIconMode iconMode;
  final AppButtonSize size;
  final AppButtonType type;
  final AppButtonTone tone;
  final bool loading;
  final String? loadingSemanticsLabel;

  @override
  Widget build(BuildContext context) {
    assert(
      semanticLabel.trim().isNotEmpty,
      'AppIconButton requires a non-empty semanticLabel',
    );
    return AppButton(
      elementId: elementId,
      runtimeLocator: runtimeLocator,
      label: semanticLabel,
      family: AppButtonFamily.icon,
      size: size,
      type: type,
      tone: tone,
      icon: icon,
      iconMode: iconMode,
      onPressed: onPressed,
      loading: loading,
      loadingSemanticsLabel: loadingSemanticsLabel,
    );
  }
}
