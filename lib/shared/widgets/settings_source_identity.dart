import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

/// Source identity for shared Settings/Legal v2 compositions, without personal content.
Widget accountInstanceIdentity(
  BuildContext context, {
  required String elementId,
  required String componentId,
  required String sourceNode,
  String? sourcePath,
  required String rawName,
  Map<String, String> variants = const {},
  required Widget child,
}) {
  assert(
    Theme.of(context).brightness == Brightness.dark,
    'D-231: Settings Light awaits design.',
  );
  return ElementIdentity(
    elementId: elementId,
    runtimeLocator: UiIdentityScope.resolve(context),
    componentId: componentId,
    structureRef: componentId,
    fileKey: DesignSource.legacyGamesFileKey,
    variantId: sourceNode,
    componentSetId: null,
    rawSetName: rawName,
    rawVariantName: rawName,
    variants: variants,
    declared: const {},
    resolved: {
      'scope': 'Dark instance; master axes not certified',
      'sourcePath': ?sourcePath,
    },
    child: child,
  );
}
