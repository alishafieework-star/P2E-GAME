import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/session/session.dart';
import '../domain/account_address_data.dart';
import '../domain/account_menu_data.dart';
import 'account_menu_providers.dart';

final class AccountAddressActions {
  AccountAddressActions(this.operations, this.gateway, this.current);
  final AccountOperations operations;
  final AccountMenuGateway gateway;
  final bool Function() current;
  Future<AccountAddress?> save(
    String requestId,
    Map<String, Object?> address,
  ) async {
    if (!current()) return null;
    await operations.submit(AccountOperation.saveAddress, {
      'requestId': requestId,
      'address': address,
    });
    if (!current()) return null;
    final confirmed = await gateway.load();
    if (!current()) return null;
    final matching = AccountAddress.readList(confirmed['addresses'])
        .where((row) => row.lastRequestId == requestId);
    if (matching.length != 1) {
      throw const FormatException('Address save was not confirmed');
    }
    final result = matching.single;
    final coordinate = AddressCoordinate.fromJson(address['coordinate']);
    if (result.address != address['address'] ||
        result.plaque != address['plaque'] ||
        result.unit != address['unit'] ||
        result.postalCode != address['postalCode'] ||
        result.kind.name != address['kind'] ||
        result.isDefault != address['isDefault'] ||
        result.coordinate?.latitude != coordinate?.latitude ||
        result.coordinate?.longitude != coordinate?.longitude ||
        result.selectionId != address['selectionId'] ||
        (address['id'] != null && result.id != address['id'])) {
      throw const FormatException('Address readback mismatch');
    }
    return result;
  }
}

final accountAddressActionsProvider = Provider<AccountAddressActions?>((ref) {
  final scope = ref.watch(sessionScopeProvider);
  final operations = ref.watch(accountOperationsProvider),
      gateway = ref.watch(accountMenuGatewayProvider);
  if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn ||
      operations == null ||
      gateway == null) {
    return null;
  }
  return AccountAddressActions(
    operations,
    gateway,
    () =>
        ref.mounted &&
        ref.read(sessionScopeProvider) == scope &&
        ref.read(sessionControllerProvider) == SessionStatus.signedIn,
  );
});
