import '../shared/platform/native_game_play.dart';
import 'platform/native_game_play_adapter.dart';
import '../shared/platform/receipt_export.dart';
import 'platform/receipt_export_adapter.dart';
import '../shared/platform/image_selection.dart';
import 'platform/image_selection_adapter.dart';

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart' show Override;

import '../core/diagnostics/app_logger.dart';
import '../features/player_profile/player_profile.dart';
import '../shared/platform/notification_permission.dart';
import '../shared/preferences/device_preferences.dart';
import '../shared/preferences/device_motion_preference.dart';
import '../shared/preferences/device_audio_preferences.dart';
import '../shared/preferences/device_audio_processing.dart';
import '../shared/preferences/device_haptic_preferences.dart';
import '../shared/platform/app_haptics.dart';
import '../shared/platform/menu_feedback.dart';
import '../shared/platform/notification_delivery.dart';
import '../shared/preferences/device_notification_preferences.dart';
import 'platform/notification_delivery_adapter.dart';
import '../shared/preferences/device_boolean_preference.dart';
import '../shared/preferences/home_balance_visibility.dart';
import '../shared/tour/tour_replay.dart';
import 'app.dart';
import 'auth_bindings.dart';
import 'config/app_config.dart';
import 'home_bindings.dart';
import 'lifecycle/remote_session_lifecycle.dart';
import 'startup/remote_session_probe.dart';

import 'platform/android_game_installer.dart';
import 'platform/account_download_cache.dart';
import 'platform/cache_policy_store.dart';
import 'platform/game_play_history_store.dart';
import 'platform/dev_fake_stack.dart';
import 'platform/notification_permission_adapter.dart';
import 'platform/invite_media_adapter.dart';
import 'platform/profile_photo_adapter.dart';
import 'platform/app_haptics_adapter.dart';
import 'platform/menu_feedback_adapter.dart';
import 'platform/game_audio_support.dart';
import 'platform/game_audio_policy_adapter.dart';
import '../shared/platform/game_audio_policy.dart';
import '../shared/preferences/device_audio_playback.dart';
import '../shared/preferences/device_game_audio.dart';

/// Compile-time dead branch in remote builds: the in-app fake stack is
/// removed (D-150).
const _useFake = kUseFakeBackend;

/// D-159: dev builds serve the temporary Home catalog from the in-app loopback.
const _devCatalog = kDevEnvironment;

/// Neutral composition seams. Production main uses neither hook.
/// [key] lets a host replace the scope when its override set changes shape.
ProviderScope composeApp({
  Key? key,
  required AppConfig config,
  Widget Function(Widget root)? rootWrapper,
  List<Override> providerOverrides = const [],
  bool includeHomeBindings = true,
}) => ProviderScope(
  key: key,
  overrides: [
    appConfigProvider.overrideWithValue(config),
    imageSelectionPortProvider.overrideWithValue(const SystemImageSelection()),
    ...authBindings(config),
    if (includeHomeBindings) ...homeBindings(config),
    ...providerOverrides,
  ],
  child: RemoteSessionRestore(
    config: config,
    child: RemoteSessionLifecycle(
      config: config,
      child: rootWrapper?.call(const P2EApp()) ?? const P2EApp(),
    ),
  ),
);

