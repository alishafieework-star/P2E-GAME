import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Feature-owned teardown hook for architecture10.4. Each live Stage registers
/// its actual shutdown operation; no synthetic game or success is supplied.
class ActiveGameSessions {
  final _sessions = <Object, Future<void> Function()>{};
  Future<void>? _ending;
  void Function() register(Future<void> Function() end) {
    if (_ending != null) {
      throw StateError('Account teardown is ending active games');
    }
    final key = Object();
    _sessions[key] = end;
    return () => _sessions.remove(key);
  }

  Future<void> endAll() {
    final pending = _ending;
    if (pending != null) return pending;
    // Schedule after publishing the single-flight marker so a callback cannot
    // register another Stage during shutdown.
    final operation = Future<void>.microtask(() async {
      for (final entry in _sessions.entries.toList()) {
        if (_sessions.containsKey(entry.key)) await entry.value();
      }
    });
    _ending = operation;
    return operation.whenComplete(() => _ending = null);
  }
}

final activeGameSessionsProvider = Provider<ActiveGameSessions>(
  (_) => ActiveGameSessions(),
);
