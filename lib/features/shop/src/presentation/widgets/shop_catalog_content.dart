import 'package:flutter/widgets.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/widgets/section_error.dart';

import 'shop_identity.dart';

/// Catalog destinations share explicit loading, empty and retry presentations.
class ShopCatalogContent extends StatelessWidget {
  const ShopCatalogContent({
    super.key,
    required this.loading,
    required this.empty,
    required this.failed,
    required this.offline,
    required this.onRetry,
    required this.child,
    required this.statusLabel,
    required this.retryLabel,
  });
  final bool loading, empty, failed, offline;
  final VoidCallback onRetry;
  final Widget child;
  final String statusLabel, retryLabel;

  @override
  Widget build(BuildContext context) {
    if (failed || offline) {
      return Center(
        child: SectionError(
          elementId: 'shop.catalog.failure',
          message: statusLabel,
          retryLabel: retryLabel,
          onRetry: onRetry,
        ),
      );
    }
    if (loading || empty) {
      return Center(
        child: Text(statusLabel, style: shopText(context, ShopText.body)),
      );
    }
    return child;
  }
}
