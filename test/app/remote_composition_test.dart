import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/auth_bindings.dart';
import 'package:mygame_p2e/app/config/app_config.dart';
import 'package:mygame_p2e/app/home_bindings.dart';
import 'package:mygame_p2e/app/platform/api_client_provider.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/app/platform/transports.dart';
import 'package:mygame_p2e/features/home/home_data.dart';
import 'package:mygame_p2e/features/notifications/notifications.dart';
import 'package:mygame_p2e/shared/balance/api_balance_repository.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/profile/api_profile_repository.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';

void main() {
  test('a remote build binds Home, wallet, profile and inbox to the API', () {
    const config = AppConfig(
      environment: AppEnvironment.stage,
      backendMode: BackendMode.remote,
      remoteApiBase: 'https://x.test/api/persons',
    );
    final container = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWithValue(config),
        ...authBindings(config),
        ...homeBindings(config),
        sessionCookieStoreProvider.overrideWithValue(
          MemorySessionCookieStore(),
        ),
      ],
    );
    addTearDown(container.dispose);
    expect(container.read(apiClientProvider), isNotNull);
    expect(
      container.read(homeFeedRepositoryProvider),
      isA<ApiHomeRepository>(),
    );
    expect(
      container.read(balanceRepositoryProvider),
      isA<ApiBalanceRepository>(),
    );
    expect(
      container.read(profileRepositoryProvider),
      isA<ApiProfileRepository>(),
    );
    expect(container.read(notificationRepositoryProvider), isNotNull);
  });
}
