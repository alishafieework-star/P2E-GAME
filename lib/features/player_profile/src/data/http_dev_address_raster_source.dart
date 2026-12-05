import 'dart:convert';
import 'dart:typed_data';

import '../../../../shared/backend/json_transport.dart';
import '../../../../shared/backend/raster_map_source.dart';
import '../../../../shared/backend/address_map_rendering.dart';

/// Temporary BFF JSON tile contract, through the existing authenticated client.
/// Production transport/wire adaptation remains a backend integration boundary.
final class HttpDevAddressRasterSource implements RasterMapSource {
  HttpDevAddressRasterSource({
    required this.transport,
    required this.base,
    required this.rendering,
    required this.current,
    this.onConfigurationRejected,
    this.onDisposed,
  });
  final JsonHttpTransport transport;
  final Uri base;
  final AddressMapRendering rendering;
  final bool Function() current;
  final void Function()? onConfigurationRejected;
  final void Function()? onDisposed;
  static const maxBytes = 4 * 1024 * 1024;
  static const maxEncoded = ((maxBytes + 2) ~/ 3) * 4;
  bool _disposed = false, _reportedRejection = false;
  final _aborts = <void Function()>{};
  final _loads = <RasterTileIndex, Future<Uint8List>>{};
  @override
  RasterMapConfiguration get configuration => rendering.configuration;
  void _guard() {
    if (_disposed || !current()) throw StateError('Retired raster source');
  }

  @override
  Future<Uint8List> loadTile(RasterTileIndex tile) {
    _guard();
    if (tile.z < configuration.minZoom ||
        tile.z > configuration.maxZoom ||
        tile.x < 0 ||
        tile.y < 0 ||
        tile.x >= 1 << tile.z ||
        tile.y >= 1 << tile.z) {
      throw const FormatException('Tile outside supported XYZ range');
    }
    return _loads.putIfAbsent(
      tile,
      () => _load(tile).whenComplete(() {
        _loads.remove(tile);
      }),
    );
  }

  Future<Uint8List> _load(RasterTileIndex tile) async {
    void Function()? cancel;
    try {
      final response = await transport.send(
        uri: base.resolve('v1/missions/address-map/tile'),
        method: JsonMethod.post,
        headers: const {'accept': 'application/json'},
        timeout: const Duration(seconds: 8),
        body: {
          'renderingId': rendering.id,
          'z': tile.z,
          'x': tile.x,
          'y': tile.y,
        },
        attachAbort: (abort) {
          cancel = abort;
          _aborts.add(abort);
          if (_disposed || !current()) abort();
        },
      );
      _guard();
      if (response.status != 200) {
        if ((response.status == 403 || response.status == 410) &&
            !_reportedRejection) {
          _reportedRejection = true;
          onConfigurationRejected?.call();
        }
        throw StateError('Raster backend did not return a tile');
      }
      if (response.body.length > maxEncoded + 2048) {
        throw const FormatException('Oversized tile response');
      }
      final data = jsonDecode(response.body);
      if (data is! Map ||
          data['renderingId'] != rendering.id ||
          data['z'] != tile.z ||
          data['x'] != tile.x ||
          data['y'] != tile.y ||
          data['mimeType'] != 'image/png' ||
          data['data'] is! String ||
          (data['data'] as String).length > maxEncoded) {
        throw const FormatException('Mismatched raster tile receipt');
      }
      final bytes = base64Decode(data['data'] as String);
      const signature = [137, 80, 78, 71, 13, 10, 26, 10];
      if (bytes.length < 33 ||
          bytes.length > maxBytes ||
          !Iterable<int>.generate(8)
              .every((index) => bytes[index] == signature[index])) {
        throw const FormatException('Invalid PNG tile');
      }
      final header = ByteData.sublistView(bytes);
      if (header.getUint32(16) != configuration.tilePixels ||
          header.getUint32(20) != configuration.tilePixels) {
        throw const FormatException('Unexpected tile dimensions');
      }
      _guard();
      return bytes.asUnmodifiableView();
    } finally {
      if (cancel != null) _aborts.remove(cancel);
    }
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    for (final abort in _aborts.toList()) {
      abort();
    }
    _aborts.clear();
    _loads.clear();
    onDisposed?.call();
  }
}
