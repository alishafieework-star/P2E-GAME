import '../shared/platform/receipt_export.dart';
import 'platform/receipt_export_adapter.dart';
import '../shared/platform/image_selection.dart';
import 'platform/image_selection_adapter.dart';

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart' show Override;

import '../core/diagnostics/app_logger.dart';
import '../features/games/games.dart';
import '../shared/platform/notification_permission.dart';
import '../shared/preferences/device_preferences.dart';
import 'app.dart';
import 'auth_bindings.dart';
import 'config/app_config.dart';
import 'home_bindings.dart';
import 'startup/remote_session_probe.dart';

import 'platform/android_game_installer.dart';
import 'platform/dev_fake_stack.dart';
import 'platform/notification_permission_adapter.dart';

/// Compile-time dead branch in remote builds: the in-app fake stack is
/// removed (D-150).
const _useFake =
    String.fromEnvironment(
      'BACKEND_MODE',
      defaultValue:
          String.fromEnvironment('APP_ENV', defaultValue: 'dev') == 'dev'
          ? 'fake'
          : 'remote',
    ) ==
    'fake';

/// D-159: dev builds serve the temporary Home catalog from the in-app loopback.
const _devCatalog =
    String.fromEnvironment('APP_ENV', defaultValue: 'dev') == 'dev';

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
    child: rootWrapper?.call(const P2EApp()) ?? const P2EApp(),
  ),
);

void bootstrap({
  Widget Function(Widget root)? rootWrapper,
  List<Override> providerOverrides = const [],
}) {
  WidgetsFlutterBinding.ensureInitialized();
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
        notificationPermissionPortProvider.overrideWith(
          (_) => const PermissionHandlerNotificationAdapter(),
        ),
        androidGameInstallerProvider.overrideWithValue(
          const PlatformAndroidGameInstaller(),
        ),
        receiptExportPortProvider.overrideWithValue(
          const SystemReceiptExport(),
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
