import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as image;
import 'package:mygame_p2e/features/player_profile/src/presentation/account_destinations.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_menu_providers.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_storage_controller.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/storage_category_row.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/storage_summary.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/storage_usage_ring.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/app/platform/account_managed_cache.dart';
import 'package:mygame_p2e/app/platform/account_download_cache.dart';
import 'package:mygame_p2e/app/platform/account_profile_media_cache.dart';
import 'package:mygame_p2e/app/platform/game_details_store.dart';
import 'package:mygame_p2e/core/storage/account_json_store.dart';
import 'package:mygame_p2e/core/storage/file_json_store.dart';
import 'package:mygame_p2e/core/storage/json_store.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/games/games_data.dart';
import 'package:mygame_p2e/shared/platform/managed_cache.dart';
import 'package:mygame_p2e/shared/platform/device_storage.dart';
import 'package:mygame_p2e/shared/platform/device_data_usage.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_data_usage.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/settings_group.dart';
import 'package:mygame_p2e/shared/backend/profile_avatar_media.dart';

import '../../support/settings_capture.dart';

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

class _DeviceStorageFixture implements DeviceStoragePort {
  _DeviceStorageFixture(this.usage);
  final DeviceStorageUsage? Function() usage;
  int reads = 0;

  @override
  Future<DeviceStorageUsage?> readUsage() async {
    reads++;
    return usage();
  }
}

class _DataUsageFixture implements DeviceDataUsagePort {
  DeviceDataUsage value = (receivedBytes: 1000, sentBytes: 500);
  @override
  Future<DeviceDataUsage?> readUsage() async => value;
}

class _RetentionFixture implements CacheRetentionPort {
  CacheRetention value = CacheRetention.never;
  bool fail = false;
  int saves = 0;
  Completer<void>? pending;
  @override
  Future<CacheRetention> readRetention() async => value;
  @override
  Future<void> saveRetention(CacheRetention next) async {
    saves++;
    await pending?.future;
    if (fail) throw StateError('disk unavailable');
    value = next;
  }
}

class _LimitFixture implements CacheSizeLimitPort {
  CacheSizeLimit value = CacheSizeLimit.gigabyte;
  bool fail = false;
  int saves = 0;

  @override
  Future<CacheSizeLimit> readLimit() async => value;

  @override
  Future<void> saveLimit(CacheSizeLimit next) async {
    saves++;
    if (fail) throw StateError('disk unavailable');
    value = next;
  }
}

