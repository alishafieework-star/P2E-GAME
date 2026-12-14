import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart'
    show AsyncValueExtensions, Provider;
import 'package:share_plus/share_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart' show Override;

import '../core/storage/account_json_store.dart';
import 'app.dart' show appLocaleProvider;
import '../core/storage/memory_json_store.dart';
import '../core/time/clock.dart';
import '../features/games/games.dart';
import '../features/games/games_data.dart';
import '../features/home/home_data.dart';
import '../features/missions/missions.dart';
import '../features/player_profile/player_profile.dart';
import '../features/player_profile/player_profile_data.dart';
import '../features/missions/missions_data.dart';
import '../features/help_center/help_center.dart';
import '../features/help_center/help_center_data.dart';
import '../features/notifications/notifications.dart';
import '../features/notifications/notifications_data.dart';
import '../features/shop/shop.dart';
import '../features/shop/shop_data.dart';
import '../features/tour/tour.dart';
import '../core/errors/app_failure.dart';
import '../shared/balance/balance.dart';
import '../shared/balance/fake_balance.dart';
import '../shared/profile/fake_profile.dart';
import '../shared/profile/profile.dart';
import '../shared/profile/avatar_image.dart';
import '../shared/profile/api_profile_repository.dart';
import '../shared/profile/avatar_ids.dart';
import '../shared/balance/api_balance_repository.dart';
import 'platform/api_client_provider.dart';
import '../shared/formatting/initials.dart';
import '../shared/notifications/notification_status.dart';
import '../shared/session/session.dart';
import '../shared/navigation/app_locations.dart';
import '../shared/platform/identity_camera.dart';
import '../shared/platform/game_play_history.dart';
import '../shared/platform/daily_play_limit.dart';
import '../shared/platform/play_reminders.dart';
import '../shared/platform/play_warnings.dart';
import '../shared/platform/responsible_break.dart';
import '../shared/platform/reel_media_cache.dart';
import 'platform/identity_camera_adapter.dart';
import 'config/app_config.dart';
import 'platform/game_details_store.dart';
import 'platform/account_managed_cache.dart';
import 'platform/device_storage_adapter.dart';
import 'platform/device_data_usage_adapter.dart';
import 'platform/account_profile_media_cache.dart';
import 'platform/account_download_cache.dart';
import 'platform/account_reel_cache.dart';
import 'platform/bounded_account_cache.dart';
import 'platform/account_game_play_history.dart';
import 'platform/responsible_usage_adapter.dart';
import 'platform/http_responsible_break_gateway.dart';
import 'platform/dev_account_deletion_gateway.dart';
import 'platform/dev_add_account.dart';
import 'platform/dev_account_sessions.dart';
import 'lifecycle/dev_session_lifecycle.dart';
import 'platform/isolated_session_transport.dart';
import 'platform/remembered_account_sessions.dart';
import 'platform/mission_launch_adapter.dart';
import 'platform/transports.dart';
import 'platform/linked_account_browser.dart';
import 'platform/address_location_adapter.dart';
import 'platform/address_raster_binding.dart';
import 'platform/address_raster_renderer.dart';
import 'router/shop_address_bridge.dart';
import 'startup/session_recovery.dart';

/// Compile-time dead branch in remote builds: fake factories are removed.
const _useFake = kUseFakeBackend;

/// D-159: a dev build keeps the temporary Home catalog next to remote auth.
const _devCatalog = kDevEnvironment;

// Fake credentials have a process-local lifetime. This roster has the same
// lifetime; it is not production storage or a cached authorization decision.
final _devRememberedAccountSessionsProvider =
    Provider<RememberedAccountSessionStore>(
      (_) => MemoryRememberedAccountSessionStore(),
    );

