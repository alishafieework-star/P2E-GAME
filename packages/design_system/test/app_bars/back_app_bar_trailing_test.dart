import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

// Master Page=Back 18618:13169 ends in "Trailing Icon · Notifications"
// 18618:13178 (D-409); the back-only mode hides the trailing slot.
Finder _key(String value) => find.byKey(ValueKey('test.bar.$value'));

Future<void> _mount(WidgetTester tester, BackAppBar config) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(402, 200);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppThemeFactory.build(brightness: Brightness.dark),
      home: Scaffold(
        appBar: AppBarScaffoldAdapter(
          content: AppBarContent(
            elementId: 'test.bar',
            runtimeLocator: const UiRuntimeLocator(
              routeName: 'test',
              routeInstanceId: 'back',
            ),
            configuration: config,
          ),
        ),
        body: const SizedBox(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('notifications trailing follows Master geometry', (tester) async {
    var taps = 0;
    await _mount(
      tester,
      BackAppBar.notifications(
        back: const AppBarAction(label: 'Back', onPressed: null),
        notifications: AppBarAction(
          label: 'Notifications',
          onPressed: () => taps++,
        ),
        artwork: const AssetAppIcon(
          AppIconId.notifications,
          style: AppIconStyle.outline,
          decorative: true,
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(_key('help.hit'), findsNothing);
    final hit = tester.getRect(_key('notifications.hit'));
    expect(hit.size, const Size.square(48));
    // 16px inline padding: the slot ends 16px from the end edge.
    expect(hit.right, 402 - 16);
    expect(tester.getSize(_key('back.surface')), const Size.square(32));
    expect(
      tester.getSize(
        find.descendant(
          of: _key('notifications.artwork'),
          matching: find.byType(AssetAppIcon),
        ),
      ),
      const Size.square(24),
    );
    await tester.tap(_key('notifications.hit'));
    expect(taps, 1);
    final config = tester
        .widget<AppBarContent>(find.byType(AppBarContent))
        .configuration;
    expect(config.actions.keys, ['back', 'notifications']);
  });

  testWidgets('back only hides the trailing slot', (tester) async {
    await _mount(
      tester,
      BackAppBar.backOnly(
        back: AppBarAction(label: 'Back', onPressed: () {}),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(_key('back.hit'), findsOneWidget);
    expect(_key('help.hit'), findsNothing);
    expect(_key('notifications.hit'), findsNothing);
  });

  testWidgets('default constructor keeps the help trailing', (tester) async {
    await _mount(
      tester,
      const BackAppBar(
        back: AppBarAction(label: 'Back', onPressed: null),
        help: AppBarAction(label: 'Help', onPressed: null),
      ),
    );
    expect(_key('help.hit'), findsOneWidget);
    expect(_key('notifications.hit'), findsNothing);
  });
}
