import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../../features/auth/auth_data.dart';
import '../../features/missions/missions_data.dart';
import '../../features/notifications/notifications_data.dart';

/// D-068: loopback development server. Logs the path and status only.
Future<HttpServer> bindDevOtpServer({int port = DevOtpApi.port}) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  server.listen((request) async {
    final body = await utf8.decoder.bind(request).join();
    final response = DevOtpApi.handle(
      OtpApiRequest(
        method: request.method,
        path: request.uri.path,
        body: body,
        authToken: request.cookies
            .where((cookie) => cookie.name == 'AuthToken')
            .firstOrNull
            ?.value,
      ),
    );
    if (response.deletedAccountId case final deleted?) {
      DevMissionsApi.eraseDeletedAccount(deleted);
      DevNotificationsApi.eraseAccount(deleted);
    }
    stdout.writeln(
      'dev-otp ${request.method} ${request.uri.path} ${response.status}',
    );
    request.response.statusCode = response.status;
    response.headers.forEach(request.response.headers.set);
    request.response.headers.contentType = ContentType.json;
    request.response.write(response.body);
    await request.response.close();
  });
  return server;
}