/// Home read models. Fake data is in-process; sample artwork comes from the
/// development media origin and is never bundled (D-102).
List<Override> homeBindings(AppConfig config) {
  return [
    if (_realBackend(config))
      ..._realHome(
        inboxBound:
            _devCatalog || (_useFake && config.backendMode == BackendMode.fake),
      ),
    if (_useFake && config.backendMode == BackendMode.fake)
      responsibleBreakGatewayProvider.overrideWith(
        (ref) => HttpResponsibleBreakGateway(
          ref.watch(jsonHttpTransportProvider),
          Uri.parse(config.fakeApiBase),
        ),
      ),
    identityCameraPortProvider.overrideWith((ref) {
      final port = NativeIdentityCameraPort();
      ref.onDispose(() {
        unawaited(port.stopAll().catchError((Object _) {}));
      });
      return port;
    }),
    accountStoragePortProvider.overrideWith(
      (ref) => ref.watch(accountManagedCacheProvider),
    ),
    deviceStoragePortProvider.overrideWithValue(const SystemDeviceStorage()),
    deviceDataUsagePortProvider.overrideWithValue(
      const SystemDeviceDataUsage(),
    ),
    profileMediaCacheProvider.overrideWith(
      (ref) => ref.watch(accountProfileMediaCacheProvider),
    ),
    // The account menu is the dev sample: with a real backend the App Bar draws
    // the server profile only (D-495).
    if (!_realBackend(config))
      profileAvatarImageProvider.overrideWith(
        (ref) => ref.watch(accountProfileAvatarImageProvider),
      ),
    if (!_realBackend(config))
      profileAvatarInitialProvider.overrideWith((ref) {
        final data = ref.watch(accountMenuDataProvider);
        if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn ||
            data.isLoading ||
            data.hasError) {
          return '';
        }
        final name = data.value?['username'];
        // No account menu (the real backend): the App Bar uses the profile.
        if (data.value == null) return null;
        return name is String ? profileInitial(name) : '';
      }),
    imageCacheRetentionPortProvider.overrideWith(
      (ref) => ref.watch(accountProfileMediaCacheProvider),
    ),
    downloadCacheRetentionPortProvider.overrideWith(
      (ref) => ref.watch(accountDownloadCacheProvider),
    ),
    reelCacheRetentionPortProvider.overrideWith(
      (ref) => ref.watch(accountReelCacheProvider),
    ),
    reelMediaCacheProvider.overrideWith(
      (ref) => ref.watch(accountReelCacheProvider),
    ),
    if (config.environment == AppEnvironment.dev)
      reelDevelopmentOriginsProvider.overrideWithValue({
        Uri.parse(config.fakeApiBase).origin,
        Uri.parse(config.fakeMediaBase).origin,
      }),
    cacheSizeLimitPortProvider.overrideWith(
      (ref) => ref.watch(boundedAccountCacheProvider),
    ),
    accountResponsibleUsagePortProvider.overrideWithValue(
      const SystemResponsibleUsage(),
    ),
    gamePlayHistoryProvider.overrideWith(
      (ref) => ref.watch(accountGamePlayHistoryProvider),
    ),
    dailyPlayLimitProvider.overrideWith((ref) {
      final account = ref.watch(accountMenuDataProvider);
      if (account.hasError) return null;
      return DailyPlayLimitSettings.parse(account.value?['dailyPlayLimit'])
          ?.value;
    }),
    playRemindersProvider.overrideWith((ref) {
      final account = ref.watch(accountMenuDataProvider);
      if (account.hasError) return null;
      return parsePlayReminderSettings(account.value?['playReminders'])?.value;
    }),
    playWarningsProvider.overrideWith((ref) {
      final account = ref.watch(accountMenuDataProvider);
      if (account.hasError) return null;
      return parsePlayWarningSettings(account.value?['playWarnings'])?.value;
    }),
    if (_useFake && config.backendMode == BackendMode.fake)
      readDailyPlayLimitProvider.overrideWith((ref) {
        final gateway = ref.watch(accountMenuGatewayProvider);
        if (gateway == null) return null;
        return () async {
          final account = await gateway.load();
          return DailyPlayLimitSettings.parse(account['dailyPlayLimit'])?.value;
        };
      }),
    accountResponsibleGameNamesProvider.overrideWith((ref, language) async {
      final scope = ref.watch(sessionScopeProvider);
      final status = ref.watch(sessionControllerProvider);
      if (scope.userId == null || status != SessionStatus.signedIn) {
        return const {};
      }
      final catalog = await ref.watch(gamesCatalogProvider(language).future);
      if (!ref.mounted || ref.read(sessionScopeProvider) != scope) {
        return const {};
      }
      return {
        for (final game in catalog.games.values) game.game.id: game.game.name,
      };
    }),
    if (_useFake && config.backendMode == BackendMode.fake)
      startupSessionRecoveryProvider.overrideWith(
        (ref) => ref
            .watch(devSessionLifecycleProvider(Uri.parse(config.fakeApiBase)))
            .recoverConfirmedLogout(),
      ),
    ..._homeBindings(config),
  ];
}

