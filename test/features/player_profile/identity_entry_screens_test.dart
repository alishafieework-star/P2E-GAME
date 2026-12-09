import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/identity_entry_screens.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/identity_entry_surfaces.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';

IdentityVerificationOptions serverOptions() {
  final login = DevOtpApi.handle(
    OtpApiRequest(
      method: 'POST',
      path: '/auth/phone/password',
      body: jsonEncode({
        'phone': '+989120001111',
        'password': DevOtpApi.phonePassword,
      }),
    ),
  );
  final token = Cookie.fromSetCookieValue(login.headers['set-cookie']!).value;
  final response = DevOtpApi.handle(
    OtpApiRequest(
      method: 'GET',
      path: '/auth/identity/options',
      body: '',
      authToken: token,
    ),
  );
  expect(response.status, 200);
  return IdentityVerificationOptions.fromJson(jsonDecode(response.body));
}

Widget host(
  Widget child, {
  double scale = 1,
  bool rtl = false,
  bool reducedMotion = false,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: AppThemeFactory.build(brightness: Brightness.dark, skin: productSkin),
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: MediaQuery(
    data: MediaQueryData(
      padding: const EdgeInsets.fromLTRB(0, 54, 0, 12),
      textScaler: TextScaler.linear(scale),
      disableAnimations: reducedMotion,
    ),
    child: Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: UiIdentityScope(
        routeName: 'identity.entry.fixture',
        child: RepaintBoundary(
          key: const ValueKey('identity.capture'),
          child: child,
        ),
      ),
    ),
  ),
);

Finder button(String id) =>
    find.byWidgetPredicate((w) => w is AppButton && w.elementId == id);

