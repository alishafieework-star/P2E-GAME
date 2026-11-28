import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart' show Override;
import 'package:mygame_p2e/app/config/app_config.dart';
import 'package:mygame_p2e/app/platform/dev_games_server.dart';
import 'package:mygame_p2e/app/platform/dev_game_reviews.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/app/startup/startup_controller.dart';
import 'package:mygame_p2e/core/time/clock.dart';
import 'package:mygame_p2e/features/auth/auth.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/games/games_data.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/shop/shop.dart';
import 'package:mygame_p2e/features/shop/shop_data.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/navigation/app_locations.dart';
import 'package:mygame_p2e/shared/platform/one_time_code.dart';
import 'package:mygame_p2e/shared/preferences/device_preferences.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:mygame_p2e/shared/session/session.dart';

import 'game_details_fixtures.dart';
import 'home_fixtures.dart';

class _PresetSplashGateController extends SplashGateController {
  _PresetSplashGateController(this._initial);
  final SplashGate _initial;

  @override
  SplashGate build() => _initial;
}

class _PresetSessionController extends SessionController {
  _PresetSessionController(this._initial);
  final SessionStatus _initial;

  @override
  SessionStatus build() => _initial;
}

class _PresetAuthFlow extends AuthFlow {
  _PresetAuthFlow(this._initial);
  final AuthFlowResult? _initial;

  @override
  AuthFlowResult? build() => _initial;
}

/// In-memory preferences repository so inspector scenarios never block on disk I/O.
final class HostDevicePreferences implements DevicePreferencesRepository {
  HostDevicePreferences(this.prefs);
  DevicePreferences prefs;

  @override
  Future<DevicePreferences> read() async => prefs;

  @override
  Future<void> save(DevicePreferences value) async {
    prefs = value;
  }
}

/// Stable product routes and in-process fixtures. This module is imported only
/// by the removable product host.
class ProductScenario {
  const ProductScenario({
    required this.id,
    required this.label,
    this.path,
    this.parentPath,
    this.revealKey,
    this.signedIn = false,
    this.fixtures = false,
    this.freezeStartup,
    this.flow,
    this.home,
    this.details,
    this.tourPending = false,
    this.askSms = false,
    this.rememberedRaw = '',
    this.rememberedLabel = '',
  });
  final String id, label;
  final String? path;
  final String? parentPath;
  final String? revealKey;
  final bool signedIn, fixtures;
  final StartupState? freezeStartup;
  final AuthFlowResult Function()? flow;
  final HomeFixture? home;
  final GameDetailsFixture? details;
  final bool tourPending, askSms;
  final String rememberedRaw, rememberedLabel;

  /// First scenario menu. States of one area share this id.
  String get sectionId {
    if (id == 'onboarding') return 'onboarding';
    if (id == 'fixtures.ds') return 'designSystem';
    if (id.startsWith('route.') || id.startsWith('startup.')) return 'startup';
    if (id.startsWith('auth.')) return 'auth';
    if (id == 'shell.home' || id.startsWith('home.')) return 'home';
    if (id.startsWith('account.')) return 'home';
    if (id == 'shell.mission' ||
        id == 'detail.quest' ||
        id.startsWith('mission.'))
      return 'missions';
    if (id == 'shell.games' || id == 'detail.game' || id.startsWith('game.')) {
      return 'games';
    }
    if (id == 'shell.leaderboard') return 'leaderboard';
    if (id == 'shell.shop' || id.startsWith('shop.')) return 'shop';
    if (id.startsWith('legal.')) return 'legal';
    throw StateError('No scenario section for $id');
  }

  StartupState get targetStartupState {
    if (freezeStartup != null) return freezeStartup!;
    if (signedIn) return StartupState.ready;
    if (path == '/entry/onboarding') return StartupState.onboarding;
    return StartupState.entry;
  }

