import '../shell/shop_mission_branch_motion.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show Consumer;
import 'package:go_router/go_router.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../features/auth/auth.dart';
import '../../features/legal/legal.dart';
import '../../features/onboarding/onboarding.dart';
import '../../features/games/games.dart';
import '../../features/tour/tour.dart';
import '../../features/home/home.dart';
import '../../features/missions/missions.dart';
import '../../features/help_center/help_center.dart';
import '../../features/notifications/notifications.dart';
import '../../features/player_profile/player_profile.dart';
import '../../features/shop/shop.dart';
import '../../shared/platform/secure_screen.dart';
import '../../shared/navigation/app_locations.dart';
import '../../shared/navigation/push_once.dart';
import '../platform/app_navigator.dart';
import '../shell/app_shell.dart';
import '../shell/shell_placeholders.dart';
import '../startup/registration_resume.dart';
import '../startup/startup_controller.dart';
import 'auth_transition.dart';
import 'account_transition.dart';
import 'onboarding_transition.dart';
import 'game_detail_transition.dart';
import 'game_missions_destination.dart';
import 'games_tour_destination.dart';
import 'mission_tour_destination.dart';
import 'shop_transition.dart';

import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';
part 'app_router.g.dart';

Page<void> _accountOriginPage(GoRouterState state, Widget child) =>
    state.extra == RouteOrigin.account
    ? AccountContentPage(key: state.pageKey, child: child)
    : ShopTransitionPage(key: state.pageKey, child: child);

Widget _buildProfileGame(RecentProfileGame game) => GameCompactCard(
  elementId: 'profile.recently-played.game:${game.id}',
  appearance: GameCompactCardAppearance.detailed,
  image: game.image,
  name: game.title,
  creator: game.creator,
  rating: game.rating,
  ratingLabel: game.ratingLabel,
  rewardAmount: game.reward,
  rewardUnit: game.rewardUnit,
  rewardOverlay: game.rewardOverlay,
  onPressed: game.open,
);

