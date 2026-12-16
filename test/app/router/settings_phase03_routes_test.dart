import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:mygame_p2e/app/platform/address_raster_renderer.dart';
import 'package:go_router/go_router.dart';

import '../../support/raster_map_fixture.dart';
import '../../support/settings_capture.dart';

import 'package:mygame_p2e/app/app.dart';
import 'package:mygame_p2e/app/router/shop_address_bridge.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/shop/shop.dart';
import 'package:mygame_p2e/features/shop/shop_data.dart';
import 'package:mygame_p2e/app/router/account_transition.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/app/startup/startup_controller.dart';
import 'package:mygame_p2e/features/auth/auth.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart'
    show DevIdentityVerificationApi, DevOtpApi;
import 'package:mygame_p2e/features/auth/src/presentation/entry/widgets/auth_entry_widgets.dart'
    show LinkText;
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/address_map_chrome.dart';
import 'package:mygame_p2e/shared/widgets/settings_address_card.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_achievements_body.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/identity_face_capture_controller.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_linked_screen.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_language_body.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_inactivity_sheet.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_reference_pages.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_sheet_host.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_play_rings.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_progress_track.dart';
import 'package:mygame_p2e/shared/widgets/settings_request_feedback.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_edit_identity_fields.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_invite_card.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/settings_group.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/settings_password_text_link.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/navigation/app_locations.dart';
import 'package:mygame_p2e/shared/navigation/push_once.dart';
import 'package:mygame_p2e/shared/platform/invite_gallery.dart';
import 'package:mygame_p2e/shared/platform/identity_camera.dart';
import 'package:mygame_p2e/shared/preferences/device_motion_preference.dart';
import 'package:mygame_p2e/shared/preferences/device_audio_preferences.dart';
import 'package:mygame_p2e/shared/preferences/device_audio_processing.dart';
import 'package:mygame_p2e/shared/preferences/device_audio_playback.dart';
import 'package:mygame_p2e/shared/preferences/device_haptic_preferences.dart';
import 'package:mygame_p2e/shared/preferences/device_boolean_preference.dart';
import 'package:mygame_p2e/shared/preferences/home_balance_visibility.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:mygame_p2e/shared/tour/tour_replay.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/product_capture.dart';
import '../../support/shop_identity_image.dart';
import '../../features/player_profile/identity_verification_contract_test.dart'
    as identity_fixture;
import '../../support/auth_harness.dart' show ImmediateRepositories;

import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/address_map_preview.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';
import 'package:mygame_p2e/shared/widgets/page_back_app_bar.dart';
import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

class _ReadyStartup extends StartupController {
  @override
  StartupState build() => StartupState.ready;
}

class _MapTestRenderer extends AddressMapRenderer {
  _MapTestRenderer({this.autoReady = true});
  final bool autoReady;
  VoidCallback? makeReady;
  final centers = <AddressCoordinate>[];
  ValueChanged<AddressCoordinate>? change;
  VoidCallback? unavailable;
  VoidCallback? movement;
  AddressMapViewport? viewport;
  AddressMapPointOverlay? userLocation;
  bool scheduled = false, disposed = false;
  final zooms = <int>[];
  final moves = <AddressCoordinate>[];
  @override
  Widget build(
    BuildContext context, {
    required AddressCoordinate initialCenter,
    required ValueChanged<AddressCoordinate> onCenterChanged,
    required VoidCallback onReady,
    required VoidCallback onUnavailable,
    VoidCallback? onMovementStarted,
    AddressMapViewport? viewport,
    AddressMapPointOverlay? userLocation,
    ValueChanged<AddressCoordinate>? onViewportPointChanged,
  }) {
    change = onCenterChanged;
    unavailable = onUnavailable;
    makeReady = onReady;
    movement = onMovementStarted;
    this.viewport = viewport;
    this.userLocation = userLocation;
    if (!scheduled) {
      scheduled = true;
      centers.add(initialCenter);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!disposed && autoReady) onReady();
      });
    }
    // Test-only readiness surface; never claims real map tiles/native gestures.
    return const SizedBox.expand(key: ValueKey('test.map.renderer'));
  }

  @override
  Future<void> move(AddressCoordinate point) async {
    moves.add(point);
  }

  @override
  Future<void> zoom(int delta) async {
    zooms.add(delta);
  }

  @override
  void dispose() {
    disposed = true;
  }
}

AddressMapRenderer Function() _rendererFactory(_MapTestRenderer first) {
  var used = false;
  return () {
    if (!used) {
      used = true;
      return first;
    }
    return _MapTestRenderer();
  };
}

class _MapDelayedGateway implements AddressMapGateway {
  AddressMapSelection? selection;
  Completer<AddressMapSelection?>? next;
  @override
  Future<AddressMapSelection?> resolve(AddressCoordinate point) async {
    final pending = next;
    next = null;
    if (pending != null) return pending.future;
    final value = selection;
    return value?.coordinate.latitude == point.latitude &&
            value?.coordinate.longitude == point.longitude
        ? value
        : null;
  }

  @override
  Future<List<AddressMapSelection>> search(String query) async => [];
}

class _DeniedMapLocation implements AddressCurrentLocation {
  int calls = 0;
  int cancels = 0;
  @override
  Future<void> cancel() async {
    cancels++;
  }

  @override
  Future<AddressCoordinate> locate() async {
    calls++;
    throw AddressLocationFailure.denied;
  }
}

class _PendingMapLocation implements AddressCurrentLocation {
  final result = Completer<AddressCoordinate>();
  int calls = 0, cancels = 0;
  @override
  Future<AddressCoordinate> locate() {
    calls++;
    return result.future;
  }

  @override
  Future<void> cancel() async {
    cancels++;
    if (!result.isCompleted) {
      result.completeError(AddressLocationFailure.cancelled);
    }
  }
}

// Models a transport/OS callback that cannot be physically aborted. The
// feature must still reject its successful reply after lifecycle cancellation.
class _LateMapLocation extends _PendingMapLocation {
  @override
  Future<void> cancel() async {
    cancels++;
  }
}

class _EntryStartup extends StartupController {
  @override
  StartupState build() => StartupState.entry;
}

class _UnexecutedAuthorization extends AccountLinkAuthorization {
  @override
  Future<void> authorize(String providerId) => throw StateError(
    'Appearance-only port; no external authorization claimed',
  );
}

class _ConsentSession implements AccountLinkBrowserSession {
  final done = Completer<void>();
  @override
  bool get isClosed => done.isCompleted;
  @override
  Future<void> get closed => done.future;
  @override
  Future<void> close() async {
    if (!done.isCompleted) done.complete();
  }
}

class _DevConsentBrowser implements AccountLinkBrowser {
  @override
  Future<AccountLinkBrowserSession> open(Uri url) async {
    final page = await DevMissionsApi.handle(
      MissionsApiRequest(
        method: 'GET',
        path: url.path,
        query: url.queryParameters,
      ),
    );
    final fields = {
      for (final m in RegExp(
        'name="(ticket|state)" value="([a-f0-9]+)"',
      ).allMatches(page.body))
        m[1]!: m[2]!,
    };
    if (page.status != 200 || fields.length != 2) {
      throw StateError('Test consent unavailable');
    }
    final response = await DevMissionsApi.handle(
      MissionsApiRequest(
        method: 'POST',
        path: url.path,
        query: {'op': url.queryParameters['op']!},
        body: Uri(queryParameters: {...fields, 'decision': 'approve'}).query,
      ),
    );
    if (response.status != 200) throw StateError('Test consent rejected');
    return _ConsentSession();
  }
}

class _AccountMock implements JsonHttpTransport {
  _AccountMock(this.accountKey);

  String accountKey;
  final writes = <AccountMenuData>[];
  final actions = <AccountMenuData>[];
  bool failNextAction = false;
  bool loseNextActionResponse = false;
  Completer<void>? delayNextAction;
  List<Map<String, Object?>>? privacyModules;
  final shopActions = <Map>[];
  bool failNextShopRead = false;
  Completer<void>? delayNextShopRead;
  bool loseNextShopAddress = false;
  Completer<void>? delayNextMenuRead;
  final selectionReadbacks = <String, List<Map<String, Object?>>>{};

  @override
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function() abort)? attachAbort,
  }) async {
    final requestAccount = accountKey;
    if (uri.path == '/v1/missions/account-menu' && method == JsonMethod.get) {
      final pending = delayNextMenuRead;
      delayNextMenuRead = null;
      if (pending != null) await pending.future;
    }
    if (uri.path == '/v1/shop/physical') {
      final payload = body! as Map;
      shopActions.add(payload);
      if (failNextShopRead && payload['action'] == 'read') {
        failNextShopRead = false;
        return const JsonHttpResponse(status: 503, body: '{}');
      }
      if (payload['action'] == 'read') {
        final pending = delayNextShopRead;
        delayNextShopRead = null;
        if (pending != null) await pending.future;
      }
      final response = DevShopApi.handle(
        ShopApiRequest(
          method: method.name.toUpperCase(),
          path: uri.path,
          accountKey: requestAccount,
          verifiedIdentity: DevIdentityVerificationApi.verifiedUser(
            requestAccount,
          ),
          body: jsonEncode(body),
          resolveDeliveryAddress: (id) =>
              DevMissionsApi.deliveryAddress(requestAccount, id),
        ),
      );
      if (loseNextShopAddress &&
          payload['action'] == 'saveAddress' &&
          response.status == 200) {
        loseNextShopAddress = false;
        return const JsonHttpResponse(status: 503, body: '{}');
      }
      return JsonHttpResponse(status: response.status, body: response.body);
    }
    expectSync(
      uri.path,
      anyOf(
        '/v1/missions/account-menu',
        '/v1/missions/account-actions',
        startsWith('/v1/missions/account-link/'),
        startsWith('/v1/missions/address-map/'),
      ),
    );
    if (uri.path == '/v1/missions/account-actions') {
      actions.add(body! as AccountMenuData);
      final delayed = delayNextAction;
      delayNextAction = null;
      if (delayed != null) await delayed.future;
      if (failNextAction) {
        failNextAction = false;
        return const JsonHttpResponse(status: 503, body: '{}');
      }
    } else if (method == JsonMethod.post) {
      writes.add(body! as AccountMenuData);
    }
    final response = await DevMissionsApi.handle(
      MissionsApiRequest(
        method: method.name.toUpperCase(),
        path: uri.path,
        accountKey: requestAccount,
        apiBase: Uri.parse('https://mock.test/'),
        accountUsername: 'route_player',
        verifiedIdentity: DevIdentityVerificationApi.verifiedUser(
          requestAccount,
        ),
        body: body == null ? '' : jsonEncode(body),
      ),
    );
    if ((privacyModules != null ||
            selectionReadbacks.containsKey(requestAccount)) &&
        response.status == 200 &&
        uri.path == '/v1/missions/account-menu') {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (privacyModules != null) {
        (data['profilePrivacy'] as Map)['modules'] = privacyModules;
      }
      if (selectionReadbacks[requestAccount] case final selections?) {
        data['addressSelections'] = selections;
      }
      return JsonHttpResponse(status: response.status, body: jsonEncode(data));
    }
    if (uri.path == '/v1/missions/account-actions' && loseNextActionResponse) {
      loseNextActionResponse = false;
      return const JsonHttpResponse(status: 503, body: '{}');
    }
    return JsonHttpResponse(status: response.status, body: response.body);
  }
}

class _TabletGallery implements InviteGalleryPort {
  final saved = <Uint8List>[];

  @override
  Future<bool> ensureAccess() async => true;

  @override
  Future<void> savePng(Uint8List bytes) async => saved.add(bytes);
}

Future<({GoRouter router, _AccountMock backend})> _openMenu(
  WidgetTester tester,
  String accountKey, {
  required bool reduced,
  bool preAuth = false,
  AccountLinkAuthorization? authorization,
  bool devConsent = false,
  AddressMapRenderer Function()? mapRenderer,
  AddressMapGateway? mapGateway,
  AddressCurrentLocation? mapLocation,
  bool shopAddressBridge = false,
  bool shopMapAvailable = true,
  Size size = const Size(402, 874),
  Locale locale = const Locale('en'),
  double textScale = 1,
  InviteGalleryPort? gallery,
  DeviceMotionStore? productMotionStore,
  DeviceAudioStore? audioStore,
  DeviceAudioProcessingStore? processingStore,
  DeviceAudioPlaybackStore? playbackStore,
  DeviceHapticStore? hapticStore,
  DeviceBoolStore? homeBalanceStore,
  TourReplayStore? tourReplayStore,
  IdentityVerificationGateway? identityGateway,
  IdentityCameraPort? identityCamera,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: 54, bottom: 12);
  tester.view.viewPadding = const FakeViewPadding(top: 54, bottom: 12);
  addTearDown(tester.view.reset);
  final backend = _AccountMock(accountKey);
  final accountGateway = HttpAccountMenuGateway(
    backend,
    Uri.parse('https://mock.test/'),
  );
  final auth = ImmediateRepositories();
  final container = ProviderContainer(
    overrides: [
      shopRepositoryProvider.overrideWithValue(
        HttpShopRepository(
          transport: backend,
          base: Uri.parse('https://mock.test/'),
        ),
      ),
      if (shopAddressBridge)
        shopDeliveryV2AvailableProvider.overrideWithValue(true),
      if (shopAddressBridge)
        shopDeliveryAddressBookProvider.overrideWith((ref) async {
          ref.watch(sessionScopeProvider);
          final payload = await ref.watch(accountMenuDataProvider.future);
          return ShopDeliveryBook(
            addresses: [
              for (final row in AccountAddress.readList(payload?['addresses']))
                ShopDeliveryAddress(
                  id: row.id,
                  kind: row.kind.name,
                  address: row.address,
                  plaque: row.plaque,
                  unit: row.unit,
                  postalCode: row.postalCode,
                  isDefault: row.isDefault,
                ),
            ],
            hasUnread: payload?['hasUnreadNotifications'] == true,
          );
        }),
      if (shopAddressBridge && !shopMapAvailable)
        shopDeliveryAddressPickerProvider.overrideWithValue(null),
      if (shopAddressBridge && shopMapAvailable)
        shopDeliveryAddressPickerProvider.overrideWith((ref) {
          final scope = ref.watch(sessionScopeProvider);
          return (context) => pickShopDeliveryAddress(
            context,
            current: () =>
                ref.mounted &&
                ref.read(sessionScopeProvider) == scope &&
                ref.read(sessionControllerProvider) == SessionStatus.signedIn,
          );
        }),
      if (mapRenderer != null)
        addressMapRendererProvider.overrideWithValue(mapRenderer),
      if (mapLocation != null)
        addressCurrentLocationProvider.overrideWithValue(mapLocation),
      addressMapGatewayProvider.overrideWithValue(
        mapGateway ??
            HttpDevAddressMapGateway(
              backend,
              Uri.parse('https://mock.test/'),
              () => true,
            ),
      ),
      if (authorization != null)
        accountLinkAuthorizationProvider.overrideWithValue(authorization),
      if (devConsent)
        accountLinkAuthorizationProvider.overrideWith((ref) {
          final scope = ref.watch(sessionScopeProvider);
          final adapter = HttpDevAccountLinkAuthorization(
            transport: backend,
            base: Uri.parse('https://mock.test/'),
            browser: _DevConsentBrowser(),
            current: () =>
                ref.mounted && ref.read(sessionScopeProvider) == scope,
            delay: (_) async {},
          );
          ref.onDispose(adapter.dispose);
          return adapter;
        }),
      if (preAuth) ...[
        welcomeOfferRepositoryProvider.overrideWithValue(auth),
        phoneSignInRepositoryProvider.overrideWithValue(auth),
        emailSignInRepositoryProvider.overrideWithValue(auth),
        socialSignInRepositoryProvider.overrideWithValue(auth),
      ],
      startupControllerProvider.overrideWith(
        preAuth ? _EntryStartup.new : _ReadyStartup.new,
      ),
      accountMenuGatewayProvider.overrideWithValue(accountGateway),
      accountOperationsProvider.overrideWithValue(accountGateway),
      if (identityGateway != null)
        identityVerificationGatewayProvider.overrideWithValue(identityGateway),
      if (identityGateway != null)
        shopIdentityVerificationAvailableProvider.overrideWithValue(true),
      if (identityCamera != null)
        identityCameraPortProvider.overrideWithValue(identityCamera),
      profileProvider.overrideWith(
        (_) async => const Profile(
          displayName: 'Route player',
          username: 'route_player',
        ),
      ),
      balanceProvider.overrideWith(
        (_) async => const Balance(points: 350, coins: 40),
      ),
      accountInviteShareImageProvider.overrideWithValue((_, _) async {}),
      if (gallery != null)
        accountInviteGalleryProvider.overrideWithValue(gallery),
      if (productMotionStore != null)
        deviceMotionStoreProvider.overrideWithValue(productMotionStore),
      if (audioStore != null)
        deviceAudioStoreProvider.overrideWithValue(audioStore),
      if (processingStore != null)
        deviceAudioProcessingStoreProvider.overrideWithValue(processingStore),
      if (playbackStore != null)
        deviceAudioPlaybackStoreProvider.overrideWithValue(playbackStore),
      if (hapticStore != null)
        deviceHapticStoreProvider.overrideWithValue(hapticStore),
      if (homeBalanceStore != null)
        homeBalanceStoreProvider.overrideWithValue(homeBalanceStore),
      if (tourReplayStore != null)
        tourReplayStoreProvider.overrideWithValue(tourReplayStore),
    ],
  );
  addTearDown(container.dispose);
  if (!preAuth) {
    container.read(sessionScopeProvider.notifier).advance(accountKey);
    container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedIn);
  }
  final subscription = container.listen(appRouterProvider, (_, _) {});
  addTearDown(subscription.close);
  final router = subscription.read();
  router.go(preAuth ? '/entry' : AppLocations.accountMenu);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: productMotionStore != null
          ? const RepaintBoundary(
              key: ValueKey('phase03.route.capture'),
              child: P2EApp(),
            )
          : MaterialApp.router(
              routerConfig: router,
              theme: AppThemeFactory.build(
                brightness: Brightness.dark,
                skin: productSkin,
              ),
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => RepaintBoundary(
                key: const ValueKey('phase03.route.capture'),
                child: MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    disableAnimations: reduced,
                    textScaler: TextScaler.linear(textScale),
                  ),
                  child: child!,
                ),
              ),
            ),
    ),
  );
  await tester.pumpAndSettle();
  return (router: router, backend: backend);
}

Finder _page(AccountDestination kind) => find.byWidgetPredicate(
  (widget) => widget is AccountDestinationScreen && widget.destination == kind,
);

Finder _button(String id) => find.byWidgetPredicate(
  (widget) => widget is AppButton && widget.elementId == id,
);

Finder _back(AccountDestination kind) =>
    find.byKey(ValueKey('account.${kind.slug}.app-bar.back.hit'));

ScrollPosition _scroll(WidgetTester tester, Finder page) => tester
    .state<ScrollableState>(
      find.descendant(of: page, matching: find.byType(Scrollable)).first,
    )
    .position;

Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.hitTestable().evaluate().isEmpty) {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }
  await tester.tap(finder);
}

Finder _inactivityRow() => find.byWidgetPredicate(
  (w) => w is SettingsRow && w.elementId == 'account.devices.inactivity',
);
Finder _inactivityOption(int months) => find.byWidgetPredicate(
  (w) =>
      w is AppRadio<int> &&
      w.elementId == 'account.devices.inactivity.option-$months',
);

Future<({GoRouter router, _AccountMock backend})> _openInactivity(
  WidgetTester tester,
  String account, {
  Locale locale = const Locale('en'),
  double scale = 1,
  Size size = const Size(402, 874),
}) async {
  final app = await _openMenu(
    tester,
    account,
    reduced: true,
    locale: locale,
    textScale: scale,
    size: size,
  );
  app.router.push<void>('/account/devices');
  await tester.pumpAndSettle();
  await _tap(tester, _inactivityRow());
  await tester.pumpAndSettle();
  expect(find.byType(AccountInactivitySheet), findsOneWidget);
  return app;
}

class _IdentityRouteCamera implements IdentityCameraPort {
  final sessions = <_IdentityRouteCameraSession>[];
  var permission = IdentityCameraAccess.denied;
  var permissionRequests = 0;
  var allow = false;
  bool frontAvailable = true;
  Future<void> Function()? requesting;

  @override
  Future<IdentityCameraAccess> access() async => permission;

  @override
  Future<IdentityCameraAccess> requestAccess() async {
    permissionRequests++;
    await requesting?.call();
    return permission = allow
        ? IdentityCameraAccess.granted
        : IdentityCameraAccess.denied;
  }

  @override
  Future<bool> openSettings() async => true;

  @override
  Future<IdentityCameraSession> open(
    IdentityCameraConfiguration configuration,
  ) async {
    if (configuration.facing == IdentityCameraFacing.front && !frontAvailable) {
      throw const IdentityCameraFailure('camera_unavailable');
    }
    final session = _IdentityRouteCameraSession(configuration.facing);
    sessions.add(session);
    return session;
  }

  @override
  Future<void> stopAll() async {
    for (final session in sessions) {
      await session.stop();
    }
  }
}

class _IdentityRouteCameraSession implements IdentityCameraSession {
  _IdentityRouteCameraSession(this.facing);
  final IdentityCameraFacing facing;
  final frames = StreamController<IdentityCameraSample>(
    sync: true,
    onCancel: () async {},
  );
  var recording = false;

