import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import '../../../../shared/backend/raster_map_source.dart';

/// Trusted development-host fixtures only. Default is explicitly unavailable;
/// no product basemap, key, provider request or fabricated geocoder is installed.
abstract final class DevAddressRasterFixture {
  static final _active = <String, _Fixture>{};
  static final _retired = <String, Set<String>>{};
  static void reset() {
    _active.clear();
    _retired.clear();
  }

  static void expire(String account) {
    final previous = _active.remove(account);
    if (previous != null) (_retired[account] ??= {}).add(previous.id);
  }

  static void install(
    String account,
    RasterMapConfiguration config,
    String attribution,
    FutureOr<Uint8List> Function(RasterTileIndex) load,
  ) {
    if (account.isEmpty ||
        attribution.trim().isEmpty ||
        attribution.length > 160) {
      throw const FormatException('Invalid trusted raster fixture');
    }
    expire(account);
    final random = Random.secure();
    final id = List.generate(
      24,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    _active[account] = _Fixture(id, config, attribution, load);
  }

  static Map<String, Object?> capability(String account) {
    final fixture = _active[account];
    if (fixture == null) return {'status': 'unavailable'};
    return {
      'status': 'ready',
      'variant': 'raster_xyz_v1',
      'id': fixture.id,
      'provider': fixture.config.provider,
      'initialZoom': fixture.config.initialZoom,
      'minZoom': fixture.config.minZoom,
      'maxZoom': fixture.config.maxZoom,
      'tilePixels': fixture.config.tilePixels,
      'attribution': {'variant': 'text', 'text': fixture.attribution},
    };
  }

  static Future<({int status, String body})> tile(
    String account,
    Object? body,
  ) async {
    ({int status, String body}) error(int status, String code) =>
        (status: status, body: jsonEncode({'code': code}));
    if (body is! Map ||
        body.length != 4 ||
        body['renderingId'] is! String ||
        body['z'] is! int ||
        body['x'] is! int ||
        body['y'] is! int) {
      return error(400, 'tile_input');
    }
    final id = body['renderingId'];
    final current = _active[account];
    if (_retired[account]?.contains(id) == true) {
      return error(410, 'rendering_expired');
    }
    if (current == null) return error(503, 'map_unavailable');
    if (id != current.id) return error(403, 'rendering_owner');
    final index = (
      z: body['z'] as int,
      x: body['x'] as int,
      y: body['y'] as int,
    );
    if (index.z < current.config.minZoom ||
        index.z > current.config.maxZoom ||
        index.x < 0 ||
        index.y < 0 ||
        index.x >= 1 << index.z ||
        index.y >= 1 << index.z) {
      return error(400, 'tile_input');
    }
    try {
      final bytes = await current.load(index);
      if (!identical(_active[account], current)) {
        return error(410, 'rendering_expired');
      }
      if (bytes.isEmpty || bytes.length > 4 * 1024 * 1024) {
        return error(503, 'tile_unavailable');
      }
      return (
        status: 200,
        body: jsonEncode({
          'renderingId': current.id,
          'z': index.z,
          'x': index.x,
          'y': index.y,
          'mimeType': 'image/png',
          'data': base64Encode(bytes),
        }),
      );
    } catch (_) {
      return error(503, 'tile_unavailable');
    }
  }
}

final class _Fixture {
  const _Fixture(this.id, this.config, this.attribution, this.load);
  final String id, attribution;
  final RasterMapConfiguration config;
  final FutureOr<Uint8List> Function(RasterTileIndex) load;
}
