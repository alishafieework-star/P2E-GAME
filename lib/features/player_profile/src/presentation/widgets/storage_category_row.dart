import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'storage_usage_ring.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _T = SettingsProfileInstanceText;

class StorageCategoryRow extends StatelessWidget {
  const StorageCategoryRow({
    super.key,
    required this.slice,
    required this.label,
    required this.share,
    required this.sizeLabel,
    required this.selected,
    required this.onPressed,
  });
  final StorageRingSlice slice;
  final String label, share, sizeLabel;
  final bool selected;
  final VoidCallback? onPressed;

  String get id => switch (slice) {
    StorageRingSlice.gamesData => 'games-data',
    StorageRingSlice.reelsAndVideos => 'reels-and-videos',
    _ => slice.name,
  };

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Brightness.dark);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: 'account.storage.category.$id',
      componentId: 'account.storage-category',
      sourceNode:
          '23168:${switch (slice) {
            StorageRingSlice.gamesData => 228122,
            StorageRingSlice.reelsAndVideos => 228130,
            StorageRingSlice.images => 228138,
            StorageRingSlice.cache => 228146,
            StorageRingSlice.other => 228154,
          }}',
      rawName: 'Row · Storage category',
      child: Semantics(
        checked: selected,
        enabled: onPressed != null,
        label: [label, share, sizeLabel].where((s) => s.isNotEmpty).join(', '),
        onTap: onPressed,
        child: ExcludeSemantics(
          child: PressAction(
            onPressed: onPressed,
            pressedScale: ButtonMotion.rowPressedScale,
            style: const ButtonStyle(
              padding: WidgetStatePropertyAll(EdgeInsets.zero),
              minimumSize: WidgetStatePropertyAll(Size.zero),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: _M.summaryMinimumHeight,
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: _M.preferencePaddingInline,
                  vertical: _M.preferencePaddingBlock,
                ),
                child: Row(
                  spacing: _M.preferenceGap,
                  children: [
                    Container(
                      width: _M.storageMarkExtent,
                      height: _M.storageMarkExtent,
                      alignment: AlignmentDirectional.center,
                      decoration: BoxDecoration(
                        color: selected ? slice.color : null,
                        border: selected
                            ? null
                            : Border.all(
                                color: roles.color('Outline/Base'),
                                width: _M.settingsChoiceBorder,
                              ),
                        borderRadius: BorderRadiusDirectional.circular(
                          _M.storageMarkRadius,
                        ),
                      ),
                      child: selected
                          ? const AccountSourceArtwork(
                              SettingsAccountArtwork.storageCheck,
                            )
                          : null,
                    ),
                    Expanded(
                      child: Wrap(
                        spacing: _M.storageChartGap,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            label,
                            style: _T
                                .summaryLabel(persian: persian)
                                .copyWith(color: roles.onSurfaceEmphasis),
                          ),
                          if (share.isNotEmpty)
                            Text(
                              share,
                              style: _T
                                  .storageShare(persian: persian)
                                  .copyWith(color: roles.onSurfaceMuted),
                            ),
                        ],
                      ),
                    ),
                    // Hugs its text so the label keeps the remaining width (Persian
                    // labels with a share would wrap in a 50/50 split).
                    Text(
                      sizeLabel,
                      textAlign: TextAlign.end,
                      style: _T
                          .storageDetail(persian: persian)
                          .copyWith(
                            color: SettingsAccountInstanceColors.primary,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
