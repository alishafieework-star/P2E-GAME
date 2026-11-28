import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../domain/player_hub_repository.dart';

final playerHubRepositoryProvider = Provider<PlayerHubRepository>(
  (_) => const UnwiredPlayerHubRepository(),
);
final playerHubLaunchProvider = Provider<Future<void> Function(String)>(
  (_) => (_) async {
    throw const BusinessFailure('not_configured');
  },
);
