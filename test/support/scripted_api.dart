import 'dart:convert';
import 'dart:io';

import 'package:mygame_p2e/shared/backend/api_client.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

/// Answers per path (query included) with a status and a body.
final class ScriptedTransport implements JsonHttpTransport {
  ScriptedTransport(this.replies, {this.onSend});

  Map<String, (int, String)> replies;
  final void Function(Uri uri, Object? body)? onSend;
  final asked = <String>[];

  @override
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function() abort)? attachAbort,
  }) async {
    final path = uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;
    asked.add(path);
    onSend?.call(uri, body);
    final reply = replies[path];
    if (reply == null) return const JsonHttpResponse(status: 404, body: '');
    return JsonHttpResponse(status: reply.$1, body: reply.$2);
  }
}

ApiClient scriptedApi(
  Map<String, (int, String)> replies, {
  void Function(Uri uri, Object? body)? onSend,
}) => ApiClient(
  transport: ScriptedTransport(replies, onSend: onSend),
  root: Uri.parse('https://x.test'),
);

/// A real response recorded from the local backend (docs/api/home/fixtures).
(int, String) fixtureReply(String name) {
  final file = File('docs/api/home/fixtures/$name.json');
  final decoded = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
  return (decoded['status']! as int, jsonEncode(decoded['body']));
}