  List<Override> overrides(AppConfig config) {
    final rows = <Override>[
      startupControllerProvider.overrideWithValue(targetStartupState),
      if (freezeStartup != StartupState.initializing)
        splashGateProvider.overrideWith(
          () => _PresetSplashGateController(SplashGate.collapsed),
        ),
      sessionControllerProvider.overrideWith(
        () => _PresetSessionController(
          signedIn ? SessionStatus.signedIn : SessionStatus.signedOut,
        ),
      ),
      if (flow != null)
        authFlowProvider.overrideWith(() => _PresetAuthFlow(flow!())),
      devicePreferencesRepositoryProvider.overrideWithValue(
        HostDevicePreferences(
          DevicePreferences(
            onboardingSeen: path != '/entry/onboarding',
            homeTourPending: tourPending,
            notificationsAsked: true,
            smsAccessAsked: !askSms,
            rememberedRaw: rememberedRaw,
            rememberedLabel: rememberedLabel,
          ),
        ),
      ),
      if (askSms)
        oneTimeCodeAccessProvider.overrideWithValue(const _ClosedSmsAccess()),
    ];
    final fixture = home;
    if (fixture == null) return rows;
    final reviewDetails = id == 'game.catalog-reviews' || id == 'game.about'
        ? _HostReviewDetails()
        : null;
    final now = DateTime.utc(2026, 10, 24, 12);
    final media = Uri.parse(
      fixture == HomeFixture.brokenMedia
          ? 'http://127.0.0.1:9/'
          : config.fakeMediaBase,
    );
    rows.addAll([
      clockProvider.overrideWith((ref) => _FixedClock(now)),
      secondTickerProvider.overrideWith((ref) => Stream<DateTime>.value(now)),
      gamesRepositoryProvider.overrideWithValue(gamesFor(fixture, media)),
      gamesCatalogRepositoryProvider.overrideWithValue(
        _HostGamesCatalog(media),
      ),
      gameLeaderboardRepositoryProvider.overrideWithValue(
        const _HostGameLeaderboard(),
      ),
      gamePlayProgressRepositoryProvider.overrideWithValue(
        const _HostGamePlayProgress(),
      ),
      if (id == 'game.installed-progress')
        androidInstallsProvider.overrideWith(_HostInstalledGame.new),
      if (id == 'game.campaign')
        missionsRepositoryProvider.overrideWithValue(
          HttpMissionsRepository(
            transport: _HostCampaignTransport(media.toString()),
            base: Uri.parse(config.fakeApiBase),
          ),
        ),
      gamesAccountRequestProvider.overrideWithValue((
        group, {
        id,
        enabled,
      }) async {
        return switch (group) {
          'search-history' => {'8 Ball Pool', 'Clash Royale', 'Chess'},
          _ => <String>{},
        };
      }),
      questsRepositoryProvider.overrideWithValue(
        questsFor(fixture, media, now),
      ),
      balanceRepositoryProvider.overrideWithValue(balanceFor(fixture)),
      profileRepositoryProvider.overrideWithValue(profileFor(fixture)),
      gameDetailsRepositoryProvider.overrideWithValue(
        reviewDetails ??
            HostGameDetailsRepository(
              details ?? GameDetailsFixture.success,
              mediaBase: media.toString(),
            ),
      ),
      if (reviewDetails != null && id == 'game.catalog-reviews')
        gameReviewSubmitProvider.overrideWithValue(reviewDetails.submit),
      gameBookmarkStoreProvider.overrideWithValue(HostBookmarks()),
      shopRepositoryProvider.overrideWithValue(const FakeShopRepository()),
    ]);
    return rows;
  }
}

final class _HostGamesCatalog implements GamesCatalogRepository {
  const _HostGamesCatalog(this.media);
  final Uri media;

  @override
  Future<GamesCatalog> load(String language) async {
    final raw = await buildDevGamesCatalog(
      (asset) async {
        try {
          return await rootBundle.loadString('packages/mygame_p2e/$asset');
        } on FlutterError {
          return null;
        }
      },
      media.toString().replaceFirst(RegExp(r'/+$'), ''),
      language,
    );
    return decodeGamesCatalog(jsonDecode(raw) as Map<String, dynamic>);
  }
}

final class _HostGameLeaderboard implements GameLeaderboardRepository {
  const _HostGameLeaderboard();

  @override
  Future<GameLeaderboard> load({
    required String gameId,
    required String filter,
    required String language,
  }) async {
    final raw = await buildDevGameLeaderboard(
      (asset) async {
        try {
          return await rootBundle.loadString('packages/mygame_p2e/$asset');
        } on FlutterError {
          return null;
        }
      },
      gameId: gameId,
      filter: filter,
      language: language,
    );
    return decodeGameLeaderboard(raw, expectedFilter: filter);
  }
}

