import 'dart:convert';
import 'dart:io';

/// Posts one debug line from VM, desktop and mobile targets.
void postScrollDebugLine(String line) {
  for (final host in ['10.0.2.2', '127.0.0.1']) {
    final client = HttpClient()
      ..connectionTimeout = const Duration(milliseconds: 300);
    client
        .postUrl(
          Uri.parse(
            'http://$host:7720/ingest/c0b039f1-007e-4921-8e17-0d2997b3a341',
          ),
        )
        .then((request) {
          request.headers
            ..set(HttpHeaders.contentTypeHeader, 'application/json')
            ..set('X-Debug-Session-Id', '3881ce');
          request.add(utf8.encode(line));
          return request.close();
        })
        .then((response) {
          response.drain();
          client.close();
        })
        .catchError((_) {
          client.close(force: true);
        });
  }
}