void main() {
  setUp(DevOtpApi.debugReset);
  testWidgets(
    'Intro artwork reveals once, retains source geometry and honours Reduced Motion',
    (tester) async {
      tester.view.physicalSize = const Size(402, 874);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var starts = 0;
      final hero = IdentityIntroScreen(
        onBack: null,
        onStart: () => starts++,
        hasUnread: true,
      );
      Finder layer(String part) =>
          find.byKey(ValueKey('account.identity.intro.$part.opacity'));
      double opacity(String part) =>
          tester.widget<Opacity>(layer(part)).opacity;

      await tester.pumpWidget(host(hero));
      await tester.pump();
      expect(opacity('card'), 0);
      expect(opacity('badges'), 0);
      final heroRect = tester.getRect(find.byType(IdentityIntroHero));
      final action = button('account.identity.intro.start');
      final actionRect = tester.getRect(action);
      await tester.runAsync(
        () => precacheImage(
          AssetImage(
            SettingsAccountArtwork.kycIntroCard.rasterAssetPath!,
            package: 'p2e_design_system',
          ),
          tester.element(find.byType(IdentityIntroHero)),
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      expect(opacity('card'), greaterThan(0));
      expect(opacity('badges'), 0);
      expect(tester.getRect(action), actionRect);
      expect(tester.getRect(find.byType(IdentityIntroHero)), heroRect);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('identity.capture')),
        'phase08-identity-intro-card-d333',
        configuration: {
          'source': '23168:227006',
          'elapsedMs': 100,
          'scope': 'engineering Intro entrance; card first',
        },
      );

      await tester.pump(const Duration(milliseconds: 120));
      expect(opacity('badges'), allOf(greaterThan(0), lessThan(1)));
      await tester.tap(action);
      expect(starts, 1);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('identity.capture')),
        'phase08-identity-intro-badges-d333',
        configuration: {
          'source': '23168:227006',
          'elapsedMs': 220,
          'scope': 'engineering Intro entrance; badges reveal together',
        },
      );

      await tester.pump(AccountMenuTokens.pagePush);
      expect(opacity('card'), 1);
      expect(opacity('badges'), 1);
      await tester.pumpWidget(host(hero));
      expect(opacity('card'), 1);
      expect(opacity('badges'), 1);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(host(hero, reducedMotion: true));
      expect(opacity('card'), 1);
      expect(opacity('badges'), 1);
      expect(tester.getRect(action), actionRect);
    },
  );
  for (final scale in [1.0, 2.0]) {
    for (final rtl in [false, true]) {
      testWidgets(
        'Intro and document choice source surfaces at ${scale}x RTL=$rtl',
        (tester) async {
          tester.view.physicalSize = Size(
            scale == 1 ? 402 : 320,
            scale == 1 ? 874 : 640,
          );
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          var starts = 0, backs = 0, countries = 0, continues = 0;
          await tester.pumpWidget(
            host(
              IdentityIntroScreen(
                onBack: () => backs++,
                onStart: () => starts++,
                hasUnread: true,
              ),
              scale: scale,
              rtl: rtl,
            ),
          );
          await tester.pumpAndSettle();
          await tester.runAsync(
            () => precacheImage(
              AssetImage(
                SettingsAccountArtwork.kycIntroCard.rasterAssetPath!,
                package: 'p2e_design_system',
              ),
              tester.element(find.byType(IdentityIntroHero)),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            tester.widget<RawImage>(find.byType(RawImage)).image,
            isNotNull,
          );
          expect(find.text('Verify your identity'), findsOneWidget);
          if (scale == 1 && !rtl) {
            expect(tester.getTopLeft(find.byType(IdentityIntroHero)).dy, 118);
            expect(tester.getSize(find.byType(IdentityIntroHero)).height, 190);
            final bounds = tester.getRect(
              button('account.identity.intro.start'),
            );
            expect(bounds.left, 16);
            expect(bounds.right, 386);
            expect(bounds.bottom, 850);
            await captureProductEvidence(
              tester,
              find.byKey(const ValueKey('identity.capture')),
              'phase08-identity-intro',
              configuration: {
                'source': '23168:227000',
                'scope': 'source composition only, not live camera flow',
              },
            );
          }
          await tester.ensureVisible(button('account.identity.intro.start'));
          await tester.tap(button('account.identity.intro.start'));
          await tester.pumpAndSettle();
          expect(starts, 1);
          expect(tester.takeException(), isNull);

          final options = serverOptions();
          var selected = options.document;
          await tester.pumpWidget(
            host(
              StatefulBuilder(
                builder: (context, setState) => IdentityDocumentScreen(
                  options: options,
                  country: options.country,
                  document: selected,
                  onBack: () => backs++,
                  onCountry: () => countries++,
                  onDocument: (value) => setState(() => selected = value),
                  onContinue: () => continues++,
                  hasUnread: true,
                ),
              ),
              scale: scale,
              rtl: rtl,
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Iran'), findsOneWidget);
          expect(find.text('Recommended'), findsOneWidget);
          if (scale == 1 && !rtl) {
            final countryIdentity = find.byWidgetPredicate(
              (w) =>
                  w is ElementIdentity &&
                  w.elementId == 'account.identity.document.country',
            );
            final selectedIdentity = find.byWidgetPredicate(
              (w) =>
                  w is ElementIdentity &&
                  w.elementId == 'account.identity.document.national-card',
            );
            expect(tester.getTopLeft(countryIdentity).dy, closeTo(244.01, .01));
            expect(tester.getSize(countryIdentity).height, 60);
            expect(tester.getSize(selectedIdentity).height, 75);
            await captureProductEvidence(
              tester,
              find.byKey(const ValueKey('identity.capture')),
              'phase08-identity-document',
              configuration: {
                'source': '23168:227053',
                'scope': 'source composition with actual mock-server options, not live route',
              },
            );
          }
          for (final option in options.documents.reversed) {
            await tester.ensureVisible(find.text(option.label));
            await tester.tap(find.text(option.label));
            await tester.pumpAndSettle();
            expect(selected, option.kind);
          }
          await tester.ensureVisible(find.text('Iran'));
          await tester.tap(find.text('Iran'));
          await tester.pumpAndSettle();
          expect(countries, 1);
          await tester.ensureVisible(
            button('account.identity.document.continue'),
          );
          await tester.tap(button('account.identity.document.continue'));
          await tester.pumpAndSettle();
          expect(continues, 1);
          await tester.tap(
            find.byKey(
              const ValueKey('account.identity.document.app-bar.back.hit'),
            ),
          );
          expect(backs, 1);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  testWidgets('busy and unavailable entry actions cannot dispatch', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      host(
        IdentityIntroScreen(
          onBack: () => calls++,
          onStart: () => calls++,
          hasUnread: false,
          busy: true,
        ),
      ),
    );
    await tester.pump();
    expect(
      tester
          .widget<AppButton>(button('account.identity.intro.start'))
          .onPressed,
      isNull,
    );
    final options = serverOptions();
    await tester.pumpWidget(
      host(
        IdentityDocumentScreen(
          options: options,
          country: options.country,
          document: options.document,
          onBack: () => calls++,
          onCountry: () => calls++,
          onDocument: (_) => calls++,
          onContinue: () => calls++,
          hasUnread: false,
          busy: true,
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Driving licence'));
    await tester.tap(find.text('Iran'));
    await tester.pump();
    expect(calls, 0);
    expect(
      tester
          .widget<AppButton>(button('account.identity.document.continue'))
          .onPressed,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });
}