void bootstrap({
  Widget Function(Widget root)? rootWrapper,
  List<Override> providerOverrides = const [],
}) {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(retireLegacyDownloadArchives());
  final config = AppConfig.fromEnvironment();
  if (_devCatalog || (_useFake && config.backendMode == BackendMode.fake)) {
    unawaited(startDevFakeStack(config));
  }
  AppLogger().log(
    LogLevel.info,
    'Application bootstrap',
    fields: {'environment': config.environment.name},
  );
  runApp(
    composeApp(
      config: config,
      rootWrapper: rootWrapper,
      providerOverrides: [
        devicePreferencesRepositoryProvider.overrideWithValue(
          SharedPrefsDevicePreferences(),
        ),
        deviceMotionStoreProvider.overrideWithValue(
          const SharedPrefsDeviceMotionStore(),
        ),
        deviceAudioStoreProvider.overrideWithValue(
          const SharedPrefsDeviceAudioStore(),
        ),
        deviceGameAudioStoreProvider.overrideWithValue(
          const SharedPrefsGameAudioStore(),
        ),
        deviceAudioProcessingStoreProvider.overrideWithValue(
          const SharedPrefsAudioProcessingStore(),
        ),
        deviceAudioPlaybackStoreProvider.overrideWithValue(
          const SharedPrefsAudioPlaybackStore(),
        ),
        gameAudioPolicyPortProvider.overrideWithValue(
          SystemGameAudioPolicyPort(),
        ),
        deviceHapticStoreProvider.overrideWithValue(
          const SharedPrefsDeviceHapticStore(),
        ),
        appHapticPortProvider.overrideWithValue(const SystemAppHapticPort()),
        menuFeedbackPortProvider.overrideWithValue(SystemMenuFeedbackPort()),
        notificationDeliveryPortProvider.overrideWithValue(
          const SystemNotificationDeliveryPort(),
        ),
        notificationTapPortProvider.overrideWithValue(
          const SystemNotificationDeliveryPort(),
        ),
        deviceNotificationStoreProvider.overrideWithValue(
          const SharedPrefsDeviceNotificationStore(),
        ),
        gameAudioDocumentStartProvider.overrideWith(
          (_) => supportsGameAudioDocumentStart(),
        ),
        homeBalanceStoreProvider.overrideWithValue(
          const SharedPrefsBoolPreferenceStore(
            'pref.showHomeBalance',
            defaultValue: true,
          ),
        ),
        tourReplayStoreProvider.overrideWithValue(
          const SharedPrefsTourReplayStore(),
        ),
        notificationPermissionPortProvider.overrideWith(
          (_) => const PermissionHandlerNotificationAdapter(),
        ),
        accountDownloadDirectoryProvider.overrideWithValue(
          systemAccountDownloadDirectory,
        ),
        cachePolicyStoreProvider.overrideWithValue(openCachePolicyStore()),
        gamePlayHistoryStoreProvider.overrideWithValue(
          openGamePlayHistoryStore(),
        ),
        androidGameInstallerProvider.overrideWith(
          (ref) => PlatformAndroidGameInstaller(
            downloadCache: ref.watch(accountDownloadCacheProvider),
            beforeLaunch: (package) async =>
                ref.read(nativeGamePlayProvider)?.willLaunch(package),
          ),
        ),
        nativeGamePlayTodayProvider.overrideWith((ref) {
          final games = ref.watch(nativeGamePlayProvider);
          return () async => await games?.today() ?? Duration.zero;
        }),
        receiptExportPortProvider.overrideWithValue(
          const SystemReceiptExport(),
        ),
        accountInviteShareImageProvider.overrideWithValue(shareInviteQrPng),
        accountInviteGalleryProvider.overrideWithValue(
          const SystemInviteGallery(),
        ),
        accountAvatarMediaProvider.overrideWithValue(
          const SystemProfilePhoto(),
        ),
        ...providerOverrides,
      ],
    ),
  );
}

/// D-150: loopback fake API and media origin inside the app process. A bind
/// failure (for example `adb reverse` already owning the port) falls back to
/// whatever already serves that port instead of blocking startup.
Future<void>? _devStackStartup;
final _devStackDisposers = <Future<void> Function()>[];

Future<void> startDevFakeStack(AppConfig config) =>
    _devStackStartup ??= _startDevFakeStack(config);

/// Close embedded development listeners when their host is disposed. A normal
/// application owns them for its process lifetime; tests and removable hosts
/// can await startup and release them deterministically.
Future<void> stopDevFakeStack() async {
  await _devStackStartup;
  for (final close in _devStackDisposers.reversed) {
    await close();
  }
  _devStackDisposers.clear();
  _devStackStartup = null;
}

Future<void> _startDevFakeStack(AppConfig config) async {
  // D-219: external emulator origins are served by the host process.
  bool embedded(String origin) =>
      const {'127.0.0.1', 'localhost', '::1'}.contains(Uri.parse(origin).host);
  Future<ByteData?> loadAsset(String key) async {
    for (final candidate in [key, 'packages/mygame_p2e/$key']) {
      try {
        return await rootBundle.load(candidate);
      } catch (_) {}
    }
    return null;
  }

  try {
    if (embedded(config.fakeApiBase)) {
      final api = await bindDevApiServer(
        loadAsset: loadAsset,
        mediaBase: config.fakeMediaBase,
      );
      _devStackDisposers.add(() async {
        await api.close(force: true);
      });
      AppLogger().log(
        LogLevel.info,
        'Dev fake API listening',
        fields: {'port': api.port},
      );
    }
  } catch (error) {
    AppLogger().log(
      LogLevel.warning,
      'Dev fake API unavailable',
      fields: {'error': error.toString()},
    );
  }
  try {
    if (embedded(config.fakeMediaBase)) {
      final media = await bindDevMediaServer(loadAsset: loadAsset);
      _devStackDisposers.add(() async {
        await media.close(force: true);
      });
      AppLogger().log(
        LogLevel.info,
        'Dev fake media listening',
        fields: {'port': media.port},
      );
    }
  } catch (error) {
    AppLogger().log(
      LogLevel.warning,
      'Dev fake media unavailable',
      fields: {'error': error.toString()},
    );
  }
}
