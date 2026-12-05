import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:latlong2/latlong.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/app/platform/address_raster_renderer.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/shared/maps/raster_map_source.dart';
import 'package:p2e_design_system/design_system.dart';

// Explicit test-only tile grid, not a real basemap or Figma substitute.
Uint8List tileFixture({int size = 256}) {
  final image = img.Image(width: size, height: size);
  img.fill(image, color: img.ColorRgb8(28, 35, 43));
  img.drawLine(
    image,
    x1: 0,
    y1: 0,
    x2: size - 1,
    y2: size - 1,
    color: img.ColorRgb8(34, 174, 208),
    thickness: 3,
  );
  return img.encodePng(image);
}

class _Source implements RasterMapSource {
  _Source({this.hold = false, this.badSize = false});
  final bool hold, badSize;
  final requests = <RasterTileIndex>[];
  final pending = <RasterTileIndex, Completer<Uint8List>>{};
  int closes = 0;
  @override
  final configuration = RasterMapConfiguration(
    provider: 'neshan',
    initialZoom: 4,
    minZoom: 2,
    maxZoom: 6,
  );
  late final bytes = tileFixture(size: badSize ? 32 : 256);
  @override
  Future<Uint8List> loadTile(RasterTileIndex tile) {
    requests.add(tile);
    if (!hold) return Future.value(bytes);
    return (pending[tile] ??= Completer<Uint8List>()).future;
  }

  void releaseAll() {
    for (final pending in this.pending.values) {
      if (!pending.isCompleted) pending.complete(bytes);
    }
  }

  @override
  void dispose() {
    closes++;
    for (final pending in this.pending.values) {
      if (!pending.isCompleted) {
        pending.completeError(StateError('Retired source'));
      }
    }
  }
}

Future<void> flush(WidgetTester tester, bool Function() done) async {
  for (var attempt = 0; attempt < 80 && !done(); attempt++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 20));
  }
  expect(
    done(),
    isTrue,
    reason: 'Native decoder and viewport callback did not settle',
  );
}

