import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/app.dart';
import 'package:mygame_p2e/app/platform/menu_feedback_adapter.dart';
import 'package:mygame_p2e/shared/platform/menu_feedback.dart';
import 'package:mygame_p2e/shared/preferences/device_audio_preferences.dart';
import 'package:p2e_design_system/design_system.dart';

class _NativePort implements MenuFeedbackPort {
  final native = SystemMenuFeedbackPort();
  final gains = <double>[];
  final receipts = <bool>[];
  @override
  Future<bool> play(double gain) async {
    gains.add(gain);
    final receipt = await native.play(gain);
    receipts.add(receipt);
    return receipt;
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Android actual control activation plays native Menu at Master times Menu',
    (tester) async {
      final port = _NativePort();
      final container = ProviderContainer(
        overrides: [menuFeedbackPortProvider.overrideWithValue(port)],
      );
      addTearDown(container.dispose);
      await container.read(deviceAudioLevelsProvider.future);
      var activations = 0;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: container.read(appDarkThemeProvider),
            home: UiIdentityScope(
              routeName: 'phase04.native-menu',
              child: Center(
                child: AppButton(
                  elementId: 'native.menu-feedback',
                  label: 'Menu feedback verification',
                  onPressed: () => activations++,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final button = find.byType(AppButton);
      await tester.tap(button);
      for (var i = 0; i < 100 && port.receipts.isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
      }
      expect(port.receipts, [true]);
      expect(port.gains.single, closeTo(.32, .0001));
      expect(activations, 1);
      await container
          .read(deviceAudioLevelsProvider.notifier)
          .setLevel(AudioVolume.menu, 0);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(port.receipts, hasLength(1));
      expect(activations, 2);
      await container
          .read(deviceAudioLevelsProvider.notifier)
          .setLevel(AudioVolume.menu, 50);
      await container
          .read(deviceAudioLevelsProvider.notifier)
          .setLevel(AudioVolume.master, 20);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.tap(button);
      for (var i = 0; i < 100 && port.receipts.length < 2; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
      }
      expect(port.receipts, [true, true]);
      expect(port.gains.last, closeTo(.1, .0001));
      expect(activations, 3);
      debugPrint(
        'Native Menu streams accepted at gain 0.32 and 0.10; zero produced no stream',
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
