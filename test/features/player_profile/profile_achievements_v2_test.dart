import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_achievements_body.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_achievements_list.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_progress_track.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/widgets/page_back_app_bar.dart';

import '../../support/product_capture.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';

class _Gateway implements AccountMenuGateway {
  _Gateway(this.read);
  final Future<AccountMenuData> Function() read;
  @override
  Future<AccountMenuData> load() => read();
  @override
  Future<AccountMenuData> save(AccountMenuData values) =>
      throw StateError('Read-only achievement page');
}

Future<AccountMenuData> _source() async {
  final response = await DevMissionsApi.handle(
    const MissionsApiRequest(
      method: 'GET',
      path: '/v1/missions/account-menu',
      accountKey: 'phase03-achievements-ui',
    ),
  );
  expect(response.status, 200);
  return Map<String, Object?>.from(jsonDecode(response.body) as Map);
}

Future<({ProviderContainer container, GoRouter router})> _mount(
  WidgetTester tester,
  _Gateway gateway, {
  double width = 402,
  double height = 874,
  bool persian = false,
  double scale = 1,
  String initial = '/account/achievements',
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      accountMenuGatewayProvider.overrideWithValue(gateway),
      profileProvider.overrideWith(
        (ref) async => const Profile(
          displayName: 'Source fixture',
          username: 'ardeshir_r',
        ),
      ),
      balanceProvider.overrideWith(
        (ref) async => const Balance(points: 12450, coins: 1450),
      ),
    ],
  );
  addTearDown(container.dispose);
  container.read(sessionScopeProvider.notifier).advance('first');
  container
      .read(sessionControllerProvider.notifier)
      .update(SessionStatus.signedIn);
  final router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(
        path: '/profile',
        builder: (_, _) => const UiIdentityScope(
          routeName: 'profile',
          child: AccountDestinationScreen(AccountDestination.profile),
        ),
      ),
      GoRoute(
        path: '/account/achievements',
        builder: (_, _) => const UiIdentityScope(
          routeName: 'account.achievements',
          child: RepaintBoundary(
            key: ValueKey('achievements.capture'),
            child: AccountDestinationScreen(AccountDestination.achievements),
          ),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        locale: Locale(persian ? 'fa' : 'en'),
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            padding: const EdgeInsets.only(top: 54, bottom: 12),
            viewPadding: const EdgeInsets.only(top: 54, bottom: 12),
          ),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pump();
  return (container: container, router: router);
}

