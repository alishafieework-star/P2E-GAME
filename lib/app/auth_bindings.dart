import 'package:riverpod_annotation/riverpod_annotation.dart'
    show Override, Ref;

import '../features/auth/auth.dart';
import '../features/auth/auth_data.dart';
import '../features/player_profile/player_profile.dart';
import '../shared/balance/balance.dart';
import '../shared/profile/profile.dart';
import '../shared/session/session.dart';
import '../shared/tour/tour_replay.dart';
import '../core/diagnostics/app_logger.dart';
import '../core/errors/app_failure.dart';
import '../shared/preferences/device_preferences.dart';
import 'config/app_config.dart';
import 'platform/api_client_provider.dart';
import 'lifecycle/dev_session_lifecycle.dart';
import '../shared/platform/external_links.dart';
import '../shared/platform/one_time_code.dart';
import '../shared/platform/secure_screen.dart';
import 'platform/external_link_adapter.dart';
import 'platform/secure_screen_adapter.dart';
import 'platform/one_time_code_adapter.dart';
import 'platform/transports.dart';
import 'platform/session_cookie_store.dart';
import 'platform/users_api_provider.dart';
import 'startup/remote_session_probe.dart';
import 'startup/session_recovery.dart';

/// Compile-time dead branch in remote builds: fake factories/marker are removed.
const _useFake = kUseFakeBackend;

/// D-487: after a confirmed Logout, Auth Entry no longer offers "Continue as".
Future<void> _forgetIdentifier(Ref ref) async {
  try {
    final current = await ref.read(devicePreferencesProvider.future);
    await ref
        .read(devicePreferencesProvider.notifier)
        .save(current.copyWith(rememberedRaw: '', rememberedLabel: ''));
  } on Object catch (error) {
    // A preferences failure must never keep the player signed in.
    AppLogger().log(
      LogLevel.warning,
      'remembered identifier not cleared',
      fields: {'error': error.runtimeType.toString()},
    );
  }
}

