import 'package:mygame_p2e/core/errors/app_failure.dart';

import 'home_extras.dart';

abstract interface class HomeExtrasRepository {
  Future<Result<HomeExtras>> load();
}
