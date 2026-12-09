import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_menu_action.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_menu_avatar.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_menu_close.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_menu_group.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_menu_identity_card.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_menu_item.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';

Future<void> mount(
  WidgetTester tester,
  Widget child, {
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(
    MaterialApp(
      theme: AppThemeFactory.build(
        brightness: Brightness.dark,
        skin: productSkin,
      ),
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Directionality(
          textDirection: direction,
          child: Scaffold(
            body: UiIdentityScope(
              routeName: 'account.menu',
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: SizedBox(width: 374, child: child),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'identity preserves source geometry and both expanded hit controls',
    (tester) async {
      addTearDown(tester.view.reset);
      var edited = 0, switched = 0;
      await mount(
        tester,
        AccountMenuIdentityCard(
          elementId: 'account.identity',
          name: 'ardeshir_r',
          contact: '+98 912 827 9503',
          initial: 'A',
          editLabel: 'Edit profile',
          switchLabel: 'Switch account',
          onEdit: () => edited++,
          onSwitch: () => switched++,
        ),
      );
      final card = tester.getRect(find.byType(AccountMenuIdentityCard));
      final avatar = tester.getRect(find.byType(AccountMenuAvatar));
      final name = tester.getRect(find.text('ardeshir_r'));
      expect(card.size, const Size(374, 76));
      expect(avatar.topLeft - card.topLeft, const Offset(14, 14));
      expect(name.left - card.left, 76);
      expect(name.top - card.top, 17);
      // The source edit badge overhangs its48px avatar by4px/2px.
      await tester.tapAt(avatar.bottomRight + const Offset(2, -9));
      await tester.pumpAndSettle();
      expect(edited, 1);
      final arrow = tester.getRect(
        find.byWidgetPredicate(
          (w) =>
              w is AccountSourceArtwork &&
              w.artwork == SettingsAccountArtwork.expand,
        ),
      );
      await tester.tapAt(arrow.centerRight + const Offset(12, 0));
      await tester.pumpAndSettle();
      expect(switched, 1);
      expect(tester.getRect(find.byType(AccountMenuIdentityCard)), card);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('long RTL identity2x grows and preserves LTR contact', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    const contact = 'long.account.address@example.test';
    await mount(
      tester,
      const AccountMenuIdentityCard(
        elementId: 'account.identity',
        name: 'نام نمایشی طولانی برای بررسی خوانایی حساب کاربر',
        contact: contact,
        initial: 'م',
        editLabel: 'ویرایش نمایه',
        switchLabel: 'تغییر حساب',
        onEdit: null,
        onSwitch: null,
      ),
      scale: 2,
      direction: TextDirection.rtl,
    );
    expect(
      tester.getSize(find.byType(AccountMenuIdentityCard)).height,
      greaterThan(76),
    );
    expect(
      tester.widget<Text>(find.text(contact)).textDirection,
      TextDirection.ltr,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('both standalone actions keep source geometry and original art', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    for (final kind in AccountMenuActionKind.values) {
      var activated = 0;
      await mount(
        tester,
        AccountMenuAction(
          elementId: 'account.action',
          kind: kind,
          label: kind == AccountMenuActionKind.manageAccount
              ? 'Manage your My Game account'
              : 'Get My Game Plus',
          onPressed: () => activated++,
        ),
      );
      expect(
        tester.getSize(find.byType(AccountMenuAction)),
        const Size(374, 56),
      );
      final artwork = tester.getSize(find.byType(AccountSourceArtwork));
      expect(
        artwork,
        kind == AccountMenuActionKind.manageAccount
            ? const Size(30, 20)
            : const Size(24, 24),
      );
      await tester.tap(find.byType(AccountMenuAction));
      await tester.pumpAndSettle();
      expect(activated, 1);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('three-row app group has source dividers and rose Sign out', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    var signedOut = 0;
    await mount(
      tester,
      AccountMenuGroup(
        elementId: 'account.app-links',
        kind: AccountMenuGroupKind.appLinks,
        children: [
          AccountMenuItem(
            elementId: 'account.settings',
            kind: AccountMenuItemKind.settings,
            label: 'Settings',
            leadingIcon: const AccountSourceArtwork(
              SettingsAccountArtwork.settings,
            ),
            onPressed: () {},
          ),
          const AccountMenuItem(
            elementId: 'account.help',
            kind: AccountMenuItemKind.help,
            label: 'Help & FAQ',
            leadingIcon: AccountSourceArtwork(SettingsAccountArtwork.help),
            onPressed: null,
          ),
          AccountMenuItem(
            elementId: 'account.signout',
            kind: AccountMenuItemKind.signOut,
            label: 'Sign out',
            leadingIcon: const AccountSourceArtwork(
              SettingsAccountArtwork.signOut,
            ),
            onPressed: () => signedOut++,
          ),
        ],
      ),
    );
    expect(tester.getSize(find.byType(AccountMenuGroup)), const Size(374, 170));
    expect(
      tester.widget<Text>(find.text('Sign out')).style!.color,
      productSkin.dark.rose500,
    );
    await tester.tap(find.text('Help & FAQ'));
    await tester.pumpAndSettle();
    expect(signedOut, 0);
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(signedOut, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Close40px paint retains a48px target in its source top bar', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    var closed = 0;
    await mount(
      tester,
      SizedBox(
        height: 64,
        child: ButtonHitRegion(
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: AccountMenuClose(
                elementId: 'account.close',
                label: 'Close',
                onPressed: () => closed++,
              ),
            ),
          ),
        ),
      ),
    );
    final rect = tester.getRect(find.byType(AccountMenuClose));
    expect(rect.size, const Size.square(40));
    await tester.tapAt(rect.centerLeft - const Offset(3, 0));
    await tester.pumpAndSettle();
    expect(closed, 1);
    expect(tester.takeException(), isNull);
  });
}