  @override
  Widget buildPreview() =>
      SizedBox.expand(key: ValueKey('identity-route-${facing.name}'));

  @override
  Stream<IdentityCameraSample> get samples => frames.stream;

  @override
  Future<Uint8List> captureJpeg() async =>
      base64Decode(shopIdentityImageBase64);

  @override
  Future<void> startRecording() async => recording = true;

  @override
  Future<Uint8List> finishRecording() async {
    recording = false;
    return base64Decode(identity_fixture.clip['data']!);
  }

  @override
  Future<void> stop() async {
    recording = false;
    if (!frames.isClosed) unawaited(frames.close());
  }

  void frame(int sequence) => frames.add(
    IdentityCameraSample(
      jpeg: base64Decode(identity_fixture.image['data']!),
      width: 640,
      height: 480,
      sensorOrientation: 270,
      deviceOrientation: 'portraitUp',
      facing: facing,
      sequence: sequence,
    ),
  );
}

void main() {
  testWidgets(
    'Profile and Achievements retain their mounted charts through same-account refresh',
    (tester) async {
      final app = await _openMenu(
        tester,
        'chart-refresh-regression',
        reduced: false,
      );
      for (final destination in [
        AccountDestination.profile,
        AccountDestination.achievements,
      ]) {
        app.router.push<void>(
          destination == AccountDestination.profile
              ? AppLocations.profile
              : AppLocations.accountDestination(destination.slug),
        );
        await tester.pumpAndSettle();
        final chart = destination == AccountDestination.profile
            ? find.byType(ProfilePlayRings)
            : find.byType(ProfileProgressTrack).first;
        expect(chart, findsOneWidget);
        final mountedState = tester.state(chart);
        final container = ProviderScope.containerOf(tester.element(chart));
        final pending = Completer<void>();
        app.backend.delayNextMenuRead = pending;
        container.invalidate(accountMenuDataProvider);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.state(chart), same(mountedState));
        expect(find.byType(CircularProgressIndicator), findsWidgets);
        pending.complete();
        await tester.pumpAndSettle();
        expect(tester.state(chart), same(mountedState));
        app.router.pop();
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Linked loading keeps app Back active; pending disconnect can be dismissed without stale roster',
    (tester) async {
      final app = await _openMenu(
        tester,
        'linked-loading-regression',
        reduced: true,
      );
      app.router.push<void>('/account/linked-accounts');
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AccountLinkedScreen)),
      );
      final loading = Completer<void>();
      app.backend.delayNextMenuRead = loading;
      container.invalidate(accountMenuDataProvider);
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsWidgets);
      await tester.tap(
        find.byKey(const ValueKey('account.linked-accounts.app-bar.back.hit')),
      );
      await tester.pump();
      expect(find.byType(AccountLinkedScreen), findsNothing);
      loading.complete();
      await tester.pumpAndSettle();
      app.router.push<void>('/account/linked-accounts');
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('account.linked.google.disconnect')),
      );
      await tester.pumpAndSettle();
      final pending = Completer<void>();
      app.backend.delayNextAction = pending;
      await tester.tap(_button('account.linked.disconnect.primary'));
      await tester.pump();
      expect(
        find.byWidgetPredicate((w) => w is SettingsRequestFeedback && w.busy),
        findsOneWidget,
      );
      await Navigator.of(
        tester.element(_button('account.linked.disconnect.primary')),
      ).maybePop();
      await tester.pumpAndSettle();
      expect(_button('account.linked.disconnect.primary'), findsNothing);
      pending.complete();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('account.linked.google.disconnect')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Shop Verify first returns to the same request and retries authenticated readback',
    (tester) async {
      DevOtpApi.debugReset();
      addTearDown(DevOtpApi.debugReset);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final token = identity_fixture.login();
      final server = await identity_fixture.host(token);
      final account = DevOtpApi.identityForSession(token)!['id']!;
      final (router: router, backend: backend) = await _openMenu(
        tester,
        account,
        reduced: true,
        identityGateway: server.gateway,
        shopAddressBridge: true,
      );
      final prizeLocation = AppLocations.shopPrizeRedeem(
        'iphone-18-pro',
        cash: true,
      );
      unawaited(router.push<void>(prizeLocation));
      await tester.pumpAndSettle();
      expect(find.text('Verify first'), findsOneWidget);
      expect(find.text('Not verified'), findsOneWidget);
      final start = find.byKey(const ValueKey('shop.verify-first.start'));
      final step = find.byKey(const ValueKey('shop.verify-first.step.1'));
      final status = find.byKey(const ValueKey('shop.verify-first.status'));
      expect(tester.getSize(step), const Size(370, 34));
      expect(tester.getSize(status).height, 22);
      expect(tester.getRect(start), const Rect.fromLTWH(16, 430, 370, 46));
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('phase03.route.capture')),
        'phase08-shop-verify-first',
        configuration: {
          'sourceNode': '23168:218167',
          'locale': 'en',
          'theme': 'Dark',
          'scale': 1,
        },
      );

      Future<void> tap(Finder target) async {
        await _tap(tester, target);
        await tester.pumpAndSettle();
      }

      await tap(start);
      expect(router.state.uri.path, AppLocations.identityVerification);
      expect(router.state.extra, RouteOrigin.shop);
      await tap(
        find.byKey(const ValueKey('account.identity.intro.app-bar.back.hit')),
      );
      expect(router.state.uri.toString(), prizeLocation);
      expect(find.text('Verify first'), findsOneWidget);
      expect(backend.shopActions.map((call) => call['action']), [
        'start',
        'read',
      ]);
      final originalRead = backend.shopActions.singleWhere(
        (call) => call['action'] == 'read',
      );
      final reference = originalRead['reference'];
      expect(reference, isNotEmpty);

      await tap(start);
      await tap(find.text('Start verification'));
      final container = ProviderScope.containerOf(
        tester.element(find.byType(IdentityVerificationFlow)),
        listen: false,
      );
      final commands = container.read(
        identityVerificationControllerProvider.notifier,
      );
      Future<void> send(
        IdentityVerificationAction action, [
        Map<String, Object?> values = const {},
      ]) async {
        expect(await commands.send(action, values), isTrue);
      }

      await send(IdentityVerificationAction.document, {
        'country': 'IR',
        'document': 'nationalCard',
      });
      await send(IdentityVerificationAction.continueStep);
      await send(
        IdentityVerificationAction.captureFront,
        identity_fixture.image,
      );
      await send(IdentityVerificationAction.continueStep);
      await send(
        IdentityVerificationAction.captureBack,
        identity_fixture.image,
      );
      await send(IdentityVerificationAction.continueStep);
      for (var index = 0; index < 12; index++) {
        await send(IdentityVerificationAction.frame, identity_fixture.image);
      }
      await send(IdentityVerificationAction.faceClip, identity_fixture.clip);
      await send(IdentityVerificationAction.name, {
        'firstName': 'Diagnostic',
        'lastName': 'Player',
      });
      await send(IdentityVerificationAction.details, {
        'documentNumber': '0012345678',
        'birthDate': '2000-01-01',
      });
      await tester.pumpAndSettle();
      for (var index = 0; index < 2; index++) {
        await tester.pump(const Duration(milliseconds: 750));
        await tester.pumpAndSettle();
      }
      expect(find.text("You're verified"), findsOneWidget);
      backend.failNextShopRead = true;
      await tap(find.text('Done'));
      expect(router.state.uri.toString(), prizeLocation);
      expect(find.text('Verify first'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('shop.verify-first.start')),
        findsNothing,
      );
      await tap(_button('shop.verify-first.error.retry'));
      expect(_button('shop.physical.continue-redeem'), findsOneWidget);
      expect(backend.shopActions.map((call) => call['action']), [
        'start',
        'read',
        'read',
        'read',
      ]);
      expect(
        backend.shopActions.skip(1).map((call) => call['reference']),
        everyElement(reference),
      );
      expect((backend.shopActions.first['fields'] as Map)['tender'], 'cash');
    },
  );

  testWidgets('Shop Verify first remains scrollable at compact RTL 2x', (
    tester,
  ) async {
    DevOtpApi.debugReset();
    addTearDown(DevOtpApi.debugReset);
    final token = identity_fixture.login('+989130001111');
    final server = await identity_fixture.host(token);
    final account = DevOtpApi.identityForSession(token)!['id']!;
    final route = await _openMenu(
      tester,
      account,
      reduced: false,
      identityGateway: server.gateway,
      size: const Size(320, 600),
      locale: const Locale('fa'),
      textScale: 2,
    );
    unawaited(
      route.router.push<void>(AppLocations.shopPrizeRedeem('iphone-18-pro')),
    );
    await tester.pumpAndSettle();
    final start = find.byKey(const ValueKey('shop.verify-first.start'));
    expect(start, findsOneWidget);
    final startContext = tester.element(start);
    expect(Directionality.of(startContext), TextDirection.rtl);
    await _tap(tester, start);
    await tester.pumpAndSettle();
    expect(find.byType(IdentityVerificationFlow), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Shop Verify first retires a pending read on account change', (
    tester,
  ) async {
    DevOtpApi.debugReset();
    addTearDown(DevOtpApi.debugReset);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final token = identity_fixture.login();
    final server = await identity_fixture.host(token);
    final account = DevOtpApi.identityForSession(token)!['id']!;
    final (router: router, backend: backend) = await _openMenu(
      tester,
      account,
      reduced: true,
      identityGateway: server.gateway,
    );
    unawaited(router.push<void>(AppLocations.shopPrizeRedeem('iphone-18-pro')));
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(const ValueKey('shop.verify-first.start')));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(IdentityVerificationFlow)),
      listen: false,
    );
    final response = Completer<void>();
    backend.delayNextShopRead = response;
    await _tap(
      tester,
      find.byKey(const ValueKey('account.identity.intro.app-bar.back.hit')),
    );
    for (var index = 0; index < 10 && backend.shopActions.length < 2; index++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(backend.shopActions.map((call) => call['action']), [
      'start',
      'read',
    ]);
    final nextToken = identity_fixture.login('+989130001111');
    final nextAccount = DevOtpApi.identityForSession(nextToken)!['id']!;
    backend.accountKey = nextAccount;
    container.read(sessionScopeProvider.notifier).advance(nextAccount);
    response.complete();
    await tester.pumpAndSettle();
    expect(find.text('Verify first'), findsNothing);
    expect(_button('shop.physical.continue-redeem'), findsNothing);
    expect(backend.shopActions.map((call) => call['action']), [
      'start',
      'read',
    ]);
  });

  testWidgets(
    'Removing the identity route retires its draft for the same account',
    (tester) async {
      DevOtpApi.debugReset();
      addTearDown(DevOtpApi.debugReset);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final token = identity_fixture.login();
      final server = await identity_fixture.host(token);
      final camera = _IdentityRouteCamera();
      final account = DevOtpApi.identityForSession(token)!['id']!;
      final route = await _openMenu(
        tester,
        account,
        reduced: false,
        identityGateway: server.gateway,
        identityCamera: camera,
      );
      await _tap(tester, find.text('Identity verification'));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Start verification'));
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(IdentityVerificationFlow)),
        listen: false,
      );
      final draft = container
          .read(identityVerificationControllerProvider)
          .snapshot!;
      expect(draft.step, IdentityVerificationStep.document);
      route.router.go(AppLocations.accountMenu);
      await tester.pumpAndSettle();
      expect(find.byType(IdentityVerificationFlow), findsNothing);
      expect(
        container.read(identityVerificationControllerProvider).snapshot,
        isNull,
      );
      final retired = await server.gateway.fetch(
        draft.id,
        IdentityVerificationRequest(),
      );
      expect(retired.step, IdentityVerificationStep.cancelled);
      expect(find.text('Verify now'), findsOneWidget);
    },
  );
  for (final (result, compact) in [
    ('verified', false),
    ('inReview', false),
    ('rejected', false),
    ('verified', true),
  ]) {
    testWidgets('Persian identity verification reaches $result'
        '${compact ? ' at 320 2x' : ''}', (tester) async {
      DevOtpApi.debugReset();
      addTearDown(DevOtpApi.debugReset);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final token = identity_fixture.login();
      final server = await identity_fixture.host(token);
      final camera = _IdentityRouteCamera()
        ..permission = IdentityCameraAccess.granted;
      final account = DevOtpApi.identityForSession(token)!['id']!;
      DevIdentityVerificationApi.debugResult['+989120001111'] = result;
      final (:router, backend: _) = await _openMenu(
        tester,
        account,
        reduced: true,
        identityGateway: server.gateway,
        identityCamera: camera,
        locale: const Locale('fa'),
        size: compact ? const Size(320, 640) : const Size(402, 874),
        textScale: compact ? 2 : 1,
      );
      final all = result == 'verified' && !compact;
      Future<void> shot(String name) async {
        if (all) await captureSettings(tester, 'p6-$name-fa');
      }

      Future<void> press(Finder finder) async {
        await _tap(tester, finder);
        await tester.pumpAndSettle();
      }

      if (compact) {
        unawaited(
          router.push<void>(
            AppLocations.identityVerification,
            extra: RouteOrigin.account,
          ),
        );
        await tester.pumpAndSettle();
      } else {
        await press(find.text('احراز هویت'));
      }
      expect(find.text('شروع احراز هویت'), findsOneWidget);
      await shot('intro');
      await press(find.text('شروع احراز هویت'));
      expect(find.text('مدرکت را انتخاب کن'), findsOneWidget);
      await shot('document');
      await press(_button('account.identity.document.continue'));
      expect(find.text('از روی کارت عکس بگیر'), findsOneWidget);
      await shot('front-tips');
      await press(find.text('گرفتن عکس'));
      expect(find.text('روی کارت ملی'), findsOneWidget);
      await shot('camera-front');
      await press(
        find.byKey(const ValueKey('account.identity.front-camera.capture')),
      );
      expect(find.text('همه‌چیز خواناست؟'), findsOneWidget);
      await shot('check-front');
      await press(find.text('بله، ادامه'));
      expect(find.text('پشت کارت ملی'), findsOneWidget);
      await shot('camera-back');
      await press(
        find.byKey(const ValueKey('account.identity.back-camera.capture')),
      );
      expect(find.text('حالا یک ویدیوی سلفی کوتاه'), findsOneWidget);
      await shot('selfie-tips');
      await press(find.text('شروع سلفی'));
      expect(find.text('تأیید چهره'), findsOneWidget);
      await shot('camera-face');
      final container = ProviderScope.containerOf(
        tester.element(find.byType(IdentityVerificationFlow)),
        listen: false,
      );
      final commands = container.read(
        identityVerificationControllerProvider.notifier,
      );
      Future<void> send(
        IdentityVerificationAction action, [
        Map<String, Object?> values = const {},
      ]) async {
        expect(await commands.send(action, values), isTrue);
        await tester.pumpAndSettle();
      }

      for (var index = 0; index < 12; index++) {
        await send(IdentityVerificationAction.frame, identity_fixture.image);
      }
      await send(IdentityVerificationAction.faceClip, identity_fixture.clip);
      expect(find.text('اسمت چیست؟'), findsOneWidget);
      await shot('name');
      await send(IdentityVerificationAction.name, {
        'firstName': 'اردشیر',
        'lastName': 'رشیدی',
      });
      expect(find.text('اطلاعات هویتی را بررسی کن'), findsOneWidget);
      await shot('details');
      await press(find.text('۱۳۷۴/۰۶/۲۱'));
      expect(find.text('تقویم هجری شمسی، مثل کارتت'), findsOneWidget);
      await shot('birth-sheet');
      await press(find.text('انصراف'));
      // Persian digits typed by the player reach the server as ASCII.
      await tester.enterText(find.byType(EditableText).first, '۰۰۱۲۳۴۵۶۷۹');
      await tester.pumpAndSettle();
      expect(find.text('۰۰۱۲۳۴۵۶۷۹'), findsOneWidget);
      await press(find.text('ثبت'));
      expect(
        container
            .read(identityVerificationControllerProvider)
            .snapshot!
            .documentNumber,
        '0012345679',
      );
      expect(find.text('در حال بررسی اطلاعات'), findsOneWidget);
      await shot('checking');
      for (var index = 0; index < 2; index++) {
        await tester.pump(const Duration(milliseconds: 750));
        await tester.pumpAndSettle();
      }
      expect(
        find.text(switch (result) {
          'verified' => 'احراز هویت شدی',
          'rejected' => 'نتوانستیم هویتت را تأیید کنیم',
          _ => 'در حال بررسی مدارک',
        }),
        findsWidgets,
      );
      if (!compact) await captureSettings(tester, 'p6-result-$result-fa');
      // The capture lets the fake camera's placeholder bytes reach the real
      // image decoder; that decode error is not part of the flow under test.
      final error = tester.takeException();
      expect(error == null || '$error'.contains('Codec failed'), isTrue);
    });
  }

  for (final capture in [
    'document preview',
    'front review',
    'face recording',
  ]) {
    testWidgets(
      'KYC inactive focus loss retires $capture until explicit confirmation',
      (tester) async {
        final face = capture == 'face recording';
        final reviewing = capture == 'front review';
        DevOtpApi.debugReset();
        addTearDown(DevOtpApi.debugReset);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        addTearDown(
          () => tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.resumed,
          ),
        );
        final token = identity_fixture.login();
        final server = await identity_fixture.host(token);
        final camera = _IdentityRouteCamera()
          ..permission = IdentityCameraAccess.granted;
        final account = DevOtpApi.identityForSession(token)!['id']!;
        await _openMenu(
          tester,
          account,
          reduced: true,
          identityGateway: server.gateway,
          identityCamera: camera,
        );
        Future<void> press(Finder finder) async {
          await _tap(tester, finder);
          await tester.pumpAndSettle();
        }

        Future<void> label(String copy) => press(find.text(copy));
        await label('Identity verification');
        await label('Start verification');
        await press(_button('account.identity.document.continue'));
        await label('Take photo');
        if (face || reviewing) {
          await press(
            find.byKey(const ValueKey('account.identity.front-camera.capture')),
          );
        }
        if (face) {
          await label('Yes, continue');
          await press(
            find.byKey(const ValueKey('account.identity.back-camera.capture')),
          );
          await label('Start selfie');
        }
        final original = camera.sessions.last;
        final count = camera.sessions.length;
        if (face) expect(original.recording, isTrue);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        await tester.pumpAndSettle();
        expect(
          original.frames.isClosed,
          isTrue,
          reason: 'Focus loss must retire the camera without waiting for hidden/paused',
        );
        expect(original.recording, isFalse);
        expect(
          find.byKey(ValueKey('identity-route-${face ? 'front' : 'rear'}')),
          findsNothing,
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
        expect(
          camera.sessions,
          hasLength(count),
          reason: 'Resuming must not silently restart capture',
        );
        if (reviewing) {
          expect(find.text('Yes, continue'), findsOneWidget);
          await label('Yes, continue');
          expect(find.text('Back of national card'), findsOneWidget);
          expect(camera.sessions, hasLength(count + 1));
          return;
        }
        final paused = find.text(
          'Camera paused. Try again when you are ready.',
        );
        expect(paused, findsOneWidget);
        expect(
          tester.getRect(_button('account.menu.status.retry')).top,
          greaterThan(tester.getRect(paused).bottom),
        );
        await label('Try again');
        expect(camera.sessions, hasLength(count + 1));
        expect(
          find.byKey(ValueKey('identity-route-${face ? 'front' : 'rear'}')),
          findsOneWidget,
        );
        expect(camera.permissionRequests, 0);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'KYC owns the native permission dialog without cancelling its pending request',
    (tester) async {
      DevOtpApi.debugReset();
      addTearDown(DevOtpApi.debugReset);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      addTearDown(
        () => tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        ),
      );
      final token = identity_fixture.login();
      final server = await identity_fixture.host(token);
      final answer = Completer<void>();
      final camera = _IdentityRouteCamera()
        ..allow = true
        ..requesting = () => answer.future;
      final account = DevOtpApi.identityForSession(token)!['id']!;
      await _openMenu(
        tester,
        account,
        reduced: true,
        identityGateway: server.gateway,
        identityCamera: camera,
      );
      Future<void> press(Finder finder) async {
        await _tap(tester, finder);
        await tester.pumpAndSettle();
      }

      await press(find.text('Identity verification'));
      await press(find.text('Start verification'));
      await press(_button('account.identity.document.continue'));
      await press(find.text('Take photo'));
      await press(find.text('Allow'));
      expect(camera.permissionRequests, 1);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pumpAndSettle();
      expect(camera.sessions, isEmpty);
      answer.complete();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(camera.sessions, hasLength(1));
      expect(find.text('Front of national card'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Account identity route denies early, then completes the server flow and refreshes its caller',
    (tester) async {
      DevOtpApi.debugReset();
      addTearDown(DevOtpApi.debugReset);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      const diagnosticPhone = '+989120001111';
      final token = identity_fixture.login(diagnosticPhone);
      final server = await identity_fixture.host(token);
      final camera = _IdentityRouteCamera();
      final account = DevOtpApi.identityForSession(token)!['id']!;
      DevIdentityVerificationApi.debugResult[diagnosticPhone] = 'rejected';
      final route = await _openMenu(
        tester,
        account,
        reduced: true,
        identityGateway: server.gateway,
        identityCamera: camera,
      );
      Future<void> press(Finder finder) async {
        await _tap(tester, finder);
        await tester.pumpAndSettle();
      }

      Future<void> label(String label) => press(find.text(label));
      await label('Identity verification');
      expect(find.byType(IdentityVerificationFlow), findsOneWidget);
      await label('Start verification');
      await press(_button('account.identity.document.continue'));
      await label('Take photo');
      expect(camera.permissionRequests, 0);
      expect(camera.sessions, isEmpty);
      await label('Allow');
      expect(camera.permissionRequests, 1);
      expect(camera.sessions, isEmpty);
      expect(
        find.text('Camera access is off. Allow access to continue.'),
        findsOneWidget,
      );
      camera.allow = true;
      await label('Try again');
      await label('Allow');
      expect(camera.permissionRequests, 2);
      expect(find.byKey(const ValueKey('identity-route-rear')), findsOneWidget);
      expect(find.text('Front of national card'), findsOneWidget);
      await press(
        find.byKey(const ValueKey('account.identity.front-camera.capture')),
      );
      expect(camera.sessions.first.frames.isClosed, isTrue);
      await label('Yes, continue');
      expect(find.text('Back of national card'), findsOneWidget);
      await press(
        find.byKey(const ValueKey('account.identity.back-camera.capture')),
      );
      camera.frontAvailable = false;
      await label('Start selfie');
      final failure = find.text(
        'The front camera is unavailable. Check your camera connection and try again.',
      );
      expect(failure, findsOneWidget);
      expect(
        tester.getRect(_button('account.menu.status.retry')).top,
        greaterThan(tester.getRect(failure).bottom),
      );
      expect(find.byKey(const ValueKey('identity-route-front')), findsNothing);
      camera.frontAvailable = true;
      await label('Try again');
      expect(
        find.byKey(const ValueKey('identity-route-front')),
        findsOneWidget,
      );
      final face = camera.sessions.last;
      expect(camera.sessions.map((session) => session.facing), [
        IdentityCameraFacing.rear,
        IdentityCameraFacing.rear,
        IdentityCameraFacing.front,
      ]);
      expect(face.recording, isTrue);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(IdentityVerificationFlow)),
        listen: false,
      );
      IdentityVerificationSnapshot? snapshot() =>
          container.read(identityVerificationControllerProvider).snapshot;
      for (var index = 1; index <= 12; index++) {
        face.frame(index);
        for (
          var tick = 0;
          tick < 20 && (snapshot()?.feedback?.sequence ?? 0) < index;
          tick++
        ) {
          await tester.pump(const Duration(milliseconds: 10));
        }
        expect(snapshot()?.feedback?.sequence, index);
      }
      expect(snapshot()?.feedback?.captureComplete, isTrue);
      for (
        var tick = 0;
        tick < 20 && snapshot()?.step != IdentityVerificationStep.name;
        tick++
      ) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      expect(
        snapshot()?.step,
        IdentityVerificationStep.name,
        reason:
            'Face error ${container.read(identityFaceCaptureControllerProvider).error}, '
            'protocol error ${container.read(identityVerificationControllerProvider).error}, '
            'recording ${face.recording}, closed ${face.frames.isClosed}',
      );
      await tester.pumpAndSettle();
      expect(face.frames.isClosed, isTrue);
      expect(find.text("What's your name?"), findsOneWidget);
      await label('Continue');
      final date = find.byKey(
        const ValueKey('account.identity.birth-date.visual'),
      );
      await press(date);
      expect(find.text('Date of birth'), findsWidgets);
      await label('Done');
      await label('Submit');
      Future<void> pollResult() async {
        for (var index = 0; index < 2; index++) {
          await tester.pump(const Duration(milliseconds: 750));
          await tester.pumpAndSettle();
        }
      }

      await pollResult();
      final rejected = snapshot()!;
      expect(rejected.step, IdentityVerificationStep.rejected);
      await label('Retake back photo');
      expect(find.text('Back of national card'), findsOneWidget);
      expect(camera.sessions.length, 4);
      final retake = snapshot()!;
      expect(retake.attemptId, isNot(rejected.attemptId));
      expect(retake.frontReference, rejected.frontReference);
      expect(retake.videoReference, rejected.videoReference);
      DevIdentityVerificationApi.debugResult[diagnosticPhone] = 'verified';
      await press(
        find.byKey(const ValueKey('account.identity.back-camera.capture')),
      );
      await pollResult();
      expect(find.text("You're verified"), findsOneWidget);
      await label('Done');
      expect(find.byType(IdentityVerificationFlow), findsNothing);
      expect(
        route.router.routeInformationProvider.value.uri.path,
        AppLocations.accountMenu,
      );
      expect(find.text('Verify now'), findsNothing);
      expect(
        camera.sessions.every((session) => session.frames.isClosed),
        isTrue,
      );
    },
  );
  testWidgets(
    'Device inactivity Cancel and Back discard draft and preserve Devices scroll',
    (tester) async {
      final app = await _openInactivity(tester, 'p05-inactivity-cancel');
      final position = _scroll(
        tester,
        _page(AccountDestination.devices),
      ).pixels;
      final identity = find.byWidgetPredicate(
        (w) =>
            w is ElementIdentity &&
            w.componentId == 'account.device-inactivity-sheet',
      );
      expect(tester.widget<ElementIdentity>(identity).status, 'provisional');
      expect(tester.widget<ElementIdentity>(identity).variantId, isNull);
      await _tap(tester, _inactivityOption(3));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<AppRadioGroup<int>>(find.byType(AppRadioGroup<int>))
            .value,
        3,
      );
      await _tap(tester, _button('account.devices.inactivity.cancel'));
      await tester.pumpAndSettle();
      expect(tester.widget<SettingsRow>(_inactivityRow()).value, '6 months');
      expect(
        _scroll(tester, _page(AccountDestination.devices)).pixels,
        position,
      );
      await _tap(tester, _inactivityRow());
      await tester.pumpAndSettle();
      await _tap(tester, _inactivityOption(12));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(AccountInactivitySheet), findsNothing);
      expect(tester.widget<SettingsRow>(_inactivityRow()).value, '6 months');
      expect(app.backend.actions, isEmpty);
    },
  );
  testWidgets(
    'Device inactivity lost-response Retry retains draft and confirms server assignment',
    (tester) async {
      final app = await _openInactivity(tester, 'p05-inactivity-retry');
      await _tap(tester, _inactivityOption(3));
      await tester.pumpAndSettle();
      app.backend.loseNextActionResponse = true;
      await _tap(tester, _button('account.devices.inactivity.save'));
      await tester.pumpAndSettle();
      expect(find.byType(AccountInactivitySheet), findsOneWidget);
      expect(
        tester
            .widget<AppRadioGroup<int>>(find.byType(AppRadioGroup<int>))
            .value,
        3,
      );
      expect(
        tester
            .widget<AppButton>(_button('account.devices.inactivity.save'))
            .label,
        AppLocalizations.of(tester.element(find.byType(AccountInactivitySheet)))
            .accountDetailRetry,
      );
      expect(app.backend.actions, hasLength(1));
      await _tap(tester, _button('account.devices.inactivity.save'));
      await tester.pumpAndSettle();
      expect(find.byType(AccountInactivitySheet), findsNothing);
      expect(tester.widget<SettingsRow>(_inactivityRow()).value, '3 months');
      expect(app.backend.actions.map((a) => a['values']).toList(), [
        {'months': 3},
        {'months': 3},
      ]);
    },
  );
  testWidgets(
    'Pending inactivity Save blocks duplicate submission, Cancel and Back',
    (tester) async {
      final app = await _openInactivity(tester, 'p05-inactivity-busy');
      await _tap(tester, _inactivityOption(3));
      await tester.pumpAndSettle();
      final pending = Completer<void>();
      app.backend.delayNextAction = pending;
      await _tap(tester, _button('account.devices.inactivity.save'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        tester
            .widget<AppButton>(_button('account.devices.inactivity.save'))
            .onPressed,
        isNull,
      );
      expect(
        tester
            .widget<AppButton>(_button('account.devices.inactivity.cancel'))
            .onPressed,
        isNull,
      );
      await tester.tap(
        _button('account.devices.inactivity.save'),
        warnIfMissed: false,
      );
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byType(AccountInactivitySheet), findsOneWidget);
      expect(app.backend.actions, hasLength(1));
      pending.complete();
      await tester.pumpAndSettle();
      expect(find.byType(AccountInactivitySheet), findsNothing);
    },
  );
  testWidgets(
    'Inactivity server option changes retain valid draft and require replacing a removed choice',
    (tester) async {
      final app = await _openInactivity(tester, 'p05-inactivity-options');
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AccountInactivitySheet)),
      );
      await _tap(tester, _inactivityOption(3));
      await tester.pumpAndSettle();
      DevMissionsApi.configureDeviceInactivityFixture(
        app.backend.accountKey,
        months: 6,
        allowedMonths: [12, 3, 6],
      );
      container.invalidate(accountMenuDataProvider);
      await tester.pumpAndSettle();
      expect(
        tester
            .widgetList<AppRadio<int>>(find.byType(AppRadio<int>))
            .map((w) => w.value)
            .toList(),
        [12, 3, 6],
      );
      expect(
        tester
            .widget<AppRadioGroup<int>>(find.byType(AppRadioGroup<int>))
            .value,
        3,
      );
      DevMissionsApi.configureDeviceInactivityFixture(
        app.backend.accountKey,
        months: 6,
        allowedMonths: [9, 6],
      );
      container.invalidate(accountMenuDataProvider);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<AppButton>(_button('account.devices.inactivity.save'))
            .onPressed,
        isNull,
      );
      expect(
        find.text('Available durations changed. Choose an option again.'),
        findsOneWidget,
      );
      await _tap(tester, _inactivityOption(9));
      await tester.pumpAndSettle();
      await _tap(tester, _button('account.devices.inactivity.save'));
      await tester.pumpAndSettle();
      expect(tester.widget<SettingsRow>(_inactivityRow()).value, '9 months');
      expect(app.backend.actions.single['values'], {'months': 9});
    },
  );
  testWidgets(
    'Withdrawal of inactivity editing while the Sheet is open disables choices and Save',
    (tester) async {
      final app = await _openInactivity(tester, 'p05-inactivity-withdrawn');
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AccountInactivitySheet)),
      );
      await _tap(tester, _inactivityOption(3));
      await tester.pumpAndSettle();
      DevMissionsApi.configureDeviceInactivityFixture(
        app.backend.accountKey,
        months: 6,
        allowedMonths: [1, 3, 6, 12],
        writable: false,
      );
      container.invalidate(accountMenuDataProvider);
      await tester.pumpAndSettle();
      expect(
        find.text('This setting is currently unavailable.'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<AppButton>(_button('account.devices.inactivity.save'))
            .onPressed,
        isNull,
      );
      expect(
        tester.widget<AppRadio<int>>(_inactivityOption(3)).enabled,
        isFalse,
      );
      await _tap(tester, _button('account.devices.inactivity.cancel'));
      await tester.pumpAndSettle();
      expect(app.backend.actions, isEmpty);
      expect(tester.widget<SettingsRow>(_inactivityRow()).value, '6 months');
    },
  );

  testWidgets(
    'Unwritable inactivity capability keeps its source row inactive',
    (tester) async {
      final app = await _openMenu(
        tester,
        'p05-inactivity-read-only',
        reduced: true,
      );
      DevMissionsApi.configureDeviceInactivityFixture(
        app.backend.accountKey,
        months: 6,
        allowedMonths: [6, 12],
        writable: false,
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AccountMenuScreen)),
      );
      container.invalidate(accountMenuDataProvider);
      await tester.pumpAndSettle();
      app.router.push<void>('/account/devices');
      await tester.pumpAndSettle();
      expect(tester.widget<SettingsRow>(_inactivityRow()).value, '6 months');
      expect(tester.widget<SettingsRow>(_inactivityRow()).onPressed, isNull);
      expect(app.backend.actions, isEmpty);
    },
  );
  testWidgets(
    'Account replacement retires the pending inactivity draft and leaves the new policy untouched',
    (tester) async {
      final app = await _openInactivity(tester, 'p05-inactivity-stale');
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AccountInactivitySheet)),
      );
      final pending = Completer<void>();
      app.backend.delayNextAction = pending;
      await _tap(tester, _inactivityOption(3));
      await tester.pumpAndSettle();
      await _tap(tester, _button('account.devices.inactivity.save'));
      await tester.pump(const Duration(milliseconds: 100));
      app.backend.accountKey = 'p05-inactivity-replacement';
      container
          .read(sessionScopeProvider.notifier)
          .advance(app.backend.accountKey);
      await tester.pump();
      pending.complete();
      await tester.pumpAndSettle();
      expect(find.byType(AccountInactivitySheet), findsNothing);
      expect(tester.widget<SettingsRow>(_inactivityRow()).value, '6 months');
      expect(app.backend.actions, hasLength(1));
    },
  );
  for (final (locale, scale, width) in [
    (const Locale('en'), 1.0, 402.0),
    (const Locale('en'), 2.0, 320.0),
    (const Locale('fa'), 2.0, 320.0),
  ]) {
    testWidgets(
      'Inactivity provisional selector scrolls at ${locale.languageCode} ${scale}x',
      (tester) async {
        await _openInactivity(
          tester,
          'p05-inactivity-layout-${locale.languageCode}-$scale',
          locale: locale,
          scale: scale,
          size: Size(width, 874),
        );
        final capture = find.byKey(const ValueKey('phase03.route.capture'));
        await captureProductEvidence(
          tester,
          capture,
          'phase05-inactivity-${locale.languageCode}-${scale}x',
          configuration: {
            'locale': locale.languageCode,
            'scale': scale,
            'width': width,
            'surface': 'provisional R-125; no supplied selector frame',
            'sourceRow': '23168:228288',
            'shadowsDisabledByTestBinding': debugDisableShadows,
          },
        );
        await _tap(tester, _inactivityOption(12));
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          _button('account.devices.inactivity.cancel'),
        );
        await tester.pumpAndSettle();
        expect(
          _button('account.devices.inactivity.cancel').hitTestable(),
          findsOneWidget,
        );
        await _tap(tester, _button('account.devices.inactivity.cancel'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'An unanswered location completed after background cannot publish Me or Confirm',
    (tester) async {
      final renderer = _MapTestRenderer(), location = _LateMapLocation();
      final (router: router, backend: _) = await _openMenu(
        tester,
        'p07-me-late-background',
        reduced: true,
        mapRenderer: _rendererFactory(renderer),
        mapLocation: location,
      );
      router.push<void>('/account/address-map');
      await tester.pumpAndSettle();
      await tester.tap(
        find.byWidgetPredicate(
          (widget) => widget is AddressMapIconAction && widget.id == 'location',
        ),
      );
      await tester.pump();
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      location.result.complete(const AddressCoordinate(35, 51));
      await tester.pumpAndSettle();
      expect(renderer.userLocation, isNull);
      expect(location.calls, 1);
      expect(
        tester
            .widget<AppButton>(_button('account.address-map.confirm'))
            .onPressed,
        isNull,
      );
    },
  );
  testWidgets(
    'Me exists only after explicit location and clears on background/account replacement',
    (tester) async {
      final renderers = <_MapTestRenderer>[];
      final location = _PendingMapLocation();
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'p07-me-lifecycle',
        reduced: true,
        mapRenderer: () {
          final renderer = _MapTestRenderer();
          renderers.add(renderer);
          return renderer;
        },
        mapLocation: location,
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AccountMenuScreen)),
      );
      final payload = await container.read(accountMenuDataProvider.future);
      final chosen = AddressMapSelection.fromJson(
        (payload!['addressSelections'] as List).single,
      );
      router.push<void>('/account/address-map');
      await tester.pumpAndSettle();
      expect(location.calls, 0);
      expect(renderers.single.userLocation, isNull);
      final action = find.byWidgetPredicate(
        (widget) => widget is AddressMapIconAction && widget.id == 'location',
      );
      await tester.tap(action);
      await tester.pump();
      location.result.complete(chosen.coordinate);
      await tester.pumpAndSettle();
      expect(location.calls, 1);
      expect(
        renderers.single.userLocation?.point.latitude,
        chosen.coordinate.latitude,
      );
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump();
      expect(renderers.single.userLocation, isNull);
      expect(location.calls, 1);
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(renderers.single.userLocation, isNotNull);
      backend.accountKey = 'p07-me-new-account';
      container.read(sessionScopeProvider.notifier).advance(backend.accountKey);
      await tester.pumpAndSettle();
      expect(renderers.first.disposed, isTrue);
      expect(renderers.last.userLocation, isNull);
    },
  );
  testWidgets(
    'Map camera movement retires Confirm before an old lookup can finish',
    (tester) async {
      final renderer = _MapTestRenderer();
      final gateway = _MapDelayedGateway();
      final (router: router, backend: _) = await _openMenu(
        tester,
        'p07-raster-movement',
        reduced: true,
        mapRenderer: _rendererFactory(renderer),
        mapGateway: gateway,
      );
      final context = tester.element(find.byType(AccountMenuScreen));
      final container = ProviderScope.containerOf(context);
      final data = await container.read(accountMenuDataProvider.future);
      gateway.selection = AddressMapSelection.fromJson(
        (data!['addressSelections'] as List).single,
      );
      router.push<void>('/account/address-map');
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<AppButton>(_button('account.address-map.confirm'))
            .onPressed,
        isNotNull,
      );
      final stale = Completer<AddressMapSelection?>();
      gateway.next = stale;
      renderer.change!(gateway.selection!.coordinate);
      await tester.pump();
      renderer.movement!();
      stale.complete(gateway.selection);
      // A moving map deliberately keeps its loading indicator active until
      // the new covered center arrives; do not settle an intentional spinner.
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        tester
            .widget<AppButton>(_button('account.address-map.confirm'))
            .onPressed,
        isNull,
      );
      renderer.change!(gateway.selection!.coordinate);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<AppButton>(_button('account.address-map.confirm'))
            .onPressed,
        isNotNull,
      );
    },
  );

  testWidgets(
    'Real raster renderer drives Map and independent Details preview through actual routes',
    (tester) async {
      final shadows = debugDisableShadows;
      debugDisableShadows = false;
      try {
        final sources = <FixtureRasterMapSource>[];
        final (router: router, backend: _) = await _openMenu(
          tester,
          'p07-real-raster',
          reduced: false,
          mapRenderer: () {
            final source = FixtureRasterMapSource();
            sources.add(source);
            return AddressRasterRenderer(source, current: () => true);
          },
        );
        router.push<void>('/account/address-map');
        Future<void> waitFor(bool Function() done) async {
          for (var i = 0; i < 100 && !done(); i++) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 10)),
            );
            await tester.pump(const Duration(milliseconds: 20));
          }
          expect(done(), isTrue);
        }

        await waitFor(
          () =>
              find.byType(FlutterMap).evaluate().isNotEmpty &&
              tester
                      .widget<AppButton>(_button('account.address-map.confirm'))
                      .onPressed !=
                  null,
        );
        expect(sources.single.requests, isNotEmpty);
        await tester.pumpAndSettle();
        final canvasRect = tester.getRect(find.byType(FlutterMap));
        expect(canvasRect.top, 0);
        expect(canvasRect.height, 874);
        final pinRect = tester.getRect(find.byType(AddressMapPin));
        final ground =
            Offset(
              pinRect.center.dx,
              pinRect.bottom -
                  SettingsProfileInstanceMetrics.mapPinGroundExtent / 2,
            ) -
            canvasRect.topLeft;
        final container = ProviderScope.containerOf(
          tester.element(find.byType(FlutterMap)),
        );
        final payload = await container.read(accountMenuDataProvider.future);
        final chosen = AddressMapSelection.fromJson(
          (payload!['addressSelections'] as List).single,
        );
        final camera = tester
            .widget<FlutterMap>(find.byType(FlutterMap))
            .mapController!
            .camera;
        expect(
          (camera.latLngToScreenOffset(
                    LatLng(
                      chosen.coordinate.latitude,
                      chosen.coordinate.longitude,
                    ),
                  ) -
                  ground)
              .distance,
          lessThan(.01),
        );
        await tester.runAsync(
          () => precacheImage(
            AssetImage(
              SettingsAccountArtwork.mapPin.rasterAssetPath!,
              package: 'p2e_design_system',
            ),
            tester.element(find.byType(AddressMapPin)),
          ),
        );
        await tester.pump();
        expect(
          tester
              .widget<AppButton>(_button('account.address-map.confirm'))
              .foregroundColor,
          SettingsAccountInstanceColors.onPrimary,
        );
        await captureProductEvidence(
          tester,
          find.byKey(const ValueKey('phase03.route.capture')),
          'phase07-projection-map-diagnostic',
          configuration: {
            'shadows': 'enabled for source diagnostics',
            'sourceNode': '23168:227330',
            'locale': 'en',
            'theme': 'Dark',
            'scale': 1,
            'mapData': 'generated test-only geometry grid; no provider data',
            'verdict':
                'renderer/chrome diagnostic only; no Figma map acceptance',
          },
        );
        await _tap(tester, _button('account.address-map.confirm'));
        await waitFor(
          () => find
              .byKey(const ValueKey('account.address.details.edit-map'))
              .evaluate()
              .isNotEmpty,
        );
        expect(find.text('Address details'), findsOneWidget);
        expect(sources, hasLength(2));
        await tester.pumpAndSettle();
        final previewCanvas = tester.getRect(find.byType(FlutterMap));
        final previewPin = tester.getRect(
          find.byWidgetPredicate(
            (widget) =>
                widget is AccountSourceArtwork &&
                widget.artwork == SettingsAccountArtwork.mapPreviewPin,
          ),
        );
        final previewGround =
            Offset(
              previewPin.center.dx,
              previewPin.bottom -
                  SettingsProfileInstanceMetrics.mapPinGroundExtent / 2,
            ) -
            previewCanvas.topLeft;
        final previewCamera = tester
            .widget<FlutterMap>(find.byType(FlutterMap))
            .mapController!
            .camera;
        expect(
          (previewCamera.latLngToScreenOffset(
                    LatLng(
                      chosen.coordinate.latitude,
                      chosen.coordinate.longitude,
                    ),
                  ) -
                  previewGround)
              .distance,
          lessThan(.01),
        );
        await tester.runAsync(
          () => precacheImage(
            AssetImage(
              SettingsAccountArtwork.mapPreviewPin.rasterAssetPath!,
              package: 'p2e_design_system',
            ),
            tester.element(find.text('Address details')),
          ),
        );
        await tester.pump();
        await captureProductEvidence(
          tester,
          find.byKey(const ValueKey('phase03.route.capture')),
          'phase07-projection-preview-diagnostic',
          configuration: {
            'shadows': 'enabled for source diagnostics',
            'sourceNode': '23168:227356',
            'locale': 'en',
            'theme': 'Dark',
            'scale': 1,
            'mapData': 'independent generated test-only tile-grid source',
            'verdict':
                'renderer/chrome diagnostic only; no Figma map acceptance',
          },
        );
        router.pop();
        await tester.pumpAndSettle();
        expect(sources.last.disposed, isTrue);
        router.pop();
        await tester.pumpAndSettle();
        expect(sources.every((source) => source.disposed), isTrue);
      } finally {
        debugDisableShadows = shadows;
      }
    },
  );
  Future<ShopPhysicalSnapshot> verifiedShop(_AccountMock backend) async {
    final repository = HttpShopRepository(
      transport: backend,
      base: Uri.parse('https://mock.test/'),
    );
    final start = await repository.physical(
      action: ShopPhysicalAction.start,
      sku: 'iphone-18-pro',
    ) as Success<ShopPhysicalSnapshot>;
    final photo = await repository.uploadIdentityPhoto(
      reference: start.value.reference,
      fileName: 'identity.png',
      bytes: base64Decode(shopIdentityImageBase64),
    ) as Success<ShopPhysicalPhoto>;
    await repository.physical(
      action: ShopPhysicalAction.submitIdentity,
      reference: start.value.reference,
      fields: {
        'name': 'Route test player',
        'nationalId': '1234567890',
        'birthDate': '1990/01/01',
        'phone': '09120001111',
        'idPhoto': photo.value.reference,
      },
    );
    return (await repository.physical(
      action: ShopPhysicalAction.refreshIdentity,
      reference: start.value.reference,
    ) as Success<ShopPhysicalSnapshot>).value;
  }

  testWidgets(
    'Shop Delivery source selection and Add return preserve caller until explicit Continue',
    (tester) async {
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'p07-delivery-source',
        reduced: true,
        mapRenderer: () => _MapTestRenderer(),
        shopAddressBridge: true,
      );
      final verified = await verifiedShop(backend);
      backend.shopActions.clear();
      router.push<void>(physicalLocation(verified), extra: verified);
      await tester.pumpAndSettle();
      await _tap(tester, _button('shop.physical.continue-redeem'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/shop/physical/address');
      expect(find.text('Step 1 of 2 · Delivery'), findsOneWidget);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('phase03.route.capture')),
        'phase07-shop-delivery',
        configuration: {
          'sourceNode': '23168:218188',
          'locale': 'en',
          'theme': 'Dark',
          'scale': 1,
          'recipient': 'verified server identity',
          'otherRecipient': 'disabled pending supported form',
        },
      );
      await _tap(tester, _button('shop.delivery.add'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/address-map');
      router.pop();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/shop/physical/address');
      expect(
        backend.shopActions.where((row) => row['action'] == 'saveAddress'),
        isEmpty,
      );
      await _tap(tester, _button('shop.delivery.add'));
      await tester.pumpAndSettle();
      await _tap(tester, _button('account.address-map.confirm'));
      await tester.pumpAndSettle();
      await _tap(tester, _button('account.address.save'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/shop/physical/address');
      expect(
        backend.shopActions.where((row) => row['action'] == 'saveAddress'),
        isEmpty,
      );
      backend.loseNextShopAddress = true;
      await _tap(tester, _button('shop.delivery.continue'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/shop/physical/address');
      await _tap(tester, _button('shop.delivery.retry'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/shop/physical/review');
      final saves = backend.shopActions
          .where((row) => row['action'] == 'saveAddress')
          .toList();
      expect(saves, hasLength(2));
      expect(saves.first['fields'], saves.last['fields']);
      expect((saves.last['fields'] as Map).keys, ['addressId']);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Shop Delivery selects an existing address without requiring a map renderer',
    (tester) async {
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'p07-delivery-saved',
        reduced: true,
        shopAddressBridge: true,
        shopMapAvailable: false,
      );
      final verified = await verifiedShop(backend);
      router.push<void>(physicalLocation(verified), extra: verified);
      await tester.pumpAndSettle();
      await _tap(tester, _button('shop.physical.continue-redeem'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<AppButton>(_button('shop.delivery.add')).onPressed,
        isNull,
      );
      final work = find.byWidgetPredicate(
        (w) =>
            w is AddressSavedCard &&
            w.elementId == 'shop.delivery.address-address-work',
      );
      await _tap(tester, work);
      await tester.pumpAndSettle();
      await _tap(tester, _button('shop.delivery.continue'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/shop/physical/review');
      expect(
        (backend.shopActions.lastWhere(
              (r) => r['action'] == 'saveAddress',
            )['fields']
            as Map)['addressId'],
        'address-work',
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Shop Delivery already-verified start shows selection and Back preserves parent',
    (tester) async {
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'p07-delivery-start',
        reduced: true,
        shopAddressBridge: true,
      );
      await verifiedShop(backend);
      backend.shopActions.clear();
      router.push<void>('/shop/physical/start?sku=iphone-18-pro');
      await tester.pumpAndSettle();
      expect(find.text('Step 1 of 2 · Delivery'), findsOneWidget);
      expect(router.state.uri.path, '/shop/physical/start');
      await _tap(
        tester,
        find.byKey(const ValueKey('shop.delivery.app-bar.back.hit')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AccountMenuScreen), findsOneWidget);
      expect(
        backend.shopActions.where(
          (r) => r['action'] == 'saveAddress' || r['action'] == 'confirm',
        ),
        isEmpty,
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Shop Delivery ignores a Map address returned after account replacement',
    (tester) async {
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'p07-delivery-stale',
        reduced: true,
        shopAddressBridge: true,
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AccountMenuScreen)),
      );
      final verified = await verifiedShop(backend);
      backend.shopActions.clear();
      router.push<void>(physicalLocation(verified), extra: verified);
      await tester.pumpAndSettle();
      await _tap(tester, _button('shop.physical.continue-redeem'));
      await tester.pumpAndSettle();
      await _tap(tester, _button('shop.delivery.add'));
      await tester.pumpAndSettle();
      backend.accountKey = 'p07-delivery-replacement';
      container.read(sessionScopeProvider.notifier).advance(backend.accountKey);
      await tester.pumpAndSettle();
      router.pop(
        const AccountAddress(
          id: 'foreign-saved',
          kind: AddressKind.home,
          address: 'Old private address',
          plaque: '24',
          unit: '7',
          postalCode: '1991945631',
          isDefault: false,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        backend.shopActions.where((r) => r['action'] == 'saveAddress'),
        isEmpty,
      );
      expect(find.textContaining('Old private address'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  for (final width in [320.0, 402.0]) {
    for (final locale in ['en', 'fa']) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('Delivery layout $width $locale ${scale}x', (tester) async {
          final (router: router, backend: backend) = await _openMenu(
            tester,
            'p07-delivery-layout-$width-$locale-$scale',
            reduced: true,
            shopAddressBridge: true,
            shopMapAvailable: false,
            size: Size(width, 874),
            locale: Locale(locale),
            textScale: scale,
          );
          final verified = await verifiedShop(backend);
          router.push<void>(physicalLocation(verified), extra: verified);
          await tester.pumpAndSettle();
          await _tap(tester, _button('shop.physical.continue-redeem'));
          await tester.pumpAndSettle();
          final work = find.byWidgetPredicate(
            (w) =>
                w is AddressSavedCard &&
                w.elementId == 'shop.delivery.address-address-work',
          );
          await _tap(tester, work);
          await tester.pumpAndSettle();
          await _tap(tester, _button('shop.delivery.continue'));
          await tester.pumpAndSettle();
          expect(router.state.uri.path, '/shop/physical/review');
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
  testWidgets('Map cannot bypass a pending location request through Manual', (
    tester,
  ) async {
    final renderer = _MapTestRenderer(), location = _PendingMapLocation();
    final (router: router, backend: _) = await _openMenu(
      tester,
      'p07-map-location-manual-cancel',
      reduced: true,
      mapRenderer: _rendererFactory(renderer),
      mapLocation: location,
    );
    router.push<void>('/account/address-map');
    await tester.pumpAndSettle();
    await tester.tap(
      find.byWidgetPredicate(
        (widget) => widget is AddressMapIconAction && widget.id == 'location',
      ),
    );
    await tester.pump();
    expect(
      tester.widget<AppButton>(_button('account.address-map.manual')).onPressed,
      isNull,
    );
    expect(location.calls, 1);
    expect(location.cancels, 0);
    router.pop();
    await tester.pumpAndSettle();
    expect(location.cancels, 1);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'Map Back cancels a pending native-location port without accepting a point',
    (tester) async {
      final renderer = _MapTestRenderer(), location = _PendingMapLocation();
      final (router: router, backend: _) = await _openMenu(
        tester,
        'p07-map-location-cancel',
        reduced: true,
        mapRenderer: _rendererFactory(renderer),
        mapLocation: location,
      );
      router.push<void>('/account/address-map');
      await tester.pumpAndSettle();
      await tester.tap(
        find.byWidgetPredicate(
          (widget) => widget is AddressMapIconAction && widget.id == 'location',
        ),
      );
      await tester.pump();
      expect(location.calls, 1);
      router.pop();
      await tester.pumpAndSettle();
      expect(location.cancels, 1);
      expect(find.byType(AccountMenuScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Map Manual Save forwards the server address to its original caller',
    (tester) async {
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'p07-map-manual-return',
        reduced: true,
        mapRenderer: () => _MapTestRenderer(),
      );
      final result = router.push<AccountAddress>('/account/address-map');
      await tester.pumpAndSettle();
      await _tap(tester, _button('account.address-map.manual'));
      await tester.pumpAndSettle();
      for (final (id, value) in [
        ('address', 'Manual test avenue'),
        ('plaque', '12'),
        ('unit', '3'),
        ('postal-code', '12345-67890'),
      ]) {
        final editable = find.descendant(
          of: find.byKey(ValueKey('account.address.$id.editor')),
          matching: find.byType(EditableText),
        );
        await tester.ensureVisible(editable);
        await tester.pumpAndSettle();
        await tester.enterText(editable, value);
        await tester.pumpAndSettle();
      }
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      await _tap(tester, _button('account.address.save'));
      await tester.pumpAndSettle();
      final saved = await result;
      expect(saved?.id, isNotEmpty);
      expect(saved?.address, 'Manual test avenue');
      expect(saved?.postalCode, '1234567890');
      expect(saved?.coordinate, isNotNull);
      expect(saved?.selectionId, isNotNull);
      expect(backend.actions, hasLength(1));
      expect(find.byType(AccountMenuScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Map unavailable preserves Back and cannot bypass choosing a location',
    (tester) async {
      final (router: router, backend: _) = await _openMenu(
        tester,
        'p07-map-unavailable',
        reduced: true,
      );
      router.push<AccountAddress>('/account/address-map');
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<AppButton>(_button('account.address-map.confirm'))
            .onPressed,
        isNull,
      );
      expect(find.byType(AddressMapPin), findsNothing);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('phase03.route.capture')),
        'phase07-address-map-unavailable',
        configuration: {
          'sourceNode': '23168:227330',
          'renderer': 'unavailable; no map/gesture/provider acceptance',
          'locale': 'en',
          'scale': 1,
          'theme': 'Dark',
        },
      );
      expect(
        tester
            .widget<AppButton>(_button('account.address-map.manual'))
            .onPressed,
        isNull,
      );
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(AccountMenuScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Map Confirm routes through backend Details and returns the saved typed address to caller',
    (tester) async {
      final renderer = _MapTestRenderer();
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'p07-map-confirm',
        reduced: true,
        mapRenderer: _rendererFactory(renderer),
      );
      final result = router.push<AccountAddress>('/account/address-map');
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<AppButton>(_button('account.address-map.confirm'))
            .onPressed,
        isNotNull,
      );
      expect(find.byType(AddressMapPin), findsOneWidget);
      await _tap(tester, _button('account.address-map.confirm'));
      await tester.pumpAndSettle();
      expect(find.text('Address details'), findsOneWidget);
      await _tap(tester, _button('account.address.save'));
      await tester.pumpAndSettle();
      final saved = await result;
      expect(saved?.selectionId, isNotNull);
      expect(saved?.coordinate, isNotNull);
      expect(backend.actions.single['operation'], 'saveAddress');
      expect(find.byType(AccountMenuScreen), findsOneWidget);
      expect(renderer.disposed, isTrue);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Map Search uses server matches, moves renderer, and zoom controls dispatch to it',
    (tester) async {
      final renderer = _MapTestRenderer();
      final (router: router, backend: _) = await _openMenu(
        tester,
        'p07-map-search',
        reduced: true,
        mapRenderer: _rendererFactory(renderer),
      );
      router.push<void>('/account/address-map');
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Sheikh');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.byType(SettingsRow), findsOneWidget);
      await _tap(tester, find.byType(SettingsRow));
      await tester.pumpAndSettle();
      expect(renderer.moves, hasLength(1));
      expect(
        tester
            .widget<AppButton>(_button('account.address-map.confirm'))
            .onPressed,
        isNotNull,
      );
      await tester.tap(
        find.byWidgetPredicate(
          (widget) => widget is AddressMapIconAction && widget.id == 'zoom-in',
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byWidgetPredicate(
          (widget) => widget is AddressMapIconAction && widget.id == 'zoom-out',
        ),
      );
      await tester.pumpAndSettle();
      expect(renderer.zooms, [1, -1]);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Map new point rejects late old resolution and account replacement disposes renderer',
    (tester) async {
      final gateway = _MapDelayedGateway();
      final renderers = <_MapTestRenderer>[];
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'p07-map-stale',
        reduced: true,
        mapGateway: gateway,
        mapRenderer: () {
          final value = _MapTestRenderer();
          renderers.add(value);
          return value;
        },
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AccountMenuScreen)),
      );
      final data = await container.read(accountMenuDataProvider.future);
      gateway.selection = AddressMapSelection.fromJson(
        (data!['addressSelections'] as List).single,
      );
      router.push<void>('/account/address-map');
      await tester.pumpAndSettle();
      final old = Completer<AddressMapSelection?>();
      gateway.next = old;
      renderers.single.change!(gateway.selection!.coordinate);
      await tester.pump();
      renderers.single.change!(const AddressCoordinate(0, 0));
      await tester.pumpAndSettle();
      old.complete(gateway.selection);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<AppButton>(_button('account.address-map.confirm'))
            .onPressed,
        isNull,
      );
      final pending = Completer<AddressMapSelection?>();
      gateway.next = pending;
      renderers.single.change!(gateway.selection!.coordinate);
      await tester.pump();
      backend.accountKey = 'p07-map-replacement';
      final oldSelection = gateway.selection;
      gateway.selection = null;
      container.read(sessionScopeProvider.notifier).advance(backend.accountKey);
      await tester.pumpAndSettle();
      pending.complete(oldSelection);
      await tester.pumpAndSettle();
      expect(renderers.first.disposed, isTrue);
      // The generic Pin is independent of a confirmed address; private text
      // and confirmation may never survive replacement of the owning account.
      expect(
        tester.widget<AddressMapPin>(find.byType(AddressMapPin)).showCallout,
        isFalse,
      );
      expect(find.text(oldSelection!.address), findsNothing);
      expect(
        tester
            .widget<AppButton>(_button('account.address-map.confirm'))
            .onPressed,
        isNull,
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Map location requests only on tap and denial keeps manual entry available',
    (tester) async {
      final renderer = _MapTestRenderer(), location = _DeniedMapLocation();
      final (router: router, backend: _) = await _openMenu(
        tester,
        'p07-map-location',
        reduced: true,
        mapRenderer: _rendererFactory(renderer),
        mapLocation: location,
      );
      router.push<void>('/account/address-map');
      await tester.pumpAndSettle();
      expect(location.calls, 0);
      await tester.tap(
        find.byWidgetPredicate(
          (widget) => widget is AddressMapIconAction && widget.id == 'location',
        ),
      );
      await tester.pumpAndSettle();
      expect(location.calls, 1);
      expect(
        find.textContaining('Location permission was not granted.'),
        findsWidgets,
      );
      expect(
        tester
            .widget<AppButton>(_button('account.address-map.confirm'))
            .onPressed,
        isNull,
      );
      expect(
        tester
            .widget<AppButton>(_button('account.address-map.manual'))
            .onPressed,
        isNull,
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Map renderer failure Retry replaces the renderer and ignores its old callbacks',
    (tester) async {
      final renderers = <_MapTestRenderer>[];
      final (router: router, backend: _) = await _openMenu(
        tester,
        'p07-map-renderer-retry',
        reduced: true,
        mapRenderer: () {
          final value = _MapTestRenderer();
          renderers.add(value);
          return value;
        },
      );
      router.push<void>('/account/address-map');
      await tester.pumpAndSettle();
      final old = renderers.single;
      old.unavailable!();
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<AppButton>(_button('account.address-map.confirm'))
            .onPressed,
        isNull,
      );
      await _tap(tester, _button('account.address-map.retry'));
      await tester.pumpAndSettle();
      expect(old.disposed, isTrue);
      expect(renderers, hasLength(2));
      old.change!(const AddressCoordinate(0, 0));
      old.unavailable!();
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<AppButton>(_button('account.address-map.confirm'))
            .onPressed,
        isNotNull,
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Map ready at320 2x keeps selected address readable in footer without callout overflow',
    (tester) async {
      final renderer = _MapTestRenderer();
      final (router: router, backend: _) = await _openMenu(
        tester,
        'p07-map-ready-scaled',
        reduced: true,
        mapRenderer: _rendererFactory(renderer),
        size: const Size(320, 640),
        textScale: 2,
      );
      router.push<void>('/account/address-map');
      await tester.pumpAndSettle();
      expect(
        tester.widget<AddressMapPin>(find.byType(AddressMapPin)).showCallout,
        isFalse,
      );
      expect(
        tester
            .widget<AppButton>(_button('account.address-map.confirm'))
            .onPressed,
        isNotNull,
      );
      await _tap(tester, _button('account.address-map.confirm'));
      await tester.pumpAndSettle();
      expect(find.text('Address details'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Map list Add requires capability and Details Cancel restores selection',
    (tester) async {
      final renderer = _MapTestRenderer();
      final (router: router, backend: _) = await _openMenu(
        tester,
        'p07-map-add',
        reduced: true,
        mapRenderer: _rendererFactory(renderer),
      );
      router.push<void>('/account/addresses');
      await tester.pumpAndSettle();
      await _tap(tester, _button('account.addresses.add'));
      await tester.pumpAndSettle();
      await _tap(tester, _button('account.address-map.confirm'));
      await tester.pumpAndSettle();
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(AddressMapFooter), findsOneWidget);
      expect(
        tester
            .widget<AppButton>(_button('account.address-map.confirm'))
            .onPressed,
        isNotNull,
      );
      expect(tester.takeException(), isNull);
    },
  );
  for (final rtl in [false, true]) {
    testWidgets(
      'Map unavailable at320 2x rtl=$rtl keeps Manual inactive until location is available',
      (tester) async {
        final (router: router, backend: _) = await _openMenu(
          tester,
          'p07-map-scaled-ui-$rtl',
          reduced: true,
          size: const Size(320, 640),
          textScale: 2,
          locale: Locale(rtl ? 'fa' : 'en'),
        );
        router.push<void>('/account/address-map');
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<AppButton>(_button('account.address-map.manual'))
              .onPressed,
          isNull,
        );
        expect(find.byType(AddressMapFooter), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets(
    'Details preview readiness, Retry, disposal and text correction',
    (tester) async {
      final renderers = <_MapTestRenderer>[];
      final (router: router, backend: _) = await _openMenu(
        tester,
        'p07-preview-lifecycle',
        reduced: true,
        mapRenderer: () {
          final r = _MapTestRenderer(autoReady: false);
          renderers.add(r);
          return r;
        },
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AccountMenuScreen)),
      );
      final data = await container.read(accountMenuDataProvider.future);
      final row = (data!['addressSelections'] as List).single as Map;
      router.push<void>('/account/address-details?selection=${row['id']}');
      await tester.pumpAndSettle();
      final edit = find.byKey(
        const ValueKey('account.address.details.edit-map'),
      );
      expect(edit, findsNothing);
      expect(
        renderers.single.centers.single.latitude,
        (row['coordinate'] as Map)['latitude'],
      );
      renderers.first.unavailable!();
      await tester.pumpAndSettle();
      renderers.first.makeReady!();
      await tester.pumpAndSettle();
      expect(edit, findsNothing);
      await _tap(tester, _button('account.address.preview.retry'));
      await tester.pumpAndSettle();
      expect(renderers.first.disposed, isTrue);
      renderers.first.makeReady!();
      await tester.pumpAndSettle();
      expect(edit, findsNothing);
      renderers.last.makeReady!();
      await tester.pumpAndSettle();
      expect(edit, findsOneWidget);
      final preview = find.byType(AddressMapPreview);
      final pin = find.byWidgetPredicate(
        (w) =>
            w is AccountSourceArtwork &&
            w.artwork == SettingsAccountArtwork.mapPreviewPin,
      );
      expect(tester.getSize(preview).height, 140);
      expect(tester.getTopLeft(pin).dy - tester.getTopLeft(preview).dy, 7);
      expect(tester.getTopLeft(edit).dy - tester.getTopLeft(preview).dy, 98);
      await tester.runAsync(
        () => precacheImage(
          AssetImage(
            SettingsAccountArtwork.mapPreviewPin.rasterAssetPath!,
            package: 'p2e_design_system',
          ),
          tester.element(preview),
        ),
      );
      await tester.pump();
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('phase03.route.capture')),
        'phase07-address-details-preview-chrome',
        configuration: {
          'sourceNode': '23168:227356',
          'mapBase': 'test-only empty renderer; no real map acceptance',
          'locale': 'en',
          'scale': 1,
          'theme': 'Dark',
        },
      );
      final input = find.descendant(
        of: find.byKey(const ValueKey('account.address.address.editor')),
        matching: find.byType(EditableText),
      );
      await tester.enterText(
        input,
        'Corrected address with no known coordinate',
      );
      await tester.pumpAndSettle();
      expect(edit, findsOneWidget);
      expect(renderers.last.disposed, isFalse);
      renderers.last.makeReady!();
      await tester.pumpAndSettle();
      expect(edit, findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Details Edit map Cancel preserves draft and Confirm remains unsaved until Save',
    (tester) async {
      final renderers = <_MapTestRenderer>[];
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'p07-preview-edit',
        reduced: true,
        mapRenderer: () {
          final r = _MapTestRenderer();
          renderers.add(r);
          return r;
        },
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AccountMenuScreen)),
      );
      final data = await container.read(accountMenuDataProvider.future);
      final row = (data!['addressSelections'] as List).single as Map;
      final result = router.push<AccountAddress>(
        '/account/address-details?selection=${row['id']}',
      );
      await tester.pumpAndSettle();
      final plaque = find.descendant(
        of: find.byKey(const ValueKey('account.address.plaque.editor')),
        matching: find.byType(EditableText),
      );
      await tester.enterText(plaque, '42');
      await _tap(
        tester,
        find.byKey(const ValueKey('account.address.details.edit-map')),
      );
      await tester.pumpAndSettle();
      expect(router.state.uri.queryParameters['editSelection'], row['id']);
      expect(renderers.length, 2);
      expect(
        renderers.last.centers.single.longitude,
        (row['coordinate'] as Map)['longitude'],
      );
      router.pop();
      await tester.pumpAndSettle();
      expect(tester.widget<EditableText>(plaque).controller.text, '42');
      expect(renderers.last.disposed, isTrue);
      expect(backend.actions, isEmpty);
      await _tap(
        tester,
        find.byKey(const ValueKey('account.address.details.edit-map')),
      );
      await tester.pumpAndSettle();
      await _tap(tester, _button('account.address-map.confirm'));
      await tester.pumpAndSettle();
      expect(find.text('Address details'), findsOneWidget);
      expect(
        tester.widget<EditableText>(plaque).controller.text,
        row['plaque'],
      );
      expect(backend.actions, isEmpty);
      expect(renderers.first.disposed, isFalse);
      await _tap(tester, _button('account.address.save'));
      await tester.pumpAndSettle();
      final saved = await result;
      expect(saved?.selectionId, row['id']);
      expect(
        saved?.coordinate?.latitude,
        (row['coordinate'] as Map)['latitude'],
      );
      expect(backend.actions.length, 1);
      expect(renderers.first.disposed, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Details Edit map Manual Save forwards one confirmed address through its caller',
    (tester) async {
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'p07-preview-manual',
        reduced: true,
        mapRenderer: () => _MapTestRenderer(),
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AccountMenuScreen)),
      );
      final data = await container.read(accountMenuDataProvider.future);
      final row = (data!['addressSelections'] as List).single as Map;
      final result = router.push<AccountAddress>(
        '/account/address-details?selection=${row['id']}',
      );
      await tester.pumpAndSettle();
      await _tap(
        tester,
        find.byKey(const ValueKey('account.address.details.edit-map')),
      );
      await tester.pumpAndSettle();
      await _tap(tester, _button('account.address-map.manual'));
      await tester.pumpAndSettle();
      for (final entry in {
        'address': 'Explicit manual delivery address',
        'plaque': '42',
        'unit': '3',
        'postal-code': '1234567890',
      }.entries) {
        final input = find.descendant(
          of: find.byKey(ValueKey('account.address.${entry.key}.editor')),
          matching: find.byType(EditableText),
        );
        await tester.ensureVisible(input);
        await tester.enterText(input, entry.value);
      }
      await _tap(tester, _button('account.address.save'));
      await tester.pumpAndSettle();
      final saved = await result;
      expect(saved?.address, 'Explicit manual delivery address');
      expect(saved?.coordinate, isNotNull);
      expect(backend.actions.length, 1);
      expect(find.byType(AccountMenuScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Details draft survives same-account reload and clears on account replacement',
    (tester) async {
      final renderers = <_MapTestRenderer>[];
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'p07-preview-scope',
        reduced: true,
        mapRenderer: () {
          final r = _MapTestRenderer();
          renderers.add(r);
          return r;
        },
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AccountMenuScreen)),
      );
      final data = await container.read(accountMenuDataProvider.future);
      final row = (data!['addressSelections'] as List).single as Map;
      router.push<void>('/account/address-details?selection=${row['id']}');
      await tester.pumpAndSettle();
      final plaque = find.descendant(
        of: find.byKey(const ValueKey('account.address.plaque.editor')),
        matching: find.byType(EditableText),
      );
      await tester.enterText(plaque, '42');
      container.invalidate(accountMenuDataProvider);
      await tester.pumpAndSettle();
      expect(tester.widget<EditableText>(plaque).controller.text, '42');
      backend.accountKey = 'p07-preview-replacement';
      container.read(sessionScopeProvider.notifier).advance(backend.accountKey);
      await tester.pumpAndSettle();
      expect(plaque, findsNothing);
      expect(renderers.first.disposed, isTrue);
      renderers.first.makeReady!();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('account.address.details.edit-map')),
        findsNothing,
      );
      expect(backend.actions, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Details changed point uses explicit mock readback and clears old dependent fields',
    (tester) async {
      final renderers = <_MapTestRenderer>[], gateway = _MapDelayedGateway();
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'p07-preview-changed',
        reduced: true,
        mapGateway: gateway,
        mapRenderer: () {
          final r = _MapTestRenderer();
          renderers.add(r);
          return r;
        },
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AccountMenuScreen)),
      );
      final data = await container.read(accountMenuDataProvider.future);
      final row = Map<String, Object?>.from(
        (data!['addressSelections'] as List).single as Map,
      );
      gateway.selection = AddressMapSelection.fromJson(row);
      router.push<void>('/account/address-details?selection=${row['id']}');
      await tester.pumpAndSettle();
      await _tap(
        tester,
        find.byKey(const ValueKey('account.address.details.edit-map')),
      );
      await tester.pumpAndSettle();
      // A transport-only normalized readback fixture; no live geocoder/save claim.
      final changed = {
        ...row,
        'id': 'edited-selection',
        'address': 'Different normalized test address',
        'coordinate': {'latitude': 35.8, 'longitude': 51.5},
        'plaque': '',
        'unit': '',
        'postalCode': '',
      };
      backend.selectionReadbacks[backend.accountKey] = [row, changed];
      gateway.selection = AddressMapSelection.fromJson(changed);
      renderers.last.change!(gateway.selection!.coordinate);
      await tester.pumpAndSettle();
      await _tap(tester, _button('account.address-map.confirm'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<EditableText>(
              find.descendant(
                of: find.byKey(
                  const ValueKey('account.address.address.editor'),
                ),
                matching: find.byType(EditableText),
              ),
            )
            .controller
            .text,
        changed['address'],
      );
      for (final field in ['plaque', 'unit', 'postal-code']) {
        expect(
          tester
              .widget<EditableText>(
                find.descendant(
                  of: find.byKey(ValueKey('account.address.$field.editor')),
                  matching: find.byType(EditableText),
                ),
              )
              .controller
              .text,
          isEmpty,
        );
      }
      expect(backend.actions, isEmpty);
      await _tap(
        tester,
        find.byKey(const ValueKey('account.address.details.edit-map')),
      );
      await tester.pumpAndSettle();
      expect(renderers.last.centers.single.latitude, 35.8);
      expect(
        router.state.uri.queryParameters['editSelection'],
        'edited-selection',
      );
      router.pop();
      await tester.pumpAndSettle();
      expect(backend.actions, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Details Edit map rejects confirmation readback after account replacement',
    (tester) async {
      final renderers = <_MapTestRenderer>[];
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'p07-preview-pending',
        reduced: true,
        mapRenderer: () {
          final r = _MapTestRenderer();
          renderers.add(r);
          return r;
        },
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AccountMenuScreen)),
      );
      final data = await container.read(accountMenuDataProvider.future);
      final row = (data!['addressSelections'] as List).single as Map;
      router.push<void>('/account/address-details?selection=${row['id']}');
      await tester.pumpAndSettle();
      await _tap(
        tester,
        find.byKey(const ValueKey('account.address.details.edit-map')),
      );
      await tester.pumpAndSettle();
      final pending = Completer<void>();
      backend.delayNextMenuRead = pending;
      await _tap(tester, _button('account.address-map.confirm'));
      await tester.pump();
      backend.accountKey = 'p07-preview-new-scope';
      container.read(sessionScopeProvider.notifier).advance(backend.accountKey);
      await tester.pumpAndSettle();
      pending.complete();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/address-map');
      expect(renderers.first.disposed, isTrue);
      expect(renderers[1].disposed, isTrue);
      expect(backend.actions, isEmpty);
      router.pop();
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('account.address.address.editor')),
          matching: find.byType(EditableText),
        ),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Hidden Map and Details preview retire immediately on account replacement',
    (tester) async {
      final renderers = <_MapTestRenderer>[];
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'p07-hidden-map',
        reduced: true,
        mapRenderer: () {
          final r = _MapTestRenderer();
          renderers.add(r);
          return r;
        },
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AccountMenuScreen)),
      );
      router.push<void>('/account/address-map');
      await tester.pumpAndSettle();
      await _tap(tester, _button('account.address-map.confirm'));
      await tester.pumpAndSettle();
      expect(renderers.length, 2);
      backend.accountKey = 'p07-hidden-map-replacement';
      container.read(sessionScopeProvider.notifier).advance(backend.accountKey);
      await tester.pumpAndSettle();
      expect(renderers.every((r) => r.disposed), isTrue);
      for (final r in renderers) {
        r.makeReady?.call();
      }
      await tester.pumpAndSettle();
      router.pop();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Address Details keeps normalized server point and returns the confirmed saved address',
    (tester) async {
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'p07-map-details',
        reduced: true,
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AccountMenuScreen)),
      );
      final data = await container.read(accountMenuDataProvider.future);
      final selection = (data!['addressSelections'] as List).single as Map;
      final savedResult = router.push<AccountAddress>(
        '/account/address-details?selection=${selection['id']}',
      );
      await tester.pumpAndSettle();
      expect(find.text('Address details'), findsOneWidget);
      expect(
        find.text('Map preview is unavailable right now.'),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('account.address.details.edit-map')),
        findsNothing,
      );
      expect(find.text('Set as default address'), findsNothing);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('phase03.route.capture')),
        'phase07-address-details-unavailable-preview',
        configuration: {
          'sourceNode': '23168:227356',
          'locale': 'en',
          'theme': 'Dark',
          'scale': 1,
          'mapPreview': 'unavailable; no static wireframe substitute; visual gate remains open',
          'input': 'normalized mock-server selection',
        },
      );
      await _tap(tester, _button('account.address.save'));
      await tester.pumpAndSettle();
      expect(find.byType(AccountMenuScreen), findsOneWidget);
      final saved = backend.actions.single['values'] as Map;
      final address = saved['address'] as Map;
      expect(address['coordinate'], selection['coordinate']);
      expect(address['selectionId'], selection['id']);
      expect(address['isDefault'], selection['isDefault']);
      final result = await savedResult;
      expect(result?.selectionId, selection['id']);
      expect(
        result?.coordinate?.latitude,
        (selection['coordinate'] as Map)['latitude'],
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Details edited address clears obsolete point and foreign selection cannot resolve',
    (tester) async {
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'p07-map-edited',
        reduced: true,
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AccountMenuScreen)),
      );
      final data = await container.read(accountMenuDataProvider.future);
      final id = ((data!['addressSelections'] as List).single as Map)['id'];
      router.push<void>('/account/address-details?selection=$id');
      await tester.pumpAndSettle();
      final input = find.descendant(
        of: find.byKey(const ValueKey('account.address.address.editor')),
        matching: find.byType(EditableText),
      );
      await tester.ensureVisible(input);
      await tester.enterText(input, 'Manually corrected backend address');
      await tester.pumpAndSettle();
      await _tap(tester, _button('account.address.save'));
      await tester.pumpAndSettle();
      final payload =
          (backend.actions.single['values'] as Map)['address'] as Map;
      expect(payload['coordinate'], isNotNull);
      expect(payload['selectionId'], id);
      backend.accountKey = 'p07-map-foreign';
      container.read(sessionScopeProvider.notifier).advance(backend.accountKey);
      router.push<void>('/account/address-details?selection=$id');
      await tester.pumpAndSettle();
      expect(find.text('Map preview is unavailable right now.'), findsNothing);
      expect(_button('account.addresses.retry'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('account.address.address.editor')),
          matching: find.byType(EditableText),
        ),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );

  for (final rtl in [false, true]) {
    testWidgets(
      'Address Details at 320px 2x rtl=$rtl keeps fields and keyboard Save scrollable',
      (tester) async {
        final (router: router, backend: _) = await _openMenu(
          tester,
          'p07-map-scaled-$rtl',
          reduced: true,
          mapRenderer: () => _MapTestRenderer(),
          size: const Size(320, 640),
          textScale: 2,
          locale: Locale(rtl ? 'fa' : 'en'),
        );
        final container = ProviderScope.containerOf(
          tester.element(find.byType(AccountMenuScreen)),
        );
        final data = await container.read(accountMenuDataProvider.future);
        final id = ((data!['addressSelections'] as List).single as Map)['id'];
        router.push<void>('/account/address-details?selection=$id');
        await tester.pumpAndSettle();
        final address = find.descendant(
          of: find.byKey(const ValueKey('account.address.address.editor')),
          matching: find.byType(EditableText),
        );
        final originalState = tester.state<EditableTextState>(address);
        await tester.enterText(address, 'Keyboard draft must survive');
        expect(find.byType(AddressMapPreview), findsOneWidget);
        tester.view.viewInsets = const FakeViewPadding(bottom: 240);
        await tester.pumpAndSettle();
        expect(find.byType(AddressMapPreview), findsNothing);
        expect(tester.state<EditableTextState>(address), same(originalState));
        expect(originalState.widget.focusNode.hasFocus, isTrue);
        expect(
          originalState.widget.controller.text,
          'Keyboard draft must survive',
        );
        await tester.ensureVisible(
          find.descendant(
            of: find.byKey(
              const ValueKey('account.address.postal-code.editor'),
            ),
            matching: find.byType(EditableText),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.getBottomLeft(_button('account.address.save')).dy,
          lessThanOrEqualTo(400),
        );
        expect(tester.takeException(), isNull);
        tester.view.viewInsets = const FakeViewPadding();
        await tester.pumpAndSettle();
        expect(find.byType(AddressMapPreview), findsOneWidget);
        expect(tester.state<EditableTextState>(address), same(originalState));
        expect(
          originalState.widget.controller.text,
          'Keyboard draft must survive',
        );
      },
    );
  }

  testWidgets(
    'Linked confirmed consent creates source success toast without changing account session',
    (tester) async {
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'p06-link-consent',
        reduced: true,
        devConsent: true,
      );
      router.push<void>(
        AppLocations.accountDestination(AccountDestination.linked.slug),
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(AccountLinkedScreen));
      final container = ProviderScope.containerOf(context);
      final scope = container.read(sessionScopeProvider);
      await tester.tap(_button('account.linked.add'));
      await tester.pumpAndSettle();
      await tester.tap(_button('account.linked.choose.primary'));
      await tester.pumpAndSettle();
      expect(
        find.text('Steam linked. Progress and friends will sync.'),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('account.linked.steam.disconnect')),
        findsOneWidget,
      );
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('phase03.route.capture')),
        'phase06-linked-success',
        configuration: {
          'sourceNode': '23168:226335',
          'locale': 'en',
          'theme': 'Dark',
          'scale': 1,
          'authorization': 'explicit development consent only',
        },
      );
      expect(container.read(sessionScopeProvider), scope);
      expect(container.read(sessionControllerProvider), SessionStatus.signedIn);
      expect(backend.actions, isEmpty);
      container
          .read(sessionScopeProvider.notifier)
          .advance('p06-link-replacement');
      backend.accountKey = 'p06-link-replacement';
      await tester.pumpAndSettle();
      expect(
        find.text('Steam linked. Progress and friends will sync.'),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Linked disconnect drops stale completion on account replacement',
    (tester) async {
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'p06-linked-old',
        reduced: true,
      );
      router.push<void>(
        AppLocations.accountDestination(AccountDestination.linked.slug),
      );
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AccountLinkedScreen)),
      );
      await tester.tap(
        find.byKey(const ValueKey('account.linked.google.disconnect')),
      );
      await tester.pumpAndSettle();
      final pending = Completer<void>();
      backend.delayNextAction = pending;
      await tester.tap(_button('account.linked.disconnect.primary'));
      await tester.pump();
      final sheetContext = tester.element(
        _button('account.linked.disconnect.primary'),
      );
      await Navigator.of(sheetContext).maybePop();
      await tester.pump();
      // Owner requested Back to remain available while the request is pending.
      expect(_button('account.linked.disconnect.primary'), findsNothing);
      backend.accountKey = 'p06-linked-new';
      container.read(sessionScopeProvider.notifier).advance(backend.accountKey);
      await tester.pumpAndSettle();
      expect(_button('account.linked.disconnect.primary'), findsNothing);
      pending.complete();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('account.linked.google.disconnect')),
        findsOneWidget,
      );
      final readback = await DevMissionsApi.handle(
        const MissionsApiRequest(
          method: 'GET',
          path: '/v1/missions/account-menu',
          accountKey: 'p06-linked-new',
        ),
      );
      expect(
        (jsonDecode(readback.body) as Map)['linkedAccounts'][0]['connected'],
        isTrue,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Linked Accounts source page, choice draft and confirmed disconnect Retry',
    (tester) async {
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'p06-linked-flow',
        reduced: true,
        authorization: _UnexecutedAuthorization(),
      );
      router.push<void>(
        AppLocations.accountDestination(AccountDestination.linked.slug),
      );
      await tester.pumpAndSettle();
      final capture = find.byKey(const ValueKey('phase03.route.capture'));
      expect(
        find.byKey(const ValueKey('account.linked.google.disconnect')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('account.linked.xbox.disconnect')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('account.linked.steam.disconnect')),
        findsNothing,
      );
      await captureProductEvidence(
        tester,
        capture,
        'phase06-linked-accounts',
        configuration: {
          'sourceNode': '23168:226214',
          'locale': 'en',
          'theme': 'Dark',
          'scale': 1,
        },
      );
      await tester.tap(_button('account.linked.add'));
      await tester.pumpAndSettle();
      await captureProductEvidence(
        tester,
        capture,
        'phase06-linked-choose',
        configuration: {
          'sourceNode': '23168:226241',
          'locale': 'en',
          'theme': 'Dark',
          'scale': 1,
          'authorizationPort': 'test appearance capability only; not executed',
        },
      );
      expect(
        tester
            .widget<AppButton>(_button('account.linked.choose.primary'))
            .onPressed,
        isNotNull,
      );
      await tester.tap(
        find.byKey(const ValueKey('account.linked.choice.epic')),
      );
      await tester.pumpAndSettle();
      expect(backend.actions, isEmpty);
      await tester.tap(_button('account.linked.choose.secondary'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('account.linked.google.disconnect')),
      );
      await tester.pumpAndSettle();
      await captureProductEvidence(
        tester,
        capture,
        'phase06-linked-disconnect',
        configuration: {
          'sourceNode': '23168:226364',
          'locale': 'en',
          'theme': 'Dark',
          'scale': 1,
          'dynamicProvider': 'Google; source sample is Steam',
        },
      );
      await tester.tap(_button('account.linked.disconnect.secondary'));
      await tester.pumpAndSettle();
      expect(backend.actions, isEmpty);
      await tester.tap(
        find.byKey(const ValueKey('account.linked.google.disconnect')),
      );
      await tester.pumpAndSettle();
      backend.loseNextActionResponse = true;
      await tester.tap(_button('account.linked.disconnect.primary'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.text('The operation could not be completed. Please try again.'),
        findsOneWidget,
      );
      await tester.pumpAndSettle();
      expect(_button('account.linked.disconnect.primary'), findsOneWidget);
      expect(
        find
            .byKey(const ValueKey('account.linked.google.disconnect'))
            .evaluate(),
        isNotEmpty,
      );
      await tester.tap(_button('account.linked.disconnect.primary'));
      await tester.pumpAndSettle();
      expect(_button('account.linked.disconnect.primary'), findsNothing);
      expect(
        find.byKey(const ValueKey('account.linked.google.disconnect')),
        findsNothing,
      );
      expect(backend.actions, hasLength(2));
      expect(backend.actions.first, backend.actions.last);
      expect(backend.actions.last['operation'], 'disconnectLinkedAccount');
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(AccountMenuScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final language in ['en', 'fa']) {
    testWidgets(
      'Linked Accounts 320px 2x and unavailable authorization $language',
      (tester) async {
        final (router: router, backend: _) = await _openMenu(
          tester,
          'p06-linked-scaled-$language',
          reduced: true,
          size: const Size(320, 640),
          textScale: 2,
          locale: Locale(language),
        );
        router.push<void>(
          AppLocations.accountDestination(AccountDestination.linked.slug),
        );
        await tester.pumpAndSettle();
        await _tap(tester, _button('account.linked.add'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(_button('account.linked.choose.primary'));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<AppButton>(_button('account.linked.choose.primary'))
              .onPressed,
          isNull,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('Legal pre-authentication route returns without authenticating', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final (router: router, backend: backend) = await _openMenu(
      tester,
      'no-private-session',
      reduced: true,
      preAuth: true,
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    final scope = container.read(sessionScopeProvider);
    expect(router.state.uri.path, '/entry');
    final links = tester.widget<LinkText>(find.byType(LinkText));
    links.segments.lastWhere((segment) => segment.onTap != null).onTap!();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('legal.toc.privacy.7')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('legal.terms')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('legal.toc.terms.8')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('legal.back-bar.back.hit')));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/entry');
    expect(container.read(sessionControllerProvider), SessionStatus.signedOut);
    expect(container.read(sessionScopeProvider), scope);
    expect(backend.actions, isEmpty);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'Legal actual Settings and Menu callers retain tab and scroll on Back',
    (tester) async {
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'p06-legal-callers',
        reduced: true,
      );
      final menu = find.byType(AccountMenuScreen);
      final strings = AppLocalizations.of(tester.element(menu));
      final container = ProviderScope.containerOf(tester.element(menu));
      final scope = container.read(sessionScopeProvider);
      router.push<void>(
        AppLocations.accountDestination(AccountDestination.settings.slug),
      );
      await tester.pumpAndSettle();
      final page = _page(AccountDestination.settings);
      await _tap(tester, find.text(strings.accountDetailLegal));
      final saved = _scroll(tester, page).pixels;
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/legal/terms');
      expect(find.byKey(const ValueKey('legal.toc.terms.8')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('legal.privacy')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('legal.toc.privacy.7')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('legal.back-bar.back.hit')));
      await tester.pumpAndSettle();
      expect(page, findsOneWidget);
      expect(_scroll(tester, page).pixels, saved);
      router.pop();
      await tester.pumpAndSettle();
      _scroll(tester, menu).jumpTo(_scroll(tester, menu).maxScrollExtent);
      await tester.pumpAndSettle();
      await _tap(tester, find.text(strings.accountMenuPrivacy));
      final menuOffset = _scroll(tester, menu).pixels;
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/legal/privacy');
      expect(find.byKey(const ValueKey('legal.toc.privacy.7')), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(_scroll(tester, menu).pixels, menuOffset);
      expect(container.read(sessionScopeProvider), scope);
      expect(container.read(sessionControllerProvider), SessionStatus.signedIn);
      expect(backend.actions, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  for (final reduced in [false, true]) {
    testWidgets('real Profile routes and shared page motion reduced=$reduced', (
      tester,
    ) async {
      final (router: router, backend: _) = await _openMenu(
        tester,
        'p03-profile-$reduced',
        reduced: reduced,
      );
      final menu = find.byType(AccountMenuScreen);
      final s = AppLocalizations.of(tester.element(menu));
      final menuPosition = _scroll(tester, menu)..jumpTo(170);
      await tester.pump();
      await _tap(tester, find.text(s.accountMenuProfile));
      final menuOffset = menuPosition.pixels;
      expect(menuOffset, greaterThan(0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      final profile = _page(AccountDestination.profile);
      final route = ModalRoute.of(tester.element(profile))!;
      expect(route.settings, isA<AccountContentPage>());
      expect(
        route.transitionDuration,
        reduced ? Duration.zero : AccountMenuTokens.pagePush,
      );
      expect(
        route.reverseTransitionDuration,
        reduced ? Duration.zero : AccountMenuTokens.pagePop,
      );
      if (reduced) {
        expect(route.animation!.isCompleted, isTrue);
      } else {
        expect(route.animation!.value, allOf(greaterThan(0), lessThan(1)));
      }
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppLocations.profile);
      for (final (id, destination, body) in [
        (
          'profile.achievements.earned',
          AccountDestination.achievements,
          AccountAchievementsBody,
        ),
        (
          'profile.achievements.next',
          AccountDestination.achievements,
          AccountAchievementsBody,
        ),
        ('profile.account.games', AccountDestination.games, AccountGamesBody),
        (
          'profile.account.wallet',
          AccountDestination.wallet,
          AccountWalletBody,
        ),
      ]) {
        await _tap(tester, find.byKey(ValueKey(id)));
        final before = _scroll(tester, profile).pixels;
        expect(before, greaterThan(0));
        await tester.pumpAndSettle();
        expect(
          router.state.uri.path,
          AppLocations.accountDestination(destination.slug),
        );
        expect(find.byType(body), findsOneWidget);
        final canUseSourceBack = destination != AccountDestination.wallet;
        if (canUseSourceBack) {
          await tester.tap(_back(destination));
        } else {
          expect(
            await router.routerDelegate.navigatorKey.currentState!.maybePop(),
            isTrue,
          );
        }
        await tester.pumpAndSettle();
        expect(router.state.uri.path, AppLocations.profile);
        expect(_scroll(tester, profile).pixels, before);
      }

      await tester.tap(_back(AccountDestination.profile));
      await tester.pump();
      if (!reduced) {
        await tester.pump(const Duration(milliseconds: 80));
        expect(route.animation!.status, AnimationStatus.reverse);
        expect(route.animation!.value, allOf(greaterThan(0), lessThan(1)));
      }
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppLocations.accountMenu);
      expect(_scroll(tester, menu).pixels, menuOffset);
    });
  }

  testWidgets('Profile starts at the top for a replacement session', (
    tester,
  ) async {
    await _openMenu(tester, 'p03-scroll-scope', reduced: false);
    final s = AppLocalizations.of(
      tester.element(find.byType(AccountMenuScreen)),
    );
    await _tap(tester, find.text(s.accountMenuProfile));
    await tester.pumpAndSettle();
    final profile = _page(AccountDestination.profile);
    final container = ProviderScope.containerOf(
      tester.element(profile),
      listen: false,
    );
    _scroll(tester, profile).jumpTo(350);
    await tester.pump();
    expect(_scroll(tester, profile).pixels, 350);
    container
        .read(sessionScopeProvider.notifier)
        .advance('replacement-scroll-scope');
    await tester.pumpAndSettle();
    expect(_scroll(tester, profile).pixels, 0);
  });

  testWidgets(
    'real Edit returns to Profile or Manage account and saves only on confirmation',
    (tester) async {
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'p03-edit-entries',
        reduced: true,
      );
      final s = AppLocalizations.of(
        tester.element(find.byType(AccountMenuScreen)),
      );
      await _tap(tester, find.text(s.accountMenuProfile));
      await tester.pumpAndSettle();
      await _tap(tester, _button('profile.edit'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/edit');
      final input = find.byKey(const ValueKey('account.edit.name.editor'));
      await tester.enterText(input, 'Discard this draft');
      await tester.tap(_back(AccountDestination.edit));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppLocations.profile);
      expect(backend.writes, isEmpty);

      await tester.tap(_back(AccountDestination.profile));
      await tester.pumpAndSettle();
      await _tap(tester, find.text(s.accountMenuManage));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/edit');
      expect(tester.widget<TextField>(input).controller!.text, 'route_player');
      await tester.enterText(input, 'Confirmed route player');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await _tap(tester, _button('account.edit.save'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppLocations.accountMenu);
      expect(backend.writes.single['displayName'], 'Confirmed route player');
    },
  );

  testWidgets(
    'Phase04 and Phase05 source hubs share Settings rows on the real router',
    (tester) async {
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'p04-p05-chrome',
        reduced: true,
      );
      final menu = find.byType(AccountMenuScreen);
      final s = AppLocalizations.of(tester.element(menu));
      final settingsEntry = find.text(s.accountMenuSettings);
      await tester.scrollUntilVisible(
        settingsEntry,
        150,
        scrollable: find.descendant(
          of: find.byKey(const ValueKey('account.menu.scroll')),
          matching: find.byType(Scrollable),
        ),
      );
      await _tap(tester, settingsEntry);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/settings');
      final heading = find.byType(AppPageHeader);
      final backBar = find.byType(PageBackAppBar);
      expect(
        tester.widget<AppPageHeader>(heading).elementId,
        'account.settings.heading',
      );
      expect(tester.getRect(heading), const Rect.fromLTWH(0, 118, 402, 62));
      // D-409/D-457: Master Page=Back with the Notifications trailing open.
      expect(
        tester
            .widget<PageBackAppBar>(backBar)
            .configuration
            .actions['notifications']!
            .onPressed,
        isNotNull,
      );
      expect(
        tester
            .widgetList<SettingsGroup>(find.byType(SettingsGroup))
            .map((group) => group.title),
        [
          s.accountSettingsPreferences,
          s.accountSettingsPlay,
          s.accountSettingsPrivacySecurity,
          s.accountSettingsData,
          s.accountSettingsAbout,
        ],
      );
      final appearance = find.widgetWithText(
        SettingsRow,
        s.accountDetailAppearance,
      );
      expect(tester.widget<SettingsRow>(appearance).onPressed, isNotNull);
      for (final row in tester.widgetList<SettingsRow>(
        find.byType(SettingsRow),
      )) {
        final content = find.byWidgetPredicate((w) => identical(w, row));
        for (final text in tester.widgetList<Text>(
          find.descendant(of: content, matching: find.byType(Text)),
        )) {
          expect(text.style?.color, HtmlJourneyTokens.obGray);
        }
      }
      expect(
        tester
            .widget<Text>(
              find.descendant(
                of: appearance,
                matching: find.text(s.accountDetailAppearance),
              ),
            )
            .style
            ?.color,
        HtmlJourneyTokens.obGray,
      );
      final securityRow = find.widgetWithText(
        SettingsRow,
        s.accountDetailSecurity,
      );
      expect(tester.getTopLeft(find.byType(SettingsGroup).first).dx, 14);
      final appearanceChevron = find.descendant(
        of: appearance,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is AssetAppIcon && widget.id == AppIconId.chevronRight,
        ),
      );
      expect(tester.getTopRight(appearanceChevron).dx, closeTo(370, 0.001));
      final settingsDevice = find.widgetWithText(
        SettingsRow,
        s.accountSettingsDevices,
      );
      final deviceCount = tester.widget<SettingsRow>(settingsDevice).value;
      expect(deviceCount, s.accountSettingsDeviceCount('3'));
      final capture = find.byKey(const ValueKey('phase03.route.capture'));
      await captureProductEvidence(
        tester,
        capture,
        'phase04-settings-body',
        configuration: {
          'source': '23168:227738',
          'scope': 'Back bar, heading and visible Settings groups',
        },
      );

      final settings = _page(AccountDestination.settings);
      await _tap(tester, securityRow);
      final previousOffset = _scroll(tester, settings).pixels;
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/security');
      expect(
        tester.widget<AppPageHeader>(heading).elementId,
        'account.security.heading',
      );
      expect(tester.getRect(heading), const Rect.fromLTWH(0, 118, 402, 82));
      expect(
        tester
            .widget<PageBackAppBar>(backBar)
            .configuration
            .actions['notifications']!
            .onPressed,
        isNotNull,
      );
      expect(find.text(s.accountSecuritySubtitleV2), findsOneWidget);
      expect(
        tester
            .widgetList<SettingsGroup>(find.byType(SettingsGroup))
            .map((group) => group.title),
        [
          s.accountSettingsPassword,
          s.accountSettingsProtection,
          s.accountSettingsSessions,
        ],
      );
      expect(
        tester
            .widget<SettingsRow>(
              find.widgetWithText(SettingsRow, s.accountSettingsDevices),
            )
            .value,
        deviceCount,
      );
      await captureProductEvidence(
        tester,
        capture,
        'phase05-security-body',
        configuration: {
          'source': '23168:226183',
          'scope': 'Back bar, heading and Security groups',
        },
      );

      final signInSwitch = find.byKey(
        const ValueKey('account.security.sign-in-alerts.switch.track'),
      );
      final switchControl = find.ancestor(
        of: signInSwitch,
        matching: find.byType(AppSwitch),
      );
      expect(tester.widget<AppSwitch>(switchControl).state, AppSwitchState.on);
      await _tap(tester, signInSwitch);
      await tester.pumpAndSettle();
      expect(backend.writes.single, {'signInAlerts': false});
      expect(tester.widget<AppSwitch>(switchControl).state, AppSwitchState.off);

      await tester.tap(_back(AccountDestination.security));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/settings');
      expect(_scroll(tester, settings).pixels, previousOffset);
      final logout = _button('account.settings.signout');
      await tester.ensureVisible(logout);
      await tester.pumpAndSettle();
      await captureProductEvidence(
        tester,
        capture,
        'phase04-settings-footer',
        configuration: {
          'source': '23168:227674',
          'scope': 'Scrolled Settings groups, actions and app note',
        },
      );
      await _tap(tester, logout);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/signout');
      expect(find.text(s.accountDetailExitTitle), findsOneWidget);
      await _tap(tester, find.text(s.accountDetailStay));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/settings');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Settings opens Language and the selection preview changes only inside its test frame',
    (tester) async {
      final (router: router, backend: _) = await _openMenu(
        tester,
        'p04-language',
        reduced: true,
      );
      router.go('/account/settings');
      await tester.pumpAndSettle();
      final settings = _page(AccountDestination.settings);
      final s = AppLocalizations.of(tester.element(settings));
      await _tap(
        tester,
        find.widgetWithText(SettingsRow, s.accountMenuLanguage),
      );
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/language');
      final english = find.byWidgetPredicate(
        (widget) =>
            widget is SettingsRow && widget.elementId == 'account.language.en',
      );
      final persian = find.byWidgetPredicate(
        (widget) =>
            widget is SettingsRow && widget.elementId == 'account.language.fa',
      );
      expect(tester.widget<SettingsRow>(english).selected, isTrue);
      // D-505: Persian is selectable; Arabic stays unavailable until it ships.
      expect(tester.widget<SettingsRow>(persian).onPressed, isNotNull);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('phase03.route.capture')),
        'phase04-language',
        configuration: {'source': '23168:229452'},
      );
      await tester.tap(_back(AccountDestination.language));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/settings');

      var selection = 'en';
      const captureKey = ValueKey('language.preview.capture');
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, refresh) => MaterialApp(
            locale: Locale(selection),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            home: RepaintBoundary(
              key: captureKey,
              child: UiIdentityScope(
                routeName: 'account.language.preview',
                child: Scaffold(
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppPageHeader(
                        elementId: 'account.language.preview.heading',
                        title: s.accountMenuLanguage,
                        subtitle: s.accountSettingsLanguageSubtitle,
                      ),
                      AccountLanguageBody(
                        onSelect: (next) => refresh(() => selection = next),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _tap(tester, persian);
      await tester.pumpAndSettle();
      expect(tester.widget<SettingsRow>(persian).selected, isTrue);
      expect(
        Localizations.localeOf(tester.element(persian)).languageCode,
        'fa',
      );
      expect(
        tester
            .widget<SettingsRow>(
              find.byWidgetPredicate(
                (widget) =>
                    widget is SettingsRow &&
                    widget.elementId == 'account.language.ar',
              ),
            )
            .onPressed,
        isNull,
      );
      await captureProductEvidence(
        tester,
        find.byKey(captureKey),
        'phase04-language-switch-test-frame',
        configuration: {
          'purpose': 'isolated locale switch preview',
          'previewLocale': 'fa',
        },
      );
      await _tap(tester, english);
      await tester.pumpAndSettle();
      expect(tester.widget<SettingsRow>(english).selected, isTrue);
      expect(
        Localizations.localeOf(tester.element(english)).languageCode,
        'en',
      );
    },
  );

  testWidgets(
    'Devices confirms a single server session and sends current device to shared Log Out',
    (tester) async {
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'p05-devices',
        reduced: true,
      );
      router.go('/account/security');
      await tester.pumpAndSettle();
      final s = AppLocalizations.of(
        tester.element(_page(AccountDestination.security)),
      );
      await _tap(
        tester,
        find.widgetWithText(SettingsRow, s.accountSettingsDevices),
      );
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/devices');
      final devices = _page(AccountDestination.devices);
      final capture = find.byKey(const ValueKey('phase03.route.capture'));
      await captureProductEvidence(
        tester,
        capture,
        'phase05-devices',
        configuration: {'source': '23168:228297'},
      );
      final other = find.widgetWithText(SettingsRow, 'Chrome on Windows');
      await _tap(tester, other);
      await tester.pumpAndSettle();
      expect(
        find.text(s.accountDevicesSignOutTitle('Chrome on Windows')),
        findsOneWidget,
      );
      await captureProductEvidence(
        tester,
        capture,
        'phase05-devices-sign-out-session',
        configuration: {'source': '23168:228335'},
      );
      final offset = _scroll(tester, devices).pixels;
      await _tap(tester, _button('account.devices.sign-out-session.cancel'));
      await tester.pumpAndSettle();
      expect(backend.actions, isEmpty);
      expect(_scroll(tester, devices).pixels, offset);
      final scroll = _scroll(tester, devices);
      scroll.jumpTo(scroll.maxScrollExtent);
      await tester.pumpAndSettle();
      await captureProductEvidence(
        tester,
        capture,
        'phase05-devices-scrolled',
        configuration: {
          'source': '23168:228259',
          'scope': 'Inactivity policy and end of session list',
        },
      );
      scroll.jumpTo(scroll.maxScrollExtent / 2);
      await tester.pumpAndSettle();
      final retryOffset = scroll.pixels;
      await _tap(tester, other);
      await tester.pumpAndSettle();
      backend.failNextAction = true;
      final confirm = _button('account.devices.sign-out-session.confirm');
      await _tap(tester, confirm);
      await tester.pumpAndSettle();
      expect(find.text(s.accountDetailRetry), findsOneWidget);
      await _tap(tester, confirm);
      await tester.pumpAndSettle();
      expect(backend.actions, hasLength(2));
      expect(backend.actions.first, backend.actions.last);
      expect(backend.actions.last['operation'], 'signOutDevice');
      expect(other, findsNothing);
      expect(find.text('iPad Air'), findsOneWidget);
      expect(scroll.pixels, retryOffset.clamp(0, scroll.maxScrollExtent));
      await _tap(tester, find.widgetWithText(SettingsRow, 'Galaxy A71'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/signout');
      expect(find.text(s.accountDetailExitTitle), findsOneWidget);
      await _tap(tester, find.text(s.accountDetailStay));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/devices');
      await tester.tap(_back(AccountDestination.devices));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/security');
      expect(
        tester
            .widget<SettingsRow>(
              find.widgetWithText(SettingsRow, s.accountSettingsDevices),
            )
            .value,
        s.accountSettingsDeviceCount('2'),
      );
      router.go('/account/settings');
      await tester.pumpAndSettle();
      await _tap(
        tester,
        find.widgetWithText(SettingsRow, s.accountSettingsDevices),
      );
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/devices');
      await tester.tap(_back(AccountDestination.devices));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/settings');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Sound sliders persist locally and reset on the real Settings route',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      const store = SharedPrefsDeviceAudioStore();
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'phase04-sound',
        reduced: true,
        audioStore: store,
      );
      router.go('/account/settings');
      await tester.pumpAndSettle();
      final s = AppLocalizations.of(
        tester.element(_page(AccountDestination.settings)),
      );
      await _tap(
        tester,
        find.widgetWithText(SettingsRow, s.accountSettingsSound),
      );
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/sound');
      final track = find.byKey(
        const ValueKey('account.sound.volume.master.slider'),
      );
      expect(tester.widget<Slider>(track).value, 80);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('phase03.route.capture')),
        'phase04-sound-viewport',
        configuration: {
          'source': '23168:227906',
          'locale': 'en',
          'textScale': 1,
        },
      );
      final bounds = tester.getRect(track);
      await tester.tapAt(
        Offset(bounds.left + bounds.width / 4, bounds.center.dy),
      );
      await tester.pumpAndSettle();
      final level = tester.widget<Slider>(track).value;
      expect(level, inInclusiveRange(24, 26));
      final saved = (await tester.runAsync(store.read))!;
      expect(saved[AudioVolume.master], level);
      expect(saved[AudioVolume.music], 60);
      final reset = _button('account.sound.reset');
      await _tap(tester, reset);
      await tester.pumpAndSettle();
      expect((await tester.runAsync(store.read))![AudioVolume.master], 80);
      await tester.tap(_back(AccountDestination.sound));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/settings');
      expect(backend.writes, isEmpty);
    },
  );

  testWidgets('Sound Expand renders source row geometry and Back chrome', (
    tester,
  ) async {
    final (router: router, backend: _) = await _openMenu(
      tester,
      'phase04-sound-expand',
      reduced: true,
      size: const Size(402, 1748),
    );
    router.go('/account/sound');
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byType(AppPageHeader)).dy, 118);
    expect(find.byType(PageBackAppBar), findsOneWidget);
    final slider = find.byKey(
      const ValueKey('account.sound.volume.master.slider'),
    );
    expect(tester.getCenter(slider).dy, 290);
    expect(tester.getSize(slider).width, 338);
    await captureProductEvidence(
      tester,
      find.byKey(const ValueKey('phase03.route.capture')),
      'phase04-sound-expand',
      configuration: {'source': '23168:227803', 'locale': 'en', 'textScale': 1},
    );
  });

  testWidgets('Sound haptics choices persist, dismiss safely and reset', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    const store = SharedPrefsDeviceHapticStore();
    final (router: router, backend: _) = await _openMenu(
      tester,
      'phase04-haptics',
      reduced: true,
      hapticStore: store,
    );
    router.go('/account/sound');
    await tester.pumpAndSettle();
    final s = AppLocalizations.of(
      tester.element(_page(AccountDestination.sound)),
    );
    final keyboardTrack = find.byKey(
      const ValueKey('account.sound.keyboard.switch.track'),
    );
    await _tap(tester, keyboardTrack);
    await tester.pumpAndSettle();
    expect((await tester.runAsync(store.read))!.keyboard, isTrue);
    final strength = find.widgetWithText(SettingsRow, s.accountAudioStrength);
    await _tap(tester, strength);
    await tester.pumpAndSettle();
    final choices = find.byType(AppRadio<HapticStrength>);
    expect(choices, findsNWidgets(3));
    await captureProductEvidence(
      tester,
      find.byKey(const ValueKey('phase03.route.capture')),
      'phase04-haptic-strength',
      configuration: {
        'scope': 'D-260 provisional choice sheet',
        'locale': 'en',
        'textScale': 1,
      },
    );
    final sheetContext = tester.element(choices.first);
    Navigator.of(sheetContext).pop();
    await tester.pumpAndSettle();
    expect(
      (await tester.runAsync(store.read))!.strength,
      HapticStrength.medium,
    );
    await _tap(tester, strength);
    await tester.pumpAndSettle();
    await _tap(
      tester,
      find.widgetWithText(AppRadio<HapticStrength>, s.accountAudioHigh),
    );
    await tester.pumpAndSettle();
    expect((await tester.runAsync(store.read))!.strength, HapticStrength.high);
    expect(tester.widget<SettingsRow>(strength).value, s.accountAudioHigh);
    await _tap(tester, _button('account.sound.reset'));
    await tester.pumpAndSettle();
    final reset = (await tester.runAsync(store.read))!;
    expect(reset.vibration, isTrue);
    expect(reset.game, isTrue);
    expect(reset.keyboard, isFalse);
    expect(reset.strength, HapticStrength.medium);
  });

  testWidgets('Sound processing switches persist coupled choices and Reset', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    const store = SharedPrefsAudioProcessingStore();
    final (router: router, backend: _) = await _openMenu(
      tester,
      'sound-processing',
      reduced: true,
      processingStore: store,
    );
    router.go('/account/sound');
    await tester.pumpAndSettle();
    final mono = find.byKey(const ValueKey('account.sound.mono.switch.track'));
    final spatial = find.byKey(
      const ValueKey('account.sound.spatial.switch.track'),
    );
    await _tap(tester, mono);
    await tester.pumpAndSettle();
    expect((await tester.runAsync(store.read))!.mono, isTrue);
    expect((await tester.runAsync(store.read))!.spatial, isFalse);
    await captureProductEvidence(
      tester,
      find.byKey(const ValueKey('phase03.route.capture')),
      'phase04-sound-mono-on',
      configuration: {
        'source': '23168:227872',
        'scope': 'D-266 behavioral state; no separate Figma frame',
      },
    );
    await _tap(tester, spatial);
    await tester.pumpAndSettle();
    expect((await tester.runAsync(store.read))!.mono, isFalse);
    expect((await tester.runAsync(store.read))!.spatial, isTrue);
    await _tap(tester, _button('account.sound.reset'));
    await tester.pumpAndSettle();
    expect((await tester.runAsync(store.read))!.mono, isFalse);
    expect((await tester.runAsync(store.read))!.spatial, isTrue);
  });

  testWidgets(
    'Sound playback switches persist and Reset restores source policy',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      const store = SharedPrefsAudioPlaybackStore();
      final (router: router, backend: _) = await _openMenu(
        tester,
        'sound-playback',
        reduced: true,
        playbackStore: store,
      );
      router.go('/account/sound');
      await tester.pumpAndSettle();
      final background = find.byKey(
        const ValueKey('account.sound.background.switch.track'),
      );
      final silent = find.byKey(
        const ValueKey('account.sound.silent.switch.track'),
      );
      await _tap(tester, background);
      await tester.pumpAndSettle();
      expect((await tester.runAsync(store.read))!.background, isTrue);
      await _tap(tester, silent);
      await tester.pumpAndSettle();
      expect((await tester.runAsync(store.read))!.muteWhenSilent, isFalse);
      await _tap(tester, _button('account.sound.reset'));
      await tester.pumpAndSettle();
      expect((await tester.runAsync(store.read))!.background, isFalse);
      expect((await tester.runAsync(store.read))!.muteWhenSilent, isTrue);
    },
  );

  testWidgets(
    'Privacy caller, draft Cancel, server failure Retry and switches',
    (tester) async {
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'phase06-privacy-router',
        reduced: true,
      );
      router.go(AppLocations.profile);
      await tester.pumpAndSettle();
      final profile = _page(AccountDestination.profile);
      final s = AppLocalizations.of(tester.element(profile));
      await _tap(tester, find.text(s.accountProfilePrivacyV2));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/privacy');
      final capture = find.byKey(const ValueKey('phase03.route.capture'));
      await captureProductEvidence(
        tester,
        capture,
        'phase06-privacy-viewport',
        configuration: {'source': '23168:228612'},
      );
      final points = find.byWidgetPredicate(
        (w) => w is SettingsRow && w.elementId == 'account.privacy.points',
      );
      expect(tester.widget<SettingsRow>(points).value, s.accountPrivacyFriends);
      await _tap(tester, points);
      await tester.pumpAndSettle();
      await captureProductEvidence(
        tester,
        capture,
        'phase06-privacy-points',
        configuration: {'source': '23168:228656'},
      );
      final nobody = find.byWidgetPredicate(
        (w) =>
            w is SettingsRow &&
            w.elementId == 'account.privacy.audience.nobody',
      );
      await _tap(tester, nobody);
      await tester.pumpAndSettle();
      expect(backend.actions, isEmpty);
      await _tap(tester, _button('account.privacy.audience.cancel'));
      await tester.pumpAndSettle();
      expect(tester.widget<SettingsRow>(points).value, s.accountPrivacyFriends);
      await _tap(tester, points);
      await tester.pumpAndSettle();
      await _tap(tester, nobody);
      await tester.pumpAndSettle();
      backend.failNextAction = true;
      await _tap(tester, _button('account.privacy.audience.save'));
      await tester.pumpAndSettle();
      expect(find.text(s.accountDetailError), findsOneWidget);
      expect(
        tester
            .widget<AppButton>(_button('account.privacy.audience.save'))
            .label,
        s.accountDetailRetry,
      );
      await _tap(tester, _button('account.privacy.audience.save'));
      await tester.pumpAndSettle();
      expect(tester.widget<SettingsRow>(points).value, s.accountPrivacyNobody);
      expect(backend.actions, hasLength(2));
      expect(backend.actions.last['values'], {
        'field': 'points',
        'value': 'nobody',
      });
      final realName = find.byKey(
        const ValueKey('account.privacy.real-name.switch.track'),
      );
      await _tap(tester, realName);
      await tester.pumpAndSettle();
      expect(backend.actions.last['values'], {
        'field': 'realName',
        'value': true,
      });
      await tester.tap(_back(AccountDestination.privacy));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppLocations.profile);
      router.go('/account/settings');
      await tester.pumpAndSettle();
      await _tap(tester, find.text(s.accountProfilePrivacyV2));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/privacy');
      expect(tester.widget<SettingsRow>(points).value, s.accountPrivacyNobody);
      await tester.tap(_back(AccountDestination.privacy));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/settings');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Privacy pending write cannot lock or overwrite replacement account',
    (tester) async {
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'phase06-privacy-old',
        reduced: true,
      );
      router.go('/account/privacy');
      await tester.pumpAndSettle();
      final gate = Completer<void>();
      backend.delayNextAction = gate;
      final publicBoards = find.byKey(
        const ValueKey('account.privacy.public-leaderboards.switch.track'),
      );
      await _tap(tester, publicBoards);
      await tester.pump();
      expect(backend.actions, hasLength(1));
      final page = _page(AccountDestination.privacy);
      final container = ProviderScope.containerOf(tester.element(page));
      backend.accountKey = 'phase06-privacy-new';
      container
          .read(sessionScopeProvider.notifier)
          .advance('phase06-privacy-new');
      await tester.pumpAndSettle();
      final realName = find.byKey(
        const ValueKey('account.privacy.real-name.switch.track'),
      );
      await _tap(tester, realName);
      await tester.pumpAndSettle();
      expect(backend.actions, hasLength(2));
      gate.complete();
      await tester.pumpAndSettle();
      final board = find.byWidgetPredicate(
        (w) =>
            w is SettingsRow &&
            w.elementId == 'account.privacy.public-leaderboards',
      );
      final name = find.byWidgetPredicate(
        (w) => w is SettingsRow && w.elementId == 'account.privacy.real-name',
      );
      expect(tester.widget<SettingsRow>(board).switchState, AppSwitchState.on);
      expect(tester.widget<SettingsRow>(name).switchState, AppSwitchState.on);
      expect(tester.widget<SettingsRow>(name).onChanged, isNotNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Privacy module order and row presence follow server composition',
    (tester) async {
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'phase06-privacy-modules',
        reduced: true,
      );
      backend.privacyModules = [
        {
          'kind': 'interactions',
          'rows': ['clanInvites'],
        },
        {
          'kind': 'leaderboards',
          'rows': ['realName', 'publicLeaderboards'],
        },
      ];
      router.go('/account/privacy');
      await tester.pumpAndSettle();
      final page = _page(AccountDestination.privacy);
      final container = ProviderScope.containerOf(tester.element(page));
      container.invalidate(accountMenuDataProvider);
      await tester.pump();
      final refreshed = await container.read(accountMenuDataProvider.future);
      expect(
        (refreshed!['profilePrivacy'] as Map)['modules'],
        backend.privacyModules,
      );
      await tester.pumpAndSettle();
      final rows = find.descendant(
        of: page,
        matching: find.byType(SettingsRow),
      );
      final ids = rows
          .evaluate()
          .map((element) => (element.widget as SettingsRow).elementId)
          .toList();
      expect(ids, [
        'account.privacy.clan-invites',
        'account.privacy.real-name',
        'account.privacy.public-leaderboards',
      ]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Privacy full source canvas retains all source groups', (
    tester,
  ) async {
    final (router: router, backend: _) = await _openMenu(
      tester,
      'phase06-privacy-expand',
      reduced: true,
      size: const Size(402, 1052),
    );
    router.go('/account/privacy');
    await tester.pumpAndSettle();
    await captureProductEvidence(
      tester,
      find.byKey(const ValueKey('phase03.route.capture')),
      'phase06-privacy-expand',
      configuration: {'source': '23168:228568'},
    );
    expect(tester.takeException(), isNull);
  });
  for (final locale in [const Locale('en'), const Locale('fa')]) {
    testWidgets(
      'Privacy compact 2x remains scrollable ${locale.languageCode}',
      (tester) async {
        final (router: compact, backend: _) = await _openMenu(
          tester,
          'phase06-privacy-${locale.languageCode}',
          reduced: true,
          size: const Size(320, 640),
          locale: locale,
          textScale: 2,
        );
        compact.go('/account/privacy');
        await tester.pumpAndSettle();
        final points = find.byWidgetPredicate(
          (w) => w is SettingsRow && w.elementId == 'account.privacy.points',
        );
        await _tap(tester, points);
        await tester.pumpAndSettle();
        await _tap(tester, _button('account.privacy.audience.cancel'));
        await tester.pumpAndSettle();
        final rank = find.byKey(
          const ValueKey('account.privacy.clan-rank.switch.track'),
        );
        await tester.ensureVisible(rank);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'Address list and manual input save through server with lost-response Retry',
    (tester) async {
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'phase07-manual-route',
        reduced: true,
        mapRenderer: () => _MapTestRenderer(),
      );
      router.go('/account/addresses');
      await tester.pumpAndSettle();
      final s = AppLocalizations.of(
        tester.element(_page(AccountDestination.addresses)),
      );
      expect(
        find.text(s.accountAddressDetailsLine('24', '7', '19919-45631')),
        findsOneWidget,
      );
      expect(find.text('Ardeshir Rashidi · 0912 827 9503'), findsOneWidget);
      final capture = find.byKey(const ValueKey('phase03.route.capture'));
      await captureProductEvidence(
        tester,
        capture,
        'phase07-addresses-d312',
        configuration: {
          'source': '23168:227315',
          'mapEntry':
              'Add opens location selection before the editable Details form',
        },
      );
      expect(
        tester.widget<AppButton>(_button('account.addresses.add')).onPressed,
        isNotNull,
      );
      await _tap(tester, _button('account.addresses.add'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/address-map');
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('account.address.address.editor')),
          matching: find.byType(EditableText),
        ),
        findsNothing,
      );
      await _tap(tester, _button('account.address-map.confirm'));
      await tester.pumpAndSettle();
      expect(find.byType(AddressMapPreview), findsOneWidget);
      await captureProductEvidence(
        tester,
        capture,
        'phase07-address-manual',
        configuration: {'source': '23168:227388'},
      );
      final initialAddress = find.descendant(
        of: find.byKey(const ValueKey('account.address.address.editor')),
        matching: find.byType(EditableText),
      );
      await tester.ensureVisible(initialAddress);
      await tester.enterText(initialAddress, '');
      await _tap(tester, _button('account.address.save'));
      await tester.pumpAndSettle();
      expect(find.text(s.accountAddressInvalid), findsOneWidget);
      expect(backend.actions, isEmpty);
      Future<void> enter(String id, String value) async {
        final editable = find.descendant(
          of: find.byKey(ValueKey('account.address.$id.editor')),
          matching: find.byType(EditableText),
        );
        await tester.ensureVisible(editable);
        await tester.pumpAndSettle();
        await tester.enterText(editable, value);
        await tester.pumpAndSettle();
      }

      await enter('address', 'Manual test avenue');
      await enter('plaque', '۱۲');
      await enter('unit', '۳');
      await enter('postal-code', '۱۲۳۴۵-۶۷۸۹۰');
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      backend.loseNextActionResponse = true;
      await _tap(tester, _button('account.address.save'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/address-details');
      expect(find.text(s.accountDetailError), findsOneWidget);
      final first = backend.actions.single;
      await _tap(tester, _button('account.address.save'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/addresses');
      expect(backend.actions, hasLength(2));
      expect(backend.actions.last, first);
      expect(find.text('Manual test avenue'), findsOneWidget);
      final gateway = HttpAccountMenuGateway(
        backend,
        Uri.parse('https://mock.test/'),
      );
      final rows = (await gateway.load())['addresses'] as List;
      expect(rows, hasLength(3));
      final originalHome = rows.singleWhere(
        (value) => (value as Map)['postalCode'] == '1991945631',
      ) as Map;
      expect(originalHome['phone'], '09128279503');
      final row = rows.singleWhere(
        (row) => (row as Map)['address'] == 'Manual test avenue',
      ) as Map;
      expect(row['plaque'], '12');
      expect(row['unit'], '3');
      expect(row['postalCode'], '1234567890');
      final edits = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == s.accountAddressEdit,
      );
      await _tap(tester, edits.first);
      await tester.pumpAndSettle();
      expect(router.state.uri.queryParameters['id'], isNotEmpty);
      await enter('address', 'Unsubmitted draft');
      await tester.tap(
        find.byKey(const ValueKey('account.address-manual.app-bar.back.hit')),
      );
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/addresses');
      expect(find.text('Unsubmitted draft'), findsNothing);
      expect(backend.actions, hasLength(2));
      expect(tester.takeException(), isNull);
    },
  );

  for (final locale in [const Locale('en'), const Locale('fa')]) {
    testWidgets(
      'Address manual keyboard and 2x layout ${locale.languageCode}',
      (tester) async {
        final (router: router, backend: _) = await _openMenu(
          tester,
          'phase07-adaptive-${locale.languageCode}',
          reduced: true,
          locale: locale,
          size: const Size(320, 640),
          textScale: 2,
        );
        router.go('/account/addresses');
        await tester.pumpAndSettle();
        expect(
          find.text(
            locale.languageCode == 'fa'
                ? 'Ardeshir Rashidi · ۰۹۱۲ ۸۲۷ ۹۵۰۳'
                : 'Ardeshir Rashidi · 0912 827 9503',
          ),
          findsOneWidget,
        );
        await captureProductEvidence(
          tester,
          find.byKey(const ValueKey('phase03.route.capture')),
          'phase07-addresses-d312-${locale.languageCode}-2x',
          configuration: {
            'source': '23168:227315',
            'scope': 'formatting/RTL/2x plumbing; no Persian release or final visual acceptance',
          },
        );
        final recipient = find.text(
          locale.languageCode == 'fa'
              ? 'Ardeshir Rashidi · ۰۹۱۲ ۸۲۷ ۹۵۰۳'
              : 'Ardeshir Rashidi · 0912 827 9503',
        );
        await tester.ensureVisible(recipient);
        await tester.pumpAndSettle();
        expect(recipient.hitTestable(), findsOneWidget);
        await captureProductEvidence(
          tester,
          find.byKey(const ValueKey('phase03.route.capture')),
          'phase07-addresses-d312-${locale.languageCode}-2x-recipient',
          configuration: {
            'scope': 'Scrolled source-grouped recipient is reachable at2x; not final visual acceptance',
          },
        );
        expect(tester.takeException(), isNull);
        router.go('/account/address-manual');
        await tester.pumpAndSettle();
        final editable = find.descendant(
          of: find.byKey(const ValueKey('account.address.address.editor')),
          matching: find.byType(EditableText),
        );
        await tester.ensureVisible(editable);
        await tester.pumpAndSettle();
        await tester.showKeyboard(editable);
        tester.view.viewInsets = const FakeViewPadding(bottom: 260);
        await tester.pumpAndSettle();
        expect(_button('account.address.save').hitTestable(), findsOneWidget);
        final postal = find.descendant(
          of: find.byKey(const ValueKey('account.address.postal-code.editor')),
          matching: find.byType(EditableText),
        );
        await tester.ensureVisible(postal);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        tester.view.viewInsets = const FakeViewPadding();
        await tester.pumpAndSettle();
      },
    );
  }

  testWidgets(
    'Address draft disappears on account replacement while save is pending',
    (tester) async {
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'phase07-old',
        reduced: true,
      );
      router.go('/account/address-manual');
      await tester.pumpAndSettle();
      for (final entry in {
        'address': 'Private old account address',
        'plaque': '1',
        'unit': '2',
        'postal-code': '1234567890',
      }.entries) {
        final field = find.descendant(
          of: find.byKey(ValueKey('account.address.${entry.key}.editor')),
          matching: find.byType(EditableText),
        );
        await tester.ensureVisible(field);
        await tester.pumpAndSettle();
        await tester.enterText(field, entry.value);
      }
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      final gate = Completer<void>();
      backend.delayNextAction = gate;
      await _tap(tester, _button('account.address.save'));
      await tester.pump();
      final container = ProviderScope.containerOf(
        tester.element(_page(AccountDestination.addressManual)),
      );
      backend.accountKey = 'phase07-new';
      container.read(sessionScopeProvider.notifier).advance('phase07-new');
      await tester.pumpAndSettle();
      final field = find.descendant(
        of: find.byKey(const ValueKey('account.address.address.editor')),
        matching: find.byType(EditableText),
      );
      expect(tester.widget<EditableText>(field).controller.text, isEmpty);
      gate.complete();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/address-manual');
      expect(tester.widget<EditableText>(field).controller.text, isEmpty);
      expect(
        tester.widget<AppButton>(_button('account.address.save')).onPressed,
        isNotNull,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Settings arms account-scoped replay through the real router', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    const store = SharedPrefsTourReplayStore();
    const account = 'p04-tour-replay';
    final (router: router, backend: backend) = await _openMenu(
      tester,
      account,
      reduced: true,
      tourReplayStore: store,
    );
    router.go('/account/settings');
    await tester.pumpAndSettle();
    final page = _page(AccountDestination.settings);
    final s = AppLocalizations.of(tester.element(page));
    final row = find.widgetWithText(SettingsRow, s.accountSettingsTours);
    final track = find.byKey(
      const ValueKey('account.settings.tours.switch.track'),
    );
    expect(tester.widget<SettingsRow>(row).switchState, AppSwitchState.off);
    expect(
      tester.widget<SettingsRow>(row).icon?.iconId,
      'account.source.settingsTourFlag',
    );
    expect(tester.getSize(track), const Size(48, 28));
    final rowBounds = tester.getRect(row);
    await captureProductEvidence(
      tester,
      find.byKey(const ValueKey('phase03.route.capture')),
      'phase04-settings-tours-off',
      configuration: {
        'source': '23168:227697',
        'state': 'off',
        'locale': 'en',
        'textScale': 1,
        'rowTop': rowBounds.top,
        'rowHeight': rowBounds.height,
      },
    );
    await _tap(tester, track);
    await tester.pumpAndSettle();
    expect(tester.widget<SettingsRow>(row).switchState, AppSwitchState.on);
    final active = (await tester.runAsync(() => store.read(account)))!;
    expect(active.pending, ReplayTourPage.values.toSet());
    await captureProductEvidence(
      tester,
      find.byKey(const ValueKey('phase03.route.capture')),
      'phase04-settings-tours-enabled',
      configuration: {
        'source': '23168:227697',
        'state': 'on',
        'locale': 'en',
        'textScale': 1,
      },
    );
    final container = ProviderScope.containerOf(tester.element(page));
    final controller = container.read(tourReplayProvider(account).notifier);
    for (final replayPage in active.pending) {
      await controller.consume(replayPage, active.generation);
    }
    await tester.pumpAndSettle();
    expect(tester.widget<SettingsRow>(row).switchState, AppSwitchState.off);
    expect(backend.writes, isEmpty);
    expect(backend.actions, isEmpty);
  });

  testWidgets(
    'Appearance persists its motion choice and applies it through the real app root',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      const store = SharedPrefsDeviceMotionStore();
      const balanceStore = SharedPrefsBoolPreferenceStore(
        'pref.showHomeBalance',
        defaultValue: true,
      );
      final (router: router, backend: _) = await _openMenu(
        tester,
        'p04-appearance',
        reduced: false,
        productMotionStore: store,
        homeBalanceStore: balanceStore,
      );
      router.go('/account/settings');
      await tester.pumpAndSettle();
      final s = AppLocalizations.of(
        tester.element(_page(AccountDestination.settings)),
      );
      await _tap(
        tester,
        find.widgetWithText(SettingsRow, s.accountDetailAppearance),
      );
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/appearance');
      final appearance = _page(AccountDestination.appearance);
      final textSize = tester.widget<SettingsRow>(
        find.widgetWithText(SettingsRow, s.accountAppearanceTextSize),
      );
      expect(textSize.value, s.accountSettingsLanguageDefault);
      expect(textSize.onPressed, isNull);
      expect(
        MediaQuery.disableAnimationsOf(tester.element(appearance)),
        isFalse,
      );
      final capture = find.byKey(const ValueKey('phase03.route.capture'));
      await captureProductEvidence(
        tester,
        capture,
        'phase04-appearance',
        configuration: {'source': '23168:229424'},
      );
      final track = find.byKey(
        const ValueKey('account.appearance.reduce-motion.switch.track'),
      );
      await _tap(tester, track);
      await tester.pumpAndSettle();
      expect(
        MediaQuery.disableAnimationsOf(tester.element(appearance)),
        isTrue,
      );
      expect(await tester.runAsync(store.read), isTrue);
      await tester.tap(_back(AccountDestination.appearance));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/settings');
      expect(
        MediaQuery.disableAnimationsOf(
          tester.element(_page(AccountDestination.settings)),
        ),
        isTrue,
      );
      await _tap(
        tester,
        find.widgetWithText(SettingsRow, s.accountDetailAppearance),
      );
      await tester.pumpAndSettle();
      await _tap(tester, track);
      await tester.pumpAndSettle();
      expect(
        MediaQuery.disableAnimationsOf(tester.element(appearance)),
        isFalse,
      );
      expect(await tester.runAsync(store.read), isFalse);
      final balanceTrack = find.byKey(
        const ValueKey('account.appearance.home-balance.switch.track'),
      );
      await _tap(tester, balanceTrack);
      await tester.pumpAndSettle();
      expect(await tester.runAsync(balanceStore.read), isFalse);
      await captureProductEvidence(
        tester,
        capture,
        'phase04-appearance-balance-hidden',
        configuration: {'source': '23168:229424', 'homeBalance': 'hidden'},
      );
      final container = ProviderScope.containerOf(tester.element(appearance));
      container.invalidate(homeBalanceVisibleProvider);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<SettingsRow>(
              find.widgetWithText(SettingsRow, s.accountAppearanceHomeBalance),
            )
            .switchState,
        AppSwitchState.off,
      );
    },
  );

  testWidgets(
    'Two-step routes show password keyboard, and confirmed turn-off keeps the original page',
    (tester) async {
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'p05-two-step',
        reduced: true,
      );
      router.go('/account/security');
      await tester.pumpAndSettle();
      final s = AppLocalizations.of(
        tester.element(_page(AccountDestination.security)),
      );
      final twoStep = find.widgetWithText(SettingsRow, s.accountFlowTwoStep);
      await _tap(tester, twoStep);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/two-step');
      final capture = find.byKey(const ValueKey('phase03.route.capture'));
      expect(find.text(s.accountTwoStepOnTitle), findsOneWidget);
      await captureProductEvidence(
        tester,
        capture,
        'phase05-two-step',
        configuration: {'source': '23168:228387'},
      );

      await _tap(
        tester,
        find.widgetWithText(SettingsRow, s.accountFlowChangePassword),
      );
      await tester.pumpAndSettle();
      await captureProductEvidence(
        tester,
        capture,
        'phase05-two-step-password',
        configuration: {'source': '23168:228464'},
      );
      final password = find.byType(AppPasswordField);
      final editor = find.byKey(
        const ValueKey('account.two-step.password.current.editor'),
      );
      await _tap(tester, password);
      await tester.pumpAndSettle();
      await tester.enterText(editor, 'test-password');
      tester.view.viewInsets = const FakeViewPadding(bottom: 330);
      await tester.pumpAndSettle();
      final input = tester.widget<EditableText>(
        find.descendant(of: password, matching: find.byType(EditableText)),
      );
      expect(input.obscureText, isTrue);
      expect(input.controller.text, 'test-password');
      expect(tester.getBottomLeft(password).dy, lessThan(544));
      expect(
        tester
            .widget<AppButton>(_button('account.two-step.password.continue'))
            .onPressed,
        isNull,
      );
      expect(
        tester
            .widget<SettingsPasswordTextLink>(
              find.byWidgetPredicate(
                (w) =>
                    w is SettingsPasswordTextLink &&
                    w.elementId == 'account.two-step.password.forgot',
              ),
            )
            .onPressed,
        isNull,
      );
      await captureProductEvidence(
        tester,
        capture,
        'phase05-two-step-password-keyboard',
        configuration: {
          'source': '23168:228515',
          'keyboard': 'simulated view insets',
        },
      );
      await _tap(tester, _button('account.two-step.password.cancel'));
      tester.view.viewInsets = const FakeViewPadding();
      await tester.pumpAndSettle();
      expect(backend.actions, isEmpty);

      final turnOff = find.widgetWithText(SettingsRow, s.accountTwoStepTurnOff);
      await _tap(tester, turnOff);
      await tester.pumpAndSettle();
      await captureProductEvidence(
        tester,
        capture,
        'phase05-two-step-turn-off',
        configuration: {'source': '23168:228419'},
      );
      await _tap(tester, _button('account.two-step.confirm-off.cancel'));
      await tester.pumpAndSettle();
      expect(backend.actions, isEmpty);
      await _tap(tester, turnOff);
      await tester.pumpAndSettle();
      backend.failNextAction = true;
      final confirm = _button('account.two-step.confirm-off.confirm');
      await _tap(tester, confirm);
      await tester.pumpAndSettle();
      expect(find.text(s.accountDetailRetry), findsOneWidget);
      await _tap(tester, confirm);
      await tester.pumpAndSettle();
      expect(backend.actions, hasLength(2));
      expect(backend.actions.last, {
        'operation': 'disableTwoStep',
        'values': <String, Object?>{},
      });
      expect(router.state.uri.path, '/account/two-step');
      expect(find.text(s.accountSettingsOff), findsOneWidget);
      expect(turnOff, findsNothing);
      await tester.tap(_back(AccountDestination.twoStep));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/security');
      expect(tester.widget<SettingsRow>(twoStep).value, s.accountSettingsOff);
      router.go('/account/settings');
      await tester.pumpAndSettle();
      expect(tester.widget<SettingsRow>(twoStep).value, s.accountSettingsOff);
      await _tap(tester, twoStep);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/two-step');
    },
  );

  testWidgets('Devices full source canvas includes every session and policy', (
    tester,
  ) async {
    final (router: router, backend: _) = await _openMenu(
      tester,
      'p05-devices-expand',
      reduced: true,
      size: const Size(402, 958),
    );
    router.go('/account/devices');
    await tester.pumpAndSettle();
    final s = AppLocalizations.of(
      tester.element(_page(AccountDestination.devices)),
    );
    expect(find.text(s.accountDevicesInactiveNote), findsOneWidget);
    expect(
      tester.getBottomLeft(find.text(s.accountDevicesInactiveNote)).dy,
      lessThan(946),
    );
    await captureProductEvidence(
      tester,
      find.byKey(const ValueKey('phase03.route.capture')),
      'phase05-devices-expand',
      configuration: {'source': '23168:228259'},
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Settings full source canvas retains all groups and footer actions',
    (tester) async {
      final (router: router, backend: _) = await _openMenu(
        tester,
        'p04-settings-expand',
        reduced: true,
        size: const Size(402, 1468),
      );
      router.go('/account/settings');
      await tester.pumpAndSettle();
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('phase03.route.capture')),
        'phase04-settings-expand',
        configuration: {'source': '23168:227674'},
      );
      final position = _scroll(tester, _page(AccountDestination.settings));
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  for (final locale in [const Locale('en'), const Locale('fa')]) {
    testWidgets(
      'Settings/Security destinations remain reachable at compact 2x ${locale.languageCode}',
      (tester) async {
        final (router: router, backend: _) = await _openMenu(
          tester,
          'p04-05-compact-${locale.languageCode}',
          reduced: true,
          size: const Size(320, 640),
          locale: locale,
          textScale: 2,
        );
        for (final destination in [
          AccountDestination.settings,
          AccountDestination.appearance,
          AccountDestination.language,
          AccountDestination.sound,
          AccountDestination.security,
          AccountDestination.devices,
          AccountDestination.twoStep,
        ]) {
          router.go('/account/${destination.slug}');
          await tester.pumpAndSettle();
          final page = _page(destination);
          expect(page, findsOneWidget);
          final position = _scroll(tester, page);
          position.jumpTo(position.maxScrollExtent);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: destination.name);
        }
        final s = AppLocalizations.of(
          tester.element(_page(AccountDestination.twoStep)),
        );
        await _tap(
          tester,
          find.widgetWithText(SettingsRow, s.accountFlowChangePassword),
        );
        await tester.pumpAndSettle();
        final field = find.byType(AppPasswordField);
        await _tap(tester, field);
        tester.view.viewInsets = const FakeViewPadding(bottom: 260);
        await tester.pumpAndSettle();
        await _tap(tester, _button('account.two-step.password.cancel'));
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '/account/two-step');
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'real Invite QR preserves the page and restores its scroll and menu',
    (tester) async {
      final (router: router, backend: _) = await _openMenu(
        tester,
        'p03-invite-entry',
        reduced: false,
      );
      final menu = find.byType(AccountMenuScreen);
      final s = AppLocalizations.of(tester.element(menu));
      final menuPosition = _scroll(tester, menu);
      await _tap(tester, find.text(s.accountMenuInvite));
      final menuOffset = menuPosition.pixels;
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/invite');
      final invite = _page(AccountDestination.invite);
      final invitePosition = _scroll(tester, invite)..jumpTo(84);
      await tester.pump();
      final qr = _button('account.invite.show-qr');
      final sheet = find.byType(ProfileInviteQrSheet);

      for (final barrierDismissal in [true, false]) {
        await _tap(tester, qr);
        final inviteOffset = invitePosition.pixels;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));
        final entering = tester.getTopLeft(sheet).dy;
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '/account/invite');
        expect(sheet, findsOneWidget);
        expect(entering, greaterThan(tester.getTopLeft(sheet).dy));
        expect(invitePosition.pixels, inviteOffset);
        if (barrierDismissal) {
          await tester.tapAt(const Offset(201, 240));
        } else {
          expect(await tester.binding.handlePopRoute(), isTrue);
        }
        await tester.pumpAndSettle();
        expect(sheet, findsNothing);
        expect(router.state.uri.path, '/account/invite');
        expect(_scroll(tester, invite), same(invitePosition));
        expect(invitePosition.pixels, inviteOffset);
      }

      await tester.tap(_back(AccountDestination.invite));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppLocations.accountMenu);
      expect(_scroll(tester, menu).pixels, menuOffset);
    },
  );

  for (final (caseName, size, locale, scale, keyboardHeight) in [
    ('medium-portrait', const Size(744, 900), const Locale('en'), 1.0, 300.0),
    (
      'expanded-landscape',
      const Size(1024, 540),
      const Locale('fa'),
      2.0,
      220.0,
    ),
  ]) {
    testWidgets('Phase03 real routes on a tablet $caseName', (tester) async {
      final gallery = _TabletGallery();
      final (router: router, backend: backend) = await _openMenu(
        tester,
        'p03-tablet-$caseName',
        reduced: true,
        size: size,
        locale: locale,
        textScale: scale,
        gallery: gallery,
      );
      final menu = find.byType(AccountMenuScreen);
      final strings = AppLocalizations.of(tester.element(menu));
      final capture = find.byKey(const ValueKey('phase03.route.capture'));
      final captureInfo = {
        'locale': locale.languageCode,
        'textScale': scale,
        'scope': 'adaptive verification without a tablet Figma frame',
      };

      Future<void> openMenuItem(String label) async {
        final item = find.text(label);
        await tester.scrollUntilVisible(
          item,
          180,
          scrollable: find.descendant(
            of: find.byKey(const ValueKey('account.menu.scroll')),
            matching: find.byType(Scrollable),
          ),
        );
        await _tap(tester, item);
        await tester.pumpAndSettle();
      }

      void expectCenteredContent(AccountDestination destination) {
        final page = _page(destination);
        final scaffold = tester.widget<PageScaffold>(
          find.descendant(of: page, matching: find.byType(PageScaffold)),
        );
        final content = tester.getRect(find.byWidget(scaffold.child));
        expect(content.width, AdaptiveTokens.contentMaxWidth);
        expect(content.center.dx, size.width / 2);
        expect(tester.takeException(), isNull);
      }

      await openMenuItem(strings.accountMenuProfile);
      expectCenteredContent(AccountDestination.profile);
      await _tap(tester, _button('profile.edit'));
      await tester.pumpAndSettle();
      expectCenteredContent(AccountDestination.edit);
      final input = find.byKey(const ValueKey('account.edit.name.editor'));
      await _tap(tester, input);
      await tester.enterText(input, 'Tablet draft');
      tester.view.viewInsets = FakeViewPadding(bottom: keyboardHeight);
      await tester.pumpAndSettle();
      final nameField = find.byType(ProfileDisplayNameField);
      await tester.ensureVisible(nameField);
      await tester.pumpAndSettle();
      final fieldBounds = tester.getRect(nameField);
      expect(fieldBounds.top, greaterThanOrEqualTo(118));
      expect(
        fieldBounds.bottom,
        lessThanOrEqualTo(size.height - keyboardHeight),
      );
      expect(tester.testTextInput.isVisible, isTrue);
      expect(tester.takeException(), isNull);
      await captureProductEvidence(
        tester,
        capture,
        'phase03-edit-$caseName',
        configuration: {...captureInfo, 'keyboardInset': keyboardHeight},
      );
      tester.view.resetViewInsets();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await tester.tap(_back(AccountDestination.edit));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppLocations.profile);
      expect(backend.writes, isEmpty);

      for (final (elementId, destination) in [
        ('profile.achievements.earned', AccountDestination.achievements),
        ('profile.account.games', AccountDestination.games),
      ]) {
        await _tap(tester, find.byKey(ValueKey(elementId)));
        await tester.pumpAndSettle();
        expectCenteredContent(destination);
        await tester.tap(_back(destination));
        await tester.pumpAndSettle();
        expect(router.state.uri.path, AppLocations.profile);
      }

      await tester.tap(_back(AccountDestination.profile));
      await tester.pumpAndSettle();
      await openMenuItem(strings.accountMenuInvite);
      expectCenteredContent(AccountDestination.invite);
      final invite = _page(AccountDestination.invite);
      await _tap(tester, _button('account.invite.show-qr'));
      final hostOffset = _scroll(tester, invite).pixels;
      await tester.pumpAndSettle();
      final sheet = find.byType(AccountSheetHost);
      final qr = find.descendant(
        of: sheet,
        matching: find.byType(ProfileInviteQr),
      );
      final qrWidget = tester.widget<ProfileInviteQr>(qr);
      expect(tester.getSize(qr), const Size.square(238));
      final qrContext = tester.element(qr);
      await tester.runAsync(() => precacheImage(qrWidget.image!, qrContext));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<RawImage>(
              find.descendant(of: qr, matching: find.byType(RawImage)),
            )
            .image,
        isNotNull,
      );
      final sheetViewport = tester.getRect(
        find.descendant(
          of: sheet,
          matching: find.byType(SingleChildScrollView),
        ),
      );
      expect(sheetViewport.width, AdaptiveTokens.contentMaxWidth);
      expect(sheetViewport.center.dx, size.width / 2);
      expect(sheetViewport.top, greaterThanOrEqualTo(54));
      final title = find.descendant(
        of: sheet,
        matching: find.text(strings.accountInviteQrTitleV2),
      );
      expect(
        tester.getRect(title).top,
        greaterThanOrEqualTo(sheetViewport.top),
      );
      final save = _button('account.invite.qr.save');
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      final saveBounds = tester.getRect(save);
      expect(saveBounds.top, greaterThanOrEqualTo(sheetViewport.top));
      expect(saveBounds.bottom, lessThanOrEqualTo(sheetViewport.bottom - 12));
      if (caseName == 'expanded-landscape') {
        expect(_scroll(tester, sheet).pixels, greaterThan(0));
      }
      expect(tester.takeException(), isNull);
      await captureProductEvidence(
        tester,
        capture,
        'phase03-qr-$caseName',
        configuration: captureInfo,
      );
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(gallery.saved, hasLength(1));
      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(router.state.uri.path, '/account/invite');
      expect(_scroll(tester, invite).pixels, hostOffset);
    });
  }

  testWidgets('Persian Settings pages render at 320 2x without overflow', (
    tester,
  ) async {
    final (:router, backend: _) = await _openMenu(
      tester,
      'p7-compact-fa',
      reduced: true,
      size: const Size(320, 640),
      locale: const Locale('fa'),
      textScale: 2,
      mapRenderer: () => _MapTestRenderer(),
    );
    for (final path in [
      '/account/data-storage',
      '/account/storage-usage',
      '/account/privacy',
      '/account/change-password',
      '/account/linked-accounts',
      '/account/responsible-play',
      '/account/take-a-break',
      '/legal/terms',
      '/legal/privacy',
      '/account/addresses',
      '/account/address-map',
      '/account/address-manual',
    ]) {
      router.go(path);
      await tester.pumpAndSettle();
      for (final scrollable in find.byType(Scrollable).evaluate().toList()) {
        final position =
            (scrollable as StatefulElement).state as ScrollableState;
        if (position.position.hasContentDimensions) {
          position.position.jumpTo(position.position.maxScrollExtent);
        }
      }
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: path);
    }
  });

  // Persian review captures (docs/RTL/setting). Opt-in with
  // --dart-define=CAPTURE_SETTINGS=true; PNGs go to build/settings-fa/.
  if (const bool.fromEnvironment('CAPTURE_SETTINGS')) {
    for (var (name, path) in [
      ('security', '/account/security'),
      ('data-storage', '/account/data-storage'),
      ('storage-usage', '/account/storage-usage'),
      ('devices', '/account/devices'),
      ('two-step', '/account/two-step'),
      ('privacy', '/account/privacy'),
      ('change-password', '/account/change-password'),
      ('linked', '/account/linked-accounts'),
      ('responsible', '/account/responsible-play'),
      ('take-break', '/account/take-a-break'),
      ('legal-terms', '/legal/terms'),
      ('legal-privacy', '/legal/privacy'),
      ('addresses', '/account/addresses'),
      ('address-map', '/account/address-map'),
      ('address-manual', '/account/address-manual'),
      ('address-details', '/account/address-details'),
    ]) {
      testWidgets('fa capture $name', (tester) async {
        final (:router, backend: _) = await _openMenu(
          tester,
          'p3-capture-$name',
          reduced: true,
          locale: const Locale('fa'),
          mapRenderer: () => _MapTestRenderer(),
        );
        if (name == 'address-details') {
          final data = await ProviderScope.containerOf(
            tester.element(find.byType(AccountMenuScreen)),
          ).read(accountMenuDataProvider.future);
          final row = (data!['addressSelections'] as List).single as Map;
          path = '$path?selection=${row['id']}';
        }
        router.go(path);
        await tester.pumpAndSettle();
        await captureSettings(tester, 'p3-$name-fa');
      });
    }
  }
}