List<Override> authBindings(AppConfig config) => [
  apiClientProvider.overrideWith((ref) => apiClientFor(ref, config)),
  tourReplaySessionIdentityProvider.overrideWith((ref) async {
    if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
      return null;
    }
    final scope = ref.watch(sessionScopeProvider);
    if (scope.userId != null) return scope.userId;
    final fake = _useFake && config.backendMode == BackendMode.fake;
    if (!fake && !_remote(config)) return null;
    final transport = ref.watch(jsonHttpTransportProvider);
    final revision = transport.sessionRevision;
    final id = fake
        ? (await HttpDevSessionClient(
            transport,
            Uri.parse(config.fakeApiBase),
          ).current()).id
        : await ref
              .watch(usersApiClientProvider(_bind(config)))
              .verifiedPlayerId();
    return ref.mounted &&
            ref.read(sessionControllerProvider) == SessionStatus.signedIn &&
            ref.read(sessionScopeProvider) == scope &&
            transport.sessionRevision == revision
        ? id
        : null;
  }),
  accountMenuLogoutProvider.overrideWith((ref) {
    final remote = _remote(config);
    final fake = _useFake && config.backendMode == BackendMode.fake;
    if (!remote && !fake) return null;
    return () async {
      if (fake) {
        final coordinated = ref.read(devAccountLogoutProvider);
        if (coordinated != null) {
          await coordinated();
          await _forgetIdentifier(ref);
          return;
        }
      }
      if (remote) {
        try {
          await ref.read(usersApiClientProvider(_bind(config))).logout();
        } on AuthDataException catch (failure) {
          // Keep feature presentation on shared failures, never auth wire DTOs.
          throw failure.fault == AuthDataFault.offline
              ? const OfflineFailure()
              : const ServerFailure();
        }
      } else {
        final transport = ref.read(jsonHttpTransportProvider);
        await HttpDevSessionClient(
          transport,
          Uri.parse(config.fakeApiBase),
        ).logout();
        await transport.clearSession();
      }
      // D-237: do not clear account presentation or redirect on request failure.
      await _forgetIdentifier(ref);
      ref.read(profileSelectionProvider.notifier).clear();
      ref.invalidate(profileProvider);
      ref.invalidate(balanceProvider);
      ref.invalidate(accountMenuDataProvider);
      ref
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedOut);
    };
  }),
  // P7: the startup gate waits for the cold-start `Me` probe.
  if (_remote(config))
    startupSessionRecoveryProvider.overrideWith((ref) async {
      await ref.watch(remoteSessionProbeProvider(_bind(config)).future);
    }),
  if (_useFake && config.backendMode == BackendMode.fake)
    sessionCookieStoreProvider.overrideWith((_) => MemorySessionCookieStore()),
  externalLinkPortProvider.overrideWithValue(SystemExternalLinks(config)),
  secureScreenPortProvider.overrideWithValue(PlatformSecureScreen()),
  oneTimeCodePortProvider.overrideWithValue(const PlatformOneTimeCode()),
  oneTimeCodeAccessProvider.overrideWithValue(
    const PlatformOneTimeCodeAccess(),
  ),
  otpSmsFormatProvider.overrideWith(
    (_) => _useFake && config.backendMode == BackendMode.fake
        ? const DevOtpSmsFormat()
        : const PlayerSmsCodeFormat(),
  ),
  accountPasswordSmsParserProvider.overrideWith(
    (ref) => ref.watch(otpSmsFormatProvider)?.read,
  ),
  accountPasswordSmsExplanationProvider.overrideWithValue(showSmsAccessSheet),
  welcomeOfferRepositoryProvider.overrideWith((ref) {
    if (_useFake && config.backendMode == BackendMode.fake) {
      final env = FakeAuthEnvironment(
        scenario: () => ref.read(fakeAuthScenarioProvider),
        log: (scenario) => AppLogger().log(
          LogLevel.debug,
          'Auth fake',
          fields: {'scenario': scenario},
        ),
      );
      return WelcomeOfferRepositoryImpl(FakeWelcomeOfferSource(env));
    }
    final api = ref.watch(apiClientProvider);
    if (api != null) {
      return WelcomeOfferRepositoryImpl(ApiWelcomeOfferSource(api));
    }
    return const WelcomeOfferRepositoryImpl(RemoteWelcomeOfferSource());
  }),
  phoneSignInRepositoryProvider.overrideWith((ref) {
    if (_useFake && config.backendMode == BackendMode.fake) {
      return PhoneSignInRepositoryImpl(
        HttpPhoneSignInSource(
          transport: ref.read(devOtpTransportProvider),
          base: Uri.parse(config.fakeApiBase),
        ),
      );
    }
    if (_remote(config)) {
      return PhoneSignInRepositoryImpl(
        RemotePhoneSignInSource.connected(
          ref.watch(usersApiClientProvider(_bind(config))),
        ),
      );
    }
    return const PhoneSignInRepositoryImpl(RemotePhoneSignInSource());
  }),
  emailSignInRepositoryProvider.overrideWith((ref) {
    if (_useFake && config.backendMode == BackendMode.fake) {
      final environment = FakeAuthEnvironment(
        scenario: () => ref.read(fakeAuthScenarioProvider),
      );
      return EmailSignInRepositoryImpl(
        DevEmailSignInSource(
          local: FakeEmailSignInSource(environment),
          remote: HttpEmailAuthSource(
            transport: ref.read(devOtpTransportProvider),
            base: Uri.parse(config.fakeApiBase),
          ),
        ),
      );
    }
    if (_remote(config)) {
      return EmailSignInRepositoryImpl(
        RemoteEmailSignInSource.connected(
          ref.watch(usersApiClientProvider(_bind(config))),
        ),
      );
    }
    return const EmailSignInRepositoryImpl(RemoteEmailSignInSource());
  }),
  playerSessionCheckProvider.overrideWith((ref) {
    if (_useFake && config.backendMode == BackendMode.fake) {
      final base = Uri.parse(config.fakeApiBase);
      return _DevelopmentPlayerSessionCheck(
        ref.watch(devSessionLifecycleProvider(base)),
      );
    }
    if (_remote(config)) {
      return RemotePlayerSessionCheck(
        ref.watch(usersApiClientProvider(_bind(config))),
      );
    }
    return const ClosedPlayerSessionCheck();
  }),
  accountSetupRepositoryProvider.overrideWith((ref) {
    if (_useFake && config.backendMode == BackendMode.fake) {
      return const AccountSetupRepositoryImpl(LocalAccountSetupSource());
    }
    if (_remote(config)) {
      return AccountSetupRepositoryImpl(
        RemoteAccountSetupSource.connected(
          ref.watch(usersApiClientProvider(_bind(config))),
        ),
      );
    }
    return const AccountSetupRepositoryImpl(RemoteAccountSetupSource());
  }),
  socialSignInRepositoryProvider.overrideWith((ref) {
    if (_useFake && config.backendMode == BackendMode.fake) {
      return SocialSignInRepositoryImpl(
        FakeSocialSignInSource(
          FakeAuthEnvironment(
            scenario: () => ref.read(fakeAuthScenarioProvider),
          ),
        ),
      );
    }
    return const SocialSignInRepositoryImpl(RemoteSocialSignInSource());
  }),
];

bool _remote(AppConfig config) =>
    config.backendMode == BackendMode.remote && config.remoteApiBase.isNotEmpty;

UsersApiBind _bind(AppConfig config) =>
    UsersApiBind(config.remoteApiBase, config.remoteApiOrigin);

final class _DevelopmentPlayerSessionCheck implements PlayerSessionCheck {
  _DevelopmentPlayerSessionCheck(this.lifecycle);

  final DevSessionLifecycle lifecycle;
  Future<bool>? _activation;

  @override
  Future<bool> allowsHome() => _activation ??= lifecycle
      .activateSignIn()
      .whenComplete(() => _activation = null);

  @override
  Future<Result<String>?> publicName({AuthCancellation? cancellation}) async =>
      null;
}
