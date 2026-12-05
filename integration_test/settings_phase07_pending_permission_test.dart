import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/platform/address_location_adapter.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:path_provider/path_provider.dart';

class _Lifecycle extends WidgetsBindingObserver {
  final states = <AppLifecycleState>[];
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    states.add(state);
    debugPrint('LOCATION_PENDING_LIFECYCLE_${state.name}');
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'background cancels location while its native permission request is unanswered',
    (tester) async {
      final adapter = SystemAddressCurrentLocation(current: () => true);
      addTearDown(adapter.dispose);
      final lifecycle = _Lifecycle();
      final nonce = List.generate(
        16,
        (_) => Random.secure().nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
      final cache = await getTemporaryDirectory();
      final returned = File(
        '${cache.path}/settings-location-pending-$nonce.ack',
      );
      addTearDown(() async {
        if (await returned.exists()) await returned.delete();
      });
      WidgetsBinding.instance.addObserver(lifecycle);
      addTearDown(() => WidgetsBinding.instance.removeObserver(lifecycle));
      Object? outcome;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: UiIdentityScope(
            routeName: 'test.location.pending',
            child: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: AppButton(
                    elementId: 'test.location.request',
                    label: AppLocalizations.of(context)
                        .accountAddressMyLocation,
                    onPressed: () {
                      adapter.locate().then<void>(
                        (_) => outcome = 'unexpected point',
                        onError: (Object error) {
                          outcome = error;
                        },
                      );
                      debugPrint('LOCATION_PENDING_REQUESTED');
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(outcome, isNull);
      debugPrint('LOCATION_PENDING_ACK_$nonce');
      await tester.tap(find.byType(AppButton));
      // Host observes GrantPermissionsActivity, then navigates Home without
      // accepting/denying the prompt. No location fix or geocoder is supplied.
      // Native permission/background work must not await a rendered frame:
      // Android can suspend VSync while this Activity is not visible.
      await tester.runAsync(() async {
        final deadline = DateTime.now().add(const Duration(seconds: 90));
        while (DateTime.now().isBefore(deadline)) {
          // The unanswered OS dialog may remain above the paused Flutter
          // Activity. The native host verifies the same owned task foreground
          // and acknowledges only this nonce; it never answers the permission.
          if (lifecycle.states.contains(AppLifecycleState.paused) &&
              await returned.exists()) {
            await Future<void>.delayed(const Duration(milliseconds: 300));
            break;
          }
          await Future<void>.delayed(const Duration(milliseconds: 100));
        }
      });
      expect(lifecycle.states, contains(AppLifecycleState.paused));
      expect(
        await returned.exists(),
        isTrue,
        reason: 'Host must confirm the original owned native task return before test cleanup',
      );
      debugPrint('LOCATION_PENDING_OUTCOME ${outcome ?? 'still pending'}');
      expect(outcome, AddressLocationFailure.cancelled);
      await adapter.cancel();
      debugPrint('LOCATION_PENDING_BACKGROUND_CANCELLED');
    },
  );
}
