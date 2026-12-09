import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_motion.g.dart';
import 'package:mygame_p2e/shared/widgets/confirmation_toast.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  testWidgets('a new confirmation replaces the previous message', (
    tester,
  ) async {
    final dismissed = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => ConfirmationToast.show(
                context,
                message: 'First',
                onDismiss: () => dismissed.add('first'),
              ),
              child: const Text('Show'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Show'));
    await tester.pump();
    expect(find.text('First'), findsOneWidget);
    ConfirmationToast.show(
      tester.element(find.text('Show')),
      message: 'Second',
      onDismiss: () => dismissed.add('second'),
    );
    await tester.pump();
    expect(dismissed, ['first']);
    expect(find.text('First'), findsNothing);
    expect(find.text('Second'), findsOneWidget);
    await tester.pump(MissionMotion.toastHold);
    await tester.pump(MissionMotion.toastFade);
    expect(dismissed, ['first', 'second']);
    expect(find.text('Second'), findsNothing);
  });
}
