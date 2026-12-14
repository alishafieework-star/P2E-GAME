import 'dart:convert';

import '../../core/errors/app_failure.dart';
import 'json_transport.dart';

/// Reads and writes of the signed-in player APIs behind the gateway.
///
/// One place for the headers, the `{status, data, errorCode}` envelope and the
/// failure mapping (audit 2 §0). Cookies stay inside [transport].
final class ApiClient {
  ApiClient({required this.transport, required this.root, this.origin = ''});

  /// Gateway root, without `/api`, such as `https://host`.
  final Uri root;
  final String origin;
  final JsonHttpTransport transport;

  /// Identical GETs in flight share one request (audit 5, R5).
  final _inFlight = <String, Future<ApiResponse>>{};

  /// Splits `REMOTE_API_BASE` (`.../api/persons`) into the gateway root.
  static Uri rootOf(String personsBase) {
    final uri = Uri.parse(personsBase);
    final segments = uri.pathSegments.where((part) => part.isNotEmpty).toList();
    if (segments.length >= 2 &&
        segments[segments.length - 2] == 'api' &&
        segments.last == 'persons') {
      segments.removeRange(segments.length - 2, segments.length);
    }
    return uri.replace(pathSegments: segments);
  }

  Uri uri(String path) {
    final split = path.indexOf('?');
    final plain = split < 0 ? path : path.substring(0, split);
    final base = root.path.endsWith('/')
        ? root.path.substring(0, root.path.length - 1)
        : root.path;
    return root.replace(
      path: '$base$plain',
      query: split < 0 ? null : path.substring(split + 1),
    );
  }

  Future<ApiResponse> get(String path, {String? etag, Duration? timeout}) {
    final key = '$path ${etag ?? ''}';
    final running = _inFlight[key];
    if (running != null) return running;
    final request = _send(JsonMethod.get, path, etag: etag, timeout: timeout)
        .whenComplete(() {
          _inFlight.remove(key);
        });
    return _inFlight[key] = request;
  }

  Future<ApiResponse> post(String path, {Object? body, Duration? timeout}) =>
      _send(
        JsonMethod.post,
        path,
        body: body ?? const <String, Object?>{},
        timeout: timeout ?? const Duration(seconds: 10),
      );

  Future<ApiResponse> _send(
    JsonMethod method,
    String path, {
    Object? body,
    String? etag,
    Duration? timeout,
  }) async {
    final response = await transport.send(
      uri: uri(path),
      method: method,
      headers: {
        'accept': 'application/json',
        'x-player-auth': '1',
        if (origin.isNotEmpty) 'origin': origin,
        'if-none-match': ?etag,
      },
      body: body,
      timeout: timeout,
    );
    return decode(response);
  }

  /// Maps one response. 304 is a normal answer; a non-JSON body (gateway text
  /// for a stopped service, or a captive portal page) is never read as data.
  static ApiResponse decode(JsonHttpResponse response) {
    final status = response.status;
    final etag = response.header('etag');
    if (status == 304) {
      return ApiResponse(data: null, etag: etag, notModified: true);
    }
    Map<String, Object?>? envelope;
    try {
      final decoded = response.body.isEmpty ? null : jsonDecode(response.body);
      if (decoded is Map<String, Object?>) envelope = decoded;
    } on FormatException {
      envelope = null;
    }
    final code = envelope?['errorCode'];
    final errorCode = code is String ? code : null;
    if (status >= 200 && status < 300) {
      if (envelope == null) throw const ServerFailure();
      return ApiResponse(data: envelope['data'], etag: etag);
    }
    throw switch (status) {
      401 => const UnauthorizedFailure(),
      403 => const ForbiddenFailure(),
      404 when envelope == null => const VersionUnsupportedFailure(),
      _ when errorCode != null && status < 500 => BusinessFailure(errorCode),
      404 => const NotFoundFailure(),
      503 when errorCode != null && errorCode != 'AUTH_UNAVAILABLE' =>
        BusinessFailure(errorCode),
      _ => const ServerFailure(),
    };
  }

  /// A public FileManagement picture. Only GUID-shaped ids make a URL, so a
  /// server value can never point the app at another host (audit 3, D7).
  Uri? fileUrl(Object? guid, {bool preview = false}) {
    if (guid is! String || !_guid.hasMatch(guid)) return null;
    if (guid.replaceAll('-', '').replaceAll('0', '').isEmpty) return null;
    final view = preview ? 'Preview' : 'Thumbnail';
    return uri('/api/file-management/general/$view/$guid');
  }

  static final _guid = RegExp(
    r'^[0-9a-fA-F]{8}-?[0-9a-fA-F]{4}-?[0-9a-fA-F]{4}-?[0-9a-fA-F]{4}-?[0-9a-fA-F]{12}$',
  );
}

final class ApiResponse {
  const ApiResponse({required this.data, this.etag, this.notModified = false});

  final Object? data;
  final String? etag;
  final bool notModified;
}