final class _HostCampaignTransport implements JsonHttpTransport {
  _HostCampaignTransport(this.mediaBase);

  static var _instance = 0;
  final String mediaBase;
  final String _account = 'inspector-campaign-${++_instance}';

  @override
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function() abort)? attachAbort,
  }) async {
    final result = await DevMissionsApi.handle(
      MissionsApiRequest(
        method: method.name.toUpperCase(),
        path: uri.path,
        query: uri.queryParameters,
        headers: headers,
        body: body is String
            ? body
            : body == null
            ? ''
            : jsonEncode(body),
        mediaBase: mediaBase,
        accountKey: _account,
      ),
    );
    return JsonHttpResponse(status: result.status, body: result.body);
  }
}

final class _HostGamePlayProgress implements GamePlayProgressRepository {
  const _HostGamePlayProgress();

  @override
  Future<GamePlayProgress?> load({
    required String gameId,
    required String language,
  }) async => decodeGamePlayProgress(
    buildDevGamePlayProgress(gameId, language),
    gameId: gameId,
  );
}

final class _HostReviewDetails implements GameDetailsRepository {
  final _reviews = DevGameReviews();

  Future<void> submit({
    required String gameId,
    required int rating,
    required String text,
  }) async {
    if (!_reviews.submit(
      gameId: gameId,
      account: 'inspector',
      username: 'inspector_player',
      payload: {'rating': rating, 'text': text},
      now: DateTime.utc(2026, 11, 25),
    )) {
      throw const BusinessFailure('games_review_submit_failed');
    }
  }

  @override
  Future<void> clear() async {}

  @override
  Future<Result<GameDetailsSnapshot>> details(
    String id, {
    required String languageCode,
  }) async {
    final raw = await rootBundle.loadString(
      'packages/mygame_p2e/tool/fake_backend/fixtures/games/$id.json',
    );
    final body = _reviews
        .mergeDetails(id, raw)
        .replaceAll('{{media}}', 'http://127.0.0.1:8788');
    return Success(
      GameDetailsSnapshot(details: parseGameDetails(body), offline: false),
    );
  }
}

final class _HostInstalledGame extends AndroidInstalls {
  @override
  Map<String, AndroidInstallView> build() => const {
    'clash_of_clans': AndroidInstallView(phase: AndroidInstallPhase.installed),
  };
}

final class _FixedClock implements Clock {
  const _FixedClock(this.value);
  final DateTime value;
  @override
  DateTime now() => value;
}

