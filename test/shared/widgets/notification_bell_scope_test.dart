import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/notifications/notification_bell_scope.dart';
import 'package:mygame_p2e/shared/widgets/page_back_app_bar.dart';
import 'package:p2e_design_system/design_system.dart';

Widget _host({NotificationBellScope Function(Widget child)? scope}) {
  const bar = UiIdentityScope(
    routeName: 'bell.test',
    child: Scaffold(
      body: Column(
        children: [
          // PageBackAppBar.notifications cannot be const (record field).
          _Bar(),
        ],
      ),
    ),
  );
  return MaterialApp(
    theme: AppThemeFactory.build(
      brightness: Brightness.dark,
      skin: productSkin,
    ),
    home: scope == null ? bar : scope(bar),
  );
}

class _Bar extends StatelessWidget {
  const _Bar();
  @override
  Widget build(BuildContext context) => PageBackAppBar.notifications(
    elementId: 'bell.test.bar',
    backLabel: 'Back',
    notificationsLabel: 'Notifications',
    onBack: () {},
    hasUnread: false,
  );
}

void main() {
  testWidgets('without a scope the bell stays disabled', (tester) async {
    await tester.pumpWidget(_host());
    await tester.pump();
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('with a scope the bell opens the inbox once per tap', (
    tester,
  ) async {
    var opened = 0;
    await tester.pumpWidget(
      _host(
        scope: (child) => NotificationBellScope(
          hasUnread: true,
          onOpen: (_) => opened++,
          child: child,
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pump();
    expect(opened, 1);
  });

  testWidgets('a scope without a destination keeps the bell inert', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        scope: (child) =>
            NotificationBellScope(hasUnread: false, onOpen: null, child: child),
      ),
    );
    await tester.pump();
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
