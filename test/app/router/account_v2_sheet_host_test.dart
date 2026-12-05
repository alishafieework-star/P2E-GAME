import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/app/startup/startup_controller.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_sheet_surface.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/navigation/app_locations.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

/// Entry precondition only; the product's real router, page builders, barrier,
/// transitions, source screens and PopScope remain under test.
class _ReadyStartup extends StartupController {
  @override
  StartupState build() => StartupState.ready;
}

void main() {
  for (final reduced in [false, true]) {
    testWidgets(
      'real router keeps new menu/scroll beneath source sheets reduced=$reduced',
      (tester) async {
        tester.view.physicalSize = const Size(402, 874);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = const FakeViewPadding(top: 54, bottom: 12);
        tester.view.viewPadding = const FakeViewPadding(top: 54, bottom: 12);
        addTearDown(tester.view.reset);
        var requests = 0;
        final response = Completer<void>();
        final container = ProviderContainer(
          overrides: [
            startupControllerProvider.overrideWith(_ReadyStartup.new),
            accountMenuDataProvider.overrideWith(
              (_) async => const {
                'username': 'server_account',
                'contact': '+98 900 111 2233',
                'level': 11,
                'savedAddressCount': 2,
                'activeInventoryCount': 3,
                'verificationNeeded': true,
              },
            ),
            profileProvider.overrideWith(
              (_) async => const Profile(displayName: 'Server account'),
            ),
            balanceProvider.overrideWith(
              (_) async => const Balance(points: 12450, coins: 1450),
            ),
            accountMenuLogoutProvider.overrideWithValue(() {
              requests++;
              return response.future;
            }),
          ],
        );
        addTearDown(container.dispose);
        container
            .read(sessionControllerProvider.notifier)
            .update(SessionStatus.signedIn);
        final routerSubscription = container.listen(
          appRouterProvider,
          (_, _) {},
        );
        addTearDown(routerSubscription.close);
        final router = container.read(appRouterProvider);
        router.go(AppLocations.accountMenu);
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
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(disableAnimations: reduced),
                child: RepaintBoundary(
                  key: const ValueKey('router.capture'),
                  child: child!,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final s = AppLocalizations.of(
          tester.element(find.byType(AccountMenuScreen)),
        );
        await tester.scrollUntilVisible(find.text(s.accountMenuSignOut), 100);
        await tester.ensureVisible(find.text(s.accountMenuSignOut));
        await tester.pumpAndSettle();
        final scroll = tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position;
        final before = scroll.pixels;
        final menuRect = tester.getRect(
          find.byKey(const ValueKey('account.menu.scroll')),
        );
        await tester.tap(find.text(s.accountMenuSignOut));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));
        final entering = tester.getTopLeft(find.byType(AccountSheetSurface));
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '/account/signout');
        final settled = tester.getTopLeft(find.byType(AccountSheetSurface));
        expect(settled.dy, 660);
        expect(entering.dy, reduced ? settled.dy : greaterThan(settled.dy));
        expect(scroll.pixels, before);
        expect(
          tester.getRect(find.byKey(const ValueKey('account.menu.scroll'))),
          menuRect,
        );
        expect(find.text(s.accountMenuHistory), findsNothing);
        final barrier = tester.widget<ModalBarrier>(
          find.byType(ModalBarrier).last,
        );
        expect(barrier.color!.a, closeTo(.8, .001));
        if (reduced) {
          await captureProductEvidence(
            tester,
            find.byKey(const ValueKey('router.capture')),
            'settings-phase02-signout-current-menu-host',
            configuration: {
              'sourceNode': '23168:224555',
              'hostReconciliation': 'D-238 new Main/current scroll',
              'fixture': 'real app router with explicit server read inputs; no HTTP/teardown verdict',
              'locale': 'en',
              'textScale': 1,
            },
          );
        }
        final exitControl = find.byWidgetPredicate(
          (widget) =>
              widget is AppButton &&
              widget.elementId == 'account.signout.sheet.primary',
        );
        await tester.tap(exitControl);
        await tester.pump();
        await tester.tap(exitControl);
        await tester.pump();
        expect(requests, 1);
        await router.routerDelegate.navigatorKey.currentState!.maybePop();
        await tester.pump();
        expect(router.state.uri.path, '/account/signout');
        response.completeError(const OfflineFailure());
        await tester.pumpAndSettle();
        expect(find.text(s.shopOffline), findsOneWidget);
        expect(find.text(s.accountDetailRetry), findsOneWidget);
        expect(
          container.read(sessionControllerProvider),
          SessionStatus.signedIn,
        );
        await tester.tap(find.text(s.accountDetailStay));
        await tester.pumpAndSettle();
        expect(router.state.uri.path, AppLocations.accountMenu);
        expect(scroll.pixels, before);
        router.push<void>('/account/signout');
        await tester.pumpAndSettle();
        container.read(accountLogoutCleanupProvider.notifier).update(true);
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(200, 250));
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '/account/signout');
        await router.routerDelegate.navigatorKey.currentState!.maybePop();
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '/account/signout');
        container.read(accountLogoutCleanupProvider.notifier).update(false);
        await tester.pumpAndSettle();
        await tester.tap(find.text(s.accountDetailStay));
        await tester.pumpAndSettle();
        router.push<void>('/account/help');
        await tester.pumpAndSettle();
        expect(find.text(s.accountDetailNeedHelp), findsOneWidget);
        expect(tester.getTopLeft(find.byType(AccountSheetSurface)).dy, 660);
        expect(scroll.pixels, before);
        // Barrier dismissal is tested independently from Stay and system Back.
        await tester.tapAt(const Offset(200, 250));
        await tester.pumpAndSettle();
        expect(router.state.uri.path, AppLocations.accountMenu);
        expect(scroll.pixels, before);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
