import 'dart:convert';

import '../../../../shared/backend/json_transport.dart';
import '../domain/account_menu_data.dart';

class HttpAccountMenuGateway implements AccountMenuGateway, AccountOperations {
  const HttpAccountMenuGateway(this.transport, this.base);
  final JsonHttpTransport transport;
  final Uri base;

  @override
  Future<AccountMenuData> load() => _send(JsonMethod.get);
  @override
  Future<AccountMenuData> save(AccountMenuData values) =>
      _send(JsonMethod.post, values);

  @override
  Future<void> submit(
    AccountOperation operation,
    AccountMenuData values,
  ) async {
    final response = await transport.send(
      uri: base.resolve('v1/missions/account-actions'),
      method: JsonMethod.post,
      body: {'operation': operation.name, 'values': values},
      headers: const {'accept': 'application/json'},
      timeout: const Duration(seconds: 8),
    );
    if (response.status != 200) {
      throw StateError('Account operation failed (${response.status})');
    }
    final body = jsonDecode(response.body);
    if (body is! Map || body['confirmed'] != true) {
      throw StateError('Account operation was not confirmed');
    }
  }

  Future<AccountMenuData> _send(
    JsonMethod method, [
    AccountMenuData? values,
  ]) async {
    final response = await transport.send(
      uri: base.resolve('v1/missions/account-menu'),
      method: method,
      body: values,
      headers: const {'accept': 'application/json'},
      timeout: const Duration(seconds: 8),
    );
    if (response.status != 200) {
      throw StateError('Account menu request failed (${response.status})');
    }
    return Map<String, Object?>.from(jsonDecode(response.body) as Map);
  }
}
