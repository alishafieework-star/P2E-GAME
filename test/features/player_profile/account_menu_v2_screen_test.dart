import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_menu_item.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_menu_view.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/navigation/app_locations.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

class _Gateway implements AccountMenuGateway {
  final responses = <Future<AccountMenuData>>[];
  int calls = 0;
  AppFailure? fallbackFailure;
  @override
  Future<AccountMenuData> load() {
    calls++;
    if (responses.isEmpty && fallbackFailure != null) {
      return Future.error(fallbackFailure!);
    }
    return responses.removeAt(0);
  }

  @override
  Future<AccountMenuData> save(AccountMenuData values) =>
      throw StateError('Unused');
}

Future<(ProviderContainer, GoRouter)> _mount(
  WidgetTester tester,
  _Gateway gateway,
) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      accountMenuGatewayProvider.overrideWithValue(gateway),
      profileProvider.overrideWith(
        (_) async => const Profile(displayName: 'Server profile'),
      ),
      balanceProvider.overrideWith(
        (_) async => const Balance(points: 7654, coins: 321),
      ),
    ],
  );
  addTearDown(container.dispose);
  container
      .read(sessionControllerProvider.notifier)
      .update(SessionStatus.signedIn);
  final router = GoRouter(
    initialLocation: AppLocations.accountMenu,
    routes: [
      GoRoute(
        path: AppLocations.accountMenu,
        builder: (_, _) => const UiIdentityScope(
          routeName: 'account.menu',
          child: AccountMenuScreen(),
        ),
      ),
      for (final path in [
        AppLocations.home,
        AppLocations.profile,
        AppLocations.shopInventory,
        '/account/edit',
        '/account/plus',
        '/account/wallet',
        '/account/games',
        '/account/invite',
        '/account/settings',
        '/account/switch',
        '/account/signout',
        '/legal/terms',
        '/legal/privacy',
      ])
        GoRoute(
          path: path,
          builder: (_, _) => Scaffold(body: Text('Test destination $path')),
        ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  return (container, router);
}

const _content = <String, Object?>{
  'username': 'server_account',
  'contact': '+98 900 111 2233',
  'level': 27,
  'savedAddressCount': 0,
  'activeInventoryCount': 4,
  'verificationNeeded': false,
};

void main() {
  testWidgets(
    'server content and shared balance render without source sample defaults',
    (tester) async {
      final gateway = _Gateway()..responses.add(Future.value(_content));
      final (_, router) = await _mount(tester, gateway);
      await tester.pumpAndSettle();
      expect(gateway.calls, 1);
      expect(find.text('server_account'), findsOneWidget);
      expect(find.text('7,654'), findsOneWidget);
      expect(find.text('321'), findsOneWidget);
      expect(find.text('27'), findsOneWidget);
      expect(find.text('0 saved'), findsOneWidget);
      expect(find.text('4 active'), findsOneWidget);
      expect(find.text('12,450'), findsNothing);
      final s = AppLocalizations.of(
        tester.element(find.byType(AccountMenuView)),
      );
      expect(find.text(s.accountMenuVerifyNow), findsNothing);
      expect(find.text(s.accountMenuHistory), findsNothing);
      expect(find.text(s.accountMenuLanguage), findsNothing);
      final addressBook = find.byWidgetPredicate(
        (w) => w is AccountMenuItem && w.kind == AccountMenuItemKind.addresses,
      );
      await tester.scrollUntilVisible(addressBook, 100);
      expect(tester.widget<AccountMenuItem>(addressBook).onPressed, isNotNull);
      // D-476: Help & FAQ opens the Help Center.
      final help = find.byWidgetPredicate(
        (w) => w is AccountMenuItem && w.kind == AccountMenuItemKind.help,
      );
      await tester.scrollUntilVisible(help, 100);
      expect(tester.widget<AccountMenuItem>(help).onPressed, isNotNull);
      for (final kind in [AccountMenuItemKind.verification]) {
        final finder = find.byWidgetPredicate(
          (w) => w is AccountMenuItem && w.kind == kind,
        );
        await tester.scrollUntilVisible(finder, 100);
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        expect(tester.widget<AccountMenuItem>(finder).onPressed, isNull);
        await tester.tap(finder);
        await tester.pumpAndSettle();
        expect(router.state.uri.path, AppLocations.accountMenu);
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'loading, offline, retry, missing data and reload do not retain identity',
    (tester) async {
      final first = Completer<AccountMenuData>();
      final gateway = _Gateway()
        ..fallbackFailure = const OfflineFailure()
        ..responses.add(first.future);
      final (container, _) = await _mount(tester, gateway);
      await tester.pump();
      final s = AppLocalizations.of(
        tester.element(find.byType(AccountMenuScreen)),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('ardeshir_r'), findsNothing);
      first.completeError(const OfflineFailure());
      await tester.pumpAndSettle();
      expect(find.text(s.shopOffline), findsOneWidget);
      gateway.responses.add(Future.value(_content));
      await tester.tap(find.text(s.accountDetailRetry));
      await tester.pumpAndSettle();
      expect(gateway.calls, 6);
      expect(find.text('server_account'), findsOneWidget);
      final reload = Completer<AccountMenuData>();
      gateway.responses.add(reload.future);
      container.invalidate(accountMenuDataProvider);
      await tester.pump();
      expect(find.text('server_account'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      reload.complete(const {});
      await tester.pumpAndSettle();
      expect(find.text('server_account'), findsNothing);
      expect(find.text(s.homeValueUnknown), findsWidgets);
      expect(find.text('0 saved'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'approved destinations coalesce rapid taps and restore menu scroll',
    (tester) async {
      final gateway = _Gateway()..responses.add(Future.value(_content));
      final (_, router) = await _mount(tester, gateway);
      await tester.pumpAndSettle();
      final s = AppLocalizations.of(
        tester.element(find.byType(AccountMenuScreen)),
      );
      for (final (label, path) in [
        (s.accountMenuManage, '/account/edit'),
        (s.accountMenuPlus, '/account/plus'),
        (s.accountMenuProfile, AppLocations.profile),
        (s.accountMenuInventory, AppLocations.shopInventory),
        (s.accountMenuWallet, '/account/wallet'),
        (s.accountMenuGames, '/account/games'),
        (s.accountMenuInvite, '/account/invite'),
        (s.accountMenuSettings, '/account/settings'),
        (s.accountMenuSignOut, '/account/signout'),
        (s.accountMenuTerms, '/legal/terms'),
        (s.accountMenuPrivacy, '/legal/privacy'),
      ]) {
        final scroll = tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position;
        scroll.jumpTo(0);
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(find.text(label), 100);
        await tester.ensureVisible(find.text(label));
        await tester.pumpAndSettle();
        final offset = scroll.pixels;
        await tester.tap(find.text(label));
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(router.state.uri.path, path);
        router.pop();
        await tester.pumpAndSettle();
        expect(router.state.uri.path, AppLocations.accountMenu);
        expect(
          tester
              .state<ScrollableState>(find.byType(Scrollable).first)
              .position
              .pixels,
          offset,
        );
      }
      await tester.tap(find.byKey(const ValueKey('account.menu.close')));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppLocations.home);
      expect(tester.takeException(), isNull);
    },
  );
}
