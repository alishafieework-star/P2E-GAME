import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/app.dart';
import 'package:mygame_p2e/app/platform/dev_fake_stack.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/app/startup/startup_controller.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/session/session.dart';

class _Ready extends StartupController {
  @override
  StartupState build() => StartupState.ready;
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const runId = String.fromEnvironment('SETTINGS_LEGAL_RUN');
  testWidgets('Android Legal tabs, complete text and both caller returns', (
    tester,
  ) async {
    expect(RegExp(r'^[a-f0-9]{32}$').hasMatch(runId), isTrue);
    DevOtpApi.debugReset();
    DevMissionsApi.debugReset();
    final server = await bindDevApiServer(
      port: 0,
      mediaBase: 'http://127.0.0.1:8788',
      loadAsset: (key) async {
        try {
          return await rootBundle.load(key);
        } catch (_) {
          return null;
        }
      },
    );
    addTearDown(() => server.close(force: true));
    final base = Uri.parse('http://127.0.0.1:${server.port}/');
    final transport = IoJsonTransport(cookies: MemorySessionCookieStore());
    addTearDown(transport.close);
    expect(
      (await transport.send(
        uri: base.resolve('auth/phone/password'),
        method: JsonMethod.post,
        body: {'phone': '+989120001111', 'password': DevOtpApi.phonePassword},
      )).status,
      200,
    );
    final identity = await HttpDevSessionClient(transport, base).current();
    final gateway = HttpAccountMenuGateway(transport, base);
    final container = ProviderContainer(
      overrides: [
        startupControllerProvider.overrideWith(_Ready.new),
        accountMenuGatewayProvider.overrideWithValue(gateway),
        accountOperationsProvider.overrideWithValue(gateway),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));
    container.read(sessionScopeProvider.notifier).advance(identity.id);
    container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedIn);
    final scope = container.read(sessionScopeProvider);
    final subscription = container.listen(appRouterProvider, (_, _) {});
    addTearDown(subscription.close);
    final router = subscription.read();
    router.go('/account');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: RepaintBoundary(
          key: const ValueKey('legal.native.capture'),
          child: MaterialApp.router(
            routerConfig: router,
            theme: container.read(appDarkThemeProvider),
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final strings = AppLocalizations.of(
      tester.element(find.byType(AccountMenuScreen)),
    );
    final captures = <String, dynamic>{};
    Future<void> capture(String name, String sourceNode) async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const ValueKey('legal.native.capture')),
      );
      final image = await boundary.toImage(pixelRatio: 1);
      try {
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        captures[name] = {
          'png': base64Encode(
            bytes!.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
          ),
          'width': image.width,
          'height': image.height,
          'runId': runId,
          'sourceNode': sourceNode,
          'scope': 'Actual Android app surface; excludes native chrome; not source visual acceptance',
        };
      } finally {
        image.dispose();
      }
    }

    ScrollPosition position(Finder host) => tester
        .state<ScrollableState>(
          find.descendant(of: host, matching: find.byType(Scrollable)).first,
        )
        .position;
    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    final legalScroll = find.byKey(const ValueKey('legal.scroll'));
    Future<void> scrollEnd({required bool bottom}) async {
      for (var i = 0; i < 25; i++) {
        final scroll = position(legalScroll);
        if ((bottom && scroll.extentAfter < 1) ||
            (!bottom && scroll.extentBefore < 1)) {
          return;
        }
        await tester.drag(legalScroll, Offset(0, bottom ? -450 : 450));
        await tester.pumpAndSettle();
      }
      fail('Legal document boundary was not reachable by scrolling');
    }

    router.push<void>('/account/settings');
    await tester.pumpAndSettle();
    final settings = find.byType(AccountDestinationScreen);
    final settingsPosition = position(settings);
    await tap(find.text(strings.accountDetailLegal));
    expect(router.state.uri.path, '/legal/terms');
    final settingsOffset = settingsPosition.pixels;
    await capture('terms-top', '23168:226457');
    await tap(find.byKey(const ValueKey('legal.toc.terms.3')));
    expect(
      find.byKey(const ValueKey('legal.section.terms.3')).hitTestable(),
      findsOneWidget,
    );
    expect(position(legalScroll).pixels, greaterThan(0));
    await scrollEnd(bottom: true);
    expect(
      find.byKey(const ValueKey('legal.footer.terms')).hitTestable(),
      findsOneWidget,
    );
    await capture('terms-end', '23168:226598');
    await scrollEnd(bottom: false);
    await tap(find.byKey(const ValueKey('legal.privacy')));
    expect(find.byKey(const ValueKey('legal.toc.privacy.7')), findsOneWidget);
    expect(position(legalScroll).pixels, 0);
    await capture('privacy-top', '23168:226739');
    await scrollEnd(bottom: true);
    expect(
      find.byKey(const ValueKey('legal.footer.privacy')).hitTestable(),
      findsOneWidget,
    );
    await capture('privacy-end', '23168:226869');
    await tap(find.byKey(const ValueKey('legal.back-bar.back.hit')));
    expect(router.state.uri.path, '/account/settings');
    expect(position(settings).pixels, settingsOffset);
    router.pop();
    await tester.pumpAndSettle();
    final menu = find.byType(AccountMenuScreen);
    final menuPosition = position(menu);
    final privacyEntry = find.text(strings.accountMenuPrivacy);
    // The real menu virtualizes its rows; ensureVisible cannot create a row
    // which has not yet entered the scroll viewport/cache.
    for (var i = 0; i < 15 && privacyEntry.evaluate().isEmpty; i++) {
      await tester.drag(
        find.descendant(of: menu, matching: find.byType(Scrollable)).first,
        const Offset(0, -350),
      );
      await tester.pumpAndSettle();
    }
    await tap(privacyEntry);
    expect(router.state.uri.path, '/legal/privacy');
    final menuOffset = menuPosition.pixels;
    expect(find.byKey(const ValueKey('legal.toc.privacy.7')), findsOneWidget);
    await tap(find.byKey(const ValueKey('legal.terms')));
    expect(find.byKey(const ValueKey('legal.toc.terms.8')), findsOneWidget);
    await tap(find.byKey(const ValueKey('legal.back-bar.back.hit')));
    expect(router.state.uri.path, '/account');
    expect(position(menu).pixels, menuOffset);
    expect(container.read(sessionScopeProvider), scope);
    expect(container.read(sessionControllerProvider), SessionStatus.signedIn);
    expect(
      (await HttpDevSessionClient(transport, base).current()).id,
      identity.id,
    );
    expect(tester.takeException(), isNull);
    binding.reportData = {
      'legalRunId': runId,
      'legalCaptures': captures,
      'legalChecks': {
        'settingsTermsEntry': true,
        'menuPrivacyEntry': true,
        'contentsAnchor': true,
        'bothCompleteDocumentsReachable': true,
        'tabsResetScroll': true,
        'bothCallerScrollPositionsRetained': true,
        'accountAndSessionRetained': true,
        'sourceVisualAccepted': false,
        'iosVerified': false,
      },
    };
  });
}
