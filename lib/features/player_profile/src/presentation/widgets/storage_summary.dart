import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';

import 'storage_usage_ring.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _T = SettingsProfileInstanceText;

class StorageSummary extends StatelessWidget {
  const StorageSummary({
    super.key,
    required this.values,
    required this.amount,
    required this.unit,
    required this.title,
    required this.capacityNote,
    this.phoneFraction,
  });
  final StorageRingValues? values;
  final String amount, unit, title, capacityNote;
  final double? phoneFraction;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Brightness.dark);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final center = SizedBox(
      width: _M.storageRingSize * _M.storageRingInnerRatio,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              amount,
              style: _T
                  .storageTotal(persian: persian)
                  .copyWith(color: roles.onSurfaceEmphasis),
            ),
            if (unit.isNotEmpty)
              Text(
                unit,
                style: _T
                    .storageDetail(persian: persian)
                    .copyWith(color: roles.onSurfaceMuted),
              ),
          ],
        ),
      ),
    );
    return accountInstanceIdentity(
      context,
      elementId: 'account.storage.summary',
      componentId: 'account.storage-summary',
      sourceNode: '23168:228105',
      rawName: 'Chart',
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          vertical: _M.storageChartPaddingBlock,
          horizontal: _M.invitePageInline,
        ),
        child: Column(
          spacing: _M.storageChartGap,
          children: [
            Stack(
              alignment: AlignmentDirectional.center,
              children: [
                // Keep the same controller mounted through unavailable data so
                // Retry never replays a completed first-entry animation.
                StorageUsageRing(values: values),
                // The ring is decorative; the real total/unit remain readable
                // by assistive technology outside its ExcludeSemantics scope.
                center,
              ],
            ),
            const SizedBox(height: _M.storageChartGap),
            Text(
              title,
              textAlign: TextAlign.center,
              style: _T
                  .storageTitle(persian: persian)
                  .copyWith(color: roles.onSurfaceEmphasis),
            ),
            Text(
              capacityNote,
              textAlign: TextAlign.center,
              style: _T
                  .storageDetail(persian: persian)
                  .copyWith(color: roles.onSurfaceMuted),
            ),
            if (phoneFraction case final fraction?)
              SizedBox(
                width: _M.storagePhoneBarWidth,
                height: _M.storagePhoneBarHeight,
                child: ClipRRect(
                  borderRadius: BorderRadiusDirectional.circular(
                    _M.storagePhoneBarRadius,
                  ),
                  child: ColoredBox(
                    color: roles.surfaceContainerHighest,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FractionallySizedBox(
                        widthFactor: fraction.clamp(0.0, 1.0),
                        child: const ColoredBox(
                          color: SettingsAccountInstanceColors.primary,
                          child: SizedBox.expand(),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            else
              const SizedBox(height: _M.storagePhoneBarHeight),
          ],
        ),
      ),
    );
  }
}
