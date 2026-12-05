import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/maps/raster_map_source.dart';

/// The backend integration installs a fresh authenticated session per renderer.
/// Unconfigured builds deliberately retain the existing unavailable-map state.
final addressRasterSourceFactoryProvider =
    Provider<RasterMapSource Function()?>((_) => null);
