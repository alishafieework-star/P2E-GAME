import 'dart:io';

import 'json_store.dart';

/// Cache-directory JSON files. One store may hold several key prefixes.
final class FileJsonStore implements MeasuredJsonStore {
  FileJsonStore(Future<Directory> directory) : this.lazy(() => directory);

  FileJsonStore.lazy(this._openDirectory);

  final Future<Directory> Function() _openDirectory;
  Future<Directory>? _directory;

  /// Write chains per key: two writes to one key never interleave, so the
  /// rename always publishes a fully written temporary file. Completed tails
  /// are pruned to keep the map bounded.
  final Map<String, Future<void>> _writes = {};

  Future<Directory> _dir() async {
    final opening = _directory ??= _openDirectory();
    final Directory directory;
    try {
      directory = await opening;
    } on Object {
      if (identical(_directory, opening)) _directory = null;
      rethrow;
    }
    if (!await directory.exists()) await directory.create(recursive: true);
    return directory;
  }

  File _file(Directory directory, String key) => File(
    '${directory.path}${Platform.pathSeparator}${requireStoreKey(key).replaceAll('/', '__')}.json',
  );

  @override
  Future<String?> read(String key) => _serialize(key, () async {
    final file = _file(await _dir(), key);
    if (!await file.exists()) return null;
    return file.readAsString();
  });

  @override
  Future<void> write(String key, String value) {
    return _serialize(key, () => _writeNow(key, value));
  }

  Future<T> _serialize<T>(String key, Future<T> Function() action) {
    requireStoreKey(key);
    final previous = _writes[key] ?? Future.value();
    final operation = previous.then((_) => action());
    final tail = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    _writes[key] = tail;
    tail.whenComplete(() {
      if (identical(_writes[key], tail)) _writes.remove(key);
    });
    return operation;
  }

  Future<void> _writeNow(String key, String value) async {
    final file = _file(await _dir(), key);
    // A unique temporary name: a concurrent writer of the same key can never
    // clobber another write's temporary file before its rename.
    final temporary = File(
      '${file.path}.${DateTime.now().microsecondsSinceEpoch}.tmp',
    );
    try {
      await temporary.writeAsString(value, flush: true);
      // Rename replaces the destination. Deleting it first would lose the
      // previous value if publishing the temporary file failed.
      await temporary.rename(file.path);
    } on Exception {
      if (await temporary.exists()) await temporary.delete();
      rethrow;
    }
  }

  @override
  Future<void> delete(String key) => _serialize(key, () async {
    final file = _file(await _dir(), key);
    if (await file.exists()) await file.delete();
  });

  Future<JsonFileInfo?> _info(File file) async {
    if (await FileSystemEntity.type(file.path, followLinks: false) !=
        FileSystemEntityType.file) {
      return null;
    }
    final stat = await file.stat();
    return stat.type == FileSystemEntityType.file
        ? (bytes: stat.size, modified: stat.modified)
        : null;
  }

  @override
  Future<JsonFileInfo?> fileInfo(String key) =>
      _serialize(key, () async => _info(_file(await _dir(), key)));

  @override
  Future<bool> deleteIfFileUnchanged(String key, JsonFileInfo expected) =>
      _serialize(key, () async {
        final file = _file(await _dir(), key);
        if (await _info(file) != expected) return false;
        await file.delete();
        return true;
      });

  @override
  Future<bool> deleteIfUnchanged(String key, String expected) =>
      _serialize(key, () async {
        final file = _file(await _dir(), key);
        if (!await file.exists() || await file.readAsString() != expected) {
          return false;
        }
        await file.delete();
        return true;
      });

  @override
  Future<List<String>> keys() async {
    final directory = await _dir();
    if (!await directory.exists()) return const [];
    final names = <String>[];
    await for (final entity in directory.list()) {
      if (entity is File && entity.path.endsWith('.json')) {
        names.add(_decode(entity.uri.pathSegments.last));
      }
    }
    return names..sort();
  }

  String _decode(String filename) =>
      filename.substring(0, filename.length - 5).replaceAll('__', '/');
}
