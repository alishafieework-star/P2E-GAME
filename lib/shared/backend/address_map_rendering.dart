import 'raster_map_source.dart';

/// A supported backend capability, never a provider key or arbitrary tile URL.
final class AddressMapRendering {
  const AddressMapRendering._(this.id, this.configuration, this.attribution);
  final String id, attribution;
  final RasterMapConfiguration configuration;

  static AddressMapRendering? fromJson(Object? value) {
    if (value == null) return null;
    if (value is! Map) throw const FormatException('Invalid map capability');
    if (value['status'] == 'unavailable') return null;
    const fields = {
      'status',
      'variant',
      'id',
      'provider',
      'initialZoom',
      'minZoom',
      'maxZoom',
      'tilePixels',
      'attribution',
    };
    if (value['status'] != 'ready' ||
        value['variant'] != 'raster_xyz_v1' ||
        value.keys.any((key) => !fields.contains(key)) ||
        value['id'] is! String ||
        !RegExp(r'^[a-zA-Z0-9_-]{1,100}$').hasMatch(value['id'] as String) ||
        value['provider'] is! String ||
        value['initialZoom'] is! num ||
        value['minZoom'] is! int ||
        value['maxZoom'] is! int ||
        value['tilePixels'] is! int) {
      throw const FormatException('Unsupported map capability');
    }
    final attribution = value['attribution'];
    if (attribution is! Map ||
        attribution.length != 2 ||
        attribution['variant'] != 'text' ||
        attribution['text'] is! String ||
        (attribution['text'] as String).trim().isEmpty ||
        (attribution['text'] as String).length > 160) {
      throw const FormatException('Unsupported map attribution');
    }
    return AddressMapRendering._(
      value['id'] as String,
      RasterMapConfiguration(
        provider: value['provider'] as String,
        initialZoom: (value['initialZoom'] as num).toDouble(),
        minZoom: value['minZoom'] as int,
        maxZoom: value['maxZoom'] as int,
        tilePixels: value['tilePixels'] as int,
      ),
      attribution['text'] as String,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AddressMapRendering &&
      id == other.id &&
      attribution == other.attribution &&
      configuration.provider == other.configuration.provider &&
      configuration.initialZoom == other.configuration.initialZoom &&
      configuration.minZoom == other.configuration.minZoom &&
      configuration.maxZoom == other.configuration.maxZoom &&
      configuration.tilePixels == other.configuration.tilePixels;
  @override
  int get hashCode => Object.hash(
    id,
    attribution,
    configuration.provider,
    configuration.initialZoom,
    configuration.minZoom,
    configuration.maxZoom,
    configuration.tilePixels,
  );
}
