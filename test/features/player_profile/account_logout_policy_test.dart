import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_signout_sheet.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

void main() {
  testWidgets('failed pending check requires explicit Retry before Exit', (
    tester,
  ) async {
    var checks = 0;
    final container = ProviderContainer(
      overrides: [
        accountLogoutPreflightProvider.overrideWithValue(() async {
          checks++;
          if (checks == 1) throw StateError('Controlled pending check failure');
          return false;
        }),
        accountMenuLogoutProvider.overrideWithValue(() async {}),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const UiIdentityScope(
            routeName: 'account.signout.fixture',
            child: AccountSignoutSheet(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(checks, 1);
    expect(
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, 'Exit'))
          .onPressed,
      isNull,
    );
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(checks, 2);
    expect(
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, 'Exit'))
          .onPressed,
      isNotNull,
    );
  });
  for (final pending in [false, true]) {
    testWidgets(
      'server preflight pending=$pending gates Exit and local cleanup locks Stay/Back',
      (tester) async {
        tester.view.physicalSize = const Size(402, 874);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final checked = Completer<bool>();
        var checks = 0, exits = 0;
        late ProviderContainer container;
        container = ProviderContainer(
          overrides: [
            accountLogoutPreflightProvider.overrideWithValue(() {
              checks++;
              return checked.future;
            }),
            accountMenuLogoutProvider.overrideWithValue(() async {
              exits++;
              container
                  .read(accountLogoutCleanupProvider.notifier)
                  .update(true);
              throw StateError('Controlled local cleanup error');
            }),
          ],
        );
        addTearDown(container.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppThemeFactory.build(
                brightness: Brightness.dark,
                skin: productSkin,
              ),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const UiIdentityScope(
                routeName: 'account.signout.fixture',
                child: RepaintBoundary(
                  key: ValueKey('d241.capture'),
                  child: AccountSignoutSheet(),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        final buttons = find.byType(AppButton);
        expect(tester.widget<AppButton>(buttons.last).onPressed, isNull);
        expect(checks, 1);
        checked.complete(pending);
        await tester.pumpAndSettle();
        final context = tester.element(find.byType(AccountSignoutSheet));
        final warning = AppLocalizations.of(context)
            .accountPendingPaymentWarning;
        expect(
          find.textContaining(warning),
          pending ? findsOneWidget : findsNothing,
        );
        if (pending) {
          await captureProductEvidence(
            tester,
            find.byKey(const ValueKey('d241.capture')),
            'settings-phase02-d241-pending-warning',
            configuration: {
              'locale': 'en',
              'dpr': 1,
              'textScale': 1,
              'scenario': 'actual Sign Out composition with explicit server-pending test response',
              'decision': 'D-241',
            },
          );
        }
        await tester.tap(find.text('Exit'));
        await tester.pumpAndSettle();
        expect(exits, 1);
        if (pending) {
          await captureProductEvidence(
            tester,
            find.byKey(const ValueKey('d241.capture')),
            'settings-phase02-d241-cleanup-retry',
            configuration: {
              'locale': 'en',
              'dpr': 1,
              'textScale': 1,
              'scenario': 'confirmed logout; controlled local cleanup error; Stay and Back blocked',
              'decision': 'D-241',
            },
          );
        }
        expect(tester.widget<PopScope>(find.byType(PopScope)).canPop, isFalse);
        expect(
          tester
              .widget<AppButton>(find.widgetWithText(AppButton, 'Stay'))
              .onPressed,
          isNull,
        );
        final retry = find.text('Try again');
        expect(retry, findsWidgets);
        await tester.tap(retry.last);
        await tester.pumpAndSettle();
        expect(exits, 2);
        expect(checks, 1);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
