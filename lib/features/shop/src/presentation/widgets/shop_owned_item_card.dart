import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/tokens/shop_card_tokens.dart';

import 'shop_artwork_image.dart';
import 'shop_identity.dart';
import 'shop_physical_content.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Master Inventory Item Status axis (`20366:802`, D-421).
enum ShopOwnedItemTone { onway, active, expiring, used, expired, activated }

/// Master Inventory Item Item axis: it sets the Tile colour.
enum ShopOwnedItemKind { prize, voucher, discount, package }

/// Owned inventory row: Master Inventory Item `20366:802` (D-421). Tile,
/// title, server meta line, status badge with an optional note, and a chevron
/// when the row opens a detail. Used and Expired dim the title.
class ShopOwnedItemCard extends StatelessWidget {
  const ShopOwnedItemCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.tone,
    required this.icon,
    this.kind = ShopOwnedItemKind.prize,
    this.note,
    this.image,
    this.onPressed,
  });

  /// [subtitle] is the Master Meta line ("Type · Detail"), display-ready.
  final String title, subtitle, status;
  final String? note;
  final ShopOwnedItemTone tone;
  final ShopOwnedItemKind kind;
  final AppIcon icon;
  final ImageProvider? image;
  final VoidCallback? onPressed;

  BadgeTone get _badgeTone => switch (tone) {
    ShopOwnedItemTone.onway => BadgeTone.primary,
    ShopOwnedItemTone.active ||
    ShopOwnedItemTone.activated => BadgeTone.success,
    ShopOwnedItemTone.expiring => BadgeTone.warning,
    ShopOwnedItemTone.expired => BadgeTone.error,
    ShopOwnedItemTone.used => BadgeTone.neutral,
  };

  /// The supplied physical-flow status artwork (D-188). Master's Used glyph
  /// has no source export here, so Used shows the label only (D-421).
  ShopPhysicalArtwork? get _statusArtwork => switch (tone) {
    ShopOwnedItemTone.onway => ShopPhysicalArtwork.onway,
    ShopOwnedItemTone.active ||
    ShopOwnedItemTone.activated => ShopPhysicalArtwork.active,
    ShopOwnedItemTone.expiring => ShopPhysicalArtwork.expiring,
    ShopOwnedItemTone.expired => ShopPhysicalArtwork.rejected,
    ShopOwnedItemTone.used => null,
  };

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final tileFill = switch (kind) {
      ShopOwnedItemKind.prize => ShopRoles.surfaceHigh.resolve(context),
      ShopOwnedItemKind.voucher => roles.color('Container/Cyan'),
      ShopOwnedItemKind.discount => roles.color('Countainer/Pink'),
      ShopOwnedItemKind.package => roles.color('Countainer/Emerald'),
    };
    // Master tints the monochrome tile glyph with the kind's On Container role
    // (D-023: only monochrome artwork may be tinted).
    final tileInk = switch (kind) {
      ShopOwnedItemKind.prize => null,
      ShopOwnedItemKind.voucher => roles.color('On Container/Cyan'),
      ShopOwnedItemKind.discount => roles.color('On Container/Pink'),
      ShopOwnedItemKind.package => roles.color('On Container/Emerald'),
    };
    final dim =
        tone == ShopOwnedItemTone.used || tone == ShopOwnedItemTone.expired;
    final variant = ShopRoles.variant.resolve(context);
    final artwork = _statusArtwork;
    final tile = SizedBox.square(
      dimension: ShopInventoryItemTokens.tile,
      child: ClipRRect(
        borderRadius: BorderRadiusDirectional.all(
          Radius.circular(ShopInventoryItemTokens.tileRadius),
        ),
        child: ColoredBox(
          color: tileFill,
          child: image != null
              ? ShopArtworkImage(
                  image: ResizeImage.resizeIfNeeded(
                    (ShopInventoryItemTokens.tile *
                            MediaQuery.devicePixelRatioOf(context))
                        .ceil(),
                    null,
                    image!,
                  ),
                  fit: BoxFit.cover,
                )
              : Center(
                  child: SizedBox.square(
                    dimension: ShopInventoryItemTokens.tileIcon,
                    child: tileInk == null
                        ? icon
                        : ColorFiltered(
                            colorFilter: ColorFilter.mode(
                              tileInk,
                              BlendMode.srcIn,
                            ),
                            child: icon,
                          ),
                  ),
                ),
        ),
      ),
    );
    final body = DecoratedBox(
      decoration: shopSurface(context, radius: ShopInventoryItemTokens.radius),
      child: Padding(
        padding: EdgeInsetsDirectional.all(ShopInventoryItemTokens.padding),
        child: Row(
          children: [
            tile,
            SizedBox(width: ShopInventoryItemTokens.gap),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ShopText.title.copyWith(
                      color: (dim ? ShopRoles.onSurface : ShopRoles.emphasis)
                          .resolve(context),
                    ),
                  ),
                  SizedBox(height: ShopInventoryItemTokens.contentGap),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ShopText.bodyRegular.copyWith(color: variant),
                  ),
                  SizedBox(height: ShopInventoryItemTokens.contentGap),
                  Row(
                    children: [
                      Flexible(
                        child: AppBadge(
                          elementId: 'shop.inventory.status',
                          label: status,
                          size: BadgeSize.large,
                          appearance: BadgeAppearance.tonal,
                          tone: _badgeTone,
                          iconMode: artwork == null
                              ? BadgeIconMode.none
                              : BadgeIconMode.fill,
                          icon: artwork == null
                              ? null
                              : ShopPhysicalIcon(artwork),
                        ),
                      ),
                      if (note != null) ...[
                        SizedBox(width: ShopInventoryItemTokens.statusGap),
                        Expanded(
                          child: Text(
                            note!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ShopText.physicalInventoryNote.copyWith(
                              color: variant,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            if (onPressed != null) ...[
              SizedBox(width: ShopInventoryItemTokens.gap),
              AssetAppIcon(
                AppIconId.chevronRight,
                size: ShopInventoryItemTokens.chevron,
                color: variant,
              ),
            ],
          ],
        ),
      ),
    );
    if (onPressed == null) return body;
    return PressAction(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusDirectional.all(
            Radius.circular(ShopInventoryItemTokens.radius),
          ),
        ),
      ),
      child: body,
    );
  }
}
