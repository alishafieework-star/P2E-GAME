import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../features/player_profile/player_profile.dart';
import '../../features/player_profile/player_profile_data.dart';
import '../../shared/maps/raster_map_source.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';

/// D-286: shared Flutter renderer; provider/network/authentication stay behind
/// an account-owned backend source. No SDK key, URL or default tile server.
final class AddressRasterRenderer extends AddressMapRenderer {
  AddressRasterRenderer(this.source, {required this.current});
  final RasterMapSource source;
  final bool Function() current;
  // Account transitions can reparent their body during push/pop. Preserve this
  // owned surface instead of briefly constructing a second controller/session.
  final _surfaceKey = GlobalKey<_RasterSurfaceState>();
  _RasterSurfaceState? _state;
  bool _disposed = false;
  bool _sourceClosed = false;
  bool get active => !_disposed && !_sourceClosed && current();
  void _closeSource() {
    if (_sourceClosed) return;
    _sourceClosed = true;
    source.dispose();
  }

  @override
  Widget build(
    BuildContext context, {
    required AddressCoordinate initialCenter,
    required ValueChanged<AddressCoordinate> onCenterChanged,
    required VoidCallback onReady,
    required VoidCallback onUnavailable,
    VoidCallback? onMovementStarted,
    AddressMapViewport? viewport,
    AddressMapPointOverlay? userLocation,
    ValueChanged<AddressCoordinate>? onViewportPointChanged,
  }) => _RasterSurface(
    key: _surfaceKey,
    renderer: this,
    initialCenter: initialCenter,
    onCenterChanged: onCenterChanged,
    onReady: onReady,
    onUnavailable: onUnavailable,
    onMovementStarted: onMovementStarted,
    viewport: viewport,
    userLocation: userLocation,
    onViewportPointChanged: onViewportPointChanged,
  );

  @override
  Future<void> move(AddressCoordinate point) => active && _state != null
      ? _state!._command(point: point)
      : Future.error(StateError('Retired or unmounted map renderer'));

  @override
  Future<void> zoom(int delta) => active && _state != null
      ? _state!._command(zoomDelta: delta)
      : Future.error(StateError('Retired or unmounted map renderer'));

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _state?._retire();
    _closeSource();
  }
}

class _RasterSurface extends StatefulWidget {
  const _RasterSurface({
    super.key,
    required this.renderer,
    required this.initialCenter,
    required this.onCenterChanged,
    required this.onReady,
    required this.onUnavailable,
    this.onMovementStarted,
    this.viewport,
    this.userLocation,
    this.onViewportPointChanged,
  });
  final AddressRasterRenderer renderer;
  final AddressCoordinate initialCenter;
  final ValueChanged<AddressCoordinate> onCenterChanged;
  final VoidCallback onReady, onUnavailable;
  final VoidCallback? onMovementStarted;
  final AddressMapViewport? viewport;
  final AddressMapPointOverlay? userLocation;
  final ValueChanged<AddressCoordinate>? onViewportPointChanged;
  @override
  State<_RasterSurface> createState() => _RasterSurfaceState();
}

