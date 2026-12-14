// Development-only host tool (D-037–D-042: removable, no runtime, pubspec or CI reference).
//
// Local test proxy in front of the Docker gateway for auth connection tests.
// The Development backend allow-lists only https://player.dev.p2e.example.com as a
// player Origin, and the gateway requires Origin == the called host. This proxy lets
// the app (or a test harness) call http://127.0.0.1:8998 (emulator: http://10.0.2.2:8998)
// while the gateway sees the allow-listed player host. Nothing in the backend changes.
//
// It also prints one line per request, in arrival order, without bodies, cookie
// values, passwords or codes.
//
// Usage: dart run dev_tools/auth_gateway_proxy/proxy.dart [--port 8998]
//        [--upstream http://127.0.0.1:8999] [--host player.dev.p2e.example.com]
//        [--front http://127.0.0.1:4002]   (DevOps panel: --port 4012 --host devops.dev.p2e.example.com)
import 'dart:convert';
import 'dart:io';

Future<void> main(List<String> args) async {
  String option(String name, String fallback) {
    final index = args.indexOf('--$name');
    return index >= 0 && index + 1 < args.length ? args[index + 1] : fallback;
  }

  final port = int.parse(option('port', '8998'));
  final upstream = Uri.parse(option('upstream', 'http://127.0.0.1:8999'));
  final playerHost = option('host', 'player.dev.p2e.example.com');
  final playerOrigin = 'https://$playerHost';
  // Optional: serve a panel front (e.g. http://127.0.0.1:4002) for every non-/api path,
  // so a production panel build works on one origin like it does behind nginx.
  final frontArg = option('front', '');
  final front = frontArg.isEmpty ? null : Uri.parse(frontArg);
  final client = HttpClient()..autoUncompress = false;
  var sequence = 0;

  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  stdout.writeln(
    'auth proxy http://127.0.0.1:$port -> $upstream as $playerOrigin',
  );

  await for (final request in server) {
    final id = ++sequence;
    final started = DateTime.now();
    try {
      final body = await request.fold<List<int>>(
        <int>[],
        (all, chunk) => all..addAll(chunk),
      );
      final toFront = front != null && !request.uri.path.startsWith('/api/');
      final hadOrigin = request.headers.value('origin') != null;
      final target = (toFront ? front : upstream).replace(
        path: request.uri.path,
        query: request.uri.hasQuery ? request.uri.query : null,
      );
      final out = await client.openUrl(request.method, target);
      out.followRedirects = false;
      request.headers.forEach((name, values) {
        if (!toFront && const {'host', 'origin', 'referer'}.contains(name) ||
            name == 'content-length') {
          return;
        }
        for (final value in values) {
          out.headers.add(name, value, preserveHeaderCase: true);
        }
      });
      if (!toFront) {
        // Port 80 is the default of the http upstream, so the Host header carries
        // no port and matches the player Origin exactly.
        out.headers.host = playerHost;
        out.headers.port = 80;
        out.headers.set('X-Forwarded-Proto', 'https');
        out.headers.set('X-Forwarded-Host', playerHost);
        if (hadOrigin) out.headers.set('Origin', playerOrigin);
      }
      out.contentLength = body.length;
      out.add(body);
      final response = await out.close();
      final answer = await response.fold<List<int>>(
        <int>[],
        (all, chunk) => all..addAll(chunk),
      );

      request.response.statusCode = response.statusCode;
      response.headers.forEach((name, values) {
        if (const {
          'transfer-encoding',
          'content-length',
          'connection',
        }.contains(name)) {
          return;
        }
        for (final value in values) {
          request.response.headers.add(name, value, preserveHeaderCase: true);
        }
      });
      request.response.contentLength = answer.length;
      request.response.add(answer);
      await request.response.close();

      if (toFront) continue;
      final cookiesSent = request.cookies.map((c) => c.name).toSet().toList()
        ..sort();
      final cookiesSet = response.cookies.map((c) => c.name).toSet().toList()
        ..sort();
      final elapsed = DateTime.now().difference(started).inMilliseconds;
      stdout.writeln(
        '#$id ${started.toIso8601String().substring(11, 23)} '
        '${request.method} ${request.uri.path} -> ${response.statusCode} '
        '${_errorCode(answer)} ${elapsed}ms '
        'xPlayerAuth=${request.headers.value('x-player-auth') ?? '-'} '
        'origin=${hadOrigin ? 'yes' : 'no'} '
        'cookiesIn=$cookiesSent cookiesOut=$cookiesSet'
        '${_dataKeys(answer)}',
      );
    } on Object catch (error) {
      stdout.writeln(
        '#$id ${request.method} ${request.uri.path} -> PROXY ERROR $error',
      );
      try {
        request.response.statusCode = HttpStatus.badGateway;
        await request.response.close();
      } on Object {
        // The client is gone.
      }
    }
  }
}

String _errorCode(List<int> body) {
  try {
    final json = jsonDecode(utf8.decode(body));
    if (json is Map && json['errorCode'] != null)
      return 'errorCode=${json['errorCode']}';
  } on Object {
    // Not JSON.
  }
  return '';
}

/// Names (not values) of the envelope's data fields, to see the contract shape.
String _dataKeys(List<int> body) {
  try {
    final json = jsonDecode(utf8.decode(body));
    if (json is Map && json['data'] is Map) {
      return ' data{${(json['data'] as Map).keys.join(',')}}';
    }
  } on Object {
    // Not JSON.
  }
  return '';
}
