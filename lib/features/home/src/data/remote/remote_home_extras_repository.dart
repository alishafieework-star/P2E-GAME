import 'package:mygame_p2e/core/errors/app_failure.dart';

import '../../domain/home_extras.dart';
import '../../domain/home_extras_repository.dart';

/// No production Home-extras endpoint is invented here.
final class RemoteHomeExtrasRepository implements HomeExtrasRepository {
  const RemoteHomeExtrasRepository();

  @override
  Future<Result<HomeExtras>> load() async =>
      const Failure(BusinessFailure('not_configured'));
}
