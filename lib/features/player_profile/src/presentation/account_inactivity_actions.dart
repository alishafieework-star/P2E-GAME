import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/session/session.dart';
import '../domain/account_inactivity_policy.dart';
import '../domain/account_menu_data.dart';
import 'account_menu_providers.dart';

final class InactivityActions {
  InactivityActions(this._operations, this._gateway, this._current);
  final AccountOperations _operations;
  final AccountMenuGateway _gateway;
  final bool Function() _current;

  Future<bool> setMonths(int months) async {
    if (!_current()) return false;
    await _operations.submit(AccountOperation.setDeviceInactivity, {
      'months': months,
    });
    if (!_current()) return false;
    final data = await _gateway.load();
    if (!_current()) return false;
    final confirmed = AccountInactivityPolicy.read(data);
    if (confirmed == null || confirmed.months != months) {
      throw const FormatException(
        'Inactivity assignment not confirmed by readback',
      );
    }
    return true;
  }
}

final inactivityActionsProvider = Provider<InactivityActions?>((ref) {
  final scope = ref.watch(sessionScopeProvider);
  final signedIn =
      ref.watch(sessionControllerProvider) == SessionStatus.signedIn;
  final operations = ref.watch(accountOperationsProvider);
  final gateway = ref.watch(accountMenuGatewayProvider);
  if (!signedIn || operations == null || gateway == null) return null;
  return InactivityActions(
    operations,
    gateway,
    () =>
        ref.mounted &&
        ref.read(sessionScopeProvider) == scope &&
        ref.read(sessionControllerProvider) == SessionStatus.signedIn,
  );
});
