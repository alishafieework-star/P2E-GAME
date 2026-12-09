import 'package:flutter/widgets.dart';

import '../../identity/element_identity.dart';
import '../../identity/generated/design_source.g.dart';
import '../../theme/themed_role.dart';

/// Master Divider (FIG-052, node 20246:140050): a 1px list divider that fills
/// the available width in `Outline/Variant`. It is decorative and has no
/// variants; the labeled "or" divider of Auth stays a feature wrapper (D-067).
class AppDivider extends StatelessWidget {
  const AppDivider({super.key, required this.elementId, this.runtimeLocator});

  /// Identity contract v1.1 identifier.
  final String elementId;

  /// Optional route identity scope override.
  final UiRuntimeLocator? runtimeLocator;

  /// Master line height.
  static const double thickness = 1;

  static const _line = ThemedRole(
    dark: 'Outline/Variant',
    light: 'Outline/Variant',
  );

  @override
  Widget build(BuildContext context) {
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'divider.base',
      structureRef: 'divider.base',
      fileKey: DesignSource.masterFileKey,
      variantId: '20246:140050',
      componentSetId: null,
      rawSetName: 'Divider',
      rawVariantName: 'Divider',
      variants: const {},
      declared: const {},
      resolved: const {'role': 'Outline/Variant'},
      status: 'final',
      child: ExcludeSemantics(
        child: SizedBox(
          key: const ValueKey('divider-line'),
          height: thickness,
          width: double.infinity,
          child: ColoredBox(color: _line.resolve(context)),
        ),
      ),
    );
  }
}
