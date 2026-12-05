import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:mygame_p2e/shared/maps/raster_map_source.dart';

/// Diagnostic geometry grid only. This must never become a product map source.
final class FixtureRasterMapSource implements RasterMapSource {
  final requests = <RasterTileIndex>[];
  bool disposed = false;
  @override
  final configuration = RasterMapConfiguration(
    provider: 'neshan',
    initialZoom: 14,
    minZoom: 2,
    maxZoom: 18,
  );
  final tiles = <RasterTileIndex, Uint8List>{};
  @override
  Future<Uint8List> loadTile(RasterTileIndex tile) async {
    if (disposed) throw StateError('Retired diagnostic source');
    requests.add(tile);
    return tiles.putIfAbsent(tile, () {
      final image = img.Image(width: 256, height: 256);
      img.fill(
        image,
        color: img.ColorRgb8(25 + tile.x % 18, 28 + tile.y % 18, 33),
      );
      final grid = img.ColorRgb8(60, 170, 190);
      img.drawLine(
        image,
        x1: 0,
        y1: 0,
        x2: 255,
        y2: 0,
        color: grid,
        thickness: 2,
      );
      img.drawLine(
        image,
        x1: 0,
        y1: 0,
        x2: 0,
        y2: 255,
        color: grid,
        thickness: 2,
      );
      img.drawLine(image, x1: 0, y1: 0, x2: 255, y2: 255, color: grid);
      return img.encodePng(image);
    });
  }

  @override
  void dispose() {
    disposed = true;
    tiles.clear();
  }
}
