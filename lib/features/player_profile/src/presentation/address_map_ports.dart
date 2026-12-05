import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/account_address_data.dart';
import '../domain/address_map_gateway.dart';

/// A real renderer projects the measured Pin anchor to the picked coordinate.
/// Readiness is explicit; a widget being built never certifies map data loaded.
abstract class AddressMapRenderer {
  Widget build(
    BuildContext context, {
    required AddressCoordinate initialCenter,
    required ValueChanged<AddressCoordinate> onCenterChanged,
    required VoidCallback onReady,
    required VoidCallback onUnavailable,
    VoidCallback? onMovementStarted,
    AddressMapViewport? viewport,
    AddressMapPointOverlay? userLocation,
    ValueChanged<AddressCoordinate>? onViewportPointChanged,
  });
  Future<void> move(AddressCoordinate point);
  Future<void> zoom(int delta);
  void dispose();
}

/// Measured canvas geometry. The picked coordinate lies under [anchor], even
/// when source chrome places its Pin away from the full-bleed canvas center.
final class AddressMapViewport {
  const AddressMapViewport({required this.anchor, required this.visibleArea});
  final Offset anchor;
  final Rect visibleArea;
}

/// A real geographic point and original feature-owned decorative artwork.
final class AddressMapPointOverlay {
  const AddressMapPointOverlay({required this.point, required this.child});
  final AddressCoordinate point;
  final Widget child;
}

// D-277/D-282: each factory call owns a fresh renderer, including a noninteractive
// Details preview. The root injects only a verified backend/rendering contract.
final addressMapRendererProvider = Provider<AddressMapRenderer Function()?>(
  (_) => null,
);
final addressMapGatewayProvider = Provider<AddressMapGateway?>((_) => null);
final addressCurrentLocationProvider = Provider<AddressCurrentLocation?>(
  (_) => null,
);
