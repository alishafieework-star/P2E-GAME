import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/games/games_data.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/app/platform/dev_games_server.dart';
import 'package:mygame_p2e/app/router/game_missions_destination.dart';
import 'package:mygame_p2e/app/router/games_tour_destination.dart';
import 'package:mygame_p2e/features/tour/tour.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../tool/fake_backend/games_page.dart';

void main() {
  for (final (page, locale, brightness, scale) in [
    for (final page in GamesTourPage.values)
      for (final locale in [const Locale('en'), const Locale('fa')])
        for (final brightness in Brightness.values)
          for (final scale in [1.0, 2.0]) (page, locale, brightness, scale),
  ]) {
    testWidgets(
      'Tour reaches every populated ${page.name} section in $locale ${brightness.name} $scale×',
      (tester) async {
        final originalErrorHandler = FlutterError.onError;
        final renderingErrors = <String>[];
        FlutterError.onError = (details) {
          renderingErrors.add(details.toString());
          originalErrorHandler?.call(details);
        };
        addTearDown(() => FlutterError.onError = originalErrorHandler);
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(402, 874);
        addTearDown(tester.view.reset);
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        for (final sensor in [
          'accelerometer',
          'gyroscope',
          'user_accel',
          'magnetometer',
        ]) {
          final channel = MethodChannel(
            'dev.fluttercommunity.plus/sensors/$sensor',
          );
          messenger.setMockMethodCallHandler(channel, (_) async => null);
          addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
        }
        SharedPreferences.setMockInitialValues({});
        final gameId = page == GamesTourPage.missions
            ? 'clash_royal'
            : 'clash_of_clans';
        if (page == GamesTourPage.missions) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(disableAnimations: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        final fixture = Directory('tool/fake_backend/fixtures/games');
        final usesCatalog = [
          GamesTourPage.games,
          GamesTourPage.studio,
          GamesTourPage.downloads,
        ].contains(page);
        final catalog = usesCatalog
            ? decodeGamesCatalog(
                jsonDecode(
                  (await tester.runAsync(
                    () => buildGamesCatalog(
                      fixture,
                      'https://assets.example.test',
                      locale.languageCode,
                    ),
                  ))!,
                ) as Map<String, dynamic>,
              )
            : null;
        final details = usesCatalog || page == GamesTourPage.campaign
            ? null
            : parseGameDetails(
                File('${fixture.path}/$gameId.json')
                    .readAsStringSync()
                    .replaceAll('{{media}}', 'https://assets.example.test'),
              );
        final (location, scope, screen) = switch (page) {
          GamesTourPage.games => ('/games', 'games', const GamesTabScreen()),
          GamesTourPage.studio => (
            '/games/studio/supercell',
            'game.studio',
            const GamesStudioScreen(id: 'supercell'),
          ),
          GamesTourPage.about => (
            '/games/game/$gameId/about',
            'game.about',
            GameFollowUpScreen(id: gameId, page: GameFollowUpPage.about),
          ),
          GamesTourPage.reviews => (
            '/games/game/$gameId/reviews',
            'game.reviews',
            GameFollowUpScreen(id: gameId, page: GameFollowUpPage.reviews),
          ),
          GamesTourPage.downloads => (
            '/games/downloads',
            'games.downloads',
            const GamesDownloadsScreen(),
          ),
          GamesTourPage.campaign => (
            '/campaign/crown',
            'missions.campaign',
            const CampaignScreen(id: 'crown'),
          ),
          GamesTourPage.missions => (
            '/games/game/$gameId/missions',
            'game.missions',
            GameMissionsDestination(gameId: gameId),
          ),
        };
        final router = GoRouter(
          initialLocation: location,
          routes: [
            GoRoute(
              path: location,
              builder: (_, _) => UiIdentityScope(
                routeName: scope,
                child: page == GamesTourPage.missions
                    ? screen
                    : GamesTourDestination(
                        page: page,
                        gameId: gameId,
                        child: screen,
                      ),
              ),
            ),
          ],
        );
        addTearDown(router.dispose);
        final installer = page == GamesTourPage.downloads ? _Installer() : null;
        final container = ProviderContainer(
          overrides: [
            if (catalog != null)
              gamesCatalogRepositoryProvider.overrideWithValue(
                _Catalog(catalog),
              ),
            if (details != null)
              gameDetailsRepositoryProvider.overrideWithValue(
                _Details(details),
              ),
            if (page == GamesTourPage.downloads)
              androidInstallsProvider.overrideWith(_InstallStates.new),
            if (installer != null)
              androidGameInstallerProvider.overrideWithValue(installer),
            if (page == GamesTourPage.campaign)
              missionsRepositoryProvider.overrideWithValue(const _Campaign()),
            if (page == GamesTourPage.missions)
              questsRepositoryProvider.overrideWithValue(
                FakeQuestsRepository(
                  Uri.parse('https://assets.example.test'),
                  now: DateTime.now,
                ),
              ),
            if (page == GamesTourPage.missions)
              gamePlayProgressRepositoryProvider.overrideWithValue(
                const _Progress(),
              ),
            gameReviewSubmitProvider.overrideWithValue(
              ({required gameId, required rating, required text}) async {},
            ),
            gamesTourAccountProvider.overrideWithValue(
              const AsyncData('games-tour-test'),
            ),
            gamesAccountRequestProvider.overrideWithValue(
              (_, {id, enabled}) async => {},
            ),
          ],
        );
        addTearDown(container.dispose);
        container
            .read(sessionControllerProvider.notifier)
            .update(SessionStatus.signedIn);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              routerConfig: router,
              locale: locale,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              theme: AppThemeFactory.build(
                brightness: brightness,
                skin: productSkin,
              ).copyWith(splashFactory: InkRipple.splashFactory),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        );
        if (page == GamesTourPage.missions) {
          await tester.pump(const Duration(milliseconds: 200));
          expect(find.byType(TourSpotlight), findsNothing);
        }
        if (installer != null) {
          await tester.pump(const Duration(milliseconds: 400));
          await tester.pump();
          expect(
            find.byWidgetPredicate(
              (widget) =>
                  widget is ElementIdentity &&
                  widget.elementId == 'games.downloads.storage',
            ),
            findsOneWidget,
          );
          expect(find.byType(TourSpotlight), findsNothing);
          installer.inventoryReady.complete();
        }
        for (var frame = 0; frame < 12; frame++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.pumpAndSettle();
        final strings = lookupAppLocalizations(locale);
        final plan = gamesTourStops(page, strings);
        final stops = plan;
        final next = find.byWidgetPredicate(
          (widget) =>
              widget is AppButton && widget.elementId == 'tour.games.next',
        );
        for (final (index, (target, _, body)) in stops.indexed) {
          expect(
            find.text(body),
            findsOneWidget,
            reason:
                'Step ${index + 1} targeting $target. '
                'Rendered text: ${tester.widgetList<Text>(find.byType(Text)).map((text) => text.data).join(', ')}',
          );
          final candidate = find.byWidgetPredicate((widget) {
            final key = widget.key;
            final id = widget is ElementIdentity
                ? widget.elementId
                : key is ValueKey<String>
                ? key.value
                : null;
            if (id == null) return false;
            return target.endsWith('*')
                ? id.startsWith(target.substring(0, target.length - 1))
                : id == target;
          });
          final light = tester.widget<TourSpotlight>(
            find.byType(TourSpotlight),
          );
          final hole = light.hole!.shift(
            tester.getTopLeft(find.byType(GamesTour)),
          );
          expect(
            List.generate(
              candidate.evaluate().length,
              (index) => tester.getRect(candidate.at(index)),
            ).any(hole.overlaps),
            isTrue,
            reason: 'Spotlight does not overlap $target',
          );
          if (page == GamesTourPage.games && (index == 4 || index == 12)) {
            final card = tester.getRect(candidate.first);
            expect(
              hole.width,
              lessThanOrEqualTo(
                card.width + 2 * GamesComponentMetrics.tourFocusPadding,
              ),
            );
            if (index == 4) expect(hole.width, lessThan(201));
          }
          await tester.ensureVisible(next);
          await tester.tap(next);
          // Scanning a long lazy list can require multiple end-of-frame passes.
          for (var frame = 0; frame < 30; frame++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
          await tester.pumpAndSettle();
        }
        expect(next, findsNothing);
        FlutterError.onError = originalErrorHandler;
        expect(
          tester.takeException(),
          isNull,
          reason: renderingErrors.join('\n'),
        );
      },
    );
  }
}

final class _InstallStates extends AndroidInstalls {
  @override
  Map<String, AndroidInstallView> build() => const {
    'dome_keeper': AndroidInstallView(phase: AndroidInstallPhase.downloading),
    'clash_of_clans': AndroidInstallView(phase: AndroidInstallPhase.installed),
  };
}

final class _Installer
    implements AndroidGameInstaller, GameDownloadStorageReader {
  final inventoryReady = Completer<void>();
  @override
  Future<GameDownloadStorage?> downloadStorage() async =>
      (totalBytes: 34359738368, availableBytes: 32212254720);

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<InstalledAndroidPackage?> installed(String packageName) async {
    await inventoryReady.future;
    return const InstalledAndroidPackage(versionCode: 1);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _Campaign implements MissionsRepository {
  const _Campaign();

  @override
  int get accountEpoch => 0;

  @override
  Future<Result<CampaignDetail>> campaign(String id) async => Success(
    CampaignDetail(
      id: id,
      title: 'Crown campaign',
      joined: false,
      launchTargetId: 'clash_royal',
      content: const MissionCardContent(
        rows: [MissionDetailRow(label: 'Game', value: 'Clash Royal')],
        panels: [MissionPanelContent(title: 'Win a battle', rewardPoints: 300)],
      ),
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _Progress implements GamePlayProgressRepository {
  const _Progress();

  @override
  Future<GamePlayProgress> load({
    required String gameId,
    required String language,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return decodeGamePlayProgress(
      buildDevGamePlayProgress(gameId, language),
      gameId: gameId,
    );
  }
}

final class _Catalog implements GamesCatalogRepository {
  const _Catalog(this.value);
  final GamesCatalog value;
  @override
  Future<GamesCatalog> load(String language) async => value;
}

final class _Details implements GameDetailsRepository {
  const _Details(this.value);

  final GameDetails value;

  @override
  Future<Result<GameDetailsSnapshot>> details(
    String id, {
    required String languageCode,
  }) async => Success(GameDetailsSnapshot(details: value, offline: false));

  @override
  Future<void> clear() async {}
}
