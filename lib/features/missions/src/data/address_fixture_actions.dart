import 'dart:convert';

/// Development-only address mutations. The production backend owns this policy.
final class AddressFixtureActions {
  final _receipts = <String, String>{};
  int _next = 0;
  bool save(Map<String, Object?> account, Map values) {
    final request = values['requestId'];
    final raw = values['address'];
    if (request is! String ||
        request.isEmpty ||
        request.length > 100 ||
        raw is! Map) {
      return false;
    }
    const fields = {
      'id',
      'kind',
      'address',
      'plaque',
      'unit',
      'postalCode',
      'isDefault',
      'coordinate',
      'selectionId',
    };
    if (raw.keys.any((key) => !fields.contains(key))) return false;
    final id = raw['id'];
    if (id != null && (id is! String || id.isEmpty)) return false;
    bool text(String key, int limit) =>
        raw[key] is String &&
        (raw[key] as String).trim().isNotEmpty &&
        (raw[key] as String).length <= limit;
    if (!{'home', 'work', 'other'}.contains(raw['kind']) ||
        !text('address', 500) ||
        !text('plaque', 32) ||
        !text('unit', 32) ||
        raw['isDefault'] is! bool ||
        raw['postalCode'] is! String ||
        !RegExp(r'^\d{10}$').hasMatch(raw['postalCode'] as String)) {
      return false;
    }
    final coordinate = raw['coordinate'];
    if (coordinate != null) {
      if (coordinate is! Map || coordinate.length != 2) return false;
      final lat = coordinate['latitude'], lon = coordinate['longitude'];
      if (lat is! num ||
          lon is! num ||
          !lat.isFinite ||
          !lon.isFinite ||
          lat < -90 ||
          lat > 90 ||
          lon < -180 ||
          lon > 180) {
        return false;
      }
    }
    final normalized = <String, Object?>{
      for (final field in fields)
        if (raw.containsKey(field)) field: raw[field],
    };
    final signature = jsonEncode(normalized);
    if (_receipts.containsKey(request)) return _receipts[request] == signature;
    final rows = account['addresses'] as List<Map<String, Object?>>;
    final index = id == null ? -1 : rows.indexWhere((row) => row['id'] == id);
    if (id != null && index < 0) return false;
    final previous = index < 0 ? null : rows[index];
    if (raw['selectionId'] case final selectionId?) {
      final selections = account['addressSelections'];
      if (selectionId is! String || selections is! List || coordinate is! Map) {
        return false;
      }
      final matches = selections.where((row) => row['id'] == selectionId);
      if (matches.length != 1 ||
          raw['address'] != matches.single['address'] ||
          coordinate['latitude'] != matches.single['coordinate']['latitude'] ||
          coordinate['longitude'] !=
              matches.single['coordinate']['longitude']) {
        return false;
      }
    }
    if (raw['isDefault'] == true) {
      for (final row in rows) {
        row['isDefault'] = false;
      }
    }
    final saved = <String, Object?>{
      ...?previous,
      ...normalized,
      'id': id ?? 'address-saved-${++_next}',
      'lastRequestId': request,
    };
    if (index < 0) {
      rows.add(saved);
    } else {
      rows[index] = saved;
    }
    _receipts[request] = signature;
    return true;
  }
}