class _RasterSurfaceState extends State<_RasterSurface>
    with SingleTickerProviderStateMixin {
  final controller = MapController();
  late final animation = AnimationController(
    vsync: this,
    duration: AccountMenuTokens.pagePush,
  );
  late final tiles = _BackendTiles(widget.renderer, _scheduleCheck);
  final painted = <RasterTileIndex, TileImage>{};
  final references = <TileImage, int>{};
  Timer? settle, deadline;
  bool attached = false, failed = false, ready = false;
  bool moving = false, settled = true, commandRunning = false;
  bool emitChange = false, checking = false;
  Completer<void>? command;
  late LatLng pickedPoint = LatLng(
    widget.initialCenter.latitude,
    widget.initialCenter.longitude,
  );
  bool adjustingViewport = false;
  RasterMapConfiguration get config => widget.renderer.source.configuration;
  bool get active => mounted && !failed && widget.renderer.active;
  Offset get anchor =>
      widget.viewport?.anchor ??
      controller.camera.nonRotatedSize.center(Offset.zero);
  Offset get cameraOffset =>
      anchor - controller.camera.nonRotatedSize.center(Offset.zero);

  void _alignViewport() {
    if (!active || !attached) return;
    adjustingViewport = true;
    controller.move(pickedPoint, controller.camera.zoom, offset: cameraOffset);
    adjustingViewport = false;
    _scheduleCheck();
  }

  @override
  void didUpdateWidget(covariant _RasterSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewport?.anchor != widget.viewport?.anchor ||
        oldWidget.viewport?.visibleArea != widget.viewport?.visibleArea) {
      adjustingViewport = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (active) _alignViewport();
      });
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.renderer._state != null) {
      throw StateError('A map renderer cannot own two mounted surfaces');
    }
    widget.renderer._state = this;
    try {
      _validatePoint(widget.initialCenter);
    } on FormatException {
      failed = true;
      widget.renderer._closeSource();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onUnavailable();
      });
      return;
    }
    _armDeadline();
  }

  void _armDeadline() {
    deadline?.cancel();
    deadline = Timer(const Duration(seconds: 20), _fail);
  }

  void _retire() {
    settle?.cancel();
    deadline?.cancel();
    animation.stop();
    tiles.dispose();
    final pending = command;
    command = null;
    if (pending != null && !pending.isCompleted) {
      pending.completeError(StateError('Map request cancelled'));
    }
  }

  void _fail() {
    if (!active) return;
    failed = true;
    _retire();
    widget.renderer._closeSource();
    widget.onUnavailable();
  }

  void _scheduleCheck() {
    if (!active || !attached || checking) return;
    checking = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      checking = false;
      if (active && attached) _checkCoverage();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// Same north-up XYZ viewport math as the public camera projection, including
  /// fractional zoom, world wrapping, polar bounds and partial edge tiles.
  Set<RasterTileIndex> _visibleTiles() {
    final camera = controller.camera;
    final z = camera.zoom.round().clamp(config.minZoom, config.maxZoom);
    final n = 1 << z;
    final center = camera.projectAtZoom(camera.center, z.toDouble());
    final scale = camera.getZoomScale(camera.zoom, z.toDouble());
    final area =
        (widget.viewport?.visibleArea ?? (Offset.zero & camera.nonRotatedSize))
            .intersect(Offset.zero & camera.nonRotatedSize);
    final origin = center - camera.nonRotatedSize.center(Offset.zero) / scale;
    final minX = ((origin.dx + area.left / scale) / 256).floor();
    final maxX = ((origin.dx + area.right / scale) / 256).ceil() - 1;
    final minY = ((origin.dy + area.top / scale) / 256).floor();
    final maxY = ((origin.dy + area.bottom / scale) / 256).ceil() - 1;
    return {
      for (var y = math.max(0, minY); y <= math.min(n - 1, maxY); y++)
        for (var x = minX; x <= maxX; x++) (z: z, x: x % n, y: y),
    };
  }

  void _checkCoverage() {
    final visible = _visibleTiles();
    if (visible.any((index) => painted[index]?.loadError == true)) {
      _fail();
      return;
    }
    if (!settled ||
        visible.isEmpty ||
        !visible.every((index) => painted[index]?.imageInfo != null)) {
      return;
    }
    deadline?.cancel();
    if (!ready) {
      ready = true;
      widget.onReady();
    }
    if (emitChange) {
      emitChange = false;
      widget.onCenterChanged(
        AddressCoordinate(pickedPoint.latitude, pickedPoint.longitude),
      );
    }
    moving = false;
    final pending = command;
    command = null;
    if (pending != null && !pending.isCompleted) pending.complete();
  }

  void _positionChanged(MapCamera camera, bool hasGesture) {
    if (!active || !attached || adjustingViewport) return;
    if (commandRunning) return;
    pickedPoint = camera.screenOffsetToLatLng(anchor);
    widget.onViewportPointChanged?.call(
      AddressCoordinate(pickedPoint.latitude, pickedPoint.longitude),
    );
    if (!moving) {
      moving = true;
      widget.onMovementStarted?.call();
      _armDeadline();
    }
    emitChange = true;
    settled = false;
    settle?.cancel();
    // Request coalescing only, not an artificial server or animation delay.
    settle = Timer(const Duration(milliseconds: 150), () {
      settled = true;
      _scheduleCheck();
    });
  }

  Future<void> _command({AddressCoordinate? point, int zoomDelta = 0}) async {
    if (!active || !attached || !ready || command != null) {
      throw StateError('Map is not ready for a camera command');
    }
    if (point != null) _validatePoint(point);
    settle?.cancel();
    final pending = Completer<void>();
    // Cancellation may happen while animation is awaited, before the later
    // await attaches. Observe it immediately without changing its final result.
    pending.future.ignore();
    command = pending;
    final start = controller.camera;
    final startPoint = pickedPoint;
    final target = point == null
        ? startPoint
        : LatLng(point.latitude, point.longitude);
    final targetZoom = (start.zoom + zoomDelta).clamp(
      config.minZoom.toDouble(),
      config.maxZoom.toDouble(),
    );
    moving = true;
    settled = false;
    commandRunning = true;
    emitChange = point == null;
    if (point == null) widget.onMovementStarted?.call();
    _armDeadline();
    void tick() {
      if (!active) return;
      final t = AccountMenuTokens.enterCurve.transform(animation.value);
      // PHYSICAL: longitude is geographic east/west, independent of UI locale.
      final longitudeDelta =
          (target.longitude - startPoint.longitude + 540) % 360 - 180;
      pickedPoint = LatLng(
        startPoint.latitude + (target.latitude - startPoint.latitude) * t,
        (startPoint.longitude + longitudeDelta * t + 540) % 360 - 180,
      );
      controller.move(
        pickedPoint,
        start.zoom + (targetZoom - start.zoom) * t,
        offset: cameraOffset,
      );
    }

    animation.addListener(tick);
    try {
      if (MediaQuery.disableAnimationsOf(context)) {
        pickedPoint = target;
        controller.move(target, targetZoom, offset: cameraOffset);
      } else {
        await animation.forward(from: 0).orCancel;
      }
      if (!active) throw StateError('Map request cancelled');
      commandRunning = false;
      settled = true;
      _scheduleCheck();
    } on TickerCanceled {
      // _retire completes the same owned future with its cancellation error.
    } finally {
      animation.removeListener(tick);
    }
    await pending.future;
  }

  @override
  Widget build(BuildContext context) => !active
      ? const SizedBox.expand()
      : FlutterMap(
          mapController: controller,
          options: MapOptions(
            initialCenter: LatLng(
              widget.initialCenter.latitude,
              widget.initialCenter.longitude,
            ),
            initialZoom: config.initialZoom,
            minZoom: config.minZoom.toDouble(),
            maxZoom: config.maxZoom.toDouble(),
            backgroundColor: SkinTheme.of(context)
                .valuesFor(Theme.of(context).brightness)
                .surfaceBase,
            backgroundGridOptions: null,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
            onMapReady: () {
              attached = true;
              _alignViewport();
              _scheduleCheck();
            },
            onPositionChanged: _positionChanged,
          ),
          children: [
            TileLayer(
              tileProvider: tiles,
              minNativeZoom: config.minZoom,
              maxNativeZoom: config.maxZoom,
              minZoom: config.minZoom.toDouble(),
              maxZoom: config.maxZoom.toDouble(),
              tileDisplay: const TileDisplay.instantaneous(),
              tileBuilder: (context, child, tile) => _TileCoverage(
                key: ObjectKey(tile),
                owner: this,
                tile: tile,
                child: child,
              ),
              userAgentPackageName: 'ir.mci.mygame.p2e',
            ),
            if (widget.userLocation case final location?
                when _supportsPoint(location.point))
              MarkerLayer(
                markers: [
                  Marker(
                    point: LatLng(
                      location.point.latitude,
                      location.point.longitude,
                    ),
                    width: SettingsAccountArtwork.mapMe.width,
                    height: SettingsAccountArtwork.mapMe.height,
                    child: IgnorePointer(child: location.child),
                  ),
                ],
              ),
          ],
        );

  @override
  void dispose() {
    _retire();
    if (widget.renderer._state == this) widget.renderer._state = null;
    widget.renderer.dispose();
    animation.dispose();
    controller.dispose();
    super.dispose();
  }
}

