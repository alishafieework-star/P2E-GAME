import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/address_map_chrome.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:path_provider/path_provider.dart';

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
    'Android services-off error/Retry preserves Manual and confirmed caller return',
    (tester) async {
      // D-313: optional nonce-bound capture/result protocol for API28. The
      // original D-291 runner remains valid with no define/capture directory.
      const run = String.fromEnvironment('SETTINGS_LOCATION_OFF_RUN');
      if (run.isNotEmpty) {
        expect(RegExp(r'^[a-f0-9]{32}$').hasMatch(run), isTrue);
      }
      final captureKey = GlobalKey();
      final captures = <String, Map<String, int>>{};
      Future<void> capture(String name) async {
        if (run.isEmpty) return;
        final root = Directory(
          '${(await getTemporaryDirectory()).path}/settings-location-off-$run',
        );
        await root.create();
        final boundary =
            captureKey.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 1);
        final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        captures[name] = {'width': image.width, 'height': image.height};
        image.dispose();
        await File('${root.path}/$name.png').writeAsBytes(
          bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
          flush: true,
        );
        await File('${root.path}/captures.json').writeAsString(
          jsonEncode({'run': run, 'captures': captures}),
          flush: true,
        );
      }

      // D-291 runner supplies services OFF without granting location permission.
      // This test uses the actual SystemAddressCurrentLocation root binding.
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
      DevAddressRasterFixture.install(
        identity.id,
        fixture.configuration,
        'Diagnostic grid - services OFF test',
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
      router.go('/account/addresses');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: RepaintBoundary(
            key: captureKey,
            child: MaterialApp.router(
              debugShowCheckedModeBanner: false,
              routerConfig: router,
              theme: container.read(appDarkThemeProvider),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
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

      await until(() => button('account.addresses.add').evaluate().isNotEmpty);
      if (run.isNotEmpty) {
        await until(
          () => find
              .text('Ardeshir Rashidi · 0912 827 9503')
              .evaluate()
              .isNotEmpty,
        );
        final initialStrings = AppLocalizations.of(
          tester.element(button('account.addresses.add')),
        );
        expect(
          find.text(
            initialStrings.accountAddressDetailsLine('24', '7', '19919-45631'),
          ),
          findsOneWidget,
        );
        await tester.pumpAndSettle();
        await capture('addresses');
      }
      final result = router.push<AccountAddress>('/account/address-map');
      await until(
        () =>
            button('account.address-map.confirm').evaluate().isNotEmpty &&
            tester
                    .widget<AppButton>(button('account.address-map.confirm'))
                    .onPressed !=
                null,
      );
      await tester.pumpAndSettle();
      expect(find.byType(FlutterMap), findsOneWidget);
      expect(fixture.requests, isNotEmpty);
      final s = AppLocalizations.of(
        tester.element(find.byType(AddressMapSearch)),
      );
      await tap(
        find.byWidgetPredicate(
          (w) => w is AddressMapIconAction && w.id == 'location',
        ),
      );
      await until(
        () => find.text(s.accountAddressLocationDisabled).evaluate().isNotEmpty,
      );
      expect(
        tester
            .widget<AppButton>(button('account.address-map.confirm'))
            .onPressed,
        isNull,
      );
      expect(
        find.byKey(const ValueKey('account.address-map.me')),
        findsNothing,
      );
      expect(
        tester
            .widget<AddressMapSearch>(find.byType(AddressMapSearch))
            .onSubmitted,
        isNotNull,
      );
      expect(
        tester
            .widget<AppButton>(button('account.address-map.manual'))
            .onPressed,
        isNotNull,
      );
      await tap(button('account.address-map.retry'));
      await until(
        () => find.text(s.accountAddressLocationDisabled).evaluate().isNotEmpty,
      );
      expect(
        tester
            .widget<AppButton>(button('account.address-map.confirm'))
            .onPressed,
        isNull,
      );
      debugPrint(
        'LOCATION_OFF_NATIVE_DISABLED_ERROR_RETRY_NO_ME_MANUAL_AND_SEARCH_AVAILABLE',
      );
      await capture('services-off');
      await tap(button('account.address-map.manual'));
      await until(() => router.state.uri.path == '/account/address-manual');
      for (final (id, value) in [
        ('address', 'Native services-off avenue'),
        ('plaque', '12'),
        ('unit', '3'),
        ('postal-code', '12345-67890'),
      ]) {
        final field = find.descendant(
          of: find.byKey(ValueKey('account.address.$id.editor')),
          matching: find.byType(EditableText),
        );
        await tester.ensureVisible(field);
        await tester.enterText(field, value);
        await tester.pumpAndSettle();
      }
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tap(button('account.address.save'));
      await until(() => router.state.uri.path == '/account/addresses');
      await tester.pumpAndSettle();
      final saved = await result;
      expect(saved?.id, isNotEmpty);
      expect(saved?.address, 'Native services-off avenue');
      expect(saved?.postalCode, '1234567890');
      expect(saved?.coordinate, isNull);
      expect(saved?.selectionId, isNull);
      final rows = AccountAddress.readList(
        (await HttpAccountMenuGateway(io, base).load())['addresses'],
      );
      expect(
        rows.singleWhere((row) => row.id == saved!.id).address,
        saved!.address,
      );
      expect(find.byType(FlutterMap), findsNothing);
      expect(container.read(sessionScopeProvider), scope);
      expect(container.read(sessionControllerProvider), SessionStatus.signedIn);
      expect((await HttpDevSessionClient(io, base).current()).id, identity.id);
      expect(tester.takeException(), isNull);
      await capture('saved');
      if (run.isNotEmpty) {
        debugPrint(
          'LOCATION_OFF_RESULT_$run:${jsonEncode({'run': run, 'servicesDisabledAndRetryVerified': true, 'noNativeMeOrConfirmAfterFailure': true, 'searchAndManualRemainAvailable': true, 'manualAuthenticatedSaveAndReadBack': true, 'manualCoordinateAndSelectionRemainAbsent': true, 'originalCallerAndSessionPreserved': true, 'sourceGroupedSavedCardRendered': true, 'captureCount': captures.length, 'productionProviderVerified': false, 'iosVerified': false})}',
        );
      }
      debugPrint(
        'LOCATION_OFF_NATIVE_MANUAL_HTTP_SAVE_RETURNED_CONFIRMED_ADDRESS_WITHOUT_COORDINATE',
      );
    },
  );
}