bool _realBackend(AppConfig config) =>
    config.backendMode == BackendMode.remote && config.remoteApiBase.isNotEmpty;

List<Override> _homeBindings(AppConfig config) {
  if (_devCatalog) return _sampleHome(config);
  final fake = _useFake && config.backendMode == BackendMode.fake;
  return [
    _launchBinding(config, http: fake),
    gamesRepositoryProvider.overrideWith(
      (_) => _useFake && config.backendMode == BackendMode.fake
          ? FakeGamesRepository(Uri.parse(config.fakeMediaBase))
          : const RemoteGamesRepository(),
    ),
    homeExtrasRepositoryProvider.overrideWith(
      (_) => _useFake && config.backendMode == BackendMode.fake
          ? FakeHomeExtrasRepository(Uri.parse(config.fakeMediaBase))
          : const RemoteHomeExtrasRepository(),
    ),
    ..._missions(
      config,
      http: _useFake && config.backendMode == BackendMode.fake,
    ),
    if (!(_useFake && config.backendMode == BackendMode.fake)) ...[
      questsRepositoryProvider.overrideWith(
        (_) => const RemoteQuestsRepository(),
      ),
      if (!_realBackend(config))
        balanceRepositoryProvider.overrideWith(
          (_) => const RemoteBalanceRepository(),
        ),
    ],
    if (!_realBackend(config))
      profileRepositoryProvider.overrideWith(
        (_) => fake
            ? const FakeProfileRepository()
            : const RemoteProfileRepository(),
      ),
    gameDetailsRepositoryProvider.overrideWith((ref) {
      // Storage usage must fence downloads from the same repository that
      // started them, even after the details route releases its listeners.
      ref.keepAlive();
      final store = ref.watch(gameDetailsCacheStoreProvider);
      final scope = ref.watch(sessionScopeProvider);
      return fake
          ? CachedGameDetailsRepository(
              source: HttpGameDetailsSource(
                transport: ref.read(jsonHttpTransportProvider),
                base: Uri.parse(config.fakeApiBase),
              ),
              store: scope.userId == null
                  ? MemoryJsonStore()
                  : ref.watch(boundedAccountCacheProvider) ??
                        AccountJsonStore(store, scope.userId!),
            )
          : const RemoteGameDetailsRepository();
    }),
    gameBookmarkStoreProvider.overrideWithValue(
      const UnconfiguredGameBookmarks(),
    ),
    shopRepositoryProvider.overrideWith(
      (ref) => fake
          ? HttpShopRepository(
              transport: ref.read(jsonHttpTransportProvider),
              base: Uri.parse(config.fakeApiBase),
            )
          : const RemoteShopRepository(),
    ),
  ];
}

