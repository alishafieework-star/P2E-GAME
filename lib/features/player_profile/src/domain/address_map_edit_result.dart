import 'account_address_data.dart';
import 'address_map_selection.dart';

/// An edited point is a draft; only explicit Manual Save returns a saved record.
sealed class AddressMapEditResult {
  const AddressMapEditResult();
}

final class AddressMapEditedSelection extends AddressMapEditResult {
  const AddressMapEditedSelection(this.selection);
  final AddressMapSelection selection;
}

final class AddressMapManualSave extends AddressMapEditResult {
  const AddressMapManualSave(this.address);
  final AccountAddress address;
}
