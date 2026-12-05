import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_destinations.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_menu_providers.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_storage_controller.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/storage_category_row.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/storage_usage_ring.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/app/platform/account_managed_cache.dart';
import 'package:mygame_p2e/core/storage/account_json_store.dart';
import 'package:mygame_p2e/core/storage/file_json_store.dart';
import 'package:mygame_p2e/shared/platform/managed_cache.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';
import 'account_storage_controller_test.dart' show ControlledCache, inventory;

class _SignedIn extends SessionController {
  @override
  SessionStatus build() => SessionStatus.signedIn;
}

class _Scoped extends SessionScopeController {
  @override
  SessionScope build() =>
      const SessionScope(userId: 'fixture-a', sessionEpoch: 1);
}

class _TrackedCache implements ManagedCache {
  _TrackedCache(this.delegate);
  final ManagedCache delegate;
  Future<ManagedCacheInventory>? measured;
  Future<ManagedCacheClearResult>? cleared;
  @override
  Future<ManagedCacheInventory> measure() => measured = delegate.measure();
  @override
  Future<ManagedCacheClearResult> clear(Set<ManagedCacheCategory> selected) =>
      cleared = delegate.clear(selected);
}

Future<GoRouter> mount(
  WidgetTester tester,
  ManagedCache port, {
  double scale = 1,
  bool rtl = false,
  bool overview = false,
  bool settings = false,
}) async {
  tester.view.physicalSize = Size(
    scale == 1 ? 402 : 320,
    scale == 1 ? (overview ? 874 : 1096) : 640,
  );
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: settings
        ? '/account/settings'
        : overview
        ? '/account/data-storage'
        : '/account/storage-usage',
    routes: [
      for (final destination in [
        AccountDestination.settings,
        AccountDestination.dataStorage,
        AccountDestination.storageUsage,
      ])
        GoRoute(
          path: '/account/${destination.slug}',
          builder: (_, _) => UiIdentityScope(
            routeName: 'account.${destination.slug}',
            child: AccountDestinationScreen(destination),
          ),
        ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sessionControllerProvider.overrideWith(_SignedIn.new),
        sessionScopeProvider.overrideWith(_Scoped.new),
        accountStoragePortProvider.overrideWithValue(port),
        accountMenuDataProvider.overrideWith(
          (_) async => {
            'hasUnreadNotifications': true,
            'settingsSections': [
              {
                'kind': 'data',
                'rows': ['storage'],
              },
            ],
          },
        ),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        routerConfig: router,
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQueryData(
            padding: const EdgeInsets.fromLTRB(0, 54, 0, 12),
            textScaler: TextScaler.linear(scale),
          ),
          child: Directionality(
            textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
            child: RepaintBoundary(
              key: const ValueKey('storage.screen.capture'),
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

ControlledCache sourceFixture() => ControlledCache(
  inventory({
    // Explicit diagnostic input: source-displayed rounded MB values can sum to a
    // different displayed total. Runtime always sums exact measured bytes first.
    ManagedCacheCategory.gamesData: 297400000,
    ManagedCacheCategory.reelsAndVideos: 83200000,
    ManagedCacheCategory.images: 78200000,
    ManagedCacheCategory.cache: 51100000,
    ManagedCacheCategory.other: 58100000,
  }),
);

Finder clearButton() => find.byWidgetPredicate(
  (w) => w is AppButton && w.elementId == 'account.storage.clear',
);

void main() {
  testWidgets(
    'measurement failure and Retry retain the mounted completed ring without replay',
    (tester) async {
      final port = sourceFixture();
      await mount(tester, port);
      final ringState = tester.state(find.byType(StorageUsageRing));
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AccountDestinationScreen)),
      );
      port.failMeasure = true;
      await container.read(accountStorageControllerProvider.notifier).refresh();
      await tester.pumpAndSettle();
      expect(tester.state(find.byType(StorageUsageRing)), same(ringState));
      expect(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is StorageRingPainter,
        ),
        findsNothing,
      );
      port.failMeasure = false;
      final retry = find.byWidgetPredicate(
        (w) => w is AppButton && w.elementId == 'account.storage.retry',
      );
      await tester.ensureVisible(retry);
      await tester.tap(retry);
      await tester.pump();
      expect(tester.state(find.byType(StorageUsageRing)), same(ringState));
      final chart = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((w) => w.painter)
          .whereType<StorageRingPainter>()
          .single;
      expect(chart.visible, chart.layout);
      expect(chart.visible.values.fold(0.0, (a, b) => a + b), closeTo(1, 1e-9));
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'actual Settings trigger reaches overview and Storage; two source Backs restore caller',
    (tester) async {
      await mount(tester, sourceFixture(), settings: true);
      final entry = find.text('Data & storage');
      await tester.ensureVisible(entry);
      await tester.tap(entry);
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is AccountDestinationScreen &&
              w.destination == AccountDestination.dataStorage,
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Storage usage'));
      await tester.pumpAndSettle();
      expect(find.byType(StorageUsageRing), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('account.storage-usage.app-bar.back')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('account.data-storage.app-bar.back')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is AccountDestinationScreen &&
              w.destination == AccountDestination.settings,
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'actual FileJsonStore UI cleanup preserves protected and other-account files',
    (tester) async {
      await tester.runAsync(() async {
        final root = await Directory.systemTemp.createTemp(
          'settings-storage-ui-',
        );
        addTearDown(() async {
          final resolved = await root.resolveSymbolicLinks();
          final temp = await Directory.systemTemp.resolveSymbolicLinks();
          if (Directory(resolved).parent.path != temp ||
              !root.uri.pathSegments
                  .where((s) => s.isNotEmpty)
                  .last
                  .startsWith('settings-storage-ui-')) {
            throw StateError(
              'Refusing cleanup outside owned storage UI fixture',
            );
          }
          await Directory(resolved).delete(recursive: true);
        });
        final disk = FileJsonStore(Future.value(root));
        final first = AccountJsonStore(disk, 'fixture-a');
        final second = AccountJsonStore(disk, 'fixture-b');
        await first.write('game/en/sifu', '{"server":"downloaded"}');
        await first.write('bookmarks', '["saved-bookmark"]');
        await first.write('game/save/progress/level', 'protected-progress');
        await first.write('wallet', 'protected-wallet');
        await first.write('session', 'protected-session');
        await first.write('pending', 'protected-operation');
        await second.write('game/en/sifu', 'other-account');
        final port = _TrackedCache(
          AccountManagedJsonCache(first, current: () => true),
        );
        await mount(tester, port);
        await port.measured!;
        await tester.pumpAndSettle();
        expect(
          find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is StorageRingPainter,
          ),
          findsNothing,
        );
        await tester.ensureVisible(clearButton());
        expect(tester.widget<AppButton>(clearButton()).onPressed, isNotNull);
        await tester.tap(clearButton());
        await port.cleared!;
        await tester.pumpAndSettle();
        expect(
          tester.widget<AppButton>(clearButton()).label,
          'Clear cache · 0 B',
        );
        final protected = await Future.wait([
          first.read('game/en/sifu'),
          first.read('bookmarks'),
          first.read('game/save/progress/level'),
          first.read('wallet'),
          first.read('session'),
          first.read('pending'),
          second.read('game/en/sifu'),
        ]);
        expect(protected, [
          null,
          '["saved-bookmark"]',
          'protected-progress',
          'protected-wallet',
          'protected-session',
          'protected-operation',
          'other-account',
        ]);
        expect(tester.takeException(), isNull);
      });
      expect(tester.takeException(), isNull);
    },
  );

  for (final config in [(scale: 1.0, rtl: false), (scale: 2.0, rtl: true)]) {
    testWidgets(
      'source Storage selection/clear and full scroll ${config.scale}x RTL${config.rtl}',
      (tester) async {
        final port = sourceFixture();
        await mount(tester, port, scale: config.scale, rtl: config.rtl);
        final semantics = tester.ensureSemantics();
        await tester.pump();
        expect(find.byType(StorageUsageRing), findsOneWidget);
        expect(find.text('568'), findsOneWidget);
        try {
          expect(find.bySemanticsLabel('568'), findsOneWidget);
        } finally {
          semantics.dispose();
        }
        expect(find.text('Clear cache · 568 MB'), findsOneWidget);
        await captureProductEvidence(
          tester,
          find.byKey(const ValueKey('storage.screen.capture')),
          'phase09-storage-page-${config.scale.toInt()}x',
          configuration: {
            'source': '23168:228098',
            'scale': config.scale,
            'rtl': config.rtl,
            'scope': 'actual screen with explicit injected measurement fixture; no native capacity or policy claim',
          },
        );
        final reels = find.byWidgetPredicate(
          (w) =>
              w is StorageCategoryRow &&
              w.slice == StorageRingSlice.reelsAndVideos,
        );
        await tester.ensureVisible(reels);
        await tester.tap(reels);
        await tester.pumpAndSettle();
        await tester.ensureVisible(clearButton());
        expect(find.text('Clear cache · 485 MB'), findsOneWidget);
        await tester.tap(clearButton());
        await tester.pumpAndSettle();
        expect(port.clears, 1);
        expect(
          port.selected,
          ManagedCacheCategory.values.toSet()
            ..remove(ManagedCacheCategory.reelsAndVideos),
        );
        expect(port.data.measuredBytes, 83200000);
        final after = tester.widget<AppButton>(clearButton());
        expect(after.onPressed, isNull);
        expect(after.label, 'Clear cache · 0 B');
        await tester.ensureVisible(find.text('Game downloads'));
        await tester.pumpAndSettle();
        await captureProductEvidence(
          tester,
          find.byKey(const ValueKey('storage.screen.capture')),
          'phase09-storage-page-${config.scale.toInt()}x-after-clear',
          configuration: {
            'remainingBytes': port.data.measuredBytes,
            'scale': config.scale,
          },
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'real overview route opens Storage; Back preserves overview position',
    (tester) async {
      final router = await mount(tester, sourceFixture(), overview: true);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('storage.screen.capture')),
        'phase09-data-storage-page-1x',
        configuration: {
          'source': '23168:228054',
          'policies': 'unavailable, not fabricated On/Off values',
        },
      );
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -40),
      );
      await tester.pumpAndSettle();
      final before = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels;
      expect(before, greaterThan(0));
      await tester.tap(find.text('Storage usage'));
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is AccountDestinationScreen &&
              w.destination == AccountDestination.storageUsage,
        ),
        findsOneWidget,
      );
      expect(router.canPop(), isTrue);
      await tester.tap(
        find.byKey(const ValueKey('account.storage-usage.app-bar.back')),
      );
      await tester.pumpAndSettle();
      expect(
        router.routeInformationProvider.value.uri.path,
        '/account/data-storage',
      );
      expect(find.text('Data & storage'), findsOneWidget);
      expect(
        tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position
            .pixels,
        before,
      );
      await tester.ensureVisible(find.text('Maximum cache size'));
      await tester.pumpAndSettle();
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('storage.screen.capture')),
        'phase09-data-storage-page-1x-scrolled',
        configuration: {
          'source': '23168:228010',
          'scope': 'full-scroll reachability, no policy enforcement claim',
        },
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Data overview remains reachable at narrow2x without unknown policy defaults',
    (tester) async {
      await mount(tester, sourceFixture(), overview: true, scale: 2);
      await tester.ensureVisible(find.text('Maximum cache size'));
      await tester.pumpAndSettle();
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('storage.screen.capture')),
        'phase09-data-storage-page-2x-scrolled',
        configuration: {
          'source': '23168:228010',
          'scale': 2,
          'policies': 'unavailable',
        },
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'partial real-port inventory does not draw a fake complete ring',
    (tester) async {
      final port = ControlledCache(
        inventory({ManagedCacheCategory.cache: 321}),
      );
      await mount(tester, port);
      expect(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is StorageRingPainter,
        ),
        findsNothing,
      );
      expect(find.text('321 B'), findsOneWidget);
      final images = tester.widget<StorageCategoryRow>(
        find.byWidgetPredicate(
          (w) => w is StorageCategoryRow && w.slice == StorageRingSlice.images,
        ),
      );
      expect(images.onPressed, isNull);
      expect(images.sizeLabel, isNot('0 B'));
      await tester.ensureVisible(clearButton());
      await tester.tap(clearButton());
      await tester.pumpAndSettle();
      expect(port.selected, {ManagedCacheCategory.cache});
      expect(port.data.measuredBytes, 0);
    },
  );

  testWidgets('partial clear shows actual remaining sizes and explicit Retry', (
    tester,
  ) async {
    final port = sourceFixture()..partial = true;
    await mount(tester, port);
    await tester.ensureVisible(clearButton());
    await tester.tap(clearButton());
    await tester.pumpAndSettle();
    expect(port.data.measuredBytes, 284000000);
    final retry = find.byWidgetPredicate(
      (w) => w is AppButton && w.elementId == 'account.storage.retry',
    );
    await tester.ensureVisible(retry);
    port.partial = false;
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(port.clears, 2);
    expect(port.data.measuredBytes, 0);
    expect(retry, findsNothing);
    expect(tester.takeException(), isNull);
  });
}
