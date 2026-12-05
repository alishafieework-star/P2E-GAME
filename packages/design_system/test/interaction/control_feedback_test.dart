import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

Future<void> host(
  WidgetTester tester,
  Widget child,
  List<ControlFeedbackEvent> events,
) async {
  final base = AppThemeFactory.build(brightness: Brightness.dark);
  await tester.pumpWidget(
    MaterialApp(
      theme: base.copyWith(
        extensions: [...base.extensions.values, ControlFeedback(events.add)],
      ),
      home: UiIdentityScope(
        routeName: 'feedback-test',
        child: Scaffold(body: Center(child: child)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'activation forwards once while cancellation and inactive controls stay quiet',
    (tester) async {
      final events = <ControlFeedbackEvent>[];
      var activated = 0;
      final button = AppButton(
        elementId: 'feedback.button',
        label: 'Action',
        onPressed: () => activated++,
      );
      await host(tester, button, events);
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(AppButton)),
      );
      await gesture.moveBy(const Offset(0, -150));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(events, isEmpty);
      await tester.tap(find.byType(AppButton));
      await tester.pumpAndSettle();
      expect(activated, 1);
      expect(events, [ControlFeedbackEvent.activation]);
      await host(
        tester,
        const AppButton(
          elementId: 'feedback.inactive',
          label: 'Action',
          onPressed: null,
        ),
        events,
      );
      await tester.tap(find.byType(AppButton));
      expect(events, [ControlFeedbackEvent.activation]);
    },
  );

  testWidgets(
    'manual editing reports its kind and preserves the original callback',
    (tester) async {
      final events = <ControlFeedbackEvent>[];
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      String? changed;
      await host(
        tester,
        SizedBox(
          width: 370,
          child: AppTextField(
            elementId: 'feedback.field',
            label: 'Name',
            options: FieldInputOptions(
              controller: controller,
              onChanged: (value) => changed = value,
            ),
          ),
        ),
        events,
      );
      controller.text = 'programmatic';
      await tester.pump();
      expect(events, isEmpty);
      await tester.enterText(find.byType(TextField), 'typed value');
      expect(changed, 'typed value');
      expect(events, [ControlFeedbackEvent.textEdit]);
    },
  );
}
