// OS acquisition test: manual permission or an owned emulator permission fixture.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/platform/address_location_adapter.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const accuracy = String.fromEnvironment(
    'SETTINGS_LOCATION_ACCURACY',
    defaultValue: 'precise',
  );
  testWidgets(
    'OS current location acquires one foreground point with authorized $accuracy fixture',
    (tester) async {
      final adapter = SystemAddressCurrentLocation(current: () => true);
      addTearDown(adapter.dispose);
      Future<AddressCoordinate>? point;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: UiIdentityScope(
            routeName: 'test.settings.location',
            child: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: AppButton(
                    elementId: 'test.address-location.request',
                    label: AppLocalizations.of(context)
                        .accountAddressMyLocation,
                    onPressed: () {
                      point = adapter.locate();
                      point!.ignore();
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(point, isNull);
      await tester.tap(find.byType(AppButton));
      await tester.pumpAndSettle();
      expect(point, isNotNull);
      // Permission UI is OS-owned. The operator may grant foreground access here.
      // Emulator test fixes may be supplied with `adb emu geo fix` after granting.
      // No provider/geocoder result, map rendering or precise-address claim follows.
      final coordinate = await tester.runAsync(
        () => point!.timeout(const Duration(minutes: 2)),
      );
      expect(coordinate, isNotNull);
      expect(
        coordinate!.latitude,
        allOf(greaterThanOrEqualTo(-90), lessThanOrEqualTo(90)),
      );
      expect(
        coordinate.longitude,
        allOf(greaterThanOrEqualTo(-180), lessThanOrEqualTo(180)),
      );
      await adapter.cancel();
    },
  );
}
