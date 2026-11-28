import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  testWidgets('query can submit and clear once while retaining focus', (
    tester,
  ) async {
    final controller = TextEditingController();
    final focus = FocusNode();
    final changes = <String>[];
    final submissions = <String>[];
    addTearDown(controller.dispose);
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        home: UiIdentityScope(
          routeName: 'test.search',
          child: Scaffold(
            body: AppSearchField(
              elementId: 'test.search.field',
              controller: controller,
              hint: 'Find',
              clearLabel: 'Clear',
              focusNode: focus,
              onChanged: changes.add,
              onSubmitted: submissions.add,
            ),
          ),
        ),
      ),
    );
    final clear = find.byKey(const ValueKey('test.search.field.clear.hit'));
    final clearVisual = find.byKey(
      const ValueKey('test.search.field.clear.visual'),
    );
    expect(clear, findsNothing);
    await tester.enterText(find.byType(TextField), 'game');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    expect(submissions, ['game']);
    expect(tester.getSize(clearVisual), const Size.square(32));
    expect(tester.getSize(clear).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(clear).height, greaterThanOrEqualTo(48));
    await tester.tap(clear);
    await tester.pumpAndSettle();
    expect(controller.text, isEmpty);
    expect(changes, ['game', '']);
    expect(focus.hasFocus, isTrue);
    expect(clear, findsNothing);
  });
}
