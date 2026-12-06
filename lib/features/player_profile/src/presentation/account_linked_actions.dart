import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/session/session.dart';
import '../domain/account_linked_data.dart';
import '../domain/account_menu_data.dart';
import 'account_menu_providers.dart';

final class AccountLinkedActions {
  AccountLinkedActions(
    this.operations,
    this.gateway,
    this.current, {
    this.onConfirmed,
  });
  final AccountOperations operations;
  final AccountMenuGateway gateway;
  final bool Function() current;
  final void Function()? onConfirmed;

  Future<bool> disconnect(String id) async {
    if (!current()) return false;
    // D-274: explicit idempotent assignment, never a connection toggle.
    await operations.submit(AccountOperation.disconnectLinkedAccount, {
      'id': id,
    });
    if (!current()) return false;
    final data = await gateway.load();
    if (!current()) return false;
    final rows = LinkedAccountService.read(data['linkedAccounts'])
        .where((row) => row.id == id);
    if (rows.length != 1 || rows.single.connected) {
      throw const FormatException('Disconnect was not confirmed');
    }
    onConfirmed?.call();
    return true;
  }
}

final accountLinkedActionsProvider = Provider<AccountLinkedActions?>((ref) {
  final scope = ref.watch(sessionScopeProvider);
  final operations = ref.watch(accountOperationsProvider),
      gateway = ref.watch(accountMenuGatewayProvider);
  if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn ||
      operations == null ||
      gateway == null) {
    return null;
  }
  return AccountLinkedActions(
    operations,
    gateway,
    () =>
        ref.mounted &&
        ref.read(sessionScopeProvider) == scope &&
        identical(ref.read(accountMenuGatewayProvider), gateway) &&
        identical(ref.read(accountOperationsProvider), operations) &&
        ref.read(sessionControllerProvider) == SessionStatus.signedIn,
    onConfirmed: () {
      if (ref.mounted &&
          ref.read(sessionScopeProvider) == scope &&
          ref.read(sessionControllerProvider) == SessionStatus.signedIn) {
        ref.invalidate(accountMenuDataProvider);
      }
    },
  );
});