List<Override> _sampleHome(AppConfig config) {
  final media = Uri.parse(config.fakeMediaBase);
  return [
    accountAudioGamesProvider.overrideWith((ref, language) async {
      final scope = ref.watch(sessionScopeProvider);
      if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
        return const [];
      }
      final catalog = await ref.watch(gamesCatalogProvider(language).future);
      if (!ref.mounted || ref.read(sessionScopeProvider) != scope) {
        return const [];
      }
      return [
        for (final game in catalog.games.values)
          if (game.instant) (id: game.game.id, name: game.game.name),
      ];
    }),
    _launchBinding(config, http: true),
    gamesRepositoryProvider.overrideWith((_) => FakeGamesRepository(media)),
    homeExtrasRepositoryProvider.overrideWith(
      (_) => FakeHomeExtrasRepository(media),
    ),
    ..._missions(config, http: true),
    if (!_realBackend(config))
      profileRepositoryProvider.overrideWith(
        (_) => const FakeProfileRepository(),
      ),
    gamesTourAccountProvider.overrideWith((ref) async {
      if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
        return null;
      }
      ref.watch(gamesAccountEpochProvider);
      final account = HttpGamesAccount(
        ref.watch(jsonHttpTransportProvider),
        Uri.parse(config.fakeApiBase),
      );
      return account.tourAccountId();
    }),
    gameDetailsRepositoryProvider.overrideWith((ref) {
      ref.keepAlive();
      final store = ref.watch(gameDetailsCacheStoreProvider);
      final scope = ref.watch(sessionScopeProvider);
      return CachedGameDetailsRepository(
        source: HttpGameDetailsSource(
          transport: ref.read(jsonHttpTransportProvider),
          base: Uri.parse(config.fakeApiBase),
        ),
        store: scope.userId == null
            ? MemoryJsonStore()
            : ref.watch(boundedAccountCacheProvider) ??
                  AccountJsonStore(store, scope.userId!),
      );
    }),
    gamesCatalogRepositoryProvider.overrideWith(
      (ref) => HttpGamesCatalogRepository(
        ref.watch(jsonHttpTransportProvider),
        Uri.parse(config.fakeApiBase),
      ),
    ),
    gamesAccountRequestProvider.overrideWith(
      (ref) => HttpGamesAccount(
        ref.watch(jsonHttpTransportProvider),
        Uri.parse(config.fakeApiBase),
      ).ids,
    ),
    gameLeaderboardRepositoryProvider.overrideWith(
      (ref) => HttpGameLeaderboard(
        ref.watch(jsonHttpTransportProvider),
        Uri.parse(config.fakeApiBase),
      ),
    ),
    gamePlayProgressRepositoryProvider.overrideWith(
      (ref) => HttpGamePlayProgress(
        ref.watch(jsonHttpTransportProvider),
        Uri.parse(config.fakeApiBase),
      ),
    ),
    gameReviewSubmitProvider.overrideWith(
      (ref) => HttpGameReviews(
        ref.watch(jsonHttpTransportProvider),
        Uri.parse(config.fakeApiBase),
      ).submit,
    ),
    gameBookmarkStoreProvider.overrideWith((ref) {
      ref.watch(sessionControllerProvider);
      ref.watch(gamesAccountEpochProvider);
      return HttpGamesAccount(
        ref.watch(jsonHttpTransportProvider),
        Uri.parse(config.fakeApiBase),
      );
    }),
    shopRepositoryProvider.overrideWith(
      (ref) => HttpShopRepository(
        transport: ref.read(jsonHttpTransportProvider),
        base: Uri.parse(config.fakeApiBase),
      ),
    ),
  ];
}

Override _launchBinding(AppConfig config, {required bool http}) =>
    missionLaunchPortProvider.overrideWith((ref) {
      ref.watch(sessionControllerProvider);
      return http
          ? Html5MissionLaunch(
              resolver: HttpMissionLaunchResolver(
                transport: ref.read(jsonHttpTransportProvider),
                base: Uri.parse(config.fakeApiBase),
              ),
              accountEpoch: () =>
                  ref.read(missionsRepositoryProvider).accountEpoch,
              isSignedIn: () =>
                  ref.mounted &&
                  ref.read(sessionControllerProvider) == SessionStatus.signedIn,
            )
          : const UnwiredMissionLaunch();
    });