@riverpod
GoRouter appRouter(Ref ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'app.root');
  AppNavigator.root = rootNavigatorKey;
  final gate = ValueNotifier(0);
  ref.listen(startupControllerProvider, (_, _) => gate.value++);
  ref.listen(registrationResumeLockProvider, (_, _) => gate.value++);
  ref.listen(accountDeletionCompletionProvider, (_, _) => gate.value++);
  ref.listen(accountDeletionControllerProvider, (_, _) => gate.value++);
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/startup',
    refreshListenable: gate,
    onEnter: (_, current, _, _) {
      final completion = ref.read(accountDeletionCompletionProvider);
      if (ref.read(startupControllerProvider) == StartupState.ready &&
          !completion.confirmed &&
          (completion.status == DeletionCompletionStatus.confirming ||
              completion.uncertain) &&
          current.topRoute?.path == AccountDeletionLocations.code) {
        // D-319: stop rather than redirect the already-mounted Code route.
        // Refresh/deep-link requests must not rebuild its native editor or
        // discard its immutable request while the server result is unknown.
        return const Block.stop();
      }
      return const Allow();
    },
    redirect: (_, state) {
      final phase = ref.read(startupControllerProvider);
      // D-319: an actual server ACK owns the result even as its own teardown
      // changes signed-in state. No cached flag bypasses startup recovery.
      if (phase == StartupState.ready || phase == StartupState.entry) {
        final completion = ref.read(accountDeletionCompletionProvider);
        // Imperative pushes keep the base URI in top-level refresh state.
        // Match the visible leaf so confirming does not replace/recreate Code
        // and discard the live editor while its actual request is in flight.
        final path = state.topRoute?.path ?? state.uri.path;
        if (completion.confirmed) {
          return path == AccountDeletionLocations.deleted
              ? null
              : AccountDeletionLocations.deleted;
        }
        if (completion.status == DeletionCompletionStatus.confirming ||
            completion.uncertain) {
          return path == AccountDeletionLocations.code
              ? null
              : AccountDeletionLocations.code;
        }
        if (path == AccountDeletionLocations.deleted) {
          return phase == StartupState.ready
              ? AccountDeletionLocations.settings
              : '/entry';
        }
        final draft = ref.read(accountDeletionControllerProvider);
        if (path == AccountDeletionLocations.reason && draft.options == null) {
          return AccountDeletionLocations.settings;
        }
        if (path == AccountDeletionLocations.confirm && draft.reason == null) {
          return AccountDeletionLocations.settings;
        }
        if (path == AccountDeletionLocations.code && draft.challenge == null) {
          return AccountDeletionLocations.settings;
        }
      }
      if (state.uri.path.startsWith('/legal')) return null;
      if (phase == StartupState.entry && state.uri.path.startsWith('/entry/')) {
        final flow = ref.read(authFlowProvider);
        if (flow == null) return '/entry';
        final required = authStepPath(flow.step);
        return state.uri.path == required ? null : required;
      }
      final path = state.uri.path;
      final location = switch (phase) {
        StartupState.initializing ||
        StartupState.sessionCheck ||
        StartupState.recoveryFailure => '/startup',
        StartupState.onboarding => '/entry/onboarding',
        StartupState.entry => _entryLocation(ref, path),
        // A signed-in session may visit any product location.
        StartupState.ready =>
          path == '/' ||
                  path == '/startup' ||
                  path == '/entry' ||
                  path.startsWith('/entry/')
              ? AppLocations.home
              : path,
      };
      return path == location ? null : location;
    },
    routes: [
      GoRoute(
        path: '/entry',
        pageBuilder: (_, state) => AuthTransitionPage(
          key: state.pageKey,
          child: const UiIdentityScope(
            routeName: 'auth.entry',
            child: AuthEntryScreen(),
          ),
        ),
        routes: [
          GoRoute(
            path: 'onboarding',
            pageBuilder: (_, state) => OnboardingTransitionPage(
              key: state.pageKey,
              child: const UiIdentityScope(
                routeName: 'onboarding',
                child: OnboardingScreen(),
              ),
            ),
          ),
          GoRoute(
            path: 'verify',
            pageBuilder: (_, state) => AuthTransitionPage(
              key: state.pageKey,
              child: const UiIdentityScope(
                routeName: 'auth.verify',
                child: SecureScreen(child: AuthOtpScreen()),
              ),
            ),
          ),
          GoRoute(
            path: 'username',
            pageBuilder: (_, state) => AuthTransitionPage(
              key: state.pageKey,
              child: const UiIdentityScope(
                routeName: 'auth.username',
                child: UsernameScreen(),
              ),
            ),
          ),
          GoRoute(
            path: 'avatar',
            pageBuilder: (_, state) => AuthTransitionPage(
              key: state.pageKey,
              child: const UiIdentityScope(
                routeName: 'auth.avatar',
                child: AvatarScreen(),
              ),
            ),
          ),
          GoRoute(
            path: 'notifications',
            pageBuilder: (_, state) => AuthTransitionPage(
              key: state.pageKey,
              child: const UiIdentityScope(
                routeName: 'auth.notifications',
                child: NotificationsScreen(),
              ),
            ),
          ),
          GoRoute(
            path: 'all-set',
            pageBuilder: (_, state) => AuthTransitionPage(
              key: state.pageKey,
              child: const UiIdentityScope(
                routeName: 'auth.all-set',
                child: AllSetScreen(),
              ),
            ),
          ),
          GoRoute(
            path: 'welcome-back',
            pageBuilder: (_, state) => AuthTransitionPage(
              key: state.pageKey,
              child: const UiIdentityScope(
                routeName: 'auth.welcome-back',
                child: WelcomeBackScreen(),
              ),
            ),
          ),
          for (final step in [
            'otp',
            'password',
            'create-password',
            'forgot-password',
          ])
            GoRoute(
              path: step,
              pageBuilder: (_, state) => AuthTransitionPage(
                key: state.pageKey,
                child: UiIdentityScope(
                  routeName: 'auth.${step.replaceAll('-', '.')}',
                  child: switch (step) {
                    'otp' || 'forgot-password' => const SecureScreen(
                      child: AuthOtpScreen(),
                    ),
                    'password' => const SecureScreen(
                      child: AuthPasswordScreen(),
                    ),
                    'create-password' => const SecureScreen(
                      child: AuthCreatePasswordScreen(),
                    ),
                    _ => _AuthPlaceholder(step: step),
                  },
                ),
              ),
            ),
        ],
      ),
      GoRoute(
        path: '/startup',
        pageBuilder: (_, state) => NoTransitionPage<void>(
          key: state.pageKey,
          child: const UiIdentityScope(
            routeName: 'startup',
            child: _Placeholder(),
          ),
        ),
      ),
      StatefulShellRoute(
        navigatorContainerBuilder: (_, shell, children) =>
            ShopMissionBranchMotion(
              index: shell.currentIndex,
              children: children,
            ),
        pageBuilder: (_, state, shell) => AuthTransitionPage(
          key: state.pageKey,
          wholePage: true,
          child: UiIdentityScope(
            routeName: 'shell',
            child: MissionTourDestination(child: AppShell(shell: shell)),
          ),
        ),
        branches: [
          for (var i = 0; i < appTabIds.length; i++)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppLocations.tabs[i],
                  builder: (_, _) => UiIdentityScope(
                    routeName: appTabIds[i],
                    child: switch (i) {
                      0 => const HomeScreen(),
                      1 => const MissionScreen(),
                      2 => const GamesTourDestination(
                        page: GamesTourPage.games,
                        child: GamesTabScreen(),
                      ),
                      4 => const ShopScreen(),
                      _ => TabPlaceholder(tab: appTabIds[i]),
                    },
                  ),
                  routes: [
                    if (i == 0) ...[
                      GoRoute(
                        path: 'story/:id',
                        parentNavigatorKey: rootNavigatorKey,
                        pageBuilder: (_, state) => ShopTransitionPage(
                          key: state.pageKey,
                          child: UiIdentityScope(
                            routeName: 'home.story',
                            child: HomeStoryScreen(
                              id: state.pathParameters['id']!,
                            ),
                          ),
                        ),
                      ),
                      GoRoute(
                        path: 'reel/:id',
                        parentNavigatorKey: rootNavigatorKey,
                        pageBuilder: (_, state) => ShopTransitionPage(
                          key: state.pageKey,
                          child: UiIdentityScope(
                            routeName: 'home.reel',
                            child: HomeReelScreen(
                              id: state.pathParameters['id']!,
                            ),
                          ),
                        ),
                      ),
                    ],
                    if (i == 2) ...[
                      _gamesDestination(
                        rootNavigatorKey,
                        'bookmarks',
                        (_, _) => const GamesBookmarksScreen(),
                      ),
                      _gamesDestination(
                        rootNavigatorKey,
                        'downloads',
                        (_, _) => const GamesTourDestination(
                          page: GamesTourPage.downloads,
                          child: GamesDownloadsScreen(),
                        ),
                      ),
                      _gamesDestination(
                        rootNavigatorKey,
                        'search',
                        (_, _) => const GamesSearchScreen(),
                      ),
                      _gamesDestination(
                        rootNavigatorKey,
                        'charts',
                        (_, state) => GamesChartsScreen(
                          initialFilter: state.uri.queryParameters['filter'],
                        ),
                      ),
                      _gamesDestination(
                        rootNavigatorKey,
                        'reels/:id',
                        (_, state) => GamesReelScreen(
                          id: state.pathParameters['id']!,
                          moduleId: state.uri.queryParameters['module'],
                        ),
                      ),
                    ],
                    if (i == 1)
                      for (final placement in const [
                        'ready',
                        'waiting',
                        'games',
                        'apps',
                        'qa',
                        'surveys',
                        'platform',
                      ])
                        GoRoute(
                          path: placement,
                          parentNavigatorKey: rootNavigatorKey,
                          pageBuilder: (_, state) => ShopTransitionPage(
                            key: state.pageKey,
                            child: UiIdentityScope(
                              routeName: 'missions.$placement',
                              child: switch (placement) {
                                'games' => const GamesScreen(),
                                'apps' => const AppsScreen(),
                                'qa' => const QaScreen(),
                                'surveys' => const SurveysScreen(),
                                'platform' => const PlatformScreen(),
                                _ => MissionScreen(placement: placement),
                              },
                            ),
                          ),
                          routes: [
                            if (placement == 'games') ...[
                              // This list already sits above the tab shell.
                              // Keep its destinations on the same Navigator.
                              _gameDetailsRoute(rootNavigatorKey),
                              _gameStudioRoute(rootNavigatorKey),
                            ],
                            if (placement == 'apps')
                              GoRoute(
                                path: ':id',
                                parentNavigatorKey: rootNavigatorKey,
                                pageBuilder: (_, state) => ShopTransitionPage(
                                  key: state.pageKey,
                                  child: UiIdentityScope(
                                    routeName: 'missions.app',
                                    child: AppDetailScreen(
                                      id: state.pathParameters['id']!,
                                    ),
                                  ),
                                ),
                              ),
                            if (placement == 'qa')
                              GoRoute(
                                path: ':id',
                                parentNavigatorKey: rootNavigatorKey,
                                pageBuilder: (_, state) => ShopTransitionPage(
                                  key: state.pageKey,
                                  child: UiIdentityScope(
                                    routeName: 'missions.qa.detail',
                                    child: QaDetailScreen(
                                      id: state.pathParameters['id']!,
                                    ),
                                  ),
                                ),
                              ),
                            if (placement == 'surveys') ...[
                              GoRoute(
                                path: 'intro/:surveyId',
                                parentNavigatorKey: rootNavigatorKey,
                                pageBuilder: (_, state) => ShopTransitionPage(
                                  key: state.pageKey,
                                  child: UiIdentityScope(
                                    routeName: 'missions.survey.intro',
                                    child: SurveyIntroScreen(
                                      surveyId:
                                          state.pathParameters['surveyId']!,
                                    ),
                                  ),
                                ),
                              ),
                              GoRoute(
                                path: 'attempt/:attemptId',
                                parentNavigatorKey: rootNavigatorKey,
                                pageBuilder: (_, state) => ShopTransitionPage(
                                  key: state.pageKey,
                                  child: UiIdentityScope(
                                    routeName: 'missions.survey.attempt',
                                    child: SurveyAttemptScreen(
                                      attemptId:
                                          state.pathParameters['attemptId']!,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                    if (i == 4) ...[
                      GoRoute(
                        path: 'physical/:step',
                        parentNavigatorKey: rootNavigatorKey,
                        pageBuilder: (_, state) => ShopTransitionPage(
                          key: ValueKey('${state.pageKey.value}:${state.uri}'),
                          child: UiIdentityScope(
                            routeName: 'shop.physical',
                            child: ShopPhysicalScreen(
                              view: state.pathParameters['step'],
                              initial: state.extra is ShopPhysicalSnapshot
                                  ? state.extra as ShopPhysicalSnapshot
                                  : null,
                              reference: state.uri.queryParameters['reference'],
                              sku: state.uri.queryParameters['sku'],
                              openInventory:
                                  state.pathParameters['step'] == 'inventory',
                              cash:
                                  state.uri.queryParameters['tender'] == 'cash',
                            ),
                          ),
                        ),
                      ),
                      GoRoute(
                        path: 'prizes',
                        parentNavigatorKey: rootNavigatorKey,
                        pageBuilder: (_, state) => ShopTransitionPage(
                          key: state.pageKey,
                          child: const UiIdentityScope(
                            routeName: 'shop.prizes',
                            child: ShopPrizesScreen(),
                          ),
                        ),
                        routes: [
                          GoRoute(
                            path: ':id',
                            parentNavigatorKey: rootNavigatorKey,
                            pageBuilder: (_, state) => ShopTransitionPage(
                              key: state.pageKey,
                              child: UiIdentityScope(
                                routeName: 'shop.prize.details',
                                child: ShopPrizeDetailsScreen(
                                  id: state.pathParameters['id']!,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'coins',
                        parentNavigatorKey: rootNavigatorKey,
                        pageBuilder: (_, state) => ShopTransitionPage(
                          key: state.pageKey,
                          child: const UiIdentityScope(
                            routeName: 'shop.coins',
                            child: ShopCoinPacksScreen(),
                          ),
                        ),
                      ),
                      GoRoute(
                        path: 'packages',
                        parentNavigatorKey: rootNavigatorKey,
                        pageBuilder: (_, state) => ShopTransitionPage(
                          key: state.pageKey,
                          child: const UiIdentityScope(
                            routeName: 'shop.packages',
                            child: ShopMciPackagesScreen(),
                          ),
                        ),
                        routes: [
                          GoRoute(
                            path: 'internet',
                            parentNavigatorKey: rootNavigatorKey,
                            pageBuilder: (_, state) => ShopTransitionPage(
                              key: state.pageKey,
                              child: const UiIdentityScope(
                                routeName: 'shop.internet',
                                child: ShopInternetPackagesScreen(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'history',
                        parentNavigatorKey: rootNavigatorKey,
                        pageBuilder: (_, state) => _accountOriginPage(
                          state,
                          const UiIdentityScope(
                            routeName: 'shop.history',
                            child: ShopHistoryScreen(),
                          ),
                        ),
                      ),
                      GoRoute(
                        path: 'buy/:pack',
                        parentNavigatorKey: rootNavigatorKey,
                        pageBuilder: (_, state) => ShopTransitionPage(
                          key: state.pageKey,
                          child: UiIdentityScope(
                            routeName: 'shop.buy',
                            child: ShopBuyCoinsScreen(
                              packIndex:
                                  int.tryParse(
                                    state.pathParameters['pack'] ?? '',
                                  ) ??
                                  -1,
                            ),
                          ),
                        ),
                      ),
                    ],
                    _gameDetailsRoute(i == 2 ? rootNavigatorKey : null),
                    _gameStudioRoute(i == 2 ? rootNavigatorKey : null),
                  ],
                ),
              ],
            ),
        ],
      ),
      GoRoute(
        path: '/game/:id',
        redirect: (_, state) =>
            AppLocations.gameOn(AppLocations.home, state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/legal/:doc',
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          transitionDuration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : HtmlJourneyTokens.legalEnter,
          reverseTransitionDuration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : HtmlJourneyTokens.legalExit,
          child: UiIdentityScope(
            routeName: 'legal.reader',
            child: Consumer(
              builder: (context, ref, _) {
                // D-273: optional account chrome never gates public Legal copy.
                // Loading/error/account replacement clear the old unread badge.
                final data = ref.watch(accountMenuDataProvider);
                return LegalReaderScreen(
                  doc: state.pathParameters['doc'] ?? 'terms',
                  hasUnread:
                      !data.isLoading &&
                      !data.hasError &&
                      data.value?['hasUnreadNotifications'] == true,
                );
              },
            ),
          ),
          transitionsBuilder: (context, animation, _, child) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
      ),
      GoRoute(
        path: '/campaign/:id',
        pageBuilder: (_, state) => ShopTransitionPage(
          key: state.pageKey,
          child: UiIdentityScope(
            routeName: 'missions.campaign',
            child: GamesTour(
              page: GamesTourPage.campaign,
              child: CampaignScreen(id: state.pathParameters['id']!),
            ),
          ),
        ),
      ),
      GoRoute(
        path: AppLocations.accountMenu,
        pageBuilder: (_, state) => AccountMenuTransitionPage(
          key: state.pageKey,
          child: const UiIdentityScope(
            routeName: 'account.menu',
            child: AccountMenuScreen(),
          ),
        ),
      ),
      GoRoute(
        path: AppLocations.notifications,
        pageBuilder: (_, state) => AccountContentPage(
          key: state.pageKey,
          child: const UiIdentityScope(
            routeName: 'notifications.inbox',
            child: NotificationInboxScreen(),
          ),
        ),
      ),
      GoRoute(
        path: AppLocations.help,
        pageBuilder: (_, state) => AccountContentPage(
          key: state.pageKey,
          child: UiIdentityScope(
            routeName: 'help.center',
            child: HelpCenterScreen(
              initialTab:
                  (int.tryParse(state.uri.queryParameters['tab'] ?? '') ?? 0)
                      .clamp(0, 2),
              initialDepartment: state.uri.queryParameters['department'],
              tourBuilder: (tab, ready, page) => HelpTour(
                page: HelpTourPage.values[tab],
                contentReady: ready,
                child: page,
              ),
            ),
          ),
        ),
      ),
      GoRoute(
        path: AppLocations.helpSearch,
        pageBuilder: (_, state) => AccountContentPage(
          key: state.pageKey,
          child: UiIdentityScope(
            routeName: 'help.search',
            child: HelpSearchScreen(
              query: state.uri.queryParameters['q'] ?? '',
            ),
          ),
        ),
      ),
      GoRoute(
        path: AppLocations.helpNewTicket,
        pageBuilder: (_, state) => AccountContentPage(
          key: state.pageKey,
          child: UiIdentityScope(
            routeName: 'help.new-ticket',
            child: HelpNewTicketScreen(
              department: state.uri.queryParameters['department'],
              topicId: state.uri.queryParameters['topic'],
              orderId: state.uri.queryParameters['order'],
              answerId: state.uri.queryParameters['answer'],
            ),
          ),
        ),
      ),
      GoRoute(
        path: '${AppLocations.help}/tickets/:id',
        pageBuilder: (_, state) => AccountContentPage(
          key: state.pageKey,
          child: UiIdentityScope(
            routeName: 'help.chat',
            child: HelpChatScreen(ticketId: state.pathParameters['id']!),
          ),
        ),
      ),
      GoRoute(
        path: '${AppLocations.help}/answers/:id',
        pageBuilder: (_, state) => AccountContentPage(
          key: state.pageKey,
          child: UiIdentityScope(
            routeName: 'help.answer',
            child: HelpAnswerScreen(articleId: state.pathParameters['id']!),
          ),
        ),
      ),
      GoRoute(
        path: AppLocations.notificationSettings,
        pageBuilder: (_, state) => AccountContentPage(
          key: state.pageKey,
          child: const UiIdentityScope(
            routeName: 'notifications.settings',
            child: NotificationSettingsScreen(),
          ),
        ),
      ),
      GoRoute(
        path: AppLocations.identityVerification,
        redirect: (_, state) =>
            state.extra is RouteOrigin &&
                ref.read(identityVerificationGatewayProvider) != null
            ? null
            : AppLocations.home,
        pageBuilder: (context, state) => AccountContentPage(
          key: state.pageKey,
          child: UiIdentityScope(
            routeName: 'account.identity-verification',
            child: IdentityVerificationFlow(onExit: () => context.pop()),
          ),
        ),
      ),
      GoRoute(
        path: AppLocations.profile,
        pageBuilder: (_, state) => _accountOriginPage(
          state,
          const UiIdentityScope(
            routeName: 'profile',
            child: AccountDestinationScreen(
              AccountDestination.profile,
              buildGame: _buildProfileGame,
            ),
          ),
        ),
      ),
      GoRoute(
        path: AccountPasswordLocations.reset,
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          opaque: false,
          barrierDismissible: true,
          barrierLabel: MaterialLocalizations.of(context)
              .modalBarrierDismissLabel,
          barrierColor: SettingsProfileInstanceColors.passwordSheetScrim,
          transitionDuration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : HtmlJourneyTokens.sheetEnter,
          reverseTransitionDuration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : HtmlJourneyTokens.sheetExit,
          transitionsBuilder: (context, animation, _, child) =>
              AppSheet.routeTransition(context, animation, child),
          child: const UiIdentityScope(
            routeName: 'account.password.reset',
            child: AccountPasswordSheet(reset: true),
          ),
        ),
      ),
      GoRoute(
        path: AccountPasswordLocations.verify,
        pageBuilder: (_, state) => AccountContentPage(
          key: state.pageKey,
          child: const UiIdentityScope(
            routeName: 'account.password.verify',
            child: SecureScreen(child: AccountPasswordPage(newPassword: false)),
          ),
        ),
      ),
      GoRoute(
        path: AccountPasswordLocations.newPassword,
        pageBuilder: (_, state) => AccountContentPage(
          key: state.pageKey,
          child: const UiIdentityScope(
            routeName: 'account.password.new',
            child: SecureScreen(child: AccountPasswordPage(newPassword: true)),
          ),
        ),
      ),
      GoRoute(
        path: AccountDeletionLocations.deleted,
        pageBuilder: (_, state) => AccountContentPage(
          key: state.pageKey,
          child: const UiIdentityScope(
            routeName: 'account.deleted',
            child: AccountDeletedScreen(),
          ),
        ),
      ),
      for (final destination in AccountDestination.values.where(
        (page) => page != AccountDestination.profile,
      ))
        GoRoute(
          path: AppLocations.accountDestination(destination.slug),
          pageBuilder: (context, state) {
            final child = UiIdentityScope(
              routeName: 'account.${destination.slug}',
              child: AccountDestinationScreen(destination),
            );
            if (!destination.sheet) {
              return AccountContentPage(key: state.pageKey, child: child);
            }
            final reduced = MediaQuery.disableAnimationsOf(context);
            return CustomTransitionPage<void>(
              key: state.pageKey,
              opaque: false,
              barrierDismissible: true,
              barrierLabel: MaterialLocalizations.of(context)
                  .modalBarrierDismissLabel,
              barrierColor: switch (destination) {
                AccountDestination.changePassword
                    when Theme.of(context).brightness == Brightness.dark =>
                  SettingsProfileInstanceColors.passwordSheetScrim,
                AccountDestination.takeBreak
                    when Theme.of(context).brightness == Brightness.dark =>
                  SettingsProfileInstanceColors.inviteSheetScrim,
                _ =>
                  SkinTheme.of(context)
                      .valuesFor(Theme.of(context).brightness)
                      .color('Alpha/Black')
                      .withValues(alpha: ShopMetrics.modalScrimAlpha),
              },
              transitionDuration: reduced
                  ? Duration.zero
                  : HtmlJourneyTokens.sheetEnter,
              reverseTransitionDuration: reduced
                  ? Duration.zero
                  : HtmlJourneyTokens.sheetExit,
              transitionsBuilder: (context, animation, _, child) =>
                  AppSheet.routeTransition(context, animation, child),
              child: child,
            );
          },
        ),
      GoRoute(
        path: '/quest/:id',
        pageBuilder: (_, state) => ShopTransitionPage(
          key: state.pageKey,
          child: UiIdentityScope(
            routeName: 'quest.detail',
            child: QuestScreen(id: state.pathParameters['id']!),
          ),
        ),
      ),
    ],
  );
  ref.onDispose(() {
    if (AppNavigator.root == rootNavigatorKey) AppNavigator.root = null;
    router.dispose();
    gate.dispose();
  });
  return router;
}

GoRoute _gameDetailsRoute([GlobalKey<NavigatorState>? navigatorKey]) => GoRoute(
  path: 'game/:id',
  parentNavigatorKey: navigatorKey,
  pageBuilder: (_, state) => GameDetailTransitionPage(
    key: state.pageKey,
    child: UiIdentityScope(
      routeName: 'game.detail',
      child: GameDetailsScreen(id: state.pathParameters['id']!),
    ),
  ),
  routes: [
    GoRoute(
      path: 'missions',
      parentNavigatorKey: navigatorKey,
      builder: (context, state) => UiIdentityScope(
        routeName: 'game.missions',
        child: GameMissionsDestination(gameId: state.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: 'leaderboard',
      parentNavigatorKey: navigatorKey,
      builder: (context, state) => UiIdentityScope(
        routeName: 'game.leaderboard',
        child: GameLeaderboardScreen(gameId: state.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: 'reviews',
      parentNavigatorKey: navigatorKey,
      builder: (context, state) => UiIdentityScope(
        routeName: 'game.reviews',
        child: GamesTourDestination(
          page: GamesTourPage.reviews,
          gameId: state.pathParameters['id']!,
          child: GameFollowUpScreen(
            id: state.pathParameters['id']!,
            page: GameFollowUpPage.reviews,
          ),
        ),
      ),
    ),
    GoRoute(
      path: 'about',
      parentNavigatorKey: navigatorKey,
      builder: (context, state) => UiIdentityScope(
        routeName: 'game.about',
        child: GamesTourDestination(
          page: GamesTourPage.about,
          gameId: state.pathParameters['id']!,
          child: GameFollowUpScreen(
            id: state.pathParameters['id']!,
            page: GameFollowUpPage.about,
          ),
        ),
      ),
    ),
  ],
);

GoRoute _gameStudioRoute([GlobalKey<NavigatorState>? navigatorKey]) => GoRoute(
  path: 'studio/:studioId',
  parentNavigatorKey: navigatorKey,
  pageBuilder: (context, state) => AuthTransitionPage(
    key: state.pageKey,
    wholePage: true,
    child: UiIdentityScope(
      routeName: 'game.studio',
      child: GamesTourDestination(
        page: GamesTourPage.studio,
        child: GamesStudioScreen(id: state.pathParameters['studioId']!),
      ),
    ),
  ),
);

GoRoute _gamesDestination(
  GlobalKey<NavigatorState> navigator,
  String path,
  Widget Function(BuildContext, GoRouterState) screen,
) => GoRoute(
  path: path,
  parentNavigatorKey: navigator,
  pageBuilder: (context, state) => AuthTransitionPage(
    key: state.pageKey,
    wholePage: true,
    child: UiIdentityScope(
      routeName: 'games.${path.split('/').first}',
      child: screen(context, state),
    ),
  ),
);

class _Placeholder extends StatelessWidget {
  const _Placeholder();
  @override
  Widget build(BuildContext context) =>
      const PageScaffold(elementId: 'startup.page', child: SizedBox.shrink());
}

String _entryLocation(Ref ref, String path) {
  final flow = ref.read(authFlowProvider);
  if (ref.read(registrationResumeLockProvider) &&
      flow != null &&
      (path == '/entry' || path == '/startup')) {
    return authStepPath(flow.step);
  }
  return '/entry';
}

class _AuthPlaceholder extends StatelessWidget {
  const _AuthPlaceholder({required this.step});
  final String step;
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return PageScaffold(
      elementId: 'auth.placeholder.page',
      child: Column(
        children: [
          Text(switch (step) {
            'otp' => strings.authOtpPlaceholder,
            'password' => strings.authPasswordPlaceholder,
            'create-password' => strings.authCreatePasswordPlaceholder,
            _ => strings.authForgotPlaceholder,
          }),
          AppButton(
            elementId: 'auth.placeholder.back',
            label: strings.authBack,
            onPressed: () => context.pop(),
          ),
        ],
      ),
    );
  }
}