Future<void> mount(
  WidgetTester tester,
  AddressRasterRenderer renderer, {
  required VoidCallback ready,
  VoidCallback? failed,
  ValueChanged<AddressCoordinate>? changed,
  VoidCallback? movement,
  bool reduced = false,
  bool rtl = false,
  AddressMapViewport? viewport,
  AddressMapPointOverlay? userLocation,
}) => tester.pumpWidget(
  MaterialApp(
    theme: AppThemeFactory.build(
      brightness: Brightness.dark,
      skin: productSkin,
    ),
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduced),
      child: Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 402,
            height: 600,
            child: Builder(
              builder: (context) => renderer.build(
                context,
                initialCenter: const AddressCoordinate(35, 51),
                onReady: ready,
                onUnavailable: failed ?? () {},
                onCenterChanged: changed ?? (_) {},
                onMovementStarted: movement,
                viewport: viewport,
                userLocation: userLocation,
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets(
    'Evicted pending native decode finishes safely after its last listener leaves',
    (tester) async {
      final source = _Source(hold: true);
      final renderer = AddressRasterRenderer(source, current: () => true);
      await mount(tester, renderer, ready: () {});
      final layer = tester.widget<TileLayer>(find.byType(TileLayer));
      final image = layer.tileProvider.getImage(
        const TileCoordinates(0, 0, 4),
        layer,
      );
      final stream = image.resolve(ImageConfiguration.empty);
      var delivered = 0;
      final listener = ImageStreamListener((_, _) => delivered++);
      stream.addListener(listener);
      stream.removeListener(listener);
      await image.evict();
      source.pending[(z: 4, x: 0, y: 0)]!.complete(source.bytes);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump();
      expect(delivered, 0);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(source.closes, 1);
    },
  );

  testWidgets(
    'Measured Pin anchor, geographic Me and resized viewport keep actual coordinates',
    (tester) async {
      final source = _Source();
      final renderer = AddressRasterRenderer(source, current: () => true);
      var ready = false;
      const viewport = AddressMapViewport(
        anchor: Offset(201, 420),
        visibleArea: Rect.fromLTWH(0, 0, 402, 550),
      );
      const me = AddressMapPointOverlay(
        point: AddressCoordinate(35.1, 51.2),
        child: SizedBox(key: ValueKey('test.geographic.me')),
      );
      await mount(
        tester,
        renderer,
        ready: () => ready = true,
        viewport: viewport,
        userLocation: me,
        rtl: true,
      );
      await flush(tester, () => ready);
      final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
      final camera = map.mapController!.camera;
      expect(
        (camera.latLngToScreenOffset(const LatLng(35, 51)) - viewport.anchor)
            .distance,
        lessThan(.001),
      );
      final origin = tester.getTopLeft(find.byType(FlutterMap));
      final marker =
          tester.getCenter(find.byKey(const ValueKey('test.geographic.me'))) -
          origin;
      expect(
        (marker - camera.latLngToScreenOffset(const LatLng(35.1, 51.2)))
            .distance,
        lessThan(.001),
      );
      const resized = AddressMapViewport(
        anchor: Offset(201, 390),
        visibleArea: Rect.fromLTWH(0, 0, 402, 500),
      );
      await mount(
        tester,
        renderer,
        ready: () {},
        viewport: resized,
        userLocation: me,
        reduced: true,
      );
      await tester.pump();
      expect(
        (map.mapController!.camera.latLngToScreenOffset(const LatLng(35, 51)) -
                resized.anchor)
            .distance,
        lessThan(.001),
      );
      var moved = false;
      final move = renderer
          .move(const AddressCoordinate(36, 52))
          .then((_) => moved = true);
      await tester.pump();
      await flush(tester, () => moved);
      await move;
      expect(
        (map.mapController!.camera.latLngToScreenOffset(const LatLng(36, 52)) -
                resized.anchor)
            .distance,
        lessThan(.001),
      );
      final movedMe =
          tester.getCenter(find.byKey(const ValueKey('test.geographic.me'))) -
          origin;
      expect(
        (movedMe -
                map.mapController!.camera.latLngToScreenOffset(
                  const LatLng(35.1, 51.2),
                ))
            .distance,
        lessThan(.001),
      );
      await tester.pumpWidget(const SizedBox());
    },
  );
  test('Backend raster capability rejects unsupported provider and zoom/pixel values', () {
    for (final provider in ['other', '', 'Neshan']) {
      expect(
        () => RasterMapConfiguration(
          provider: provider,
          initialZoom: 4,
          minZoom: 0,
          maxZoom: 6,
        ),
        throwsFormatException,
      );
    }
    expect(
      () => RasterMapConfiguration(
        provider: 'neshan',
        initialZoom: double.nan,
        minZoom: 0,
        maxZoom: 6,
      ),
      throwsFormatException,
    );
    expect(
      () => RasterMapConfiguration(
        provider: 'neshan',
        initialZoom: 7,
        minZoom: 0,
        maxZoom: 6,
      ),
      throwsFormatException,
    );
    expect(
      () => RasterMapConfiguration(
        provider: 'google',
        initialZoom: 4,
        minZoom: 0,
        maxZoom: 25,
      ),
      throwsFormatException,
    );
    expect(
      () => RasterMapConfiguration(
        provider: 'google',
        initialZoom: 4,
        minZoom: 0,
        maxZoom: 6,
        tilePixels: 42,
      ),
      throwsFormatException,
    );
  });

  testWidgets(
    'Ready requires every visible decoded tile, then disposal retires the source',
    (tester) async {
      final source = _Source(hold: true);
      final renderer = AddressRasterRenderer(source, current: () => true);
      var ready = 0;
      await mount(tester, renderer, ready: () => ready++);
      await tester.pump();
      expect(source.requests.length, greaterThan(4));
      expect(ready, 0);
      source.pending.values.first.complete(source.bytes);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump();
      expect(ready, 0);
      source.releaseAll();
      await flush(tester, () => ready == 1);
      final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
      expect(map.mapController!.camera.center.latitude, closeTo(35, .00001));
      expect(map.mapController!.camera.center.longitude, closeTo(51, .00001));
      await tester.pumpWidget(const SizedBox());
      expect(source.closes, 1);
      await expectLater(renderer.zoom(1), throwsStateError);
    },
  );

  testWidgets(
    'Gesture clears old selection before reporting a covered center; RTL keeps geography',
    (tester) async {
      final source = _Source();
      final renderer = AddressRasterRenderer(source, current: () => true);
      var ready = false;
      final events = <String>[];
      final points = <AddressCoordinate>[];
      await mount(
        tester,
        renderer,
        ready: () => ready = true,
        rtl: true,
        movement: () => events.add('moving'),
        changed: (point) {
          events.add('point');
          points.add(point);
        },
      );
      await flush(tester, () => ready);
      events.clear();
      await tester.drag(find.byType(FlutterMap), const Offset(90, 0));
      expect(events.first, 'moving');
      await flush(tester, () => points.isNotEmpty);
      expect(events.last, 'point');
      expect(points.last.longitude, lessThan(51));
      await tester.pumpWidget(const SizedBox());
      expect(source.closes, 1);
    },
  );

  testWidgets(
    'Animated move waits for target coverage; reduced zoom clamps at backend bounds',
    (tester) async {
      final source = _Source();
      final renderer = AddressRasterRenderer(source, current: () => true);
      var ready = false, moved = false;
      await mount(tester, renderer, ready: () => ready = true);
      await flush(tester, () => ready);
      final before = source.requests.toSet();
      final future = renderer
          .move(const AddressCoordinate(20, -50))
          .then((_) => moved = true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 280));
      expect(moved, isFalse);
      final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
      expect(
        map.mapController!.camera.center.longitude,
        inExclusiveRange(-50, 51),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await flush(tester, () => moved);
      await future;
      expect(map.mapController!.camera.center.longitude, closeTo(-50, .00001));
      expect(source.requests.toSet().difference(before), isNotEmpty);
      await mount(tester, renderer, ready: () {}, reduced: true);
      var zoomed = false;
      final zoom = renderer.zoom(100).then((_) => zoomed = true);
      await tester.pump();
      expect(map.mapController!.camera.zoom, 6);
      await flush(tester, () => zoomed);
      await zoom;
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('Malformed tile dimensions fail instead of certifying a map', (
    tester,
  ) async {
    final source = _Source(badSize: true);
    final renderer = AddressRasterRenderer(source, current: () => true);
    var ready = 0, failed = 0;
    await mount(tester, renderer, ready: () => ready++, failed: () => failed++);
    await flush(tester, () => failed == 1);
    expect(ready, 0);
    await tester.pumpWidget(const SizedBox());
    expect(source.closes, 1);
  });

  testWidgets('Late tiles from a retired account cannot make a new map ready', (
    tester,
  ) async {
    final source = _Source(hold: true);
    var current = true, oldReady = 0, newReady = 0;
    final old = AddressRasterRenderer(source, current: () => current);
    await mount(tester, old, ready: () => oldReady++);
    await tester.pump();
    current = false;
    old.dispose();
    final nextSource = _Source();
    final next = AddressRasterRenderer(nextSource, current: () => true);
    // A new widget identity, as supplied by the real feature renderer host.
    await tester.pumpWidget(const SizedBox());
    await mount(tester, next, ready: () => newReady++);
    await flush(tester, () => newReady == 1);
    expect(oldReady, 0);
    expect(source.closes, 1);
    await tester.pumpWidget(const SizedBox());
    expect(nextSource.closes, 1);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