List<Override> _missions(AppConfig config, {required bool http}) {
  if (!http) {
    return [
      missionsRepositoryProvider.overrideWithValue(
        const RemoteMissionsRepository(),
      ),
    ];
  }
  final media = Uri.parse(config.fakeMediaBase);
  return [
    if (_useFake && config.backendMode == BackendMode.fake)
      accountLinkAuthorizationProvider.overrideWith((ref) {
        final scope = ref.watch(sessionScopeProvider);
        final signedIn =
            ref.watch(sessionControllerProvider) == SessionStatus.signedIn;
        if (!signedIn) return null;
        final adapter = HttpDevAccountLinkAuthorization(
          transport: ref.watch(jsonHttpTransportProvider),
          base: Uri.parse(config.fakeApiBase),
          browser: const NativeLinkedAccountBrowser(),
          current: () =>
              ref.mounted &&
              ref.read(sessionScopeProvider) == scope &&
              ref.read(sessionControllerProvider) == SessionStatus.signedIn,
        );
        ref.onDispose(adapter.dispose);
        return adapter;
      }),
    notificationsEnabledProvider.overrideWith(
      (ref) => ref.watch(accountNotificationPreferencesProvider).value?.enabled,
    ),
    unreadNotificationCountProvider.overrideWith((ref) {
      if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
        return 0;
      }
      return ref.watch(notificationInboxProvider).value?.unreadCount ?? 0;
    }),
    notificationInboxCacheProvider.overrideWith((ref) {
      final accountId = ref.watch(sessionScopeProvider).userId;
      if (accountId == null ||
          ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
        return null;
      }
      return JsonNotificationInboxCache(
        AccountJsonStore(ref.watch(gameDetailsCacheStoreProvider), accountId),
      );
    }),
    helpCacheProvider.overrideWith((ref) {
      final accountId = ref.watch(sessionScopeProvider).userId;
      if (accountId == null ||
          ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
        return null;
      }
      return JsonHelpCache(
        AccountJsonStore(ref.watch(gameDetailsCacheStoreProvider), accountId),
      );
    }),
    // Development stand-in until the Help Center backend exists (D-184 keeps
    // content server-side in production).
    if (_useFake && config.backendMode == BackendMode.fake)
      helpRepositoryProvider.overrideWith((ref) {
        ref.watch(sessionScopeProvider);
        return InMemoryHelpRepository();
      }),
    if (_useFake && config.backendMode == BackendMode.fake)
      notificationRepositoryProvider.overrideWith(
        (ref) => HttpNotificationRepository(
          ref.watch(jsonHttpTransportProvider),
          Uri.parse(config.fakeApiBase),
        ),
      ),
    // Never outside the dev fake stack: a release build must not talk to the
    // loopback fake server (audit 3, F10).
    if (_devCatalog || (_useFake && config.backendMode == BackendMode.fake))
      accountMenuGatewayProvider.overrideWith(
        (ref) => HttpAccountMenuGateway(
          ref.watch(jsonHttpTransportProvider),
          Uri.parse(config.fakeApiBase),
        ),
      ),
    if (_useFake && config.backendMode == BackendMode.fake)
      accountPasswordGatewayProvider.overrideWith(
        (ref) => HttpAccountPasswordGateway(
          ref.watch(jsonHttpTransportProvider),
          Uri.parse(config.fakeApiBase),
        ),
      ),
    if (_useFake && config.backendMode == BackendMode.fake)
      accountOperationsProvider.overrideWith(
        (ref) => HttpAccountMenuGateway(
          ref.watch(jsonHttpTransportProvider),
          Uri.parse(config.fakeApiBase),
        ),
      ),
    shopIdentityVerificationAvailableProvider.overrideWith(
      (ref) => ref.watch(identityVerificationGatewayProvider) != null,
    ),
    shopDeliveryV2AvailableProvider.overrideWith(
      (ref) =>
          _useFake &&
          config.backendMode == BackendMode.fake &&
          ref.watch(sessionControllerProvider) == SessionStatus.signedIn,
    ),
    shopDeliveryAddressBookProvider.overrideWith((ref) async {
      ref.watch(sessionScopeProvider);
      if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
        return null;
      }
      final payload = await ref.watch(accountMenuDataProvider.future);
      final addresses = AccountAddress.readList(payload?['addresses']);
      return ShopDeliveryBook(
        addresses: [
          for (final row in addresses)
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
    shopDeliveryAddressPickerProvider.overrideWith((ref) {
      final scope = ref.watch(sessionScopeProvider);
      final status = ref.watch(sessionControllerProvider);
      if (!(_useFake && config.backendMode == BackendMode.fake) ||
          status != SessionStatus.signedIn ||
          ref.watch(addressMapRendererProvider) == null ||
          ref.watch(addressMapGatewayProvider) == null) {
        return null;
      }
      return (context) => pickShopDeliveryAddress(
        context,
        current: () =>
            ref.mounted &&
            ref.read(sessionScopeProvider) == scope &&
            ref.read(sessionControllerProvider) == SessionStatus.signedIn,
      );
    }),
    addressCurrentLocationProvider.overrideWith((ref) {
      final scope = ref.watch(sessionScopeProvider);
      ref.watch(sessionControllerProvider);
      final location = SystemAddressCurrentLocation(
        current: () =>
            ref.mounted &&
            ref.read(sessionScopeProvider) == scope &&
            ref.read(sessionControllerProvider) == SessionStatus.signedIn,
      );
      ref.onDispose(location.dispose);
      return location;
    }),
    addressMapRendererProvider.overrideWith((ref) {
      final scope = ref.watch(sessionScopeProvider);
      final status = ref.watch(sessionControllerProvider);
      final open = ref.watch(addressRasterSourceFactoryProvider);
      if (status != SessionStatus.signedIn || open == null) return null;
      return () => AddressRasterRenderer(
        open(),
        current: () =>
            ref.mounted &&
            ref.read(sessionScopeProvider) == scope &&
            ref.read(sessionControllerProvider) == SessionStatus.signedIn,
      );
    }),
    if (_useFake && config.backendMode == BackendMode.fake)
      addressRasterSourceFactoryProvider.overrideWith((ref) {
        final scope = ref.watch(sessionScopeProvider);
        final signedIn =
            ref.watch(sessionControllerProvider) == SessionStatus.signedIn;
        final rendering = ref.watch(accountMapRenderingProvider);
        final transport = ref.watch(jsonHttpTransportProvider);
        if (!signedIn || rendering == null) return null;
        final sources = <HttpDevAddressRasterSource>{};
        bool current() =>
            ref.mounted &&
            ref.read(sessionScopeProvider) == scope &&
            ref.read(sessionControllerProvider) == SessionStatus.signedIn &&
            ref.read(accountMapRenderingProvider) == rendering;
        ref.onDispose(() {
          for (final source in sources.toList()) {
            source.dispose();
          }
        });
        return () {
          if (!current()) throw StateError('Retired raster factory');
          late final HttpDevAddressRasterSource source;
          source = HttpDevAddressRasterSource(
            transport: transport,
            base: Uri.parse(config.fakeApiBase),
            rendering: rendering,
            current: current,
            onDisposed: () => sources.remove(source),
            onConfigurationRejected: () {
              if (current()) ref.invalidate(accountMenuDataProvider);
            },
          );
          sources.add(source);
          return source;
        };
      }),
    if (_useFake && config.backendMode == BackendMode.fake)
      addressMapGatewayProvider.overrideWith((ref) {
        final scope = ref.watch(sessionScopeProvider);
        ref.watch(sessionControllerProvider);
        final gateway = HttpDevAddressMapGateway(
          ref.watch(jsonHttpTransportProvider),
          Uri.parse(config.fakeApiBase),
          () =>
              ref.mounted &&
              ref.read(sessionScopeProvider) == scope &&
              ref.read(sessionControllerProvider) == SessionStatus.signedIn,
        );
        ref.onDispose(gateway.dispose);
        return gateway;
      }),
    if (_useFake && config.backendMode == BackendMode.fake)
      accountAdditionAvailableProvider.overrideWithValue(true),
    if (_useFake && config.backendMode == BackendMode.fake)
      accountSessionsProvider.overrideWith((ref) {
        final base = Uri.parse(config.fakeApiBase);
        final lifecycle = ref.watch(devSessionLifecycleProvider(base));
        final remembered = ref.watch(_devRememberedAccountSessionsProvider);
        final sessions = DevAccountSessions(
          base: base,
          active: ref.watch(devIoTransportProvider),
          activeCookies: ref.watch(sessionCookieStoreProvider),
          candidateTransport: ref.watch(isolatedSessionTransportProvider),
          remembered: remembered,
          onActive: lifecycle.restore,
          beforeChange: (next) =>
              lifecycle.prepare(next: next, remembered: remembered),
          onChanged: (next) async => lifecycle.commit(next),
          onFinished: lifecycle.abort,
          canCommit: () => lifecycle.current,
        );
        ref.onDispose(sessions.dispose);
        return sessions;
      }),
    if (_useFake && config.backendMode == BackendMode.fake)
      devAccountLogoutProvider.overrideWith((ref) {
        final lifecycle = ref.watch(
          devSessionLifecycleProvider(Uri.parse(config.fakeApiBase)),
        );
        return lifecycle.logout;
      }),
    if (_useFake && config.backendMode == BackendMode.fake)
      identityVerificationGatewayProvider.overrideWith((ref) {
        ref.watch(sessionScopeProvider);
        if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
          return null;
        }
        return HttpIdentityVerificationGateway(
          ref.watch(jsonHttpTransportProvider),
          Uri.parse(config.fakeApiBase),
        );
      }),
    if (_useFake && config.backendMode == BackendMode.fake)
      accountDeletionGatewayProvider.overrideWith((ref) {
        ref.watch(sessionScopeProvider);
        if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
          return null;
        }
        return DevAccountDeletionGateway(
          HttpAccountDeletionGateway(
            ref.watch(jsonHttpTransportProvider),
            Uri.parse(config.fakeApiBase),
          ),
          ref.watch(devSessionLifecycleProvider(Uri.parse(config.fakeApiBase))),
        );
      }),
    if (_useFake && config.backendMode == BackendMode.fake)
      accountDeletionCleanupRetryProvider.overrideWith(
        (ref) => ref
            .watch(devSessionLifecycleProvider(Uri.parse(config.fakeApiBase)))
            .logout,
      ),
    if (_useFake && config.backendMode == BackendMode.fake)
      deletedRememberedAccountCleanupProvider.overrideWith(
        (ref) => ref.watch(_devRememberedAccountSessionsProvider).forget,
      ),
    if (_useFake && config.backendMode == BackendMode.fake)
      accountLogoutPreflightProvider.overrideWith(
        (ref) => ref
            .watch(devSessionLifecycleProvider(Uri.parse(config.fakeApiBase)))
            .hasPending,
      ),
    if (_useFake && config.backendMode == BackendMode.fake)
      addAccountSessionProvider.overrideWith((ref) {
        final lifecycle = ref.watch(
          devSessionLifecycleProvider(Uri.parse(config.fakeApiBase)),
        );
        final remembered = ref.watch(_devRememberedAccountSessionsProvider);
        final session = DevAddAccount(
          Uri.parse(config.fakeApiBase),
          ref.watch(devIoTransportProvider),
          lifecycle.commit,
          beforeSwitch: (next) =>
              lifecycle.prepare(next: next, remembered: remembered),
          onFinished: lifecycle.abort,
          candidateTransport: ref.watch(isolatedSessionTransportProvider),
          activeCookies: ref.watch(sessionCookieStoreProvider),
          remembered: remembered,
        );
        ref.onDispose(session.dispose);
        return session;
      }),
    accountInstalledPackageProvider.overrideWith((ref, package) async {
      final installer = ref.watch(androidGameInstallerProvider);
      if (!await installer.isAvailable()) return false;
      return await installer.installed(package) != null;
    }),
    accountBookmarksProvider.overrideWith((ref, languageCode) {
      final bookmarks = ref.watch(gameBookmarksProvider);
      final ids = bookmarks.isReloading ? null : bookmarks.value;
      if (ids == null) return null;
      final games = <LibraryGame>[];
      for (final id in ids) {
        final details = ref
            .watch(gameDetailsProvider(id, languageCode))
            .value
            ?.details;
        if (details == null) continue;
        games.add((
          id: id,
          title: details.name,
          category: '',
          artwork: details.icon.url.toString(),
          sizeMb: (details.installSizeBytes / 1000000).round(),
          rating: details.rating.average,
          launchKind: null,
          launchTarget: null,
          packageName: null,
        ));
      }
      return games;
    }),
    accountGameLaunchProvider.overrideWith(
      (ref) =>
          (id, kind) => ref
              .read(missionLaunchPortProvider)
              .launch(targetId: id, kind: kind),
    ),
    accountInviteShareProvider.overrideWithValue((uri, origin) async {
      await SharePlus.instance.share(
        ShareParams(uri: uri, sharePositionOrigin: origin),
      );
    }),
    playerHubRepositoryProvider.overrideWith(
      (ref) => HttpPlayerHubRepository(
        transport: ref.watch(jsonHttpTransportProvider),
        base: Uri.parse(config.fakeApiBase),
      ),
    ),
    playerHubLaunchProvider.overrideWith(
      (ref) =>
          (id) => ref
              .read(missionLaunchPortProvider)
              .launch(targetId: id, kind: 'native'),
    ),
    missionsRepositoryProvider.overrideWith((ref) {
      ref.watch(sessionScopeProvider);
      final repo = HttpMissionsRepository(
        transport: ref.watch(jsonHttpTransportProvider),
        base: Uri.parse(config.fakeApiBase),
      );
      ref.listen(sessionControllerProvider, (_, next) {
        if (next != SessionStatus.signedIn) repo.clearAccount();
      });
      ref.onDispose(repo.clearAccount);
      return repo;
    }),
    questsRepositoryProvider.overrideWith(
      (ref) => _MissionQuests(
        ref.watch(missionsRepositoryProvider),
        FakeQuestsRepository(media, now: ref.read(clockProvider).now),
      ),
    ),
    if (!_realBackend(config))
      balanceRepositoryProvider.overrideWith(
        (ref) => _MissionBalance(ref.watch(missionsRepositoryProvider)),
      ),
  ];
}

