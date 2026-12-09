import 'package:flutter/widgets.dart';

import 'shop_coin_packs_header.dart';
import 'shop_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

class ShopMciHeader extends StatelessWidget {
  const ShopMciHeader({
    super.key,
    required this.title,
    required this.lead,
    required this.phone,
    required this.suffix,
    required this.lineSemanticLabel,
  });
  final String title, lead, phone, suffix, lineSemanticLabel;
  @override
  Widget build(BuildContext context) => ShopCatalogHeaderFrame(
    kind: ShopCatalogHeaderKind.mci,
    title: title,
    subtitle: Semantics(
      label: lineSemanticLabel,
      child: ExcludeSemantics(
        child: Text.rich(
          TextSpan(
            style: shopText(context, ShopText.catalogSubtitle, muted: true),
            children: [
              TextSpan(text: lead),
              // The linked phone stays LTR inside either paragraph direction.
              TextSpan(
                text: '\u2066$phone\u2069',
                style: ShopText.catalogSubtitle.copyWith(
                  fontWeight: FontWeight.w600,
                  color: ShopRoles.emphasis.resolve(context),
                ),
              ),
              TextSpan(text: suffix),
            ],
          ),
        ),
      ),
    ),
  );
}
