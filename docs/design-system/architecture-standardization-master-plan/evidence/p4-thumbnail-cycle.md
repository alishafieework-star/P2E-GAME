# P4 / FAM-08 Thumbnail cycle (2026-12-07)

Figma Master `7P9rKyX2Qketzjwwah4peT` read-only (get_metadata, get_design_context, get_variable_defs). No PNG download.

## Master
- Thumbnail FIG-062 (set 20119:661): `Type=Image|Icon` x `Language=EN|FA`, 46x46, radius 10.
  - Image: cover-fit picture.
  - Icon: `Container/Emerald` (#a1f2dc) tile, 20px glyph in `On Container/Emerald` (#005143 = palette Primary/Emerald), centered. The icon is a swappable slot.
- Media Thumbnail FIG-019 (16432:9017): 370x200 dashed placeholder frame (Image with label, Video with play). It is a design placeholder, not a product widget: no component built.

## Change (CREATE, CR-03)
- New `AppThumbnail` (L1, `components/media/app_thumbnail.dart`, exported): `.image(ImageProvider, semanticLabel)` and `.icon(AppIcon)`; 46x46, radius 10, Master identity per type and language (EN 20119:656/658, FA 21032:113383/113385), final.
- Image comes from the caller (server-driven, no fetching in the DS). Failed decode shows the `Surface Container/Base` fill: PROVISIONAL, Master has no error state.
- Registered as IMP-ADD in `implementations-added.json`; `components.json` rebuilt (256).
- Tests `app_thumbnail_test.dart` (5): size, radius, cover fit, Container/Emerald fill, 20px slot, EN/FA identity, error placeholder.

## Parallels (not migrated)
GameMediaTile (Games, wrapper candidate), ShopPhysicalMedia and ShopPrizeMediaSlider (carousels), mission/game thumbnails inside Mission and Games rows live in files modified by another agent or have bespoke shapes. Migrating them would change appearance (OD-03); proposal only.

## Open
- Light variant of Container/Emerald is not captured in Master; the skin's role is used.
- FA frames have no visual difference from EN in Master (same 46x46).
