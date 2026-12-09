import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/src/tokens/generated/components/dialog_tokens.g.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  testWidgets('the dialog blocks the page and closes from its action', (
    tester,
  ) async {
    var under = 0;
    var closed = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        home: UiIdentityScope(
          routeName: 'test.dialog',
          child: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => under++,
                child: const Text('Under'),
              ),
              floatingActionButton: TextButton(
                onPressed: () => AppDialog.show<void>(
                  context: context,
                  elementId: 'dialog.app',
                  title: 'Couldn’t claim reward',
                  body: 'Nothing was added.',
                  actions: [
                    AppButton(
                      elementId: 'dialog.app.close',
                      label: 'Close',
                      onPressed: () {
                        closed++;
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Couldn’t claim reward'), findsOneWidget);
    final route = ModalRoute.of(tester.element(find.text('Close')));
    expect(route?.transitionDuration, DialogTokens.enter);
    expect(route?.reverseTransitionDuration, DialogTokens.exit);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(closed, 1);
    expect(find.text('Couldn’t claim reward'), findsNothing);
    await tester.tap(find.text('Under'));
    expect(under, 1);
  });

  testWidgets('tapping the scrim closes the dialog without the action', (
    tester,
  ) async {
    var closed = 0;
    var under = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        home: UiIdentityScope(
          routeName: 'test.dialog',
          child: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => under++,
                child: const Text('Under'),
              ),
              floatingActionButton: TextButton(
                onPressed: () => AppDialog.show<void>(
                  context: context,
                  elementId: 'dialog.app',
                  title: 'Couldn’t claim reward',
                  body: 'Nothing was added.',
                  actions: [
                    AppButton(
                      elementId: 'dialog.app.close',
                      label: 'Close',
                      onPressed: () {
                        closed++;
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Under'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(closed, 0);
    expect(under, 0);
    expect(find.text('Couldn’t claim reward'), findsNothing);
  });

  testWidgets('filter edits stay draft until Apply', (tester) async {
    Map<String, List<String>>? applied;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        home: UiIdentityScope(
          routeName: 'test.filter',
          child: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  applied = await AppFilterSheet.show(
                    context: context,
                    elementId: 'filter.sheet',
                    title: 'Filter',
                    clearLabel: 'Clear',
                    applyLabel: 'Apply',
                    initialSelection: const {
                      'type': ['quest'],
                    },
                    groups: const [
                      AppFilterGroup(
                        id: 'type',
                        title: 'Type',
                        options: [
                          AppFilterOption(id: 'quest', label: 'Quest'),
                          AppFilterOption(id: 'offer', label: 'Offer'),
                        ],
                      ),
                    ],
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Offer'));
    await tester.tap(find.text('Clear'));
    await tester.pump();
    expect(applied, isNull);
    await tester.tap(find.text('Quest'));
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(applied, {
      'type': ['quest'],
    });
  });
}