final productScenarios = <ProductScenario>[
  // 1. Startup & Onboarding
  const ProductScenario(
    id: 'route.startup',
    label: '[Startup] Initializing Blank',
    path: '/startup',
    freezeStartup: StartupState.initializing,
  ),
  const ProductScenario(
    id: 'startup.session',
    label: '[Startup] Session Check',
    path: '/startup',
    freezeStartup: StartupState.sessionCheck,
  ),
  const ProductScenario(
    id: 'onboarding',
    label: '[Onboarding] Welcome & Leaderboard',
    path: '/entry/onboarding',
  ),

  // 2. Complete Auth Journey
  const ProductScenario(
    id: 'auth.entry',
    label: '[Auth] 01 - Entry (Identifier)',
    path: '/entry',
  ),
  const ProductScenario(
    id: 'auth.entry.continue-as',
    label: '[Auth] 01b - Continue as',
    path: '/entry',
    rememberedRaw: '09121234567',
    rememberedLabel: '0912 123 4567',
  ),
  ProductScenario(
    id: 'auth.otp',
    label: '[Auth] 02 - Phone OTP (6 digits)',
    path: '/entry/otp',
    flow: _otpFlow,
  ),
  ProductScenario(
    id: 'auth.otp.player',
    label: '[Auth] 02b - Player SMS (letter + 5 digits)',
    path: '/entry/otp',
    flow: _playerLoginFlow,
  ),
  ProductScenario(
    id: 'auth.otp.sms-access',
    label: '[Auth] 02c - SMS access sheet',
    path: '/entry/otp',
    askSms: true,
    flow: _playerLoginFlow,
  ),
  ProductScenario(
    id: 'auth.verify.phone',
    label: '[Auth] 02d - Registration verify (phone)',
    path: '/entry/verify',
    flow: _phoneVerifyFlow,
  ),
  ProductScenario(
    id: 'auth.verify.email',
    label: '[Auth] 02e - Registration verify (email)',
    path: '/entry/verify',
    flow: _emailVerifyFlow,
  ),
  ProductScenario(
    id: 'auth.password',
    label: '[Auth] 03 - Email password',
    path: '/entry/password',
    flow: () =>
        EmailFlowResult(_fixtureEmail(), EmailAccountStatus.registered, false),
  ),
  ProductScenario(
    id: 'auth.password.phone',
    label: '[Auth] 03b - Phone password',
    path: '/entry/password',
    flow: () => PhonePasswordFlowResult(_fixturePhone(), '09121234567', false),
  ),
  ProductScenario(
    id: 'auth.create-password',
    label: '[Auth] 04 - Create password (email)',
    path: '/entry/create-password',
    flow: () => EmailNewPasswordResult(_fixtureEmail(), false),
  ),
  ProductScenario(
    id: 'auth.create-password.phone',
    label: '[Auth] 04b - Create password (phone)',
    path: '/entry/create-password',
    flow: () => PhoneNewPasswordResult(_fixturePhone(), false),
  ),
  ProductScenario(
    id: 'auth.forgot-password',
    label: '[Auth] 05 - Email reset code',
    path: '/entry/forgot-password',
    flow: () => EmailResetFlowResult(_fixtureEmail(), _challenge(), false),
  ),
  ProductScenario(
    id: 'auth.forgot.phone',
    label: '[Auth] 05b - Phone reset code',
    path: '/entry/forgot-password',
    flow: () => PhoneResetFlowResult(
      _fixturePhone(),
      '09121234567',
      _playerChallenge(),
      false,
    ),
  ),
  ProductScenario(
    id: 'auth.username',
    label: '[Auth] 06 - Choose Username',
    path: '/entry/username',
    flow: () => AccountJourney(AuthStep.username, email: _fixtureEmail()),
  ),
  ProductScenario(
    id: 'auth.avatar',
    label: '[Auth] 07 - Select Avatar & Theme',
    path: '/entry/avatar',
    flow: () => AccountJourney(
      AuthStep.avatar,
      email: _fixtureEmail(),
      username: 'gamer_pro',
    ),
  ),
  ProductScenario(
    id: 'auth.notifications',
    label: '[Auth] 08 - Push Notifications',
    path: '/entry/notifications',
    flow: () => AccountJourney(
      AuthStep.notifications,
      email: _fixtureEmail(),
      username: 'gamer_pro',
      avatarCharacter: 1,
      avatarReady: true,
    ),
  ),
  ProductScenario(
    id: 'auth.all-set',
    label: '[Auth] 09 - All Set (Celebration Confetti)',
    path: '/entry/all-set',
    flow: () => AccountJourney(
      AuthStep.allSet,
      email: _fixtureEmail(),
      username: 'gamer_pro',
      avatarCharacter: 1,
      avatarReady: true,
      notificationsOn: true,
    ),
  ),
  ProductScenario(
    id: 'auth.welcome-back',
    label: '[Auth] 10 - Welcome Back (Returning Player)',
    path: '/entry/welcome-back',
    flow: () => AccountJourney(
      AuthStep.welcomeBack,
      email: _fixtureEmail(),
      username: 'gamer_pro',
      avatarCharacter: 1,
      avatarReady: true,
    ),
  ),

  // 3. Main App Shell (Tabs)
  _home(
    'shell.home',
    '[Home] Default (2D Parallax Hero)',
    AppLocations.home,
    HomeFixture.success,
  ),
  _home(
    'home.tour',
    '[Home] First-run tour',
    AppLocations.home,
    HomeFixture.success,
    tourPending: true,
  ),
  _home(
    'home.loading',
    '[Home] Loading Skeletons',
    AppLocations.home,
    HomeFixture.loading,
  ),
  _home(
    'home.empty',
    '[Home] Empty Shelves',
    AppLocations.home,
    HomeFixture.empty,
  ),
  _home(
    'home.error',
    '[Home] Error & Retry Section',
    AppLocations.home,
    HomeFixture.error,
  ),
  _home(
    'home.offline',
    '[Home] Offline Cached Content',
    AppLocations.home,
    HomeFixture.offline,
  ),
  _home(
    'home.long-content',
    '[Home] Long Content Scroll',
    AppLocations.home,
    HomeFixture.long,
  ),
  _home(
    'home.broken-media',
    '[Home] Broken Media Fallback',
    AppLocations.home,
    HomeFixture.brokenMedia,
  ),
  _home(
    'home.quest-expired',
    '[Home] Expired Quest Marker',
    AppLocations.home,
    HomeFixture.expiredQuest,
  ),
  ProductScenario(
    id: 'shell.mission',
    label: '[Missions] Tab',
    path: AppLocations.missions,
    signedIn: true,
  ),
  ProductScenario(
    id: 'mission.ready',
    label: '[Missions] Ready',
    path: AppLocations.missionReady,
    signedIn: true,
  ),
  ProductScenario(
    id: 'mission.waiting',
    label: '[Missions] Waiting',
    path: AppLocations.missionWaiting,
    signedIn: true,
  ),
  ProductScenario(
    id: 'mission.games',
    label: '[Missions] Games',
    path: AppLocations.missionGames,
    signedIn: true,
  ),
  ProductScenario(
    id: 'mission.apps',
    label: '[Missions] Apps',
    path: AppLocations.missionApps,
    signedIn: true,
  ),
  ProductScenario(
    id: 'mission.app-detail',
    label: '[Missions] App Detail',
    path: AppLocations.missionApp('app-fitsteps'),
    signedIn: true,
  ),
  ProductScenario(
    id: 'mission.qa',
    label: '[Missions] Qa',
    path: AppLocations.missionQa,
    signedIn: true,
  ),
  ProductScenario(
    id: 'mission.qa-detail',
    label: '[Missions] Qa Detail',
    path: AppLocations.missionQaItem('qa-full'),
    signedIn: true,
  ),
  ProductScenario(
    id: 'mission.surveys',
    label: '[Missions] Surveys',
    path: AppLocations.missionSurveys,
    signedIn: true,
  ),
  ProductScenario(
    id: 'mission.survey-intro',
    label: '[Missions] Survey Intro',
    path: AppLocations.missionSurveyIntro('survey-short'),
    signedIn: true,
  ),
  ProductScenario(
    id: 'mission.platform',
    label: '[Missions] Platform',
    path: AppLocations.missionPlatform,
    signedIn: true,
  ),
  ProductScenario(
    id: 'mission.campaign',
    label: '[Missions] Campaign',
    path: AppLocations.campaign('campaign-1'),
    signedIn: true,
  ),
  ProductScenario(
    id: 'mission.quest',
    label: '[Missions] Quest',
    path: AppLocations.quest('railway_canyon'),
    signedIn: true,
  ),
  ProductScenario(
    id: 'mission.profile',
    label: '[Missions] Profile',
    path: AppLocations.profile,
    signedIn: true,
  ),
  const ProductScenario(
    id: 'home.account',
    label: '[Home] Account menu',
    path: AppLocations.accountMenu,
    signedIn: true,
  ),
  for (final destination in AccountDestination.values)
    ProductScenario(
      id: destination == AccountDestination.profile
          ? 'account.you'
          : 'account.${destination.slug}',
      label: switch (destination) {
        AccountDestination.edit => '[Account] Edit profile',
        AccountDestination.plus => '[Account] My Game Plus',
        AccountDestination.wallet => '[Account] Wallet',
        AccountDestination.games => '[Account] My games',
        AccountDestination.invite => '[Account] Invite friends',
        AccountDestination.settings => '[Account] Settings',
        AccountDestination.help => '[Account] Help & support',
        AccountDestination.switchAccount => '[Account] Switch account',
        AccountDestination.signout => '[Account] Sign out',
        AccountDestination.profile => '[Account] Your profile',
        AccountDestination.achievements => '[Account] Achievements',
        AccountDestination.topUp => '[Account] Wallet · Top Up',
        AccountDestination.security => '[Account] Password & security',
        AccountDestination.changePassword => '[Account] Change password',
        AccountDestination.otherDevices => '[Account] Sign out other devices',
        AccountDestination.linked => '[Account] Linked accounts',
        AccountDestination.responsible => '[Account] Responsible play',
        AccountDestination.takeBreak => '[Account] Take a break',
        AccountDestination.deleteAccount => '[Account] Delete account',
        AccountDestination.supportChat => '[Account] Support chat',
        AccountDestination.addAccount => '[Account] Add another account',
      },
      path: destination == AccountDestination.profile
          ? AppLocations.profile
          : AppLocations.accountDestination(destination.slug),
      parentPath: switch (destination) {
        AccountDestination.topUp => AppLocations.accountDestination(
          AccountDestination.wallet.slug,
        ),
        AccountDestination.changePassword || AccountDestination.otherDevices =>
          AppLocations.accountDestination(AccountDestination.security.slug),
        AccountDestination.takeBreak => AppLocations.accountDestination(
          AccountDestination.responsible.slug,
        ),
        AccountDestination.deleteAccount => AppLocations.accountDestination(
          AccountDestination.settings.slug,
        ),
        _ => destination.sheet ? AppLocations.accountMenu : null,
      },
      signedIn: true,
    ),
  const ProductScenario(
    id: 'account.you-achievements',
    label: '[Account] Your profile · Achievements section',
    path: AppLocations.profile,
    revealKey: 'profile.achievements.open',
    signedIn: true,
  ),
  ProductScenario(
    id: 'account.invite-ambassador',
    label: '[Account] Invite friends · Ambassador',
    path: AppLocations.accountDestination(AccountDestination.invite.slug),
    revealKey: 'account.invite.ambassador-section',
    signedIn: true,
  ),
  ProductScenario(
    id: 'account.wallet-activity',
    label: '[Account] Wallet · Recent activity',
    path: AppLocations.accountDestination(AccountDestination.wallet.slug),
    revealKey: 'account.wallet.activity-section',
    signedIn: true,
  ),
  ProductScenario(
    id: 'account.edit-save',
    label: '[Account] Edit profile · Save changes',
    path: AppLocations.accountDestination(AccountDestination.edit.slug),
    revealKey: 'account.edit.save-anchor',
    signedIn: true,
  ),
  ProductScenario(
    id: 'account.settings-bottom',
    label: '[Account] Settings · Account',
    path: AppLocations.accountDestination(AccountDestination.settings.slug),
    revealKey: 'account.settings.account-section',
    signedIn: true,
  ),
  _home('shell.games', '[Games] Tab', AppLocations.games, HomeFixture.success),
  _home(
    'game.bookmarks',
    '[Games] Bookmarks',
    AppLocations.gamesBookmarks,
    HomeFixture.success,
  ),
  _home(
    'game.search',
    '[Games] Search',
    AppLocations.gamesSearch,
    HomeFixture.success,
  ),
  _home(
    'game.downloads',
    '[Games] Downloads',
    AppLocations.gamesDownloads,
    HomeFixture.success,
  ),
  _home(
    'game.about',
    '[Games] About This Game',
    '${AppLocations.gameOn(AppLocations.games, 'clash_of_clans')}/about',
    HomeFixture.success,
  ),
  _home(
    'game.catalog-reviews',
    '[Games] Ratings & Reviews',
    AppLocations.reviewsOn(AppLocations.games, 'clash_of_clans'),
    HomeFixture.success,
  ),
  _home(
    'game.missions',
    '[Games] Missions for a game',
    '${AppLocations.gameOn(AppLocations.games, 'clash_royal')}/missions',
    HomeFixture.success,
  ),
  _home(
    'game.leaderboard',
    '[Games] Leaderboard and Your Position',
    '${AppLocations.gameOn(AppLocations.games, 'clash_of_clans')}/leaderboard',
    HomeFixture.success,
  ),
  ProductScenario(
    id: 'game.installed-progress',
    label: '[Games] Installed progress and Play Level',
    path: AppLocations.gameOn(AppLocations.games, 'clash_of_clans'),
    signedIn: true,
    home: HomeFixture.success,
    details: GameDetailsFixture.success,
  ),
  ProductScenario(
    id: 'game.campaign',
    label: '[Games] Campaign from Game Details',
    path: AppLocations.campaign('campaign-1'),
    parentPath: AppLocations.gameOn(AppLocations.games, 'clash_of_clans'),
    signedIn: true,
    home: HomeFixture.success,
    details: GameDetailsFixture.success,
  ),
  _home(
    'game.charts',
    '[Games] Top Charts',
    AppLocations.gamesCharts,
    HomeFixture.success,
  ),
  _home(
    'game.studio',
    '[Games] Studio',
    AppLocations.studioOn(AppLocations.games, 'supercell'),
    HomeFixture.success,
  ),
  _home(
    'game.reel',
    '[Games] Reel',
    AppLocations.gamesReel('sifu_combo'),
    HomeFixture.success,
  ),
  _home(
    'shell.leaderboard',
    '[Leaderboard] Tab',
    AppLocations.leaderboard,
    HomeFixture.success,
  ),
  _home('shell.shop', '[Shop] Tab', AppLocations.shop, HomeFixture.success),
  _home(
    'shop.coins',
    '[Shop] Coin Packs',
    AppLocations.shopCoins,
    HomeFixture.success,
  ),
  _home(
    'shop.packages',
    '[Shop] MCI Packages',
    AppLocations.shopPackages,
    HomeFixture.success,
  ),
  _home(
    'shop.internet',
    '[Shop] Internet Packages',
    AppLocations.shopInternet,
    HomeFixture.success,
  ),
  _home(
    'shop.history',
    '[Shop] History',
    AppLocations.shopHistory,
    HomeFixture.success,
  ),
  _home(
    'shop.buy',
    '[Shop] Buy Coins',
    AppLocations.shopBuy(0),
    HomeFixture.success,
  ),
  _home(
    'detail.game',
    '[Game Details] Sample',
    AppLocations.game('sample'),
    HomeFixture.success,
  ),
  _home(
    'detail.quest',
    '[Quest Details] Sample',
    AppLocations.quest('sample'),
    HomeFixture.success,
  ),

  // 4. Game Details Variants & Reviews
  _game(
    'game.success',
    '[Game Details] Success (Clash of Clans)',
    GameDetailsFixture.success,
  ),
  _game(
    'game.loading',
    '[Game Details] Loading State',
    GameDetailsFixture.loading,
  ),
  _game('game.error', '[Game Details] Error State', GameDetailsFixture.error),
  _game(
    'game.offline',
    '[Game Details] Offline Cache',
    GameDetailsFixture.offline,
  ),
  _game(
    'game.not-found',
    '[Game Details] Not Found',
    GameDetailsFixture.notFound,
  ),
  _game(
    'game.minimal',
    '[Game Details] Minimal Info',
    GameDetailsFixture.minimal,
  ),
  ProductScenario(
    id: 'game.reviews',
    label: '[Game Details] Reviews & Ratings',
    path: '${AppLocations.gameOn(AppLocations.home, 'clash_of_clans')}/reviews',
    signedIn: true,
    home: HomeFixture.success,
    details: GameDetailsFixture.success,
  ),
  _home(
    'game.detail-studio',
    '[Game Details] Studio',
    AppLocations.studioOn(AppLocations.home, 'sample'),
    HomeFixture.success,
  ),

  // 5. In-App Legal Reader
  const ProductScenario(
    id: 'legal.terms',
    label: '[Legal] Terms of Service',
    path: '/legal/terms',
  ),
  const ProductScenario(
    id: 'legal.privacy',
    label: '[Legal] Privacy Policy',
    path: '/legal/privacy',
  ),

  // 6. Design System Fixtures
  const ProductScenario(
    id: 'fixtures.ds',
    label: '[DS] Component Fixtures',
    fixtures: true,
  ),
];