/// Until a confirmed missions snapshot exists, Home keeps the D-102 sample.
final class _MissionBalance implements BalanceRepository {
  _MissionBalance(this._missions);

  final MissionsRepository _missions;

  @override
  Future<Result<Balance>> current() async {
    final wallet = _missions.accountBalance;
    if (wallet == null) return const FakeBalanceRepository().current();
    return Success(Balance(points: wallet.points, coins: wallet.coins));
  }
}

final class _MissionQuests implements QuestsRepository {
  _MissionQuests(this._missions, this._fallback);

  final MissionsRepository _missions;
  final QuestsRepository _fallback;

  @override
  Future<Result<QuestBoard>> board() async {
    final synced = _missions.accountQuests;
    if (synced == null) return _fallback.board();
    return Success(synced);
  }
}

/// Home, App Bar and Welcome reads against the real backend (D-495). The dev
/// sample catalog keeps only the screens that are not connected yet.
/// D-495. [inboxBound] is true when the sample composition already binds the
/// unread count and the inbox cache.
List<Override> _realHome({required bool inboxBound}) => [
  notificationRepositoryProvider.overrideWith((ref) {
    final api = ref.watch(apiClientProvider);
    return api == null ? null : ApiNotificationRepository(api, _noticeRoute);
  }),
  notificationPollIntervalProvider.overrideWithValue(
    const Duration(seconds: 45),
  ),
  notificationBackgroundPollProvider.overrideWithValue(false),
  if (!inboxBound) ...[
    unreadNotificationCountProvider.overrideWith((ref) {
      if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
        return 0;
      }
      return ref.watch(notificationInboxProvider).value?.unreadCount ?? 0;
    }),
    notificationInboxCacheProvider.overrideWith((ref) {
      final accountId = ref.watch(sessionScopeProvider).userId;
      if (accountId == null ||
          ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
        return null;
      }
      return JsonNotificationInboxCache(
        AccountJsonStore(ref.watch(gameDetailsCacheStoreProvider), accountId),
      );
    }),
  ],
  homeFeedRepositoryProvider.overrideWith((ref) {
    final api = ref.watch(apiClientProvider);
    if (api == null) return null;
    final account = ref.watch(sessionScopeProvider).userId;
    // R15: a language switch rebuilds Home on that language's cache.
    final language = ref.watch(appLocaleProvider).languageCode;
    return ApiHomeRepository(
      api,
      account == null
          ? MemoryJsonStore()
          : AccountJsonStore(ref.watch(gameDetailsCacheStoreProvider), account),
      now: ref.watch(clockProvider).now,
      language: () => language,
    );
  }),
  balanceRepositoryProvider.overrideWith((ref) {
    final api = ref.watch(apiClientProvider);
    return api == null
        ? const RemoteBalanceRepository()
        : ApiBalanceRepository(api);
  }),
  profileRepositoryProvider.overrideWith((ref) {
    final api = ref.watch(apiClientProvider);
    if (api == null) return const RemoteProfileRepository();
    final account = ref.watch(sessionScopeProvider).userId;
    return ApiProfileRepository(
      api,
      saved: account == null
          ? null
          : SavedAvatar(
              AccountJsonStore(
                ref.watch(gameDetailsCacheStoreProvider),
                account,
              ),
            ),
    );
  }),
];

/// The only screens a server notice can open, by `NoticeTargetKind`
/// (audit 3, D2). Anything else stays in the inbox.
String? _noticeRoute(int targetKind) => switch (targetKind) {
  1 => AppLocations.help,
  3 => AppLocations.missionSurveys,
  4 => AppLocations.missionApps,
  5 => AppLocations.missions,
  7 => AppLocations.identityVerification,
  _ => null,
};
