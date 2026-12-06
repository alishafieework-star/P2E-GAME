import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/file_json_store.dart';
import '../../core/storage/json_store.dart';

final gameDetailsCacheStoreProvider = Provider<JsonStore>(
  (_) => openGameDetailsStore(),
);

/// App cache files for game details and bookmarks (D-123).
JsonStore openGameDetailsStore() => FileJsonStore.lazy(() async {
  final directory = await getApplicationCacheDirectory();
  return Directory('${directory.path}/p2e-json');
});