ProductScenario productScenarioById(String id) =>
    productScenarios.firstWhere((scenario) => scenario.id == id);

ProductScenario _game(String id, String label, GameDetailsFixture details) =>
    ProductScenario(
      id: id,
      label: label,
      path: AppLocations.gameOn(AppLocations.home, 'clash_of_clans'),
      signedIn: true,
      home: HomeFixture.success,
      details: details,
    );

ProductScenario _home(
  String id,
  String label,
  String path,
  HomeFixture fixture, {
  bool tourPending = false,
}) => ProductScenario(
  id: id,
  label: label,
  path: path,
  signedIn: true,
  home: fixture,
  tourPending: tourPending,
);

/// Mounts [scenario] on an already-built product container.
Future<void> seedProductScenario(
  ProviderContainer container,
  ProductScenario scenario,
) async {
  if (scenario.fixtures) return;

  container
      .read(sessionControllerProvider.notifier)
      .update(
        scenario.signedIn ? SessionStatus.signedIn : SessionStatus.signedOut,
      );
  if (scenario.flow != null) {
    container.read(authFlowProvider.notifier).accept(scenario.flow!());
  } else if (!scenario.signedIn) {
    container.read(authFlowProvider.notifier).clear();
  }

  await Future<void>.delayed(Duration.zero);
  final path = scenario.path;
  if (path != null) {
    final router = container.read(appRouterProvider);
    if (scenario.parentPath case final parent?) {
      router.go(parent);
      await Future<void>.delayed(Duration.zero);
      unawaited(router.push<void>(path));
    } else {
      router.go(path);
    }
  }
  await Future<void>.delayed(Duration.zero);
  // #region agent log
  _scenarioLog('A', 'scenario seeded', {
    'id': scenario.id,
    'section': scenario.sectionId,
    'wanted': path,
    'actual': container.read(appRouterProvider).state.uri.path,
    'startup': container.read(startupControllerProvider).name,
    'splash': container.read(splashGateProvider).name,
    'home': scenario.home?.name,
    'freeze': scenario.freezeStartup?.name,
  });
  if (scenario.home != null || scenario.sectionId == 'home') {
    unawaited(_logHomeFeed(container, scenario.id));
  }
  // #endregion
}

