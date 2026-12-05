import 'dart:convert';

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
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/address_map_chrome.dart';
import 'package:mygame_p2e/features/shop/shop.dart';
import 'package:mygame_p2e/features/shop/shop_data.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

import '../test/support/raster_map_fixture.dart';
import '../test/support/shop_identity_image.dart';

class _Ready extends StartupController {
  @override
  StartupState build() => StartupState.ready;
}

Finder button(String id) =>
    find.byWidgetPredicate((w) => w is AppButton && w.elementId == id);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Android Shop Delivery Add/Cancel/Map Save returns a draft until explicit Continue',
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
      final shop = HttpShopRepository(transport: io, base: base);
      // Authenticated mock precondition only. This does not test/certify KYC or
      // implement Phase08: the existing Shop server supplies the verified state.
      final started = (await shop.physical(
        action: ShopPhysicalAction.start,
        sku: 'iphone-18-pro',
      ) as Success<ShopPhysicalSnapshot>).value;
      final photo = (await shop.uploadIdentityPhoto(
        reference: started.reference,
        fileName: 'identity.png',
        bytes: base64Decode(shopIdentityImageBase64),
      ) as Success<ShopPhysicalPhoto>).value;
      expect(
        (await shop.physical(
          action: ShopPhysicalAction.submitIdentity,
          reference: started.reference,
          fields: {
            'name': 'Native delivery test player',
            'nationalId': '1234567890',
            'birthDate': '1990/01/01',
            'phone': '09120001111',
            'idPhoto': photo.reference,
          },
        ) as Success<ShopPhysicalSnapshot>).value.step,
        ShopPhysicalStep.reviewing,
      );
      final verified = (await shop.physical(
        action: ShopPhysicalAction.refreshIdentity,
        reference: started.reference,
      ) as Success<ShopPhysicalSnapshot>).value;
      expect(verified.step, ShopPhysicalStep.verified);
      final initialBalance = verified.value('balance');
      final fixture = FixtureRasterMapSource();
      addTearDown(fixture.dispose);
      DevAddressRasterFixture.install(
        identity.id,
        fixture.configuration,
        'Diagnostic Shop grid - no provider data',
        fixture.loadTile,
      );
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
      final scope = container.read(sessionScopeProvider);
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

      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await until(() => container.read(addressMapRendererProvider) != null);
      router.push<void>(physicalLocation(verified), extra: verified);
      await until(
        () => button('shop.physical.continue-redeem').evaluate().isNotEmpty,
      );
      await tester.pumpAndSettle();
      await tap(button('shop.physical.continue-redeem'));
      await until(() => button('shop.delivery.add').evaluate().isNotEmpty);
      expect(router.state.uri.path, '/shop/physical/address');
      expect(find.text('Step 1 of 2 · Delivery'), findsOneWidget);
      final before = AccountAddress.readList(
        (await HttpAccountMenuGateway(io, base).load())['addresses'],
      );
      bool ready() =>
          button('account.address-map.confirm').evaluate().isNotEmpty &&
          tester
                  .widget<AppButton>(button('account.address-map.confirm'))
                  .onPressed !=
              null;
      await tap(button('shop.delivery.add'));
      await until(ready);
      expect(router.state.uri.path, '/account/address-map');
      expect(find.byType(FlutterMap), findsOneWidget);
      expect(fixture.requests, isNotEmpty);
      await tap(
        find.byWidgetPredicate(
          (w) => w is AddressMapIconAction && w.id == 'back',
        ),
      );
      await until(() => router.state.uri.path == '/shop/physical/address');
      await tester.pumpAndSettle();
      expect(find.byType(FlutterMap), findsNothing);
      final afterCancel = (await shop.physical(
        action: ShopPhysicalAction.read,
        reference: verified.reference,
      ) as Success<ShopPhysicalSnapshot>).value;
      expect(afterCancel.step, ShopPhysicalStep.address);
      expect(afterCancel.value('addressId'), isEmpty);
      expect(afterCancel.value('balance'), initialBalance);
      debugPrint(
        'SHOP_NATIVE_ADD_DIRECT_MAP_CANCEL_RESTORED_DELIVERY_NO_ASSIGNMENT',
      );
      await tap(button('shop.delivery.add'));
      await until(ready);
      await tap(button('account.address-map.confirm'));
      await until(() => button('account.address.save').evaluate().isNotEmpty);
      await tap(button('account.address.save'));
      await until(() => router.state.uri.path == '/shop/physical/address');
      await tester.pumpAndSettle();
      final rows = AccountAddress.readList(
        (await HttpAccountMenuGateway(io, base).load())['addresses'],
      );
      final created = rows
          .where((row) => before.every((old) => old.id != row.id))
          .single;
      expect(created.selectionId, isNotNull);
      final beforeContinue = (await shop.physical(
        action: ShopPhysicalAction.read,
        reference: verified.reference,
      ) as Success<ShopPhysicalSnapshot>).value;
      expect(beforeContinue.step, ShopPhysicalStep.address);
      expect(beforeContinue.value('addressId'), isEmpty);
      expect(beforeContinue.value('balance'), initialBalance);
      expect(find.byType(FlutterMap), findsNothing);
      debugPrint('SHOP_NATIVE_MAP_SAVE_SELECTED_DRAFT_NO_AUTOMATIC_REVIEW');
      await tap(button('shop.delivery.continue'));
      await until(() => router.state.uri.path == '/shop/physical/review');
      await tester.pumpAndSettle();
      final review = (await shop.physical(
        action: ShopPhysicalAction.read,
        reference: verified.reference,
      ) as Success<ShopPhysicalSnapshot>).value;
      expect(review.step, ShopPhysicalStep.review);
      expect(review.value('addressId'), created.id);
      expect(review.value('balance'), initialBalance);
      expect(container.read(sessionScopeProvider), scope);
      expect(container.read(sessionControllerProvider), SessionStatus.signedIn);
      expect((await HttpDevSessionClient(io, base).current()).id, identity.id);
      expect(tester.takeException(), isNull);
      debugPrint(
        'SHOP_NATIVE_EXPLICIT_CONTINUE_RESOLVED_SAVED_ID_REVIEW_NO_REDEMPTION',
      );
    },
  );
}
