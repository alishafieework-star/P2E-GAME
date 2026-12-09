import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/app/config/app_config.dart';
import 'package:mygame_p2e/app/home_bindings.dart';
import 'package:mygame_p2e/app/platform/dev_fake_stack.dart';
import 'package:mygame_p2e/app/platform/address_raster_binding.dart';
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
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/address_map_attribution.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/raster_map_fixture.dart';
import '../../support/product_capture.dart';

class _Http extends HttpOverrides {}

class _Ready extends StartupController {
  @override
  StartupState build() => StartupState.ready;
}

Finder button(String id) =>
    find.byWidgetPredicate((w) => w is AppButton && w.elementId == id);
Finder addresses() => find.byWidgetPredicate(
  (w) => w is AccountMenuItem && w.kind == AccountMenuItemKind.addresses,
);
Future<void> until(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 160 && !done(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 20));
  }
  expect(done(), isTrue);
}

Future<
  ({
    ProviderContainer container,
    GoRouter router,
    String account,
    FixtureRasterMapSource fixture,
    IoJsonTransport client,
    Uri base,
  })
>
host(
  WidgetTester tester, {
  bool ready = true,
  double scale = 1,
  String attribution = 'Diagnostic backend grid - no provider data',
}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: 54, bottom: 12);
  addTearDown(tester.view.reset);
  DevOtpApi.debugReset();
  DevMissionsApi.debugReset();
  final prepared = (await tester.runAsync(() async {
    final server = await bindDevApiServer(
      loadAsset: (_) async => null,
      mediaBase: 'http://127.0.0.1:8788',
      port: 0,
    );
    final base = Uri.parse('http://127.0.0.1:${server.port}/');
    final io = IoJsonTransport(
      cookies: MemorySessionCookieStore(),
      client: HttpOverrides.runWithHttpOverrides(HttpClient.new, _Http()),
    );
    final login = await io.send(
      uri: base.resolve('auth/phone/password'),
      method: JsonMethod.post,
      body: {'phone': '+989120001111', 'password': DevOtpApi.phonePassword},
    );
    expect(login.status, 200);
    final identity = await HttpDevSessionClient(io, base).current();
    return (server: server, base: base, io: io, identity: identity);
  }))!;
  final (server: server, base: base, io: io, identity: identity) = prepared;
  addTearDown(() => server.close(force: true));
  addTearDown(io.close);
  final fixture = FixtureRasterMapSource();
  addTearDown(fixture.dispose);
  if (ready) {
    DevAddressRasterFixture.install(
      identity.id,
      fixture.configuration,
      attribution,
      fixture.loadTile,
    );
  }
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
      child: RepaintBoundary(
        key: const ValueKey('backend-map.capture'),
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: true,
              textScaler: TextScaler.linear(scale),
            ),
            child: child!,
          ),
        ),
      ),
    ),
  );
  addTearDown(() => tester.pumpWidget(const SizedBox()));
  await until(tester, () => addresses().evaluate().isNotEmpty);
  return (
    container: container,
    router: router,
    account: identity.id,
    fixture: fixture,
    client: io,
    base: base,
  );
}

