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
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/address_map_chrome.dart';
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

class _PermissionLifecycle extends WidgetsBindingObserver {
  final states = <AppLifecycleState>[];
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    states.add(state);
    debugPrint('LOCATION_APPROX_LIFECYCLE_${state.name}');
  }
}

void main() {
  const legacy = bool.fromEnvironment('SETTINGS_PERMISSION_LEGACY_ALLOW');
  const marker = legacy ? 'LOCATION_LEGACY' : 'LOCATION_APPROX';
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Android actual ${legacy ? 'legacy' : 'Approximate'} Allow supplies Me and confirmed Details Save',
    (tester) async {
      const runId = String.fromEnvironment('SETTINGS_PERMISSION_APPROX_RUN');
      expect(RegExp(r'^[a-f0-9]{32}$').hasMatch(runId), isTrue);
      // D-295/D-308 host selects observed native Allow and supplies a public fix.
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
        'Diagnostic grid - ${legacy ? 'legacy' : 'approximate'} Allow test',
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
          child: MaterialApp.router(
            routerConfig: router,
            theme: container.read(appDarkThemeProvider),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      Future<void> until(bool Function() done) async {
        for (var i = 0; i < 300 && !done(); i++) {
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
      final lifecycle = _PermissionLifecycle();
      WidgetsBinding.instance.addObserver(lifecycle);
      addTearDown(() => WidgetsBinding.instance.removeObserver(lifecycle));
      expect(
        find.byKey(const ValueKey('account.address-map.me')),
        findsNothing,
      );
      debugPrint('${marker}_REQUEST_$runId');
      await tester.tap(
        find.byWidgetPredicate(
          (w) => w is AddressMapIconAction && w.id == 'location',
        ),
      );
      await tester.runAsync(() async {
        final deadline = DateTime.now().add(const Duration(seconds: 40));
        while (DateTime.now().isBefore(deadline)) {
          if (lifecycle.states.contains(AppLifecycleState.inactive) &&
              lifecycle.states.last == AppLifecycleState.resumed) {
            await Future<void>.delayed(const Duration(milliseconds: 300));
            return;
          }
          await Future<void>.delayed(const Duration(milliseconds: 100));
        }
        throw StateError(
          'Actual native Location permission selection did not return',
        );
      });
      debugPrint('${marker}_PERMISSION_RETURNED_$runId');
      await until(
        () => find
            .byKey(const ValueKey('account.address-map.me'))
            .evaluate()
            .isNotEmpty,
      );
      await tester.pumpAndSettle();
      expect(find.text(s.accountAddressLocationDenied), findsNothing);
      debugPrint('${marker}_POINT_CONFIRMED_$runId');
      // OS coarse points are intentionally different from the one exact mock
      // lookup fixture. The backend owns normalization; Me is not a geocoder.
      // Search/select the existing server result before confirming Details.
      final knownFixture =
          ((await HttpAccountMenuGateway(io, base).load())['addressSelections']
                      as List)
                  .single
              as Map;
      final search = find.byType(EditableText);
      await tester.enterText(search, 'Sheikh');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      final resultRow = find.text(knownFixture['address'] as String);
      await until(() => resultRow.hitTestable().evaluate().isNotEmpty);
      await tap(resultRow);
      await until(
        () =>
            tester
                .widget<AppButton>(button('account.address-map.confirm'))
                .onPressed !=
            null,
      );
      await tap(button('account.address-map.confirm'));
      await until(() => router.state.uri.path == '/account/address-details');
      await tester.pumpAndSettle();
      await tap(button('account.address.save'));
      await until(() => router.state.uri.path == '/account/addresses');
      await tester.pumpAndSettle();
      final saved = await result;
      expect(saved?.id, isNotEmpty);
      expect(saved?.selectionId, isNotEmpty);
      expect(saved?.coordinate, isNotNull);
      // Saved coordinates belong to the explicitly selected server result,
      // not to an invented reverse-geocode of the OS's coarse Me estimate.
      expect(
        saved!.coordinate!.latitude,
        (knownFixture['coordinate'] as Map)['latitude'],
      );
      expect(
        saved.coordinate!.longitude,
        (knownFixture['coordinate'] as Map)['longitude'],
      );
      final rows = AccountAddress.readList(
        (await HttpAccountMenuGateway(io, base).load())['addresses'],
      );
      final confirmed = rows.singleWhere((row) => row.id == saved.id);
      expect(confirmed.selectionId, saved.selectionId);
      expect(confirmed.coordinate!.latitude, saved.coordinate!.latitude);
      expect(confirmed.coordinate!.longitude, saved.coordinate!.longitude);
      expect(find.byType(FlutterMap), findsNothing);
      expect(container.read(sessionScopeProvider), scope);
      expect(container.read(sessionControllerProvider), SessionStatus.signedIn);
      expect((await HttpDevSessionClient(io, base).current()).id, identity.id);
      expect(tester.takeException(), isNull);
      debugPrint(
        '${marker}_NATIVE_ME_DETAILS_SAVE_HTTP_CALLER_SESSION_CONFIRMED',
      );
      debugPrint(
        '${marker}_RESULT_$runId:${jsonEncode({'nativeMeVisible': true, 'actualFlutterMapRendered': true, 'serverSearchResultSelected': true, 'detailsSaveReadBackVerified': true, 'originalCallerRestored': true, 'accountAndSessionPreserved': true, 'nativePointReverseGeocoded': false, 'productionProviderVerified': false})}',
      );
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
