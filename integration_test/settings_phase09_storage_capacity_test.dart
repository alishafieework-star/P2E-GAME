import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/platform/device_storage_adapter.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/storage_summary.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('routed Storage draws the installed app footprint from the OS', (
    tester,
  ) async {
    const port = SystemDeviceStorage();
    final usage = await port.readUsage();
    expect(usage, isNotNull);
    final footprint = usage!;
    expect(footprint.appBytes, greaterThan(0));
    expect(footprint.volumeBytes, greaterThan(footprint.appBytes));

    final container = ProviderContainer(
      overrides: [
        deviceStoragePortProvider.overrideWithValue(port),
        accountMenuDataProvider.overrideWith(
          (_) async => {
            'settingsSections': [
              {
                'kind': 'data',
                'rows': ['storage'],
              },
            ],
          },
        ),
      ],
    );
    addTearDown(container.dispose);
    container
        .read(sessionScopeProvider.notifier)
        .advance('device-storage-test');
    container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedIn);
    final router = GoRouter(
      initialLocation: '/account/data-storage',
      routes: [
        for (final destination in [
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
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Storage usage'));
    await tester.pumpAndSettle();
    final summary = find.byType(StorageSummary);
    for (var attempt = 0; attempt < 120; attempt++) {
      if (summary.evaluate().isNotEmpty &&
          tester.widget<StorageSummary>(summary).phoneFraction != null) {
        break;
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await tester.pump();
    }
    final meter = tester.widget<StorageSummary>(summary);
    expect(
      meter.phoneFraction,
      closeTo(footprint.appBytes / footprint.volumeBytes, 0.001),
    );
    expect(meter.capacityNote, startsWith('My Game uses '));
    expect(find.text(meter.capacityNote), findsOneWidget);
    expect(meter.values, isNull);

    final evidence = <String, Object?>{
      ...{'appBytes': footprint.appBytes, 'volumeBytes': footprint.volumeBytes},
      'renderedFraction': meter.phoneFraction,
      'renderedLabel': meter.capacityNote,
      'cacheInventorySupplied': false,
      'route': '/account/storage-usage',
    };
    binding.reportData = evidence;
    debugPrint('DEVICE_STORAGE_RESULT ${jsonEncode(evidence)}');
  });
}
