import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/domain/account_sessions.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_menu_providers.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_help_sheet.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_signout_sheet.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_switcher_controller.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_switcher_sheet.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/settings_capture.dart';

// Persian Settings review captures (docs/RTL/setting). Opt-in with
// `--dart-define=CAPTURE_SETTINGS=true`; each PNG is named after its Figma FA
// frame id and compared by eye. Fixtures only: no product data lives in widgets.

final class _Sessions implements AccountSessions {
  @override
  Future<AccountRoster> load() async => AccountRoster(
    accounts: const [
      RememberedAccount(
        id: 'one',
        username: 'ardeshir_r',
        contact: '+989128279503',
      ),
    ],
    activeId: 'one',
  );

  @override
  Future<AccountSelectionResult> select(String id) async =>
      AccountSelectionResult.switched;
}

Widget _app(Widget child, {required String locale}) {
  final container = ProviderContainer(
    overrides: [
      accountSessionsProvider.overrideWithValue(_Sessions()),
      accountAdditionAvailableProvider.overrideWithValue(true),
    ],
  );
  addTearDown(container.dispose);
  container
      .read(sessionControllerProvider.notifier)
      .update(SessionStatus.signedIn);
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppThemeFactory.build(
        brightness: Brightness.dark,
        skin: productSkin,
      ),
      locale: Locale(locale),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: UiIdentityScope(routeName: 'capture', child: child),
    ),
  );
}

void main() {
  void frame(WidgetTester tester) {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('21061:171414 Switch Account', (tester) async {
    frame(tester);
    await tester.pumpWidget(
      _app(
        AccountSwitcherSheet(
          onClose: () {},
          onAddAccount: () {},
          onSelected: (_) {},
        ),
        locale: 'fa',
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await captureSettings(tester, '21061-171414-switch-account-fa');
  });

  testWidgets('21061:171719 Help and Support', (tester) async {
    frame(tester);
    await tester.pumpWidget(_app(const AccountHelpSheet(), locale: 'fa'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await captureSettings(tester, '21061-171719-help-fa');
  });

  testWidgets('21061:171794 Sign Out', (tester) async {
    frame(tester);
    await tester.pumpWidget(_app(const AccountSignoutSheet(), locale: 'fa'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await captureSettings(tester, '21061-171794-sign-out-fa');
  });
}