Future<GoRouter> _mount(
  WidgetTester tester,
  ManagedCache? port, {
  JsonStore? disk,
  DeviceStoragePort? deviceStorage,
  DeviceDataUsagePort? dataUsage,
  CacheRetentionPort? imageRetention,
  CacheRetentionPort? downloadRetention,
  CacheRetentionPort? reelRetention,
  CacheSizeLimitPort? cacheLimit,
  void Function(_TrackedCache)? track,
  double scale = 1,
  bool rtl = false,
  bool overview = false,
  bool settings = false,
  bool settle = true,
  Locale locale = const Locale('en'),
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
        deviceStoragePortProvider.overrideWithValue(deviceStorage),
        deviceDataUsagePortProvider.overrideWithValue(dataUsage),
        imageCacheRetentionPortProvider.overrideWithValue(imageRetention),
        downloadCacheRetentionPortProvider.overrideWithValue(downloadRetention),
        reelCacheRetentionPortProvider.overrideWithValue(reelRetention),
        cacheSizeLimitPortProvider.overrideWithValue(cacheLimit),
        if (disk != null) gameDetailsCacheStoreProvider.overrideWithValue(disk),
        if (disk != null)
          gameDetailsRepositoryProvider.overrideWith(
            (_) => const RemoteGameDetailsRepository(),
          ),
        if (port != null)
          accountStoragePortProvider.overrideWithValue(port)
        else
          accountStoragePortProvider.overrideWith((ref) {
            final managed = _TrackedCache(
              ref.watch(accountManagedCacheProvider)!,
            );
            track?.call(managed);
            return managed;
          }),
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
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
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
  if (settle) await tester.pumpAndSettle();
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
  // Persian review captures (docs/RTL/setting), opt-in; fixtures are display
  // inputs for the Figma FA frames only.
  if (const bool.fromEnvironment('CAPTURE_SETTINGS')) {
    for (final overview in [false, true]) {
      testWidgets('fa capture storage overview=$overview', (tester) async {
        await _mount(
          tester,
          sourceFixture(),
          overview: overview,
          rtl: true,
          locale: const Locale('fa'),
          imageRetention: _RetentionFixture(),
          downloadRetention: _RetentionFixture(),
          reelRetention: _RetentionFixture(),
          cacheLimit: _LimitFixture(),
          deviceStorage: _DeviceStorageFixture(
            () => (appBytes: 568000000, volumeBytes: 64000000000),
          ),
          dataUsage: _DataUsageFixture(),
        );
        await captureSettings(
          tester,
          overview ? 'p3-data-storage-full-fa' : 'p3-storage-usage-full-fa',
        );
      });
    }
  }

  testWidgets(
    'selection removes sectors and renormalizes the remaining measured shares',
    (tester) async {
      await _mount(
        tester,
        ControlledCache(
          inventory({
            ManagedCacheCategory.images: 30,
            ManagedCacheCategory.cache: 70,
          }),
        ),
      );
      StorageUsageRing ring() =>
          tester.widget<StorageUsageRing>(find.byType(StorageUsageRing));
      Finder row(StorageRingSlice slice) => find.byWidgetPredicate(
        (w) => w is StorageCategoryRow && w.slice == slice,
      );
      final state = tester.state(find.byType(StorageUsageRing));
      expect(ring().values!.fractions[StorageRingSlice.images], .3);
      await tester.ensureVisible(row(StorageRingSlice.cache));
      await tester.tap(row(StorageRingSlice.cache));
      await tester.pumpAndSettle();
      expect(tester.state(find.byType(StorageUsageRing)), same(state));
      expect(ring().values!.fractions[StorageRingSlice.images], 1);
      expect(ring().values!.fractions[StorageRingSlice.cache], 0);
      expect(
        tester.widget<StorageCategoryRow>(row(StorageRingSlice.images)).share,
        '100%',
      );
      expect(
        tester.widget<StorageCategoryRow>(row(StorageRingSlice.cache)).share,
        isEmpty,
      );
      expect(find.text('Clear cache · 30 B'), findsOneWidget);
      await tester.tap(row(StorageRingSlice.images));
      await tester.pumpAndSettle();
      expect(ring().values!.fractions.values, everyElement(0));
      expect(find.text('Clear cache · 0 B'), findsOneWidget);
    },
  );
  testWidgets(
    'Storage measures and clears an actual orphan APK through Games data',
    (tester) async {
      late File file;
      late _TrackedCache tracked;
      await tester.runAsync(() async {
        final root = await Directory.systemTemp.createTemp('settings-apk-ui-');
        addTearDown(() => root.delete(recursive: true));
        final transfer = await Directory('${root.path}/transfer-crashed')
            .create();
        file = await File('${transfer.path}/game.apk')
            .writeAsBytes(List.filled(321, 7));
        final owner = AccountDownloadCache(
          () async => root,
          current: () => true,
        );
        tracked = _TrackedCache(owner);
        await _mount(tester, tracked, settle: false);
        await tester.pump();
        await tracked.measured!;
        await tester.pumpAndSettle();
        expect(find.text('Clear cache · 321 B'), findsOneWidget);
        expect(find.text('Games data'), findsOneWidget);
      });
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('storage.screen.capture')),
        'phase09-orphan-download-d348',
        configuration: {
          'source': '23168:228098',
          'scope':
              'Real app-owned archive and Storage route, diagnostic account',
        },
      );
      await tester.runAsync(() async {
        await tester.ensureVisible(clearButton());
        await tester.tap(clearButton());
        await tracked.cleared!;
        await tester.pumpAndSettle();
        expect(await file.exists(), isFalse);
        expect(find.text('Clear cache · 0 B'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    },
  );
  for (final target in ['images', 'downloads', 'reels']) {
    final images = target == 'images';
    final reels = target == 'reels';
    final prefix = switch (target) {
      'images' => 'image',
      'reels' => 'reel',
      _ => 'download',
    };
    final initial = reels ? CacheRetention.week : CacheRetention.never;
    testWidgets(
      '$target retention discards Back and preserves draft on failed Save',
      (tester) async {
        final retention = _RetentionFixture()..value = initial;
        await _mount(
          tester,
          sourceFixture(),
          imageRetention: images ? retention : null,
          downloadRetention: target == 'downloads' ? retention : null,
          reelRetention: reels ? retention : null,
          deviceStorage: images
              ? null
              : _DeviceStorageFixture(
                  () => (appBytes: 640000000, volumeBytes: 64000000000),
                ),
        );
        final entry = find.byWidgetPredicate(
          (w) =>
              w is SettingsRow &&
              w.elementId == 'account.storage.retention.$target',
        );
        await tester.ensureVisible(entry);
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: entry,
            matching: find.text(reels ? '1 week' : 'Never'),
          ),
          findsOneWidget,
        );
        if (!images) {
          await captureProductEvidence(
            tester,
            find.byKey(const ValueKey('storage.screen.capture')),
            reels
                ? 'phase09-reel-retention-row-d353'
                : 'phase09-download-retention-row-d351',
            configuration: {
              'source': '23168:228098',
              'measurements': 'Diagnostic values; production reads real bytes',
            },
          );
        }
        await tester.tap(entry);
        await tester.pumpAndSettle();
        await tester.tap(find.text(reels ? 'Never' : '1 week'));
        await tester.pumpAndSettle();
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(retention.value, initial);
        expect(retention.saves, 0);
        await tester.tap(entry);
        await tester.pumpAndSettle();
        await tester.tap(find.text('1 month'));
        await tester.pumpAndSettle();
        final save = find.byWidgetPredicate(
          (w) =>
              w is AppButton &&
              w.elementId == 'account.storage.$prefix-retention.save',
        );
        retention.fail = true;
        await tester.tap(save);
        await tester.pumpAndSettle();
        expect(retention.value, initial);
        expect(find.text('1 month'), findsOneWidget);
        expect(
          find.text(switch (target) {
            'images' => 'Could not save image retention. Try again.',
            'reels' => 'Could not save video retention. Try again.',
            _ => 'Could not save game download retention. Try again.',
          }),
          findsOneWidget,
        );
        await captureProductEvidence(
          tester,
          find.byKey(const ValueKey('storage.screen.capture')),
          switch (target) {
            'images' => 'phase09-image-retention-retry-d347',
            'reels' => 'phase09-reel-retention-retry-d353',
            _ => 'phase09-download-retention-retry-d351',
          },
          configuration: {
            'source': switch (target) {
              'images' => '23168:228169',
              'reels' => '23168:228167',
              _ => '23168:228171',
            },
            'status':
                'Provisional picker using existing Settings rows and AppSheet',
          },
        );
        retention.fail = false;
        await tester.tap(save);
        await tester.pumpAndSettle();
        expect(retention.value, CacheRetention.month);
        expect(retention.saves, 2);
        expect(save, findsNothing);
        expect(
          find.descendant(of: entry, matching: find.text('1 month')),
          findsOneWidget,
        );
      },
    );
  }
  for (final config in [(scale: 1.0, rtl: false), (scale: 2.0, rtl: true)]) {
    testWidgets(
      'shared media retention applies both owners and retries partial Save ${config.scale}',
      (tester) async {
        final images = _RetentionFixture();
        final reels = _RetentionFixture()..value = CacheRetention.week;
        await _mount(
          tester,
          sourceFixture(),
          overview: true,
          imageRetention: images,
          reelRetention: reels,
          scale: config.scale,
          rtl: config.rtl,
        );
        final row = find.byWidgetPredicate(
          (w) => w is SettingsRow && w.elementId == 'account.data-storage.keep',
        );
        await tester.ensureVisible(row);
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: row, matching: find.text('Custom')),
          findsOneWidget,
        );
        await tester.tap(row);
        await tester.pumpAndSettle();
        final save = find.byWidgetPredicate(
          (w) =>
              w is AppButton &&
              w.elementId == 'account.storage.media-retention.save',
        );
        expect(tester.widget<AppButton>(save).onPressed, isNull);
        await tester.tap(find.text('1 month'));
        await tester.pumpAndSettle();
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(images.saves, 0);
        expect(reels.saves, 0);
        await tester.tap(row);
        await tester.pumpAndSettle();
        await tester.tap(find.text('1 month'));
        await tester.pumpAndSettle();
        reels.fail = true;
        await tester.ensureVisible(save);
        await tester.tap(save);
        await tester.pumpAndSettle();
        expect(images.value, CacheRetention.month);
        expect(reels.value, CacheRetention.week);
        expect(
          find.text(
            'Could not apply retention to all media. Try again to finish updating images and reels.',
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        if (config.scale == 1) {
          await captureProductEvidence(
            tester,
            find.byKey(const ValueKey('storage.screen.capture')),
            'phase09-shared-media-retention-retry-d361',
            configuration: {
              'source': '23168:228043',
              'status': 'Provisional shared picker with partial failure',
            },
          );
        }
        reels.fail = false;
        await tester.ensureVisible(save);
        await tester.tap(save);
        await tester.pumpAndSettle();
        expect(images.value, CacheRetention.month);
        expect(reels.value, CacheRetention.month);
        expect(save, findsNothing);
        expect(
          find.descendant(of: row, matching: find.text('1 month')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'shared retention stops before the next owner when the account changes',
    (tester) async {
      final images = _RetentionFixture()..pending = Completer<void>();
      final reels = _RetentionFixture();
      await _mount(
        tester,
        sourceFixture(),
        overview: true,
        imageRetention: images,
        reelRetention: reels,
      );
      final row = find.byWidgetPredicate(
        (w) => w is SettingsRow && w.elementId == 'account.data-storage.keep',
      );
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(tester.element(row));
      await tester.tap(row);
      await tester.pumpAndSettle();
      await tester.tap(find.text('1 month'));
      await tester.pumpAndSettle();
      final save = find.byWidgetPredicate(
        (w) =>
            w is AppButton &&
            w.elementId == 'account.storage.media-retention.save',
      );
      await tester.tap(save);
      await tester.pump();
      expect(images.saves, 1);
      expect(tester.widget<AppButton>(save).onPressed, isNull);
      container.read(sessionScopeProvider.notifier).advance('fixture-b');
      await tester.pumpAndSettle();
      images.pending!.complete();
      await tester.pumpAndSettle();
      expect(reels.saves, 0);
      expect(save, findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  for (final config in [(scale: 1.0, rtl: false), (scale: 2.0, rtl: true)]) {
    testWidgets(
      'Data usage opens actual received/sent and refreshes on resume ${config.scale}',
      (tester) async {
        final usage = _DataUsageFixture();
        await _mount(
          tester,
          sourceFixture(),
          overview: true,
          dataUsage: usage,
          scale: config.scale,
          rtl: config.rtl,
        );
        final row = find.byWidgetPredicate(
          (w) => w is SettingsRow && w.elementId == 'account.data-storage.data',
        );
        await tester.ensureVisible(row);
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: row, matching: find.text('1.5 KB')),
          findsOneWidget,
        );
        await tester.tap(row);
        await tester.pumpAndSettle();
        expect(find.text('Received'), findsOneWidget);
        expect(find.text('Sent'), findsOneWidget);
        expect(find.text('500 B'), findsOneWidget);
        expect(find.text('1 KB'), findsOneWidget);
        if (config.scale == 1) {
          await captureProductEvidence(
            tester,
            find.byKey(const ValueKey('storage.screen.capture')),
            'phase09-data-usage-sheet-d364',
            configuration: {
              'source': '23168:228023',
              'status': 'Provisional OS traffic snapshot details',
              'receivedBytes': 1000,
              'sentBytes': 500,
            },
          );
        }
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        usage.value = (receivedBytes: 1500, sentBytes: 500);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: row, matching: find.text('2 KB')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'overview cache limit shows the applied value, discards Back and retries Save',
    (tester) async {
      final limit = _LimitFixture();
      await _mount(tester, sourceFixture(), overview: true, cacheLimit: limit);
      final row = find.byWidgetPredicate(
        (w) =>
            w is SettingsRow && w.elementId == 'account.data-storage.maximum',
      );
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: row, matching: find.text('1 GB')),
        findsOneWidget,
      );
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('storage.screen.capture')),
        'phase09-cache-limit-row-d352',
        configuration: {'source': '23168:228054', 'row': '23168:228089'},
      );
      await tester.tap(row);
      await tester.pumpAndSettle();
      await tester.tap(find.text('500 MB'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(limit.saves, 0);
      await tester.tap(row);
      await tester.pumpAndSettle();
      await tester.tap(find.text('500 MB'));
      await tester.pumpAndSettle();
      final save = find.byWidgetPredicate(
        (w) =>
            w is AppButton &&
            w.elementId == 'account.data-storage.cache-size.save',
      );
      limit.fail = true;
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(limit.value, CacheSizeLimit.gigabyte);
      expect(
        find.text('Could not apply the cache limit. Try again.'),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsOneWidget);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('storage.screen.capture')),
        'phase09-cache-limit-retry-d352',
        configuration: {
          'source': '23168:228089',
          'appearance': 'Provisional AppSheet',
        },
      );
      limit.fail = false;
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(limit.saves, 2);
      expect(save, findsNothing);
      expect(
        find.descendant(of: row, matching: find.text('500 MB')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'phone footprint is independent of the cache and refreshes after clear',
    (tester) async {
      final port = sourceFixture();
      final storage = _DeviceStorageFixture(
        () => (
          appBytes: port.clears == 0 ? 640000000 : 72000000,
          volumeBytes: 64000000000,
        ),
      );
      await _mount(tester, port, deviceStorage: storage);
      final summary = find.byType(StorageSummary);
      expect(tester.widget<StorageSummary>(summary).phoneFraction, 0.01);
      expect(
        find.text('My Game uses 1% of your phone storage.'),
        findsOneWidget,
      );
      expect(find.text('Clear cache · 568 MB'), findsOneWidget);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('storage.screen.capture')),
        'phase09-storage-capacity-d346',
        configuration: {
          'source': '23168:228098',
          'scope': 'Storage route with separate app footprint and managed cache fixtures',
        },
      );
      await tester.ensureVisible(clearButton());
      await tester.tap(clearButton());
      await tester.pumpAndSettle();
      expect(storage.reads, 2);
      expect(
        tester.widget<StorageSummary>(summary).phoneFraction,
        72000000 / 64000000000,
      );
      expect(
        find.text('My Game uses 0.1% of your phone storage.'),
        findsOneWidget,
      );
      expect(find.text('Clear cache · 0 B'), findsOneWidget);
    },
  );

  testWidgets(
    'partial cache preserves independent capacity and labels small usage',
    (tester) async {
      final port = ControlledCache(
        inventory({ManagedCacheCategory.cache: 1200}),
      );
      final storage = _DeviceStorageFixture(
        () => (appBytes: 30000000, volumeBytes: 64000000000),
      );
      await _mount(tester, port, deviceStorage: storage, scale: 2, rtl: true);
      expect(
        find.text('My Game uses less than 0.1% of your phone storage.'),
        findsOneWidget,
      );
      expect(find.text('Measured storage'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'measurement failure and Retry retain the mounted completed ring without replay',
    (tester) async {
      final port = sourceFixture();
      await _mount(tester, port);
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
      await _mount(tester, sourceFixture(), settings: true);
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
        find.byKey(const ValueKey('account.storage-usage.app-bar.back.hit')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('account.data-storage.app-bar.back.hit')),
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
        final reelKey = 'reel-media/${'a' * 64}';
        const video = '{"bytes":"AAAA","expires":4102444800000}';
        await first.write(reelKey, video);
        await second.write(reelKey, video);
        await first.write('game/en/sifu', '{"server":"downloaded"}');
        final photo = ProfileAvatarMedia.fromSelection(
          Uint8List.fromList(image.encodePng(image.Image(width: 4, height: 4))),
        ).toJson();
        final avatar = AccountProfileMediaCache(first, current: () => true);
        await avatar.recordAvatar(
          photo,
          revision: avatar.revision,
          stillCurrent: () => true,
        );
        await first.write('bookmarks', '["saved-bookmark"]');
        await first.write('game/save/progress/level', 'protected-progress');
        await first.write('wallet', 'protected-wallet');
        await first.write('session', 'protected-session');
        await first.write('pending', 'protected-operation');
        await second.write('game/en/sifu', 'other-account');
        late _TrackedCache port;
        await _mount(
          tester,
          null,
          disk: disk,
          settings: true,
          track: (value) => port = value,
        );
        await tester.tap(find.text('Data & storage'));
        await tester.pump();
        await port.measured!;
        await tester.pumpAndSettle();
        await tester.tap(find.text('Storage usage'));
        await tester.pumpAndSettle();
        await port.measured!;
        await tester.pumpAndSettle();
        expect(
          find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is StorageRingPainter,
          ),
          findsOneWidget,
        );
        Finder category(StorageRingSlice slice) => find.byWidgetPredicate(
          (widget) => widget is StorageCategoryRow && widget.slice == slice,
        );
        final images = category(StorageRingSlice.images);
        final reels = category(StorageRingSlice.reelsAndVideos);
        expect(
          tester.widget<StorageCategoryRow>(reels).sizeLabel,
          '${video.length} B',
        );
        expect(
          tester.widget<StorageCategoryRow>(images).sizeLabel,
          isNot('0 B'),
        );
        final details = category(StorageRingSlice.cache);
        await tester.ensureVisible(details);
        await tester.tap(details);
        await tester.pumpAndSettle();
        await tester.ensureVisible(clearButton());
        expect(tester.widget<AppButton>(clearButton()).onPressed, isNotNull);
        await tester.tap(clearButton());
        await port.cleared!;
        await tester.pumpAndSettle();
        expect(
          tester.widget<AppButton>(clearButton()).label,
          'Clear cache · 0 B',
        );
        expect(tester.widget<StorageCategoryRow>(images).sizeLabel, '0 B');
        expect(tester.widget<StorageCategoryRow>(reels).sizeLabel, '0 B');
        expect(await first.read(reelKey), isNull);
        expect(await second.read(reelKey), video);
        expect(await avatar.readAvatar(), isNull);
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
          '{"server":"downloaded"}',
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
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('storage.screen.capture')),
        'phase09-storage-avatar-cache-d344',
        configuration: {
          'source': '23168:228178',
          'input': 'Real disk after clearing only Images, with game details retained',
        },
      );
    },
  );

  for (final config in [(scale: 1.0, rtl: false), (scale: 2.0, rtl: true)]) {
    testWidgets(
      'source Storage selection/clear and full scroll ${config.scale}x RTL${config.rtl}',
      (tester) async {
        final port = sourceFixture();
        await _mount(tester, port, scale: config.scale, rtl: config.rtl);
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
      final router = await _mount(tester, sourceFixture(), overview: true);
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
        find.byKey(const ValueKey('account.storage-usage.app-bar.back.hit')),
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
      await _mount(tester, sourceFixture(), overview: true, scale: 2);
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
    'partial inventory draws measured subtotal and keeps unknown rows unavailable',
    (tester) async {
      final port = ControlledCache(
        inventory({ManagedCacheCategory.cache: 321}),
      );
      await _mount(tester, port);
      expect(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is StorageRingPainter,
        ),
        findsOneWidget,
      );
      final ring = tester.widget<StorageUsageRing>(
        find.byType(StorageUsageRing),
      );
      expect(ring.values!.fractions[StorageRingSlice.cache], 1);
      expect(ring.values!.fractions[StorageRingSlice.other], 0);
      expect(find.text('321 B'), findsOneWidget);
      expect(find.text('Measured storage'), findsOneWidget);
      expect(find.text('321'), findsOneWidget);
      final images = tester.widget<StorageCategoryRow>(
        find.byWidgetPredicate(
          (w) => w is StorageCategoryRow && w.slice == StorageRingSlice.images,
        ),
      );
      expect(images.onPressed, isNull);
      expect(images.sizeLabel, isNot('0 B'));
      expect(images.share, isEmpty);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('storage.screen.capture')),
        'phase09-measured-subtotal-d360',
        configuration: {
          'source': '23168:228098',
          'measured': {'cache': 321},
          'unknown': ['gamesData', 'reelsAndVideos', 'images', 'other'],
          'presentation': 'D-360 measured subtotal, provisional partial state',
        },
      );
      await tester.ensureVisible(clearButton());
      await tester.tap(clearButton());
      await tester.pumpAndSettle();
      expect(port.selected, {ManagedCacheCategory.cache});
      expect(port.data.measuredBytes, 0);
      expect(
        tester
            .widget<StorageUsageRing>(find.byType(StorageUsageRing))
            .values!
            .fractions
            .values
            .every((value) => value == 0),
        isTrue,
      );
    },
  );

  testWidgets('partial clear shows actual remaining sizes and explicit Retry', (
    tester,
  ) async {
    final port = sourceFixture()..partial = true;
    await _mount(tester, port);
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
