import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../../shared/widgets/settings_choice_mark.dart';
import '../../../../../shared/widgets/settings_source_identity.dart';
import '../../../../../shared/widgets/settings_source_artwork.dart';

/// Source Choice Row usage; display data and availability come from its caller.
class ShopDeliveryRecipient extends StatelessWidget {
  const ShopDeliveryRecipient({
    super.key,
    required this.self,
    required this.title,
    required this.detail,
    required this.verifiedLabel,
    this.onPressed,
  });
  final bool self;
  final String title, detail, verifiedLabel;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness),
        persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: self ? 'shop.delivery.me' : 'shop.delivery.other',
      componentId: 'shop.delivery-recipient',
      sourceNode: self ? '23168:218201' : '23168:218202',
      rawName: 'Choice Row',
      variants: {
        'selected': self.toString(),
        'enabled': (onPressed != null).toString(),
      },
      child: Semantics(
        button: true,
        selected: self,
        enabled: onPressed != null,
        child: PressAction(
          onPressed: onPressed,
          style: const ButtonStyle(
            minimumSize: WidgetStatePropertyAll(Size.zero),
            padding: WidgetStatePropertyAll(EdgeInsetsDirectional.zero),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: roles.surfaceContainerHigh,
              borderRadius: BorderRadiusDirectional.circular(
                SettingsProfileInstanceMetrics.bioInputRadius,
              ),
              border: self
                  ? Border.all(
                      color: SettingsAccountInstanceColors.primary,
                      width: SettingsProfileInstanceMetrics.bioInputBorder,
                    )
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(
                SettingsProfileInstanceMetrics.sectionPadding,
              ),
              child: Row(
                spacing: SettingsProfileInstanceMetrics.bioGap,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: roles.surfaceContainerHighest,
                      borderRadius: BorderRadiusDirectional.circular(
                        SettingsProfileInstanceMetrics.passwordOptionIconRadius,
                      ),
                    ),
                    child: SizedBox(
                      width:
                          SettingsProfileInstanceMetrics.passwordOptionIconTile,
                      height:
                          SettingsProfileInstanceMetrics.passwordOptionIconTile,
                      child: Center(
                        child: AccountSourceArtwork(
                          self
                              ? SettingsAccountArtwork.deliveryMe
                              : SettingsAccountArtwork.deliveryOther,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: SettingsProfileInstanceMetrics.inviteLabelInset,
                      children: [
                        Wrap(
                          spacing: SettingsProfileInstanceMetrics.bioLabelGap,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              title,
                              style: SettingsProfileInstanceText.gameTitle(
                                persian: persian,
                              ).copyWith(color: roles.onSurfaceEmphasis),
                            ),
                            if (self)
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: roles.surfaceContainerBase,
                                  borderRadius:
                                      BorderRadiusDirectional.circular(
                                        SettingsAccountInstanceMetrics
                                            .badgeRadius,
                                      ),
                                ),
                                child: Padding(
                                  padding:
                                      const EdgeInsetsDirectional.symmetric(
                                        horizontal:
                                            SettingsAccountInstanceMetrics
                                                .badgePaddingInline,
                                        vertical: SettingsAccountInstanceMetrics
                                            .badgePaddingBlock,
                                      ),
                                  child: Text(
                                    verifiedLabel,
                                    style:
                                        SettingsProfileInstanceText.deliveryStatus(
                                          persian: persian,
                                        ).copyWith(
                                          color: roles.onSurfaceEmphasis,
                                        ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        Text(
                          detail,
                          style: SettingsProfileInstanceText.mapDetail(
                            persian: persian,
                          ).copyWith(color: roles.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  SettingsChoiceMark(selected: self),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
