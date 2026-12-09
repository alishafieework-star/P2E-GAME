import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/json_store.dart';
import 'session_recovery_store.dart';

final confirmedLogoutStoreProvider = Provider<ConfirmedLogoutStore>(
  (ref) => ConfirmedLogoutStore(ref.watch(sessionRecoveryStoreProvider)),
);

/// D-311: local cleanup metadata only. It contains no cookie/token and cannot
/// authenticate a user or authorize a payment/claim.
final class ConfirmedLogoutRecord {
  ConfirmedLogoutRecord({
    required this.server,
    required this.userId,
    required this.credentialFingerprint,
    required this.pushUnbound,
    required Iterable<String> pending,
    required Iterable<String> resolved,
    this.accountDeleted = false,
  }) : pending = List.unmodifiable(pending),
       resolved = List.unmodifiable(resolved);

  final Uri server;
  final String userId, credentialFingerprint;
  final bool pushUnbound;
  final bool accountDeleted;
  final List<String> pending, resolved;

  String encode() => jsonEncode({
    'version': 1,
    'server': server.toString(),
    'userId': userId,
    'credentialFingerprint': credentialFingerprint,
    'pushUnbound': pushUnbound,
    'pending': pending,
    'resolved': resolved,
    if (accountDeleted) 'accountDeleted': true,
  });

  static ConfirmedLogoutRecord decode(String raw, Uri server) {
    final value = jsonDecode(raw);
    bool ids(Object? input) =>
        input is List && input.every((id) => id is String && id.isNotEmpty);
    if (value is! Map<String, dynamic> ||
        value['version'] != 1 ||
        value['server'] != server.toString() ||
        value['userId'] is! String ||
        (value['userId'] as String).isEmpty ||
        value['credentialFingerprint'] is! String ||
        !RegExp(r'^[a-f0-9]{64}$')
            .hasMatch(value['credentialFingerprint'] as String) ||
        value['pushUnbound'] is! bool ||
        (value.containsKey('accountDeleted') &&
            value['accountDeleted'] is! bool) ||
        !ids(value['pending']) ||
        !ids(value['resolved'])) {
      throw const FormatException('Invalid confirmed logout record');
    }
    final pending = List<String>.from(value['pending'] as List);
    final resolved = List<String>.from(value['resolved'] as List);
    if (pending.any(resolved.contains)) {
      throw const FormatException('Conflicting confirmed logout references');
    }
    return ConfirmedLogoutRecord(
      server: server,
      userId: value['userId'] as String,
      credentialFingerprint: value['credentialFingerprint'] as String,
      pushUnbound: value['pushUnbound'] as bool,
      pending: pending,
      resolved: resolved,
      accountDeleted: value['accountDeleted'] == true,
    );
  }
}

/// Write-once until completion: retries never replace/delete an existing receipt
/// before a new write. The underlying file store publishes a flushed new file.
final class ConfirmedLogoutStore {
  ConfirmedLogoutStore(this.store);
  final JsonStore store;
  Future<void> _writes = Future.value();

  String _key(Uri server) {
    if (!['http', 'https'].contains(server.scheme) ||
        server.host.isEmpty ||
        server.userInfo.isNotEmpty ||
        server.hasQuery ||
        server.hasFragment) {
      throw ArgumentError('A credential-free backend base URI is required');
    }
    return 'confirmed-logout/${sha256.convert(utf8.encode(server.toString()))}';
  }

  Future<ConfirmedLogoutRecord?> load(Uri server) async {
    await _writes;
    final raw = await store.read(_key(server));
    return raw == null ? null : ConfirmedLogoutRecord.decode(raw, server);
  }

  Future<void> _serialize(Future<void> Function() action) {
    final result = _writes.then((_) => action());
    _writes = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  Future<void> save(ConfirmedLogoutRecord record) => _serialize(() async {
    final key = _key(record.server);
    final encoded = record.encode();
    // Validate the same strict shape before any mutation.
    ConfirmedLogoutRecord.decode(encoded, record.server);
    final raw = await store.read(key);
    if (raw != null) {
      if (ConfirmedLogoutRecord.decode(raw, record.server).encode() !=
          encoded) {
        throw StateError('A different confirmed logout still needs recovery');
      }
      return;
    }
    await store.write(key, encoded);
  });

  Future<void> remove(ConfirmedLogoutRecord record) => _serialize(() async {
    final key = _key(record.server);
    final raw = await store.read(key);
    if (raw == null) return;
    if (ConfirmedLogoutRecord.decode(raw, record.server).encode() !=
        record.encode()) {
      throw StateError('Confirmed logout record changed during recovery');
    }
    await store.delete(key);
  });
}
