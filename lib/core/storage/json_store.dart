/// A small string store. Keys are logical (`game/en/id`), never raw paths.
abstract interface class JsonStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
  Future<List<String>> keys();
}

/// Optional per-key atomic mutation. Implementations serialize this with writes
/// and deletes so cache cleanup cannot erase a freshly replaced payload.
abstract interface class ConditionalJsonStore implements JsonStore {
  Future<bool> deleteIfUnchanged(String key, String expected);
}

typedef JsonFileInfo = ({int bytes, DateTime modified});

/// Measures file-backed cache entries without reading their payloads.
abstract interface class MeasuredJsonStore implements ConditionalJsonStore {
  Future<JsonFileInfo?> fileInfo(String key);
  Future<bool> deleteIfFileUnchanged(String key, JsonFileInfo expected);
}

final _key = RegExp(r'^[a-z0-9][a-z0-9_./-]{0,160}$');

String requireStoreKey(String key) {
  if (!_key.hasMatch(key) || key.contains('..')) {
    throw ArgumentError.value(key, 'key', 'Unsafe store key');
  }
  return key;
}
