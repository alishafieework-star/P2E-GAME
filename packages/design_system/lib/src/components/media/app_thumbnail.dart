import '../../theme/app_locale_profile.dart';

import 'package:flutter/widgets.dart';

import '../../icons/app_icon.dart';
import '../../identity/element_identity.dart';
import '../../identity/generated/design_source.g.dart';
import '../../theme/themed_role.dart';

/// Master Thumbnail `Type` axis (set 20119:661).
enum AppThumbnailType { image, icon }

/// Master Thumbnail (FIG-062): a 46x46 rounded tile that is either a cover
/// image or a centered 20px icon on `Container/Emerald`.
///
/// Image content comes from the caller (server-driven); the Design System
/// never fetches it. While an image fails to decode the tile shows the
/// `Surface Container/Base` fill (PROVISIONAL: Master draws no error state).
class AppThumbnail extends StatelessWidget {
  const AppThumbnail.image({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required ImageProvider this.image,
    this.semanticLabel,
  }) : type = AppThumbnailType.image,
       icon = null;

  const AppThumbnail.icon({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required AppIcon this.icon,
  }) : type = AppThumbnailType.icon,
       image = null,
       semanticLabel = null;

  /// Identity contract v1.1 identifier.
  final String elementId;

  /// Optional route identity scope override.
  final UiRuntimeLocator? runtimeLocator;
  final AppThumbnailType type;
  final ImageProvider? image;
  final AppIcon? icon;

  /// Accessible description of an image thumbnail; null keeps it decorative.
  final String? semanticLabel;

  /// Master frame (46x46), corner radius and icon slot.
  static const double extent = 46;
  static const double radius = 10;
  static const double iconExtent = 20;

  static const _iconFill = ThemedRole(
    dark: 'Countainer/Emerald',
    light: 'Countainer/Emerald',
  );
  static const _iconColor = ThemedRole(
    dark: 'Primary/Emerald',
    light: 'Primary/Emerald',
  );
  static const _placeholder = ThemedRole(
    dark: 'Surface Container/Base',
    light: 'Surface Container/Base',
  );

  @override
  Widget build(BuildContext context) {
    final persian = AppLocaleProfile.of(context).usesArabicScript;
    final isImage = type == AppThumbnailType.image;
    final lang = persian ? 'FA' : 'EN';
    final borderRadius = BorderRadiusDirectional.circular(radius);
    final Widget content = isImage
        ? Semantics(
            image: true,
            label: semanticLabel,
            excludeSemantics: semanticLabel == null,
            child: Image(
              image: image!,
              fit: BoxFit.cover,
              width: extent,
              height: extent,
              excludeFromSemantics: true,
              errorBuilder: (context, _, _) => ColoredBox(
                key: const ValueKey('thumbnail-placeholder'),
                color: _placeholder.resolve(context),
              ),
            ),
          )
        : ExcludeSemantics(
            child: ColoredBox(
              key: const ValueKey('thumbnail-icon-fill'),
              color: _iconFill.resolve(context),
              child: Center(
                child: SizedBox(
                  key: const ValueKey('thumbnail-icon-slot'),
                  width: iconExtent,
                  height: iconExtent,
                  child: IconTheme.merge(
                    data: IconThemeData(
                      size: iconExtent,
                      color: _iconColor.resolve(context),
                    ),
                    child: icon!.forControl(AppIconStyle.fill),
                  ),
                ),
              ),
            ),
          );
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'thumbnail.base',
      structureRef: 'thumbnail.base',
      fileKey: DesignSource.masterFileKey,
      variantId: switch ((isImage, persian)) {
        (true, false) => '20119:656',
        (false, false) => '20119:658',
        (true, true) => '21032:113383',
        (false, true) => '21032:113385',
      },
      componentSetId: '20119:661',
      rawSetName: 'Thumbnail',
      rawVariantName: 'Type=${isImage ? 'Image' : 'Icon'}, Language=$lang',
      variants: {'type': type.name},
      declared: {'iconId': icon?.iconId, 'semanticLabel': semanticLabel},
      resolved: {'size': extent, 'radius': radius},
      status: 'final',
      child: SizedBox(
        key: const ValueKey('thumbnail-frame'),
        width: extent,
        height: extent,
        child: ClipRRect(borderRadius: borderRadius, child: content),
      ),
    );
  }
}
