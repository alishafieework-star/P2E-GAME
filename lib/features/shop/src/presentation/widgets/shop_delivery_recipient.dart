import 'package:flutter/widgets.dart';

import '../../../../../shared/widgets/choice_row.dart';
import '../../../../../shared/widgets/settings_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';

/// Master Choice Row usage (D-435); display data and availability come from
/// its caller. `self` is the selected recipient.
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
  Widget build(BuildContext context) => ChoiceRow(
    elementId: self ? 'shop.delivery.me' : 'shop.delivery.other',
    title: title,
    subtitle: detail,
    badgeLabel: self ? verifiedLabel : null,
    artwork: AccountSourceArtwork(
      self
          ? SettingsAccountArtwork.deliveryMe
          : SettingsAccountArtwork.deliveryOther,
    ),
    selected: self,
    onPressed: onPressed,
  );
}
