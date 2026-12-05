import 'dart:typed_data';

/// Backend-selected rendering data, not a provider credential or URL template.
/// Only north-up Web Mercator XYZ raster tiles are supported by this client.
final class RasterMapConfiguration {
  RasterMapConfiguration({
    required this.provider,
    required this.initialZoom,
    required this.minZoom,
    required this.maxZoom,
    this.tilePixels = 256,
  }) {
    if (!{'neshan', 'google'}.contains(provider) ||
        !initialZoom.isFinite ||
        minZoom < 0 ||
        maxZoom > 24 ||
        minZoom > maxZoom ||
        initialZoom < minZoom ||
        initialZoom > maxZoom ||
        !{256, 512}.contains(tilePixels)) {
      throw const FormatException(
        'Unsupported backend raster map configuration',
      );
    }
  }
  final String provider;
  final double initialZoom;
  final int minZoom, maxZoom, tilePixels;
}

typedef RasterTileIndex = ({int z, int x, int y});

/// One renderer owns one source session. The backend adapter attaches the
/// current app authentication and handles provider credentials/failover itself.
/// No arbitrary script, URL, provider key or sample map enters the renderer.
abstract interface class RasterMapSource {
  RasterMapConfiguration get configuration;
  Future<Uint8List> loadTile(RasterTileIndex tile);

  /// Abort outstanding loads and retire the account/session immediately.
  void dispose();
}