void main() {
  for (final width in [402.0, 320.0]) {
    for (final persian in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          'source Achievements and text growth $width $persian $scale',
          (tester) async {
            final data = await _source();
            await _mount(
              tester,
              _Gateway(() async => data),
              width: width,
              persian: persian,
              scale: scale,
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            expect(find.byType(ProfileAchievementRow), findsNWidgets(6));
            expect(
              tester
                  .widget<ProfileProgressTrack>(
                    find.byType(ProfileProgressTrack).first,
                  )
                  .value,
              .25,
            );
            if (persian) {
              expect(find.textContaining('۲۵'), findsOneWidget);
            } else {
              expect(find.text('Earned (11)'), findsOneWidget);
            }
            if (!persian && scale == 1 && width == 402) {
              expect(
                tester.getSize(find.byType(ProfileAchievementOverview)),
                const Size(370, 88),
              );
              expect(
                tester.getSize(find.byType(ProfileAchievementRow).first).height,
                72,
              );
              expect(
                tester.getSize(find.byType(ProfileAchievementRow).last).height,
                68,
              );
              expect(
                tester.getSize(find.byType(AccountAchievementsBody)).height,
                790,
              );
              final lock = find.descendant(
                of: find.byType(ProfileAchievementRow).last,
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is SvgPicture &&
                      widget.bytesLoader is SvgAssetLoader &&
                      (widget.bytesLoader as SvgAssetLoader).assetName ==
                          SettingsAccountArtwork
                              .profileAchievementLock
                              .assetPath,
                ),
              );
              expect(tester.getSize(lock), const Size.square(22));
              expect(
                tester.widget<SvgPicture>(lock).colorFilter,
                ColorFilter.mode(
                  productSkin.dark.onSurfaceMuted,
                  BlendMode.srcIn,
                ),
              );
            }
            final name =
                'achievements-${persian ? 'fa' : 'en'}-${width.toInt()}-${scale.toInt()}x';
            await captureProductEvidence(
              tester,
              find.byKey(const ValueKey('achievements.capture')),
              name,
              configuration: {
                'locale': persian ? 'fa' : 'en',
                'textScale': scale,
                'sourceFrame': '23168:224817',
                'nativeInsets': {'top': 54, 'bottom': 12},
                'incomplete': [
                  'P03-SVG-04 unread marker',
                  'text raster acceptance',
                ],
                'approvedDifference': 'E-143/D-244 actual25% ratio',
              },
            );
            await tester.ensureVisible(find.byType(ProfileAchievementRow).last);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }

  testWidgets(
    'Expand source and server-count labels independent from row count',
    (tester) async {
      final data = await _source();
      await _mount(tester, _Gateway(() async => data), height: 920);
      await tester.pumpAndSettle();
      expect(find.text('Earned (11)'), findsOneWidget);
      expect(find.text('Locked (33)'), findsOneWidget);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('achievements.capture')),
        'achievements-expand-en-402-1x',
        configuration: {
          'sourceFrame': '23168:224886',
          'approvedDifference': 'D-24425%',
          'incomplete': ['P03-SVG-04 unread marker', 'raster'],
        },
      );
    },
  );

  testWidgets('actual Profile caller and Back retain their route', (
    tester,
  ) async {
    final data = await _source();
    final host = await _mount(
      tester,
      _Gateway(() async => data),
      initial: '/profile',
    );
    await tester.pumpAndSettle();
    final action = find.byKey(const ValueKey('profile.achievements.earned'));
    await tester.ensureVisible(action);
    await tester.pumpAndSettle();
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(host.router.state.uri.path, '/account/achievements');
    expect(find.byType(ProfileAchievementRow), findsNWidgets(6));
    final header = tester.widget<PageBackAppBar>(
      find.byType(PageBackAppBar).last,
    );
    expect(header.configuration.actions['notifications']!.onPressed, isNotNull);
    await tester.tap(
      find.byKey(const ValueKey('account.achievements.app-bar.back.hit')),
    );
    await tester.pumpAndSettle();
    expect(host.router.state.uri.path, '/profile');
  });

  testWidgets('empty composition uses the established empty state', (
    tester,
  ) async {
    await _mount(tester, _Gateway(() async => {}));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(AccountAchievementsBody));
    expect(
      find.text(AppLocalizations.of(context).accountFlowEmpty),
      findsOneWidget,
    );
    expect(find.byType(ProfileAchievementRow), findsNothing);
    expect(find.byType(ProfileProgressTrack), findsNothing);
  });

  testWidgets('reordered, empty and omitted modules do not fabricate items', (
    tester,
  ) async {
    final data = await _source();
    data['achievementSections'] = ['locked', 'earned'];
    data['achievementItems'] = <Object?>[];
    await _mount(tester, _Gateway(() async => data));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileAchievementRow), findsNothing);
    expect(find.byType(ProfileAchievementOverview), findsNothing);
    expect(
      tester.getTopLeft(find.text('Locked (33)')).dy,
      lessThan(tester.getTopLeft(find.text('Earned (11)')).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('malformed data exposes Retry without rendering partial points', (
    tester,
  ) async {
    final data = await _source();
    var reads = 0;
    await _mount(
      tester,
      _Gateway(
        () async => ++reads == 1 ? {...data, 'achievementProgress': 2} : data,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ProfileAchievementRow), findsNothing);
    final retry = find.byWidgetPredicate(
      (w) => w is AppButton && w.elementId == 'account.achievements.retry',
    );
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(reads, 2);
    expect(find.byType(ProfileAchievementRow), findsNWidgets(6));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'account replacement and sign-out remove old achievements immediately',
    (tester) async {
      final data = await _source();
      var reads = 0;
      final replacement = Completer<AccountMenuData>();
      final host = await _mount(
        tester,
        _Gateway(() => ++reads == 1 ? Future.value(data) : replacement.future),
      );
      await tester.pumpAndSettle();
      host.container.read(sessionScopeProvider.notifier).advance('second');
      await tester.pump();
      expect(find.byType(ProfileAchievementRow), findsNothing);
      host.container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedOut);
      replacement.complete(data);
      await tester.pumpAndSettle();
      expect(find.byType(ProfileAchievementRow), findsNothing);
      expect(find.text('Earned (11)'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