const fixtureEmailLiteral = 'fixture.player@example.com';

Email _fixtureEmail() {
  final identifier = IdentifierClassifier.classify(fixtureEmailLiteral);
  if (identifier is! Email) throw StateError('Fixture email was rejected');
  return identifier;
}

OtpChallenge _challenge() => OtpChallenge(
  challengeId: 'fixture-challenge',
  codeLength: 6,
  resendAfter: Duration.zero,
  expiresAt: DateTime.utc(2026, 10, 26),
  maskedDestination: 'masked',
);

AuthFlowResult _otpFlow() =>
    PhoneFlowResult(_challenge(), '09121234567', false);

Phone _fixturePhone() {
  final identifier = IdentifierClassifier.classify('09121234567');
  if (identifier is! Phone) throw StateError('Fixture phone was rejected');
  return identifier;
}

/// Live player SMS shape: one letter, a dash, then five digits (D-156).
OtpChallenge _playerChallenge() => OtpChallenge(
  challengeId: 'fixture-player-challenge',
  codeLength: 5,
  codePrefix: 'P-',
  resendAfter: Duration.zero,
  expiresAt: DateTime.utc(2026, 10, 26),
  maskedDestination: '0912***4567',
);

AuthFlowResult _playerLoginFlow() =>
    PhoneFlowResult(_playerChallenge(), '09121234567', false);

