enum JsonMethod { get, post }

final class JsonHttpResponse {
  const JsonHttpResponse({
    required this.status,
    required this.body,
    this.headers = const {},
  });

  final int status;
  final String body;
  final Map<String, String> headers;

  String? header(String name) {
    final wanted = name.toLowerCase();
    for (final entry in headers.entries) {
      if (entry.key.toLowerCase() == wanted) return entry.value;
    }
    return null;
  }
}

/// Product HTTP boundary. The IO implementation lives in `lib/app/platform`.
///
/// Cookies stay inside that one client. Callers do not add a second `Cookie`
/// header. [attachAbort] receives the function that aborts the in-flight request.
abstract interface class JsonHttpTransport {
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function() abort)? attachAbort,
  });
}

/// Whether a caller already chose the request language (rule R14).
bool hasAcceptLanguage(Map<String, String> headers) =>
    headers.keys.any((name) => name.toLowerCase() == 'accept-language');
