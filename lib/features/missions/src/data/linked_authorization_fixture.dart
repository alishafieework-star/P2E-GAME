import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

typedef DevLinkResponse = ({
  int status,
  String body,
  Map<String, String> headers,
});

/// Development-only BFF contract. This is our own consent simulator, never a
/// replica of an external provider's credential form or production OAuth server.
abstract final class DevLinkedAuthorization {
  static final _operations = <String, _Operation>{};
  static DateTime Function() clock = DateTime.now;
  static void reset() {
    _operations.clear();
    clock = DateTime.now;
  }

  static String _nonce() {
    final random = Random.secure();
    return List.generate(
      32,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  static bool _opaque(Object? value) =>
      value is String && RegExp(r'^[a-f0-9]{64}$').hasMatch(value);
  static DevLinkResponse _json(int status, Map<String, Object?> body) => (
    status: status,
    body: jsonEncode(body),
    headers: const {'cache-control': 'no-store'},
  );
  static const _browserPath = '/v1/missions/account-link/browser';

  static DevLinkResponse authenticated({
    required String account,
    required Map<String, Object?> menu,
    required String method,
    required String path,
    required String body,
    required Uri apiBase,
  }) {
    if (method != 'POST') return _json(405, {'code': 'method'});
    Object? decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException {
      return _json(400, {'code': 'invalid'});
    }
    if (decoded is! Map) return _json(400, {'code': 'invalid'});
    if (path == '/v1/missions/account-link/begin') {
      final provider = decoded['provider'],
          request = decoded['requestId'],
          challenge = decoded['challenge'];
      final rows = menu['linkedAccounts'];
      if (decoded.length != 3 ||
          provider is! String ||
          !_opaque(request) ||
          !_opaque(challenge) ||
          rows is! List) {
        return _json(400, {'code': 'invalid'});
      }
      final matches = rows.where((r) => r is Map && r['id'] == provider);
      if (matches.length != 1 || matches.single['connected'] != false) {
        return _json(409, {'code': 'unavailable'});
      }
      final previous = _operations.values.where(
        (op) => op.account == account && op.request == request,
      );
      _Operation operation;
      if (previous.isNotEmpty) {
        operation = previous.single;
        if (operation.provider != provider ||
            operation.challenge != challenge) {
          return _json(409, {'code': 'request_conflict'});
        }
      } else {
        // Expired operations retain no reusable browser capability.
        _operations.removeWhere(
          (_, op) => clock().difference(op.expires).inMinutes > 5,
        );
        operation = _Operation(
          id: _nonce(),
          ticket: _nonce(),
          state: _nonce(),
          account: account,
          provider: provider,
          name: matches.single['name'] as String,
          request: request as String,
          challenge: challenge as String,
          expires: clock().add(const Duration(minutes: 3)),
        );
        _operations[operation.id] = operation;
      }
      return _json(200, {
        ...operation.receipt,
        'authorizationUrl': apiBase
            .resolve(_browserPath)
            .replace(
              queryParameters: {'op': operation.id, 'ticket': operation.ticket},
            )
            .toString(),
      });
    }
    final id = decoded['operation'];
    final operation = id is String ? _operations[id] : null;
    if (operation == null || operation.account != account) {
      return _json(404, {'code': 'operation_missing'});
    }
    operation.expire(clock());
    if (path == '/v1/missions/account-link/status' && decoded.length == 1) {
      return _json(200, operation.receipt);
    }
    if (path == '/v1/missions/account-link/cancel' && decoded.length == 1) {
      if (operation.status != 'connected') operation.status = 'cancelled';
      return _json(200, operation.receipt);
    }
    if (path == '/v1/missions/account-link/finalize' &&
        decoded.length == 2 &&
        _opaque(decoded['verifier'])) {
      final proof = sha256
          .convert(utf8.encode(decoded['verifier'] as String))
          .toString();
      if (proof != operation.challenge) {
        return _json(403, {'code': 'proof_mismatch'});
      }
      if (operation.status != 'authorized' && operation.status != 'connected') {
        return _json(409, {'code': 'not_authorized'});
      }
      if (operation.status != 'connected') {
        final row = (menu['linkedAccounts'] as List).singleWhere(
          (r) => r['id'] == operation.provider,
        ) as Map;
        row['connected'] = true;
        row['accountLabel'] = menu['username'];
        operation.status = 'connected';
      }
      return _json(200, operation.receipt);
    }
    return _json(400, {'code': 'invalid'});
  }

  static DevLinkResponse browser(
    String method,
    Map<String, String> query,
    String body,
  ) {
    final operation = _operations[query['op']];
    if (operation == null) {
      return _page(404, 'This test operation is unavailable.');
    }
    operation.expire(clock());
    if (method == 'GET') {
      if (query.length != 2 ||
          query['ticket'] != operation.ticket ||
          operation.status != 'pending') {
        return _page(410, 'This test operation has ended.');
      }
      final escape = const HtmlEscape().convert;
      return _page(
        200,
        '<h1>Development connection test</h1><p>This page belongs to the MyGame mock server. It does not sign in to ${escape(operation.name)} or ask for its password.</p>'
        '<form method="post" action="$_browserPath?op=${operation.id}">'
        '<input type="hidden" name="ticket" value="${operation.ticket}">'
        '<input type="hidden" name="state" value="${operation.state}">'
        '<button name="decision" value="approve">Approve test connection</button> '
        '<button name="decision" value="cancel">Cancel</button></form>',
      );
    }
    if (method == 'POST') {
      Map<String, String> fields;
      try {
        fields = Uri.splitQueryString(body);
      } on FormatException {
        return _page(400, 'Invalid test callback.');
      }
      if (query.length != 1 ||
          fields.length != 3 ||
          fields['ticket'] != operation.ticket ||
          fields['state'] != operation.state ||
          !{'approve', 'cancel'}.contains(fields['decision']) ||
          operation.status != 'pending') {
        return _page(403, 'Invalid or reused test callback.');
      }
      operation.status = fields['decision'] == 'approve'
          ? 'authorized'
          : 'cancelled';
      return _page(
        200,
        '<h1>Test response received</h1><p>You can return to MyGame. No external service was authenticated.</p>',
      );
    }
    return _page(405, 'Unsupported request.');
  }

  static DevLinkResponse _page(int status, String content) => (
    status: status,
    body:
        '<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>MyGame development connection test</title><body>$content</body></html>',
    headers: const {
      'content-type': 'text/html; charset=utf-8',
      'cache-control': 'no-store',
      'referrer-policy': 'no-referrer',
      'content-security-policy': "default-src 'none'; form-action 'self'; frame-ancestors 'none'; base-uri 'none'",
      'x-content-type-options': 'nosniff',
    },
  );
}

final class _Operation {
  _Operation({
    required this.id,
    required this.ticket,
    required this.state,
    required this.account,
    required this.provider,
    required this.name,
    required this.request,
    required this.challenge,
    required this.expires,
  });
  final String id, ticket, state, account, provider, name, request, challenge;
  final DateTime expires;
  String status = 'pending';
  void expire(DateTime now) {
    if (!now.isBefore(expires) &&
        status != 'connected' &&
        status != 'cancelled') {
      status = 'expired';
    }
  }

  Map<String, Object?> get receipt => {
    'operation': id,
    'provider': provider,
    'requestId': request,
    'status': status,
    'expiresAt': expires.toUtc().toIso8601String(),
  };
}
