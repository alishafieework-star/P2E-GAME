import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/session/session.dart';
import '../domain/account_menu_data.dart';
import '../domain/account_privacy_data.dart';
import 'account_menu_providers.dart';

/// Assignment retries are idempotent; a stale account never starts readback.
final class PrivacyActions {
  PrivacyActions(this._operations, this._gateway, this._current);
  final AccountOperations _operations;
  final AccountMenuGateway _gateway;
  final bool Function() _current;

  Future<bool> setAudience(PrivacyField field, PrivacyAudience value) =>
      _set(field.name, value.name);
  Future<bool> setToggle(PrivacyToggle field, bool value) =>
      _set(field.name, value);

  Future<bool> _set(String field, Object value) async {
    if (!_current()) return false;
    await _operations.submit(AccountOperation.updatePrivacy, {
      'field': field,
      'value': value,
    });
    if (!_current()) return false;
    final confirmed = await _gateway.load();
    if (!_current()) return false;
    AccountPrivacyData.fromJson(confirmed['profilePrivacy']);
    if ((confirmed['profilePrivacy'] as Map)[field] != value) {
      throw const FormatException(
        'Privacy write was not confirmed by readback',
      );
    }
    return true;
  }
}

final privacyActionsProvider = Provider<PrivacyActions?>((ref) {
  final scope = ref.watch(sessionScopeProvider);
  final signedIn =
      ref.watch(sessionControllerProvider) == SessionStatus.signedIn;
  final operations = ref.watch(accountOperationsProvider);
  final gateway = ref.watch(accountMenuGatewayProvider);
  if (!signedIn || operations == null || gateway == null) return null;
  return PrivacyActions(
    operations,
    gateway,
    () =>
        ref.mounted &&
        ref.read(sessionScopeProvider) == scope &&
        ref.read(sessionControllerProvider) == SessionStatus.signedIn,
  );
});
