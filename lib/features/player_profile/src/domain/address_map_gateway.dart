import 'account_address_data.dart';
import 'address_map_selection.dart';

/// Backend owns lookup, supported result order and selection registration.
abstract interface class AddressMapGateway {
  Future<AddressMapSelection?> resolve(AddressCoordinate point);
  Future<List<AddressMapSelection>> search(String query);
}

enum AddressLocationFailure { denied, servicesDisabled, unavailable, cancelled }

/// Requested only by the user's location action; no implicit permission prompt.
abstract interface class AddressCurrentLocation {
  Future<AddressCoordinate> locate();

  /// Nonthrowing cancellation; never opens permission/settings UI.
  Future<void> cancel();
}
