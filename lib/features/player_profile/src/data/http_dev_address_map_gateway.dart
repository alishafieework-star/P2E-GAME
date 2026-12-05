import 'dart:convert';

import '../../../../shared/backend/json_transport.dart';
import '../domain/account_address_data.dart';
import '../domain/address_map_gateway.dart';
import '../domain/address_map_selection.dart';

/// Temporary authenticated mock contract; no provider key/geocoder lives here.
final class HttpDevAddressMapGateway implements AddressMapGateway {
  HttpDevAddressMapGateway(this.transport, this.base, this.current);
  final JsonHttpTransport transport;
  final Uri base;
  final bool Function() current;
  bool _disposed = false;
  final _aborts = <void Function()>{};
  void dispose() {
    _disposed = true;
    for (final abort in _aborts.toList()) {
      abort();
    }
    _aborts.clear();
  }

  void _guard() {
    if (_disposed || !current()) throw StateError('Stale map account');
  }

  Future<Map> _post(String action, Map<String, Object?> values) async {
    _guard();
    void Function()? cancel;
    try {
      final response = await transport.send(
        uri: base.resolve('v1/missions/address-map/$action'),
        method: JsonMethod.post,
        body: values,
        timeout: const Duration(seconds: 8),
        attachAbort: (abort) {
          cancel = abort;
          _aborts.add(abort);
          if (_disposed || !current()) abort();
        },
      );
      _guard();
      if (response.status != 200) {
        throw FormatException('Address map request ${response.status}');
      }
      final data = jsonDecode(response.body);
      if (data is! Map) throw const FormatException('Invalid map response');
      return data;
    } finally {
      if (cancel != null) _aborts.remove(cancel);
    }
  }

  @override
  Future<AddressMapSelection?> resolve(AddressCoordinate point) async {
    final data = await _post('resolve', {
      'latitude': point.latitude,
      'longitude': point.longitude,
    });
    if (!data.containsKey('selection')) {
      throw const FormatException('Missing map selection');
    }
    return data['selection'] == null
        ? null
        : AddressMapSelection.fromJson(data['selection']);
  }

  @override
  Future<List<AddressMapSelection>> search(String query) async =>
      AddressMapSelection.readList(
        (await _post('search', {'query': query}))['results'],
      );
}
