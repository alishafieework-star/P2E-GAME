enum AddressKind { home, work, other }

/// Coordinates are optional for a manually entered address, never fabricated.
final class AddressCoordinate {
  const AddressCoordinate(this.latitude, this.longitude);
  final double latitude, longitude;
  static AddressCoordinate? fromJson(Object? json) {
    if (json == null) return null;
    if (json case {'latitude': final num lat, 'longitude': final num lon}
        when lat.isFinite &&
            lon.isFinite &&
            lat >= -90 &&
            lat <= 90 &&
            lon >= -180 &&
            lon <= 180) {
      return AddressCoordinate(lat.toDouble(), lon.toDouble());
    }
    throw const FormatException('Invalid address coordinate');
  }
}

final class AccountAddress {
  const AccountAddress({
    required this.id,
    required this.kind,
    required this.address,
    required this.plaque,
    required this.unit,
    required this.postalCode,
    required this.isDefault,
    this.recipient,
    this.phone,
    this.coordinate,
    this.lastRequestId,
    this.selectionId,
  });
  final String id, address, plaque, unit, postalCode;
  final String? recipient, phone, selectionId;
  final AddressKind kind;
  final bool isDefault;
  final AddressCoordinate? coordinate;
  final String? lastRequestId;

  factory AccountAddress.fromJson(Object? json) {
    if (json is! Map) throw const FormatException('Invalid address payload');
    String requiredText(String key) {
      final raw = json[key];
      if (raw is! String || raw.trim().isEmpty) {
        throw FormatException('Missing address $key');
      }
      return raw;
    }

    final kinds = AddressKind.values.where((kind) => kind.name == json['kind']);
    if (kinds.length != 1 || json['isDefault'] is! bool) {
      throw const FormatException('Unsupported address variant');
    }
    for (final optional in [
      'recipient',
      'phone',
      'lastRequestId',
      'selectionId',
    ]) {
      if (json[optional] != null && json[optional] is! String) {
        throw FormatException('Invalid address $optional');
      }
    }
    return AccountAddress(
      id: requiredText('id'),
      kind: kinds.single,
      address: requiredText('address'),
      plaque: requiredText('plaque'),
      unit: requiredText('unit'),
      postalCode: requiredText('postalCode'),
      isDefault: json['isDefault'] as bool,
      recipient: json['recipient'] as String?,
      phone: json['phone'] as String?,
      coordinate: AddressCoordinate.fromJson(json['coordinate']),
      lastRequestId: json['lastRequestId'] as String?,
      selectionId: json['selectionId'] as String?,
    );
  }

  static List<AccountAddress> readList(Object? json) {
    if (json is! List) throw const FormatException('Missing account addresses');
    final addresses = json.map(AccountAddress.fromJson).toList();
    if (addresses.map((row) => row.id).toSet().length != addresses.length ||
        addresses.where((row) => row.isDefault).length > 1) {
      throw const FormatException('Inconsistent account addresses');
    }
    return List.unmodifiable(addresses);
  }
}
