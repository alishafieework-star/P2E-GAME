import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_menu_status_view.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  testWidgets('unavailable account keeps Try again and Log out', (
    tester,
  ) async {
    var retried = 0;
    var loggedOut = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        home: UiIdentityScope(
          routeName: 'account.menu',
          child: AccountMenuStatusView(
            close: const SizedBox.shrink(),
            message: 'Unavailable',
            retryLabel: 'Try again',
            onRetry: () => retried++,
            logoutLabel: 'Log out',
            onLogout: () => loggedOut++,
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Try again'));
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect((retried, loggedOut), (1, 1));
  });
}
