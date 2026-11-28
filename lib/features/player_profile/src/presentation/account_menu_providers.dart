import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/session/session.dart';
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

final accountMenuDataProvider = FutureProvider.autoDispose<AccountMenuData?>((
  ref,
) {
  if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
    return null;
  }
  return ref.watch(accountMenuGatewayProvider)?.load();
});
