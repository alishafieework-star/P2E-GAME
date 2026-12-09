import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/storage/file_json_store.dart';
import '../../core/storage/json_store.dart';

final gamePlayHistoryStoreProvider = Provider<JsonStore?>((_) => null);

/// D-375: bounded device observations survive disposable-cache eviction.
JsonStore openGamePlayHistoryStore() => FileJsonStore.lazy(() async {
  final root = await getApplicationSupportDirectory();
  return Directory('${root.path}/responsible-play');
});
