import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_sheet_surface.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';

Future<void> _mount(
  WidgetTester tester,
  AccountSheetSurface surface, {
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(
    MaterialApp(
      theme: AppThemeFactory.build(
        brightness: Brightness.dark,
        skin: productSkin,
      ),
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Directionality(
          textDirection: direction,
          child: UiIdentityScope(
            routeName: 'account.sheet.fixture',
            child: Align(
              alignment: AlignmentDirectional.bottomCenter,
              child: RepaintBoundary(
                key: const ValueKey('sheet.capture'),
                child: surface,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'pending payment notice proposal uses existing source subtitle layout',
    (tester) async {
      addTearDown(tester.view.reset);
      await _mount(
        tester,
        AccountSheetSurface(
          elementId: 'fixture.pending-proposal',
          usage: AccountSheetUsage.signOut,
          title: 'Log out?',
          subtitle: 'Next time you’ll sign in with your account and your password or a one-time code.\n\nYou have a pending payment. It stays linked to this account. Sign in again to check its status.',
          secondaryLabel: 'Stay',
          onSecondary: () {},
          primaryLabel: 'Exit',
          onPrimary: () {},
        ),
      );
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('sheet.capture')),
        'settings-phase02-pending-signout-proposal',
        configuration: {
          'proposalOnly': true,
          'notProductRuntime': true,
          'nativeSourceSurface': '23168:224620',
        },
      );
      expect(tester.takeException(), isNull);
    },
  );
  for (final usage in [AccountSheetUsage.signOut, AccountSheetUsage.help]) {
    testWidgets('$usage matches source surface, CTA geometry and semantics', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      var primary = 0, secondary = 0;
      final signOut = usage == AccountSheetUsage.signOut;
      await _mount(
        tester,
        AccountSheetSurface(
          elementId: 'fixture.sheet',
          usage: usage,
          title: signOut ? 'Log out?' : 'Need help?',
          subtitle: signOut
              ? 'Next time you’ll sign in with your account and your password or a one-time code.'
              : 'Code not arriving, or locked out? Our support team answers in the in-app chat every day, 9:00–21:00.',
          secondaryLabel: signOut ? 'Stay' : 'Close',
          onSecondary: () => secondary++,
          primaryLabel: signOut ? 'Exit' : 'Contact Support',
          onPrimary: () => primary++,
        ),
      );
      final rect = tester.getRect(find.byType(AccountSheetSurface));
      expect(rect.size, const Size(402, 214));
      final buttons = find.byType(AppButton);
      final secondaryRect = tester.getRect(buttons.first);
      final primaryRect = tester.getRect(buttons.last);
      expect(secondaryRect.left, 16);
      expect(secondaryRect.height, 46);
      expect(primaryRect.height, 46);
      expect(primaryRect.right, 386);
      expect(primaryRect.left - secondaryRect.right, 12);
      expect(rect.bottom - primaryRect.bottom, 16);
      if (signOut) expect(secondaryRect.width, 64);
      final surface = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(AccountSheetSurface),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(
        surface.borderRadius,
        const BorderRadiusDirectional.vertical(top: Radius.circular(24)),
      );
      expect(
        tester.widget<AppButton>(buttons.last).backgroundColor,
        signOut
            ? productSkin.dark.rose500
            : SettingsAccountInstanceColors.primary,
      );
      expect(
        tester.widget<AppButton>(buttons.last).foregroundColor,
        SettingsAccountInstanceColors.onPrimary,
      );
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('sheet.capture')),
        signOut
            ? 'settings-phase02-signout-surface'
            : 'settings-phase02-help-surface',
        configuration: {
          'fixture': 'isolated source surface; no overlay/controller verdict',
          'sourceNode': usage.surfaceNode,
          'locale': 'en',
          'textScale': 1,
        },
      );
      await tester.tap(buttons.first);
      await tester.pumpAndSettle();
      await tester.tap(buttons.last);
      await tester.pumpAndSettle();
      expect((primary, secondary), (1, 1));
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('Persian2x surface grows and keeps both actions reachable', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    var exited = 0;
    await _mount(
      tester,
      AccountSheetSurface(
        elementId: 'fixture.sheet',
        usage: AccountSheetUsage.signOut,
        title: 'از حسابت خارج می‌شی؟',
        subtitle: 'دفعهٔ بعد با حسابت و رمز عبور یا کد یک‌بارمصرف وارد می‌شی.',
        secondaryLabel: 'می‌مونم',
        onSecondary: () {},
        primaryLabel: 'خروج',
        onPrimary: () => exited++,
      ),
      scale: 2,
      direction: TextDirection.rtl,
    );
    expect(
      tester.getSize(find.byType(AccountSheetSurface)).height,
      greaterThan(214),
    );
    await tester.tap(find.text('خروج'));
    await tester.pumpAndSettle();
    expect(exited, 1);
    expect(tester.takeException(), isNull);
  });
}
