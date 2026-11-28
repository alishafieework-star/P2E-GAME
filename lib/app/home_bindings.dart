import 'package:flutter_riverpod/flutter_riverpod.dart'
    show AsyncValueExtensions;
import 'package:share_plus/share_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart' show Override;

import '../core/storage/json_store.dart';
import '../core/time/clock.dart';
import '../features/games/games.dart';
import '../features/games/games_data.dart';
import '../features/missions/missions.dart';
import '../features/player_profile/player_profile.dart';
import '../features/player_profile/player_profile_data.dart';
import '../features/missions/missions_data.dart';
import '../features/shop/shop.dart';
import '../features/shop/shop_data.dart';
import '../features/tour/tour.dart';
import '../core/errors/app_failure.dart';
import '../shared/balance/balance.dart';
import '../shared/balance/fake_balance.dart';
import '../shared/profile/fake_profile.dart';
import '../shared/profile/profile.dart';
import '../shared/session/session.dart';
import 'config/app_config.dart';
import 'platform/game_details_store.dart';
import 'platform/dev_add_account.dart';
import 'platform/mission_launch_adapter.dart';
import 'platform/transports.dart';

/// Compile-time dead branch in remote builds: fake factories are removed.
const _useFake =
    String.fromEnvironment(
      'BACKEND_MODE',
      defaultValue:
          String.fromEnvironment('APP_ENV', defaultValue: 'dev') == 'dev'
          ? 'fake'
          : 'remote',
    ) ==
    'fake';

/// D-159: a dev build keeps the temporary Home catalog next to remote auth.
const _devCatalog =
    String.fromEnvironment('APP_ENV', defaultValue: 'dev') == 'dev';

/// Home read models. Fake data is in-process; sample artwork comes from the
/// development media origin and is never bundled (D-102).
List<Override> homeBindings(AppConfig config) {
  final store = openGameDetailsStore();
  if (_devCatalog) return _sampleHome(config, store);
  final fake = _useFake && config.backendMode == BackendMode.fake;
  return [
    _launchBinding(config, http: fake),
    gamesRepositoryProvider.overrideWith(
      (_) => _useFake && config.backendMode == BackendMode.fake
          ? FakeGamesRepository(Uri.parse(config.fakeMediaBase))
          : const RemoteGamesRepository(),
    ),
    ..._missions(
      config,
      http: _useFake && config.backendMode == BackendMode.fake,
    ),
    if (!(_useFake && config.backendMode == BackendMode.fake)) ...[
      questsRepositoryProvider.overrideWith(
        (_) => const RemoteQuestsRepository(),
      ),
      balanceRepositoryProvider.overrideWith(
        (_) => const RemoteBalanceRepository(),
      ),
    ],
    profileRepositoryProvider.overrideWith(
      (_) => fake
          ? const FakeProfileRepository()
          : const RemoteProfileRepository(),
    ),
    gameDetailsRepositoryProvider.overrideWith(
      (ref) => fake
          ? CachedGameDetailsRepository(
              source: HttpGameDetailsSource(
                transport: ref.read(jsonHttpTransportProvider),
                base: Uri.parse(config.fakeApiBase),
              ),
              store: store,
            )
          : const RemoteGameDetailsRepository(),
    ),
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

List<Override> _sampleHome(AppConfig config, JsonStore store) {
  final media = Uri.parse(config.fakeMediaBase);
  return [
    _launchBinding(config, http: true),
    gamesRepositoryProvider.overrideWith((_) => FakeGamesRepository(media)),
    ..._missions(config, http: true),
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
    gameDetailsRepositoryProvider.overrideWith(
      (ref) => CachedGameDetailsRepository(
        source: HttpGameDetailsSource(
          transport: ref.read(jsonHttpTransportProvider),
          base: Uri.parse(config.fakeApiBase),
        ),
        store: store,
      ),
    ),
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
    accountMenuGatewayProvider.overrideWith(
      (ref) => HttpAccountMenuGateway(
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
    if (_useFake && config.backendMode == BackendMode.fake)
      accountAdditionAvailableProvider.overrideWithValue(true),
    if (_useFake && config.backendMode == BackendMode.fake)
      addAccountSessionProvider.overrideWith((ref) {
        final session = DevAddAccount(
          Uri.parse(config.fakeApiBase),
          ref.watch(jsonHttpTransportProvider),
          () {
            ref.read(gamesAccountEpochProvider.notifier).advance();
            ref.read(profileSelectionProvider.notifier).clear();
            ref.invalidate(profileProvider);
            ref.invalidate(balanceProvider);
            ref.invalidate(accountMenuDataProvider);
            ref.invalidate(missionsRepositoryProvider);
            ref.invalidate(questsRepositoryProvider);
            ref.invalidate(shopRepositoryProvider);
          },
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
