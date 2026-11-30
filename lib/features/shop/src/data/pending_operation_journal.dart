import 'dart:convert';

import '../../../../core/storage/json_store.dart';

/// Stores correlation references, never balances, eligibility or payment results.
/// User namespaces survive logout; cache cleanup must never delete this store.
final class PendingOperationJournal {
  PendingOperationJournal(this.store);
  final JsonStore store;
  Future<void> _writes = Future.value();
  String? _activeUser;
  static const _key = 'pending-operations';

  Future<Map<String, dynamic>> _read() async {
    final raw = await store.read(_key);
    if (raw == null) return {};
    final value = jsonDecode(raw);
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Invalid pending journal');
    }
    return value;
  }

  Future<List<String>> references(String userId) async {
    await _writes;
    final values = (await _read())[userId];
    if (values == null) return const [];
    if (values is! Map ||
        values['references'] is! List ||
        (values['references'] as List).any((id) => id is! String)) {
      throw const FormatException('Invalid pending references');
    }
    return List<String>.unmodifiable(values['references'] as List);
  }

  Future<void> reconcile(
    String userId, {
    required Iterable<String> pending,
    required Iterable<String> resolved,
    required bool suspend,
  }) {
    if (suspend && _activeUser == userId) _activeUser = null;
    final operation = _writes.then((_) async {
      final all = await _read();
      final previous = all[userId];
      final ids = <String>{
        if (previous is Map)
          ...List<String>.from(previous['references'] as List),
        ...pending,
      }..removeAll(resolved);
      all[userId] = {'references': ids.toList(), 'suspended': suspend};
      await store.write(_key, jsonEncode(all));
      if (!suspend) _activeUser = userId;
    });
    _writes = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }

  Future<List<String>> visible(String userId) async =>
      _activeUser == userId ? references(userId) : const [];

  /// Called synchronously only after server-validated credential adoption.
  /// Reconciliation/persistence must have finished before that adoption.
  void activateVerified(String? userId) => _activeUser = userId;
}
