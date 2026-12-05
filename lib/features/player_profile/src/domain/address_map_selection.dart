import 'account_address_data.dart';

/// A normalized backend selection, never inferred from rendered map pixels.
final class AddressMapSelection {
  const AddressMapSelection({
    required this.id,
    required this.address,
    required this.coordinate,
    required this.provider,
    required this.isDefault,
    this.plaque = '',
    this.unit = '',
    this.postalCode = '',
    this.placeName = '',
  });
  final String id, address, provider, plaque, unit, postalCode, placeName;
  final AddressCoordinate coordinate;
  final bool isDefault;

  factory AddressMapSelection.fromJson(Object? raw) {
    if (raw is! Map ||
        raw['id'] is! String ||
        !RegExp(r'^[a-zA-Z0-9_-]{1,100}$').hasMatch(raw['id'] as String) ||
        raw['address'] is! String ||
        (raw['address'] as String).trim().isEmpty ||
        (raw['address'] as String).length > 500 ||
        !{'neshan', 'google'}.contains(raw['provider']) ||
        raw['isDefault'] is! bool) {
      throw const FormatException('Invalid normalized map selection');
    }
    final coordinate = AddressCoordinate.fromJson(raw['coordinate']);
    if (coordinate == null) {
      throw const FormatException('Map selection has no coordinate');
    }
    String text(String key, int limit) {
      final value = raw[key];
      if (value == null) return '';
      if (value is! String || value.length > limit) {
        throw FormatException('Invalid map selection $key');
      }
      return value;
    }

    final postal = text('postalCode', 10);
    if (postal.isNotEmpty && !RegExp(r'^\d{10}$').hasMatch(postal)) {
      throw const FormatException('Invalid selection postal code');
    }
    return AddressMapSelection(
      id: raw['id'] as String,
      address: raw['address'] as String,
      provider: raw['provider'] as String,
      coordinate: coordinate,
      isDefault: raw['isDefault'] as bool,
      plaque: text('plaque', 32),
      unit: text('unit', 32),
      postalCode: postal,
      placeName: text('placeName', 200),
    );
  }
  static List<AddressMapSelection> readList(Object? raw) {
    if (raw is! List) throw const FormatException('Missing map selections');
    final rows = raw.map(AddressMapSelection.fromJson).toList();
    if (rows.map((row) => row.id).toSet().length != rows.length) {
      throw const FormatException('Duplicate selection IDs');
    }
    return List.unmodifiable(rows);
  }
}
