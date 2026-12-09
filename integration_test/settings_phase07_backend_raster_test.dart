import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/app.dart';
import 'package:mygame_p2e/app/config/app_config.dart';
import 'package:mygame_p2e/app/home_bindings.dart';
import 'package:mygame_p2e/app/platform/dev_fake_stack.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/app/platform/transports.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/app/startup/startup_controller.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_menu_item.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

import '../test/support/raster_map_fixture.dart';

class _Ready extends StartupController {
  @override
  StartupState build() => StartupState.ready;
}

Finder button(String id) =>
    find.byWidgetPredicate((w) => w is AppButton && w.elementId == id);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Android root BFF binding, authenticated tiles, refresh and typed Save',
    (tester) async {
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
          timeout: const Duration(seconds: 30),
        )).status,
        200,
      );
      final identity = await HttpDevSessionClient(io, base).current();
      final fixture = FixtureRasterMapSource();
      addTearDown(fixture.dispose);
      final container = ProviderContainer(
        overrides: [
          ...homeBindings(
            AppConfig(
              environment: AppEnvironment.dev,
              backendMode: BackendMode.fake,
              fakeApiBase: base.toString(),
              fakeMediaBase: 'http://127.0.0.1:8788',
            ),
          ),
          jsonHttpTransportProvider.overrideWithValue(io),
          startupControllerProvider.overrideWith(_Ready.new),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));
      container.read(sessionScopeProvider.notifier).advance(identity.id);
      container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedIn);
      final sub = container.listen(appRouterProvider, (_, _) {});
      addTearDown(sub.close);
      final router = sub.read();
      router.go('/account');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: router,
            theme: container.read(appDarkThemeProvider),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      Future<void> until(bool Function() done) async {
        for (var i = 0; i < 150 && !done(); i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(done(), isTrue);
      }

      final addresses = find.byWidgetPredicate(
        (w) => w is AccountMenuItem && w.kind == AccountMenuItemKind.addresses,
      );
      await until(() => addresses.evaluate().isNotEmpty);
      expect(tester.widget<AccountMenuItem>(addresses).onPressed, isNull);
      DevAddressRasterFixture.install(
        identity.id,
        fixture.configuration,
        'Diagnostic backend grid - no provider data',
        fixture.loadTile,
      );
      container.invalidate(accountMenuDataProvider);
      await until(
        () =>
            addresses.evaluate().isNotEmpty &&
            tester.widget<AccountMenuItem>(addresses).onPressed != null,
      );
      await tester.ensureVisible(addresses);
      await tester.tap(addresses);
      await until(() => button('account.addresses.add').evaluate().isNotEmpty);
      await tester.pumpAndSettle();
      await tester.tap(button('account.addresses.add'));
      bool mapReady() =>
          button('account.address-map.confirm').evaluate().isNotEmpty &&
          tester
                  .widget<AppButton>(button('account.address-map.confirm'))
                  .onPressed !=
              null;
      await until(mapReady);
      expect(find.byType(FlutterMap), findsOneWidget);
      expect(fixture.requests, isNotEmpty);
      expect(
        find.text('Diagnostic backend grid - no provider data'),
        findsOneWidget,
      );
      debugPrint('BFF_NATIVE_AUTHENTICATED_TILES_AND_PUBLIC_ENTRY_READY');
      await tester.pumpAndSettle();
      await tester.tap(button('account.address-map.confirm'));
      final plaque = find.descendant(
        of: find.byKey(const ValueKey('account.address.plaque.editor')),
        matching: find.byType(EditableText),
      );
      await until(() => plaque.evaluate().isNotEmpty);
      await tester.pumpAndSettle();
      final factory = container.read(addressMapRendererProvider);
      await tester.ensureVisible(plaque);
      await tester.enterText(plaque, '99');
      DevAddressRasterFixture.install(
        identity.id,
        fixture.configuration,
        'Rotated diagnostic grid',
        fixture.loadTile,
      );
      container.invalidate(accountMenuDataProvider);
      await until(
        () => find.text('Rotated diagnostic grid').evaluate().isNotEmpty,
      );
      expect(container.read(addressMapRendererProvider), isNot(same(factory)));
      expect(tester.widget<EditableText>(plaque).controller.text, '99');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.ensureVisible(button('account.address.save'));
      await tester.tap(button('account.address.save'));
      await until(() => router.state.uri.path == '/account/addresses');
      // The router URI updates before the shared380ms reverse transition
      // disposes the outgoing Map/Details surfaces.
      await tester.pumpAndSettle();
      final saved = AccountAddress.readList(
        (await HttpAccountMenuGateway(io, base).load())['addresses'],
      );
      expect(
        saved.any((row) => row.plaque == '99' && row.selectionId != null),
        isTrue,
      );
      expect(find.byType(FlutterMap), findsNothing);
      expect(tester.takeException(), isNull);
      debugPrint(
        'BFF_NATIVE_ROTATION_PRESERVED_DRAFT_AND_CONFIRMED_SAVE_RETURN',
      );
    },
  );
}
