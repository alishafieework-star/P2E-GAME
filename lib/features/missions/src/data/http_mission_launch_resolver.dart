import 'dart:convert';

import '../../../../core/errors/app_failure.dart';
import '../../../../shared/backend/json_transport.dart';
import '../domain/launch_target.dart';

/// Uses the same authenticated transport as every other Mission read.
final class HttpMissionLaunchResolver implements MissionLaunchResolver {
  const HttpMissionLaunchResolver({
    required this.transport,
    required this.base,
  });
  final JsonHttpTransport transport;
  final Uri base;
  @override
  Future<Result<MissionLaunchTarget>> resolve(String id) async {
    try {
      final response = await transport.send(
        uri: base.resolve(
          'v1/missions/launch-targets/${Uri.encodeComponent(id)}',
        ),
        method: JsonMethod.get,
      );
      if (response.status == 401) return const Failure(UnauthorizedFailure());
      if (response.status != 200) return const Failure(NotFoundFailure());
      final data = jsonDecode(response.body);
      if (data is! Map || data['id'] != id || data['name'] is! String) {
        return const Failure(UnknownFailure());
      }
      final kind = data['kind'];
      if ((kind == 'html5' || kind == 'web') && data['url'] is String) {
        final url = Uri.tryParse(data['url'] as String);
        final localDevelopment =
            url?.scheme == 'http' &&
            base.scheme == 'http' &&
            url?.host == base.host;
        if (url == null ||
            (url.scheme != 'https' &&
                !(kind == 'html5' && url.scheme == 'asset') &&
                !localDevelopment)) {
          return const Failure(BusinessFailure('unsupported_launch'));
        }
        return Success(
          MissionLaunchTarget(
            id: id,
            name: data['name'] as String,
            kind: kind == 'web'
                ? MissionLaunchKind.web
                : MissionLaunchKind.html5,
            url: url,
          ),
        );
      }
      if (kind == 'native' &&
          data['packageName'] is String &&
          RegExp(r'^[a-zA-Z][\w]*(\.[a-zA-Z][\w]*)+$')
              .hasMatch(data['packageName'] as String)) {
        return Success(
          MissionLaunchTarget(
            id: id,
            name: data['name'] as String,
            kind: MissionLaunchKind.native,
            packageName: data['packageName'] as String,
          ),
        );
      }
      return const Failure(BusinessFailure('unsupported_launch'));
    } on AppFailure catch (error) {
      return Failure(error);
    } on Exception {
      return const Failure(NetworkFailure());
    }
  }
}
