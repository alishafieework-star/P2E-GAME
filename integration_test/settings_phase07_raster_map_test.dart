import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/app.dart';
import 'package:mygame_p2e/app/platform/address_raster_renderer.dart';
import 'package:mygame_p2e/app/platform/dev_fake_stack.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/app/startup/startup_controller.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/address_map_chrome.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

import '../test/support/raster_map_fixture.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

class _Ready extends StartupController {
  @override
  StartupState build() => StartupState.ready;
}

class _FixtureLocation implements AddressCurrentLocation {
  _FixtureLocation(this.point);
  final AddressCoordinate point;
  int calls = 0;
  @override
  Future<AddressCoordinate> locate() async {
    calls++;
    return point;
  }

  @override
  Future<void> cancel() async {}
}

Finder button(String id) => find.byWidgetPredicate(
  (widget) => widget is AppButton && widget.elementId == id,
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Android raster gestures, HTTP selection and independent Details preview',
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
      final transport = IoJsonTransport(cookies: MemorySessionCookieStore());
      addTearDown(transport.close);
      final login = await transport.send(
        uri: base.resolve('auth/phone/password'),
        method: JsonMethod.post,
        body: {'phone': '+989120001111', 'password': DevOtpApi.phonePassword},
        // Host setup can contend with build/test processes. Product request
        // deadlines and map readiness criteria remain unchanged.
        timeout: const Duration(seconds: 30),
      );
      expect(login.status, 200);
      final identity = await HttpDevSessionClient(transport, base).current();
      final gateway = HttpAccountMenuGateway(transport, base);
      final payload = await gateway.load();
      final chosen = AddressMapSelection.fromJson(
        (payload['addressSelections'] as List).single,
      );
      final location = _FixtureLocation(chosen.coordinate);
      final sources = <FixtureRasterMapSource>[];
      final container = ProviderContainer(
        overrides: [
          startupControllerProvider.overrideWith(_Ready.new),
          accountMenuGatewayProvider.overrideWithValue(gateway),
          accountOperationsProvider.overrideWithValue(gateway),
          addressCurrentLocationProvider.overrideWithValue(location),
          addressMapGatewayProvider.overrideWithValue(
            HttpDevAddressMapGateway(transport, base, () => true),
          ),
          addressMapRendererProvider.overrideWithValue(() {
            final source = FixtureRasterMapSource();
            sources.add(source);
            return AddressRasterRenderer(source, current: () => true);
          }),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));
      container.read(sessionScopeProvider.notifier).advance(identity.id);
      container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedIn);
      final subscription = container.listen(appRouterProvider, (_, _) {});
      addTearDown(subscription.close);
      final router = subscription.read();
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
      await tester.pumpAndSettle();
      router.push<void>('/account/address-map');
      Future<void> waitFor(bool Function() done) async {
        for (var i = 0; i < 100 && !done(); i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(done(), isTrue);
      }

      await waitFor(
        () =>
            button('account.address-map.confirm').evaluate().isNotEmpty &&
            tester
                    .widget<AppButton>(button('account.address-map.confirm'))
                    .onPressed !=
                null,
      );
      expect(sources.single.requests, isNotEmpty);
      await tester.pumpAndSettle();
      final canvas = tester.getRect(find.byType(FlutterMap));
      final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
      final pin = tester.getRect(find.byType(AddressMapPin));
      final anchor =
          Offset(
            pin.center.dx,
            pin.bottom - SettingsProfileInstanceMetrics.mapPinGroundExtent / 2,
          ) -
          canvas.topLeft;
      expect(
        (map.mapController!.camera.latLngToScreenOffset(
                  LatLng(
                    chosen.coordinate.latitude,
                    chosen.coordinate.longitude,
                  ),
                ) -
                anchor)
            .distance,
        lessThan(1),
      );
      expect(canvas.top, 0);
      expect(location.calls, 0);
      await tester.tap(
        find.byWidgetPredicate(
          (widget) => widget is AddressMapIconAction && widget.id == 'location',
        ),
      );
      await tester.pumpAndSettle();
      expect(location.calls, 1);
      final me =
          tester.getCenter(
            find.byKey(const ValueKey('account.address-map.me')),
          ) -
          canvas.topLeft;
      expect(
        (me -
                map.mapController!.camera.latLngToScreenOffset(
                  LatLng(
                    chosen.coordinate.latitude,
                    chosen.coordinate.longitude,
                  ),
                ))
            .distance,
        lessThan(1),
      );
      debugPrint(
        'PROJECTION_NATIVE_FULL_BLEED_PIN_AND_ME_MATCH_GEOGRAPHY_FIXTURE',
      );
      final initial = map.mapController!.camera.center;
      await tester.drag(find.byType(FlutterMap), const Offset(80, 0));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<AppButton>(button('account.address-map.confirm'))
            .onPressed,
        isNull,
      );
      expect(
        map.mapController!.camera.center.longitude,
        lessThan(initial.longitude),
      );
      debugPrint('RASTER_NATIVE_GESTURE_RETIRED_OLD_SELECTION');
      // Return to the server's explicit known point through the production camera
      // command. This tile-grid fixture never invents a geocoder match.
      router.pop();
      await tester.pumpAndSettle();
      router.push<void>('/account/address-map');
      await waitFor(
        () =>
            button('account.address-map.confirm').evaluate().isNotEmpty &&
            tester
                    .widget<AppButton>(button('account.address-map.confirm'))
                    .onPressed !=
                null,
      );
      await tester.tap(button('account.address-map.confirm'));
      await waitFor(
        () => find
            .byKey(const ValueKey('account.address.details.edit-map'))
            .evaluate()
            .isNotEmpty,
      );
      expect(find.text('Address details'), findsOneWidget);
      expect(sources.length, 3);
      debugPrint('RASTER_NATIVE_HTTP_SELECTION_AND_PREVIEW_READY');
      router.pop();
      await tester.pumpAndSettle();
      expect(sources.last.disposed, isTrue);
      router.pop();
      await tester.pumpAndSettle();
      expect(sources.every((source) => source.disposed), isTrue);
      debugPrint('RASTER_NATIVE_ALL_SOURCE_SESSIONS_RETIRED');
    },
  );
}
