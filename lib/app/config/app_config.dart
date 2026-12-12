import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_config.g.dart';

enum AppEnvironment { dev, stage, prod }

enum BackendMode { fake, remote }

/// Compile-time `APP_ENV` (D-461). A release build (`dart.vm.product`) with no
/// `--dart-define=APP_ENV=...` is `prod`, never `dev`: a plain
/// `flutter build apk --release` must not ship the in-app fake stack.
const String kAppEnvironmentName = String.fromEnvironment(
  'APP_ENV',
  defaultValue: bool.fromEnvironment('dart.vm.product') ? 'prod' : 'dev',
);

/// Compile-time `BACKEND_MODE`; `fake` only follows a `dev` environment.
const String kBackendModeName = String.fromEnvironment(
  'BACKEND_MODE',
  defaultValue: kAppEnvironmentName == 'dev' ? 'fake' : 'remote',
);

/// True in the `dev` environment: the temporary Home catalog and loopback
/// servers run (D-159).
const bool kDevEnvironment = kAppEnvironmentName == 'dev';

/// Compile-time dead branch in remote builds: fake factories are removed.
const bool kUseFakeBackend = kBackendModeName == 'fake';

/// Compile-time environment selection; never contains secrets.
final class AppConfig {
  const AppConfig({
    required this.environment,
    BackendMode? backendMode,
    this.termsUrl = '',
    this.privacyUrl = '',
    this.fakeApiBase = 'http://127.0.0.1:8787',
    this.fakeMediaBase = 'http://127.0.0.1:8788',
    this.remoteApiBase = '',
    this.remoteApiOrigin = '',
  }) : backendMode =
           backendMode ??
           (environment == AppEnvironment.dev
               ? BackendMode.fake
               : BackendMode.remote);
  final AppEnvironment environment;
  final BackendMode backendMode;
  final String termsUrl, privacyUrl;

  /// D-068: development OTP origin. Production never selects the fake mode.
  final String fakeApiBase;

  /// D-102: development origin for sample Home artwork; never bundled.
  final String fakeMediaBase;

  /// D-152: UsersService origin without a trailing slash.
  /// Empty keeps remote sources unconfigured. It does not select the fake mode.
  final String remoteApiBase;

  /// D-153: `Origin` header the Users policy allow-lists. No path.
  final String remoteApiOrigin;