void _validatePoint(AddressCoordinate point) {
  if (!_supportsPoint(point)) {
    throw const FormatException('Point outside supported Mercator coverage');
  }
}

bool _supportsPoint(AddressCoordinate point) =>
    point.latitude.isFinite &&
    point.longitude.isFinite &&
    point.latitude.abs() <= 85.0511287798066 &&
    point.longitude.abs() <= 180;

class _BackendTiles extends TileProvider {
  _BackendTiles(this.owner, this.changed);
  final AddressRasterRenderer owner;
  final VoidCallback changed;
  final images = <RasterTileIndex, _BackendTileImage>{};
  bool retired = false;
  void forget(RasterTileIndex index) {
    final image = images.remove(index);
    image?.retire();
  }

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    final index = (z: coordinates.z, x: coordinates.x, y: coordinates.y);
    return images.putIfAbsent(index, () => _BackendTileImage(this, index));
  }

  @override
  void dispose() {
    if (retired) return;
    retired = true;
    for (final image in images.values) {
      image.retire();
    }
    images.clear();
  }
}

/// Identity-based keys cannot reuse another account's decoded tile images.
class _BackendTileImage extends ImageProvider<_BackendTileImage> {
  _BackendTileImage(this.tiles, this.index);
  final _BackendTiles tiles;
  final RasterTileIndex index;
  bool retired = false;
  bool get active => !retired && !tiles.retired && tiles.owner.active;
  void retire() {
    retired = true;
    unawaited(evict());
  }

