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
  void didChangeAppLifecycleState(AppLifecycleState state) => states.add(state);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Android actual repeated permission denial preserves Manual and confirmed caller return',
    (tester) async {
      const runId = String.fromEnvironment('SETTINGS_PERMISSION_DENIAL_RUN');
      expect(RegExp(r'^[a-f0-9]{32}$').hasMatch(runId), isTrue);
      // D-294 host denies two observed native prompts on a fresh owned emulator.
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
        'Diagnostic grid - permission denial test',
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
      Future<void> denyRequest(Finder target, int sequence) async {
        final before = lifecycle.states.length;
        await tester.ensureVisible(target);
        debugPrint('LOCATION_DENIAL_REQUEST_${runId}_$sequence');
        await tester.tap(target);
        // The native prompt may stop this Activity's VSync. Wait outside a
        // Flutter frame until the bounded host observes and denies that prompt.
        await tester.runAsync(() async {
          final deadline = DateTime.now().add(const Duration(seconds: 35));
          while (DateTime.now().isBefore(deadline)) {
            final current = lifecycle.states.skip(before).toList();
            if (current.contains(AppLifecycleState.inactive) &&
                current.last == AppLifecycleState.resumed) {
              await Future<void>.delayed(const Duration(milliseconds: 300));
              return;
            }
            await Future<void>.delayed(const Duration(milliseconds: 100));
          }
          throw StateError(
            'Observed native denial did not return to foreground',
          );
        });
        await tester.pumpAndSettle();
      }

      await denyRequest(
        find.byWidgetPredicate(
          (w) => w is AddressMapIconAction && w.id == 'location',
        ),
        1,
      );
      await until(
        () => find.text(s.accountAddressLocationDenied).evaluate().isNotEmpty,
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
      await denyRequest(button('account.address-map.retry'), 2);
      await until(
        () => find.text(s.accountAddressLocationDenied).evaluate().isNotEmpty,
      );
      expect(
        tester
            .widget<AppButton>(button('account.address-map.confirm'))
            .onPressed,
        isNull,
      );
      debugPrint(
        'LOCATION_DENIAL_NATIVE_TWO_OS_DENIALS_ERROR_RETRY_NO_ME_MANUAL_SEARCH_AVAILABLE',
      );
      await tap(button('account.address-map.manual'));
      await until(() => router.state.uri.path == '/account/address-manual');
      for (final (id, value) in [
        ('address', 'Native permission-denial avenue'),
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
      expect(saved?.address, 'Native permission-denial avenue');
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
      debugPrint(
        'LOCATION_DENIAL_NATIVE_MANUAL_HTTP_SAVE_CONFIRMED_WITHOUT_COORDINATE',
      );
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
