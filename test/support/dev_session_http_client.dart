import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/shop/shop_data.dart';

/// HTTP-client seam around the actual development handler. It exercises cookie
/// attachment/absorption and session revisions in IoJsonTransport, without a
/// network socket. It never logs credential values or claims live HTTP proof.
class DevSessionHttpBackend {
  Future<void> Function(String? token, Uri uri)? beforeResponse;
  Future<void> Function(Uri uri, OtpApiResponse response)? afterResponse;
  int requests = 0;
  Future<OtpApiResponse> handle(
    Uri uri,
    String method,
    String body,
    List<Cookie> cookies,
  ) async {
    final token = cookies
        .where((cookie) => cookie.name == 'AuthToken')
        .firstOrNull
        ?.value;
    requests++;
    await beforeResponse?.call(token, uri);
    final identity = token == null ? null : DevOtpApi.identityForSession(token);
    if (uri.path.startsWith('/v1/missions')) {
      final response = await DevMissionsApi.handle(
        MissionsApiRequest(
          method: method,
          path: uri.path,
          body: body,
          query: uri.queryParameters,
          accountKey: identity?['id'],
          verifiedIdentity:
              identity != null &&
              DevIdentityVerificationApi.verifiedUser(identity['id']!),
          accountUsername: identity?['username'],
          accountContact: identity?['contact'],
          accountPasswordChangedAt: token == null
              ? null
              : DevOtpApi.passwordChangedAtForSession(token),
        ),
      );
      if (response.revokeSession && token != null) {
        DevOtpApi.revokeSession(token);
      }
      return OtpApiResponse(response.status, response.body);
    }
    if (uri.path.startsWith('/v1/shop')) {
      final response = DevShopApi.handle(
        ShopApiRequest(
          method: method,
          path: uri.path,
          body: body,
          query: uri.queryParameters,
          accountKey: identity?['id'],
          verifiedIdentity:
              identity != null &&
              DevIdentityVerificationApi.verifiedUser(identity['id']!),
        ),
      );
      return OtpApiResponse(response.status, response.body);
    }
    final response = DevOtpApi.handle(
      OtpApiRequest(
        method: method,
        path: uri.path,
        body: body,
        authToken: token,
        savedAddressCount: DevMissionsApi.savedAddressCount,
      ),
    );
    if (response.deletedAccountId case final deleted?) {
      DevMissionsApi.eraseDeletedAccount(deleted);
    }
    await afterResponse?.call(uri, response);
    return response;
  }
}

class DevSessionHttpClient implements HttpClient {
  DevSessionHttpClient(this.backend);
  final DevSessionHttpBackend backend;
  bool closed = false;
  @override
  Future<HttpClientRequest> getUrl(Uri uri) async =>
      _Request(backend, uri, 'GET');
  @override
  Future<HttpClientRequest> postUrl(Uri uri) async =>
      _Request(backend, uri, 'POST');
  @override
  void close({bool force = false}) {
    closed = true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Request implements HttpClientRequest {
  _Request(this.backend, this.uri, this.method);
  final DevSessionHttpBackend backend;
  @override
  final Uri uri;
  @override
  final String method;
  @override
  final headers = _Headers();
  @override
  final cookies = <Cookie>[];
  @override
  bool followRedirects = true;
  final _body = StringBuffer();
  bool _aborted = false;
  @override
  void write(Object? object) => _body.write(object);
  @override
  void abort([Object? exception, StackTrace? stackTrace]) {
    _aborted = true;
  }

  @override
  Future<HttpClientResponse> close() async {
    if (_aborted) throw const HttpException('Aborted test request');
    final result = await backend.handle(uri, method, _body.toString(), cookies);
    if (_aborted) throw const HttpException('Aborted test request');
    return _Response(result);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Response extends Stream<List<int>> implements HttpClientResponse {
  _Response(this.result);
  final OtpApiResponse result;
  @override
  int get statusCode => result.status;
  @override
  HttpHeaders get headers => _Headers();
  @override
  List<Cookie> get cookies => [
    if (result.headers['set-cookie'] case final String raw)
      Cookie.fromSetCookieValue(raw),
  ];
  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream.value(utf8.encode(result.body)).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Headers implements HttpHeaders {
  @override
  set contentType(ContentType? value) {}
  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {}
  @override
  List<String>? operator [](String name) => null;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
