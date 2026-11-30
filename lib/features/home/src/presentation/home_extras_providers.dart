import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/core/errors/retry_policy.dart';
import 'package:mygame_p2e/shared/session/session_scope.dart';

import '../domain/home_extras.dart';
import '../domain/home_extras_repository.dart';
import '../domain/why_ad_cache.dart';

final homeExtrasRepositoryProvider = Provider<HomeExtrasRepository>(
  (ref) => throw StateError('Home extras composition missing'),
);

final whyAdCacheProvider = Provider<WhyAdCache>((ref) => WhyAdCache());

final homeExtrasProvider = FutureProvider<HomeExtras>((ref) async {
  final account = ref.watch(sessionScopeProvider).userId ?? '';
  final cache = ref.watch(whyAdCacheProvider);
  final repository = ref.watch(homeExtrasRepositoryProvider);
  switch (await repository.load()) {
    case Success(:final value):
      cache.write(account, value.whyAd);
      return value;
    case Failure(:final error):
      throw error;
  }
}, retry: retryTransient);

/// Sheet copy: the fresh payload, otherwise this account's last copy.
HomeWhyAd? whyAdForAccount(WidgetRef ref) {
  final fresh = ref.watch(homeExtrasProvider).value?.whyAd;
  if (fresh != null) return fresh;
  final account = ref.watch(sessionScopeProvider).userId ?? '';
  return ref.watch(whyAdCacheProvider).read(account);
}