void main() {
  testWidgets(
    'The address book requires Map first and enables point confirmation after a supported capability arrives',
    (tester) async {
      final app = await host(tester, ready: false);
      expect(tester.widget<AccountMenuItem>(addresses()).onPressed, isNotNull);
      await tester.ensureVisible(addresses());
      await tester.tap(addresses());
      await until(
        tester,
        () =>
            button('account.addresses.add').evaluate().isNotEmpty &&
            tester
                    .widget<AppButton>(button('account.addresses.add'))
                    .onPressed !=
                null,
      );
      await tester.tap(button('account.addresses.add'));
      await until(
        tester,
        () => app.router.state.uri.path == '/account/address-map',
      );
      expect(find.byType(FlutterMap), findsNothing);
      await until(
        tester,
        () => button('account.address-map.confirm').evaluate().isNotEmpty,
      );
      expect(
        tester
            .widget<AppButton>(button('account.address-map.confirm'))
            .onPressed,
        isNull,
      );
      expect(
        tester
            .widget<AppButton>(button('account.address-map.manual'))
            .onPressed,
        isNull,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('account.address.address.editor')),
          matching: find.byType(EditableText),
        ),
        findsNothing,
      );
      await tester.binding.handlePopRoute();
      await until(
        tester,
        () => app.router.state.uri.path == '/account/addresses',
      );
      DevAddressRasterFixture.install(
        app.account,
        app.fixture.configuration,
        'Diagnostic server map',
        app.fixture.loadTile,
      );
      app.container.invalidate(accountMenuDataProvider);
      await until(
        tester,
        () =>
            app.container.read(addressMapRendererProvider) != null &&
            button('account.addresses.add').evaluate().isNotEmpty,
      );
      await tester.tap(button('account.addresses.add'));
      await until(
        tester,
        () =>
            button('account.address-map.confirm').evaluate().isNotEmpty &&
            tester
                    .widget<AppButton>(button('account.address-map.confirm'))
                    .onPressed !=
                null,
      );
      expect(find.byType(FlutterMap), findsOneWidget);
      expect(app.fixture.requests, isNotEmpty);
      expect(find.text('Diagnostic server map'), findsOneWidget);
      final identities = find.byWidgetPredicate(
        (w) =>
            w is ElementIdentity && w.componentId == 'account.map-attribution',
      );
      expect(identities, findsOneWidget);
      expect(tester.widget<ElementIdentity>(identities).status, 'provisional');
      expect(tester.widget<ElementIdentity>(identities).variantId, isNull);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('backend-map.capture')),
        'phase07-backend-map-diagnostic',
        configuration: {
          'locale': 'en',
          'scale': 1,
          'theme': 'dark',
          'tileDelivery':
              'real cookie-authenticated loopback HTTP through homeBindings',
          'basemap': 'explicit test grid, not provider data',
          'attribution': 'provisional text-only backend caption R-124',
          'shadowsDisabledByTestBinding': debugDisableShadows,
        },
      );
      app.client.close();
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'Same-account readback retains source; rotating capability during Details preserves draft and typed return',
    (tester) async {
      final app = await host(tester);
      app.router.go('/account/addresses');
      await until(
        tester,
        () => button('account.addresses.add').evaluate().isNotEmpty,
      );
      final result = app.router.push<AccountAddress>('/account/address-map');
      await until(
        tester,
        () =>
            button('account.address-map.confirm').evaluate().isNotEmpty &&
            tester
                    .widget<AppButton>(button('account.address-map.confirm'))
                    .onPressed !=
                null,
      );
      final factory = app.container.read(addressMapRendererProvider);
      await tester.tap(button('account.address-map.confirm'));
      await until(
        tester,
        () =>
            find.text('Address details').evaluate().isNotEmpty &&
            find.byType(AddressMapAttribution).evaluate().isNotEmpty,
      );
      expect(app.container.read(addressMapRendererProvider), same(factory));
      final plaque = find.descendant(
        of: find.byKey(const ValueKey('account.address.plaque.editor')),
        matching: find.byType(EditableText),
      );
      await tester.ensureVisible(plaque);
      await tester.enterText(plaque, '99');
      DevAddressRasterFixture.install(
        app.account,
        app.fixture.configuration,
        'Rotated diagnostic map',
        app.fixture.loadTile,
      );
      app.container.invalidate(accountMenuDataProvider);
      await until(
        tester,
        () => find.text('Rotated diagnostic map').evaluate().isNotEmpty,
      );
      expect(tester.widget<EditableText>(plaque).controller.text, '99');
      tester.testTextInput.hide();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.ensureVisible(button('account.address.save'));
      await tester.tap(button('account.address.save'));
      await until(
        tester,
        () => app.router.state.uri.path == '/account/addresses',
      );
      final saved = await result;
      expect(saved?.plaque, '99');
      expect(saved?.selectionId, isNotNull);
      AccountMenuData? payload;
      final readback = HttpAccountMenuGateway(app.client, app.base).load().then(
        (value) {
          payload = value;
        },
      );
      await until(tester, () => payload != null);
      await readback;
      final rows = AccountAddress.readList(payload!['addresses']);
      expect(rows.singleWhere((row) => row.id == saved!.id).plaque, '99');
      app.client.close();
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'Cancel after source rotation restores usable Map; expired tile capability removes the binding',
    (tester) async {
      final app = await host(tester);
      app.router.go('/account/addresses');
      await until(
        tester,
        () => button('account.addresses.add').evaluate().isNotEmpty,
      );
      final result = app.router.push<AccountAddress>('/account/address-map');
      bool ready() =>
          button('account.address-map.confirm').evaluate().isNotEmpty &&
          tester
                  .widget<AppButton>(button('account.address-map.confirm'))
                  .onPressed !=
              null;
      await until(tester, ready);
      final before = tester
          .widget<FlutterMap>(find.byType(FlutterMap))
          .mapController!
          .camera
          .center;
      await tester.tap(button('account.address-map.confirm'));
      await until(
        tester,
        () => find.text('Address details').evaluate().isNotEmpty,
      );
      DevAddressRasterFixture.install(
        app.account,
        app.fixture.configuration,
        'Rotated before Cancel',
        app.fixture.loadTile,
      );
      app.container.invalidate(accountMenuDataProvider);
      await until(
        tester,
        () => find.text('Rotated before Cancel').evaluate().isNotEmpty,
      );
      app.router.pop();
      await until(tester, ready);
      final after = tester
          .widget<FlutterMap>(find.byType(FlutterMap))
          .mapController!
          .camera
          .center;
      expect(after.latitude, closeTo(before.latitude, 0.000001));
      expect(after.longitude, closeTo(before.longitude, 0.000001));
      final source = app.container.read(addressRasterSourceFactoryProvider)!();
      DevAddressRasterFixture.expire(app.account);
      Object? rejection;
      final expired = source
          .loadTile((z: 14, x: 0, y: 0))
          .then<void>(
            (_) => fail('Expired tile accepted'),
            onError: (Object error) {
              rejection = error;
            },
          );
      await until(
        tester,
        () =>
            rejection != null &&
            app.container.read(addressMapRendererProvider) == null,
      );
      await expired;
      expect(
        tester
            .widget<AppButton>(button('account.address-map.confirm'))
            .onPressed,
        isNull,
      );
      source.dispose();
      app.router.pop();
      await tester.pumpAndSettle();
      expect(await result, isNull);
      app.client.close();
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'Attribution remains scrollable at2x and never truncates backend copy',
    (tester) async {
      final text = List.filled(6, 'Diagnostic attribution ').join();
      final app = await host(tester, scale: 2, attribution: text);
      app.router.go('/account/address-map');
      await until(
        tester,
        () =>
            find.byType(AddressMapAttribution).evaluate().isNotEmpty &&
            button('account.address-map.confirm').evaluate().isNotEmpty &&
            tester
                    .widget<AppButton>(button('account.address-map.confirm'))
                    .onPressed !=
                null,
      );
      final caption = find.byType(AddressMapAttribution);
      expect(tester.widget<AddressMapAttribution>(caption).text, text);
      final scroll = find.descendant(
        of: caption,
        matching: find.byType(Scrollable),
      );
      expect(
        tester.state<ScrollableState>(scroll).position.maxScrollExtent,
        greaterThan(0),
      );
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('backend-map.capture')),
        'phase07-backend-attribution-2x-diagnostic',
        configuration: {
          'locale': 'en',
          'scale': 2,
          'theme': 'dark',
          'basemap': 'explicit test grid, not provider data',
          'attribution': 'provisional text-only full-copy scroll R-124',
          'shadowsDisabledByTestBinding': debugDisableShadows,
        },
      );
      await tester.drag(caption, const Offset(0, -80));
      await tester.pumpAndSettle();
      expect(
        tester.state<ScrollableState>(scroll).position.pixels,
        greaterThan(0),
      );
      expect(tester.takeException(), isNull);
      app.client.close();
      await tester.pumpWidget(const SizedBox());
    },
  );
}
