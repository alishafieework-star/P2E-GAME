import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_identity_block.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_stats_card.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_summary_group.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

Future<GoRouter> _mount(
  WidgetTester tester,
  ProviderContainer container, {
  Brightness brightness = Brightness.dark,
}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/profile',
    routes: [
      GoRoute(
        path: '/profile',
        builder: (_, _) => const UiIdentityScope(
          routeName: 'profile',
          child: AccountDestinationScreen(AccountDestination.profile),
        ),
      ),
      GoRoute(
        path: '/account/edit',
        builder: (_, _) => const Scaffold(body: Text('Edit destination')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppThemeFactory.build(brightness: brightness, skin: productSkin),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pump();
  return router;
}

ProviderContainer _container(
  Future<AccountMenuData> Function(SessionScope) load,
) {
  final container = ProviderContainer(
    overrides: [
      accountMenuDataProvider.overrideWith(
        (ref) => load(ref.watch(sessionScopeProvider)),
      ),
      profileProvider.overrideWith((ref) async {
        final scope = ref.watch(sessionScopeProvider);
        return Profile(
          displayName: scope.userId ?? '',
          username: scope.userId ?? '',
        );
      }),
      balanceProvider.overrideWith((ref) async {
        ref.watch(sessionScopeProvider);
        return const Balance(points: 12450, coins: 1450);
      }),
    ],
  );
  addTearDown(container.dispose);
  container.read(sessionScopeProvider.notifier).advance('first');
  container
      .read(sessionControllerProvider.notifier)
      .update(SessionStatus.signedIn);
  return container;
}

void main() {
  testWidgets('actual Profile retries a rejected summary contract', (
    tester,
  ) async {
    var reads = 0;
    final container = _container(
      (_) async => ++reads == 1
          ? {
              'profileSections': ['account'],
              'profileAccountRows': ['unknown'],
            }
          : {
              'profileSections': ['account'],
              'profileAccountRows': ['privacy'],
            },
    );
    await _mount(tester, container);
    await tester.pumpAndSettle();
    expect(find.byType(ProfileSummaryRow), findsNothing);
    final retry = find.byWidgetPredicate(
      (w) => w is AppButton && w.elementId == 'account.profile.retry',
    );
    expect(retry, findsOneWidget);
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(reads, 2);
    final row = tester.widget<ProfileSummaryRow>(
      find.byType(ProfileSummaryRow),
    );
    expect(row.entry.kind, ProfileSummaryKind.privacy);
    expect(row.entry.onPressed, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'actual Profile renders source parts and server-positioned Edit',
    (tester) async {
      final response = await DevMissionsApi.handle(
        const MissionsApiRequest(
          method: 'GET',
          path: '/v1/missions/account-menu',
          accountKey: 'phase03-profile-ui',
        ),
      );
      expect(response.status, 200);
      final data = Map<String, Object?>.from(jsonDecode(response.body) as Map);
      expect(data['profileSections'], contains('edit'));
      final container = _container((_) async => data);
      final router = await _mount(tester, container);
      await tester.pumpAndSettle();
      expect(find.byType(ProfileIdentityBlock), findsOneWidget);
      expect(find.byType(ProfileStatsCard), findsOneWidget);
      final edit = find.byWidgetPredicate(
        (w) => w is AppButton && w.elementId == 'profile.edit',
      );
      expect(
        tester.getTopLeft(find.byType(ProfileStatsCard)).dy,
        greaterThan(tester.getBottomLeft(find.byType(ProfileIdentityBlock)).dy),
      );
      expect(
        tester.getTopLeft(edit).dy,
        greaterThan(tester.getBottomLeft(find.byType(ProfileStatsCard)).dy),
      );
      await tester.ensureVisible(edit);
      await tester.tap(edit);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/edit');
    },
  );

  testWidgets(
    'module order/presence comes from data; Light retains its existing identity',
    (tester) async {
      var order = <String>['stats', 'identity', 'edit'];
      final container = _container(
        (_) async => {'profileSections': order, 'level': 11},
      );
      await _mount(tester, container);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.byType(ProfileStatsCard)).dy,
        lessThan(tester.getTopLeft(find.byType(ProfileIdentityBlock)).dy),
      );
      order = ['identity'];
      container.invalidate(accountMenuDataProvider);
      await tester.pumpAndSettle();
      expect(find.byType(ProfileIdentityBlock), findsOneWidget);
      expect(find.byType(ProfileStatsCard), findsNothing);
      expect(
        find.byWidgetPredicate(
          (w) => w is AppButton && w.elementId == 'profile.edit',
        ),
        findsNothing,
      );
      await _mount(tester, container, brightness: Brightness.light);
      await tester.pumpAndSettle();
      expect(find.byType(ProfileIdentityBlock), findsNothing);
      expect(find.byType(ProfileStatsCard), findsNothing);
      expect(
        find.byWidgetPredicate(
          (w) => w is AppButton && w.elementId == 'profile.edit',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Profile hides retained identity while the replacement account loads',
    (tester) async {
      final replacement = Completer<AccountMenuData>();
      final container = _container(
        (scope) => scope.userId == 'first'
            ? Future.value({
                'profileSections': ['identity', 'stats'],
                'level': 11,
              })
            : replacement.future,
      );
      await _mount(tester, container);
      await tester.pumpAndSettle();
      expect(find.text('@first'), findsOneWidget);
      container.read(sessionScopeProvider.notifier).advance('second');
      await tester.pump();
      expect(find.text('@first'), findsNothing);
      expect(find.byType(ProfileIdentityBlock), findsNothing);
      replacement.complete({
        'profileSections': ['identity'],
        'level': 2,
      });
      await tester.pumpAndSettle();
      expect(find.text('@second'), findsOneWidget);
      container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedOut);
      await tester.pumpAndSettle();
      expect(find.text('@second'), findsNothing);
      expect(find.byType(ProfileIdentityBlock), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
