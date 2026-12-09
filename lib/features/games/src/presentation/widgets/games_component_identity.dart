import 'package:flutter/widgets.dart';
import 'package:p2e_design_system/design_system.dart';

/// Source-linked identity for the detached Games frames.
Widget gamesComponentIdentity(
  BuildContext context, {
  required String elementId,
  required String componentId,
  required String sourceNode,
  required String sourceName,
  required Widget child,
  UiRuntimeLocator? locator,
  Map<String, String> variants = const {},
}) => ElementIdentity(
  elementId: elementId,
  runtimeLocator: UiIdentityScope.resolve(context, override: locator),
  componentId: componentId,
  structureRef: componentId,
  fileKey: DesignSource.legacyGamesFileKey,
  variantId: sourceNode,
  componentSetId: null,
  rawSetName: sourceName,
  rawVariantName: sourceName,
  variants: variants,
  resolved: const {},
  declared: const {},
  child: child,
);
