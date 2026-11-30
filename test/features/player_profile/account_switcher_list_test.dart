import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_sheet_surface.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_sheet_host.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_switcher_list.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

void main() {
  for (final (count, scale, direction) in [
    (1, 1.0, TextDirection.ltr),
    (0, 1.0, TextDirection.ltr),
    (3, 1.0, TextDirection.ltr),
    (3, 2.0, TextDirection.rtl),
  ]) {
    testWidgets('server-prepared roster slots $count $scale $direction', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(402, 874);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final selected = <int>[];
      var added = 0, closed = 0;
      final rtl = direction == TextDirection.rtl;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          home: MediaQuery(
            data: MediaQueryData(
              size: const Size(402, 874),
              textScaler: TextScaler.linear(scale),
            ),
            child: Directionality(
              textDirection: direction,
              child: UiIdentityScope(
                routeName: 'account.switch.fixture',
                child: AccountSheetHost(
                  child: RepaintBoundary(
                    key: const ValueKey('switch.capture'),
                    child: AccountSheetSurface(
                      elementId: 'fixture.switch',
                      usage: AccountSheetUsage.switchAccount,
                      title: rtl ? 'انتخاب حساب' : 'Switch account',
                      subtitle: rtl
                          ? 'حسابت را انتخاب کن یا حساب دیگری اضافه کن.'
                          : 'Pick an account to continue, or add another one.',
                      primaryLabel: rtl ? 'بستن' : 'Close',
                      onPrimary: () => closed++,
                      body: AccountSwitcherList(
                        elementId: 'fixture.accounts',
                        accounts: [
                          for (var i = 0; i < count; i++)
                            AccountSwitcherRow(
                              elementId: 'fixture.account:$i',
                              name: rtl
                                  ? 'نام حساب بلند برای بررسی متن فارسی $i'
                                  : i == 0
                                  ? 'ardeshir_r'
                                  : 'other_account_$i',
                              contact: rtl
                                  ? '+۹۸ ۹۱۲ ۸۲۷ ۹۵۰۳'
                                  : '+98 912 827 9503',
                              initial: 'A',
                              selected: i == 0,
                              onPressed: () => selected.add(i),
                            ),
                        ],
                        addAccount: AccountSwitcherAdd(
                          elementId: 'fixture.add',
                          label: rtl
                              ? 'حساب دیگری اضافه کن'
                              : 'Add another account',
                          onPressed: () => added++,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AccountSwitcherRow), findsNWidgets(count));
      if (count == 1 && scale == 1) {
        expect(
          tester.getSize(find.byType(AccountSwitcherList)),
          const Size(402, 137),
        );
        expect(
          tester.getSize(find.byType(AccountSheetSurface)),
          const Size(402, 331),
        );
        expect(
          tester.getSize(find.byType(AccountSwitcherRow)),
          const Size(370, 64),
        );
        await captureProductEvidence(
          tester,
          find.byKey(const ValueKey('switch.capture')),
          'settings-phase02-switch-surface',
          configuration: {
            'fixture': 'prepared source roster inputs; no server/authentication verdict',
            'sourceNode': '23168:224240',
            'locale': 'en',
            'textScale': 1,
          },
        );
      }
      for (var i = 0; i < count; i++) {
        await tester.ensureVisible(find.byType(AccountSwitcherRow).at(i));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(AccountSwitcherRow).at(i));
        await tester.pumpAndSettle();
        expect(selected.last, i);
        final texts = tester.widgetList<Text>(
          find.descendant(
            of: find.byType(AccountSwitcherRow).at(i),
            matching: find.byType(Text),
          ),
        );
        expect(texts.last.textDirection, TextDirection.ltr);
      }
      await tester.ensureVisible(find.byType(AccountSwitcherAdd));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(AccountSwitcherAdd));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(rtl ? 'بستن' : 'Close'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(rtl ? 'بستن' : 'Close'));
      await tester.pumpAndSettle();
      expect((added, closed), (1, 1));
      expect(tester.takeException(), isNull);
    });
  }
}
