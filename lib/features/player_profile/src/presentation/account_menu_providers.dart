import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/session/session.dart';
import '../../../../core/errors/retry_policy.dart';
import '../data/account_menu_content_provider.dart';
import '../domain/account_menu_content.dart';
import '../domain/account_menu_data.dart';
import '../domain/account_destination_models.dart';

final accountMenuGatewayProvider = Provider<AccountMenuGateway?>((_) => null);
final accountOperationsProvider = Provider<AccountOperations?>((_) => null);
final addAccountSessionProvider = Provider.autoDispose<AddAccountSession?>(
  (_) => null,
);
final accountAdditionAvailableProvider = Provider<bool>((_) => false);
final accountInstalledPackageProvider = FutureProvider.autoDispose
    .family<bool, String>((ref, package) => false);
final accountBookmarksProvider = Provider.autoDispose
    .family<List<LibraryGame>?, String>((ref, languageCode) => null);
final accountGameLaunchProvider =
    Provider<Future<void> Function(String, String)?>((_) => null);
final accountInviteShareProvider = Provider<Future<void> Function(Uri, Rect?)?>(
  (_) => null,
);
final accountMenuLogoutProvider = Provider<Future<void> Function()?>(
  (_) => null,
);

final accountMenuDataProvider = FutureProvider.autoDispose<AccountMenuData?>(
  retry: retryTransient,
  (ref) {
    ref.watch(sessionScopeProvider);
    if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
      return null;
    }
    return ref.watch(accountMenuGatewayProvider)?.load();
  },
);

/// Typed v2 projection of the shared request, retaining its lifecycle/errors.
/// No second request, sample defaults or authentication inference is introduced.
final accountMenuContentProvider =
    Provider.autoDispose<AsyncValue<AccountMenuContent?>>((ref) {
      final state = ref.watch(accountMenuDataProvider);
      final decode = ref.watch(accountMenuContentDecoderProvider);
      // AsyncValue can retain old data during reload. Do not project an
      // earlier account's identity into replacement loading/error states.
      if (state.isLoading) return const AsyncLoading();
      if (state.hasError) return AsyncError(state.error!, state.stackTrace!);
      return state.whenData((data) => data == null ? null : decode(data));
    });