AuthFlowResult _phoneVerifyFlow() => PhoneFlowResult(
  _playerChallenge(),
  '09121234567',
  false,
  registration: true,
);

AuthFlowResult _emailVerifyFlow() =>
    EmailVerifyFlowResult(_fixtureEmail(), _challenge(), false);

void _scenarioLog(
  String hypothesisId,
  String message,
  Map<String, Object?> data,
) {
  // #region agent log
  try {
    File(r'd:\projects\My-Game\.cursor\debug-e2ebb3.log').writeAsStringSync(
      '${jsonEncode({'sessionId': 'e2ebb3', 'runId': 'pre-fix', 'hypothesisId': hypothesisId, 'location': 'product_scenarios.dart', 'message': message, 'data': data, 'timestamp': DateTime.now().millisecondsSinceEpoch})}\n',
      mode: FileMode.append,
    );
  } catch (_) {}
  // #endregion
}

Future<void> _logHomeFeed(ProviderContainer container, String id) async {
  // #region agent log
  try {
    final repo = container.read(gamesRepositoryProvider);
    final result = await repo.homeFeed().timeout(const Duration(seconds: 2));
    final payload = switch (result) {
      Success(:final value) => {
        'ok': true,
        'hero': value.hero != null,
        'shelves': value.shelves.length,
        'games': value.shelves.fold<int>(
          0,
          (count, shelf) => count + shelf.games.length,
        ),
      },
      Failure(:final error) => {
        'ok': false,
        'error': error.runtimeType.toString(),
      },
    };
    _scenarioLog('D', 'home feed', {
      'id': id,
      'repo': repo.runtimeType.toString(),
      ...payload,
    });
  } catch (error) {
    _scenarioLog('D', 'home feed failed', {
      'id': id,
      'error': error.runtimeType.toString(),
    });
  }
  // #endregion
}

final class _ClosedSmsAccess implements OneTimeCodeAccess {
  const _ClosedSmsAccess();

  @override
  Future<bool> granted() async => false;

  @override
  Future<bool> request() async => false;
}