  @override
  Future<_BackendTileImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    _BackendTileImage key,
    ImageDecoderCallback decode,
  ) {
    final image = _load();
    final stream = OneFrameImageStreamCompleter(image);
    // A route/source can remove the final listener while a native decode is
    // pending. Keep only this completion alive until its registered setImage /
    // error callback finishes, then release it on either outcome.
    final handle = stream.keepAlive();
    image.then<void>(
      (_) => handle.dispose(),
      onError: (Object error, StackTrace stack) => handle.dispose(),
    );
    return stream;
  }

  Future<ImageInfo> _load() async {
    ui.Codec? codec;
    try {
      if (!active) throw StateError('Retired map tile');
      final Uint8List bytes = await tiles.owner.source
          .loadTile(index)
          .timeout(const Duration(seconds: 8));
      if (!active) throw StateError('Retired map tile');
      if (bytes.isEmpty || bytes.length > 4 * 1024 * 1024) {
        throw const FormatException('Invalid raster tile payload');
      }
      codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final image = frame.image;
      final size = tiles.owner.source.configuration.tilePixels;
      if (!active || image.width != size || image.height != size) {
        image.dispose();
        throw const FormatException('Retired or incorrectly sized raster tile');
      }
      tiles.changed();
      return ImageInfo(image: image);
    } catch (_) {
      // Disposed TileImages can remove their last error listener before an
      // aborted decode completes. Cancellation is not a visible load failure:
      // finish with a non-displayable retired pixel, then evict the owned key.
      if (!active) {
        final recorder = ui.PictureRecorder();
        ui.Canvas(recorder);
        final picture = recorder.endRecording();
        try {
          return ImageInfo(image: await picture.toImage(1, 1));
        } finally {
          picture.dispose();
        }
      }
      if (active) tiles.changed();
      throw StateError('Map tile unavailable');
    } finally {
      codec?.dispose();
      if (!active) scheduleMicrotask(() => evict());
    }
  }
}

class _TileCoverage extends StatefulWidget {
  const _TileCoverage({
    super.key,
    required this.owner,
    required this.tile,
    required this.child,
  });
  final _RasterSurfaceState owner;
  final TileImage tile;
  final Widget child;
  @override
  State<_TileCoverage> createState() => _TileCoverageState();
}

class _TileCoverageState extends State<_TileCoverage> {
  RasterTileIndex get index => (
    z: widget.tile.coordinates.z,
    x: widget.tile.coordinates.x,
    y: widget.tile.coordinates.y,
  );
  @override
  void initState() {
    super.initState();
    widget.owner.painted[index] = widget.tile;
    widget.owner.references.update(
      widget.tile,
      (count) => count + 1,
      ifAbsent: () => 1,
    );
    widget.tile.addListener(widget.owner._scheduleCheck);
    widget.owner._scheduleCheck();
  }

  @override
  void dispose() {
    widget.tile.removeListener(widget.owner._scheduleCheck);
    final count = (widget.owner.references[widget.tile] ?? 1) - 1;
    if (count == 0) {
      widget.owner.references.remove(widget.tile);
      if (identical(widget.owner.painted[index], widget.tile)) {
        widget.owner.painted.remove(index);
        widget.owner.tiles.forget(index);
      }
    } else {
      widget.owner.references[widget.tile] = count;
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
