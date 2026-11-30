import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/player_profile/src/domain/account_sessions.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_menu_providers.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_switcher_controller.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_switcher_sheet.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_switcher_list.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

final _roster = AccountRoster(
  accounts: const [
    RememberedAccount(
      id: 'one',
      username: 'Server One',
      contact: '+989110001111',
    ),
    RememberedAccount(
      id: 'two',
      username: 'Server Two',
      contact: '+989110002111',
    ),
  ],
  activeId: 'one',
);

final class _Sessions implements AccountSessions {
  final initial = Completer<AccountRoster>();
  Future<AccountSelectionResult> Function()? selection;
  int calls = 0;
  @override
  Future<AccountRoster> load() => initial.future;
  @override
  Future<AccountSelectionResult> select(String id) async {
    calls++;
    expect(id, 'two');
    return selection?.call() ?? AccountSelectionResult.switched;
  }
}

Future<void> _mount(
  WidgetTester tester,
  _Sessions sessions, {
  required VoidCallback close,
  required VoidCallback add,
  required ValueChanged<AccountSelectionResult> selected,
  bool rtl = false,
  double scale = 1,
}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      accountSessionsProvider.overrideWithValue(sessions),
      accountAdditionAvailableProvider.overrideWithValue(true),
    ],
  );
  addTearDown(container.dispose);
  container
      .read(sessionControllerProvider.notifier)
      .update(SessionStatus.signedIn);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        locale: Locale(rtl ? 'fa' : 'en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: MediaQuery(
          data: MediaQueryData(
            size: const Size(402, 874),
            textScaler: TextScaler.linear(scale),
          ),
          child: UiIdentityScope(
            routeName: 'account.switch.fixture',
            child: AccountSwitcherSheet(
              onClose: close,
              onAddAccount: add,
              onSelected: selected,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets(
    'loading then server roster, pending lock, offline Retry and one completion',
    (tester) async {
      final sessions = _Sessions();
      var closed = 0, added = 0;
      final outcomes = <AccountSelectionResult>[];
      await _mount(
        tester,
        sessions,
        close: () => closed++,
        add: () => added++,
        selected: outcomes.add,
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(AccountSwitcherRow), findsNothing);
      sessions.initial.complete(_roster);
      await tester.pumpAndSettle();
      expect(find.text('Server One'), findsOneWidget);
      expect(find.text('Server Two'), findsOneWidget);
      await tester.tap(find.byType(AccountSwitcherAdd));
      expect(added, 1);
      final pending = Completer<AccountSelectionResult>();
      sessions.selection = () => pending.future;
      await tester.tap(find.text('Server Two'));
      await tester.pump();
      expect(tester.widget<PopScope>(find.byType(PopScope)).canPop, isFalse);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.tap(find.text('Server Two'));
      expect(closed, 0);
      expect(sessions.calls, 1);
      pending.completeError(const OfflineFailure());
      await tester.pumpAndSettle();
      expect(find.text('Server One'), findsOneWidget);
      expect(find.text('Server Two'), findsOneWidget);
      expect(outcomes, isEmpty);
      sessions.selection = null;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(sessions.calls, 2);
      expect(outcomes, [AccountSelectionResult.switched]);
      await tester.tap(find.text('Close'));
      expect(closed, 1);
      expect(tester.takeException(), isNull);
    },
  );

  for (final rtl in [false, true]) {
    testWidgets('source sheet supports RTL=$rtl at 2x without overflow', (
      tester,
    ) async {
      final sessions = _Sessions()..initial.complete(_roster);
      var closed = 0, added = 0;
      await _mount(
        tester,
        sessions,
        close: () => closed++,
        add: () => added++,
        selected: (_) {},
        rtl: rtl,
        scale: 2,
      );
      await tester.pumpAndSettle();
      expect(find.byType(AccountSwitcherRow), findsNWidgets(2));
      final closeLabel = MaterialLocalizations.of(
        tester.element(find.byType(AccountSwitcherSheet)),
      ).closeButtonLabel;
      await tester.ensureVisible(find.text(closeLabel));
      await tester.tap(find.text(closeLabel));
      expect(closed, 1);
      await tester.ensureVisible(find.byType(AccountSwitcherAdd));
      await tester.tap(find.byType(AccountSwitcherAdd));
      expect(added, 1);
      expect(tester.takeException(), isNull);
    });
  }
}
