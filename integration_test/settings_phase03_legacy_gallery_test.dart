import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/app.dart';
import 'package:mygame_p2e/app/platform/dev_fake_stack.dart';
import 'package:mygame_p2e/app/platform/invite_media_adapter.dart';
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
import 'package:p2e_design_system/design_system.dart';

class _Ready extends StartupController {
  @override
  StartupState build() => StartupState.ready;
}

Finder _button(String id) => find.byWidgetPredicate(
  (widget) => widget is AppButton && widget.elementId == id,
);

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const runId = String.fromEnvironment('SETTINGS_LEGACY_GALLERY_RUN');
  testWidgets(
    'Android9 Invite requests storage only on Save; Deny then Allow',
    (tester) async {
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
      final io = IoJsonTransport(cookies: MemorySessionCookieStore());
      addTearDown(io.close);
      expect(
        (await io.send(
          uri: base.resolve('auth/phone/password'),
          method: JsonMethod.post,
          body: {'phone': '+989120001111', 'password': DevOtpApi.phonePassword},
        )).status,
        200,
      );
      final identity = await HttpDevSessionClient(io, base).current();
      final gateway = HttpAccountMenuGateway(io, base);
      final container = ProviderContainer(
        overrides: [
          startupControllerProvider.overrideWith(_Ready.new),
          accountMenuGatewayProvider.overrideWithValue(gateway),
          accountOperationsProvider.overrideWithValue(gateway),
          accountInviteGalleryProvider.overrideWithValue(
            const SystemInviteGallery(),
          ),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));
      container.read(sessionScopeProvider.notifier).advance(identity.id);
      container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedIn);
      final scope = container.read(sessionScopeProvider);
      final sub = container.listen(appRouterProvider, (_, _) {});
      addTearDown(sub.close);
      final router = sub.read();
      router.go('/account/invite');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: router,
            theme: container.read(appDarkThemeProvider),
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(_button('account.invite.show-qr'));
      await tester.tap(_button('account.invite.show-qr'));
      await tester.pumpAndSettle();
      final data = container.read(accountInviteDataProvider).requireValue!;
      final expectedPng = data.qrPng!;
      final expectedHash = sha256.convert(expectedPng).toString();
      final strings = AppLocalizations.of(
        tester.element(_button('account.invite.qr.save')),
      );
      // Let the host verify no storage prompt/grant or export occurred merely
      // by opening the Invite page and its QR Sheet.
      debugPrint('LEGACY_GALLERY_READY_$runId');
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 8)),
      );
      await tester.pump();
      final save = _button('account.invite.qr.save');
      debugPrint('LEGACY_GALLERY_DENY_$runId');
      await tester.tap(save);
      for (
        var i = 0;
        i < 600 && find.text(strings.accountDetailError).evaluate().isEmpty;
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text(strings.accountDetailError), findsOneWidget);
      expect(tester.widget<AppButton>(save).onPressed, isNotNull);
      expect(find.text(strings.accountFlowDone), findsNothing);
      expect(router.state.uri.path, '/account/invite');
      expect(container.read(sessionScopeProvider), scope);
      debugPrint('LEGACY_GALLERY_DENIED_$runId');
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 4)),
      );
      debugPrint('LEGACY_GALLERY_ALLOW_$runId');
      await tester.tap(save);
      for (
        var i = 0;
        i < 600 && find.text(strings.accountFlowDone).evaluate().isEmpty;
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text(strings.accountFlowDone), findsOneWidget);
      expect(find.text(strings.accountDetailError), findsNothing);
      expect(container.read(sessionScopeProvider), scope);
      expect(container.read(sessionControllerProvider), SessionStatus.signedIn);
      expect((await HttpDevSessionClient(io, base).current()).id, identity.id);
      expect(tester.takeException(), isNull);
      binding.reportData = {
        'legacyGallery': {
          'runId': runId,
          'expectedPngSha256': expectedHash,
          'expectedPngBytes': expectedPng.length,
          'denyRetainedSheetAndAccount': true,
          'retryAllowedAndServerBytesSaved': true,
          'nativePromptActions':
              'verified separately by current-run host observer',
        },
      };
    },
  );
}