  /// [release] is true for a release build (`dart.vm.product`). A release
  /// build never runs `dev` or the fake backend, and its remote URLs are
  /// https only. `prod` is https only in every build.
  factory AppConfig.fromValues(
    Map<String, String> values, {
    bool release = false,
  }) {
    final environment = AppEnvironment.values.firstWhere(
      (e) => e.name == (values['APP_ENV'] ?? 'dev'),
      orElse: () => throw const FormatException('Invalid APP_ENV'),
    );
    final mode = BackendMode.values.firstWhere(
      (e) =>
          e.name ==
          (values['BACKEND_MODE'] ??
              (environment == AppEnvironment.dev ? 'fake' : 'remote')),
      orElse: () => throw const FormatException('Invalid BACKEND_MODE'),
    );
    if (environment == AppEnvironment.prod && mode == BackendMode.fake) {
      throw const FormatException('Production cannot use fake backend');
    }
    if (release && environment == AppEnvironment.dev) {
      throw const FormatException(
        'A release build cannot use APP_ENV=dev; pass --dart-define=APP_ENV=stage or prod',
      );
    }
    if (release && mode == BackendMode.fake) {
      throw const FormatException(
        'A release build cannot use the fake backend',
      );
    }
    final strictTls = release || environment == AppEnvironment.prod;
    final fakeApiBase = values['FAKE_API_BASE'] ?? 'http://127.0.0.1:8787';
    final fakeMediaBase = values['FAKE_MEDIA_BASE'] ?? 'http://127.0.0.1:8788';
    final remoteApiBase = values['REMOTE_API_BASE'] ?? '';
    if (remoteApiBase.isNotEmpty) {
      if (remoteApiBase.endsWith('/')) {
        throw const FormatException('REMOTE_API_BASE must not end with /');
      }
      final remoteUri = Uri.tryParse(remoteApiBase);
      if (remoteUri == null ||
          (remoteUri.scheme != 'http' && remoteUri.scheme != 'https') ||
          remoteUri.host.isEmpty) {
        throw const FormatException('Invalid REMOTE_API_BASE');
      }
      if (strictTls && remoteUri.scheme != 'https') {
        throw const FormatException('REMOTE_API_BASE must use https');
      }
    }
    final remoteApiOrigin = values['REMOTE_API_ORIGIN'] ?? '';
    if (remoteApiOrigin.isNotEmpty) {
      if (remoteApiOrigin.endsWith('/')) {
        throw const FormatException('REMOTE_API_ORIGIN must not end with /');
      }
      final originUri = Uri.tryParse(remoteApiOrigin);
      if (originUri == null ||
          (originUri.scheme != 'http' && originUri.scheme != 'https') ||
          originUri.host.isEmpty ||
          originUri.path.isNotEmpty ||
          originUri.hasQuery ||
          originUri.hasFragment) {
        throw const FormatException('Invalid REMOTE_API_ORIGIN');
      }
      if (strictTls && originUri.scheme != 'https') {
        throw const FormatException('REMOTE_API_ORIGIN must use https');
      }
    }
    // The gateway accepts an Origin only when it equals the origin that was
    // called, so a different value is a misconfiguration (audit 02 §1).
    if (remoteApiBase.isNotEmpty &&
        remoteApiOrigin.isNotEmpty &&
        Uri.parse(remoteApiBase).origin != Uri.parse(remoteApiOrigin).origin) {
      throw const FormatException(
        'REMOTE_API_ORIGIN must equal the origin of REMOTE_API_BASE',
      );
    }
    for (final (key, value) in [
      ('FAKE_API_BASE', fakeApiBase),
      ('FAKE_MEDIA_BASE', fakeMediaBase),
    ]) {
      final fakeUri = Uri.tryParse(value);
      if (fakeUri == null ||
          (fakeUri.scheme != 'http' && fakeUri.scheme != 'https') ||
          fakeUri.host.isEmpty) {
        throw FormatException('Invalid $key');
      }
    }
    for (final key in ['TERMS_URL', 'PRIVACY_URL']) {
      final url = values[key] ?? '';
      if (url.isNotEmpty) {
        final uri = Uri.tryParse(url);
        if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
          throw FormatException('Invalid $key');
        }
      }
    }
    return AppConfig(
      environment: environment,
      backendMode: mode,
      termsUrl: values['TERMS_URL'] ?? '',
      privacyUrl: values['PRIVACY_URL'] ?? '',
      fakeApiBase: fakeApiBase,
      fakeMediaBase: fakeMediaBase,
      remoteApiBase: remoteApiBase,
      remoteApiOrigin: remoteApiOrigin,
    );
  }
  factory AppConfig.fromEnvironment() {
    // P8 / D-470: the PWA is served from the player host with `/api` proxied
    // to the gateway, so its API is same-origin and nothing is baked in.
    final webOrigin = kIsWeb ? Uri.base.origin : '';
    const definedBase = String.fromEnvironment('REMOTE_API_BASE');
    const definedOrigin = String.fromEnvironment('REMOTE_API_ORIGIN');
    final sameOrigin = webOrigin.isNotEmpty && definedBase.isEmpty;
    final config = AppConfig.fromValues({
      'APP_ENV': kAppEnvironmentName,
      'BACKEND_MODE': kBackendModeName,
      'TERMS_URL': const String.fromEnvironment('TERMS_URL'),
      'PRIVACY_URL': const String.fromEnvironment('PRIVACY_URL'),
      'FAKE_API_BASE': const String.fromEnvironment(
        'FAKE_API_BASE',
        defaultValue: 'http://127.0.0.1:8787',
      ),
      'FAKE_MEDIA_BASE': const String.fromEnvironment(
        'FAKE_MEDIA_BASE',
        defaultValue: 'http://127.0.0.1:8788',
      ),
      'REMOTE_API_BASE': sameOrigin ? '$webOrigin/api/persons' : definedBase,
      'REMOTE_API_ORIGIN': sameOrigin ? webOrigin : definedOrigin,
    }, release: const bool.fromEnvironment('dart.vm.product'));
    if (config.backendMode == BackendMode.remote &&
        config.remoteApiBase.isEmpty) {
      throw const FormatException(
        'REMOTE_API_BASE is required when BACKEND_MODE is remote',
      );
    }
    if (config.backendMode == BackendMode.remote &&
        config.remoteApiOrigin.isEmpty) {
      throw const FormatException(
        'REMOTE_API_ORIGIN is required when BACKEND_MODE is remote',
      );
    }
    return config;
  }
}

@Riverpod(keepAlive: true, dependencies: [])
AppConfig appConfig(Ref ref) =>
    throw StateError('AppConfig must be supplied by bootstrap');
