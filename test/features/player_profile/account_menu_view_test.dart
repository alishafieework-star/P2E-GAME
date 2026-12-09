import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_menu_action.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_menu_close.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_menu_group.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_menu_identity_card.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_menu_item.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_menu_legal_links.dart';
import 'package:mygame_p2e/shared/tokens/stat_verify_tokens.dart';
import 'package:mygame_p2e/shared/widgets/stat_tile.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_menu_view.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/formatting/digits.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';

/// Isolated source rendering fixture, never a product-data fallback. Server
/// requests, routes, roster and logout are verified by separate integration tests.
class _SourceComposition extends StatelessWidget {
  const _SourceComposition(this.controller, this.onAction);
  final ScrollController controller;
  final ValueChanged<String> onAction;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final persian = s.localeName == 'fa';
    String digits(String text) =>
        localizedDigits(text, languageCode: persian ? 'fa' : 'en');
    VoidCallback action(String name) =>
        () => onAction(name);
    final labels = <AccountMenuItemKind, String>{
      AccountMenuItemKind.profile: s.accountMenuProfile,
      AccountMenuItemKind.verification: s.accountMenuVerification,
      AccountMenuItemKind.addresses: s.accountMenuAddresses,
      AccountMenuItemKind.wallet: s.accountMenuWallet,
      AccountMenuItemKind.inventory: s.accountMenuInventory,
      AccountMenuItemKind.games: s.accountMenuGames,
      AccountMenuItemKind.invite: s.accountMenuInvite,
      AccountMenuItemKind.settings: s.accountMenuSettings,
      AccountMenuItemKind.help: s.accountMenuHelpFaq,
      AccountMenuItemKind.signOut: s.accountMenuSignOut,
    };
    Widget row(AccountMenuItemKind kind) {
      final badge = switch (kind) {
        AccountMenuItemKind.verification => s.accountMenuVerifyNow,
        AccountMenuItemKind.addresses => s.accountMenuSavedCount(digits('2')),
        AccountMenuItemKind.wallet => digits('1.2M IRR'),
        AccountMenuItemKind.inventory => s.accountMenuActiveCount(digits('3')),
        _ => null,
      };
      return AccountMenuItem(
        elementId: 'fixture.row.${kind.name.toLowerCase()}',
        kind: kind,
        label: labels[kind]!,
        leadingIcon: AccountSourceArtwork(
          SettingsAccountArtwork.values.byName(kind.name),
        ),
        onPressed:
            const {
              AccountMenuItemKind.help,
              AccountMenuItemKind.addresses,
              AccountMenuItemKind.verification,
            }.contains(kind)
            ? null
            : action(kind.name),
        badge: badge,
      );
    }

    return AccountMenuView(
      controller: controller,
      close: AccountMenuClose(
        elementId: 'fixture.close',
        label: MaterialLocalizations.of(context).closeButtonLabel,
        onPressed: action('close'),
      ),
      identity: AccountMenuIdentityCard(
        elementId: 'fixture.identity',
        name: 'ardeshir_r',
        contact: digits('+98 912 827 9503'),
        initial: 'A',
        editLabel: s.accountDetailEdit,
        switchLabel: s.accountMenuSwitch,
        onEdit: action('edit'),
        onSwitch: action('switch'),
      ),
      statistics: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: SettingsAccountInstanceMetrics.accountGap,
          children: [
            for (final (tone, artwork, value, label) in [
              (
                StatTileTone.pink,
                SettingsAccountArtwork.points,
                digits('12,450'),
                s.accountMenuPoints,
              ),
              (
                StatTileTone.emerald,
                SettingsAccountArtwork.coins,
                digits('1,450'),
                s.accountMenuCoins,
              ),
              (
                StatTileTone.purple,
                SettingsAccountArtwork.level,
                digits('11'),
                s.accountMenuLevel,
              ),
            ])
              Expanded(
                child: StatTile(
                  elementId: 'fixture.stat.${artwork.name}',
                  tone: tone,
                  artwork: AccountSourceArtwork(artwork),
                  value: value,
                  label: label,
                ),
              ),
          ],
        ),
      ),
      manageAccount: AccountMenuAction(
        elementId: 'fixture.manage',
        kind: AccountMenuActionKind.manageAccount,
        label: s.accountMenuManage,
        onPressed: action('manage'),
      ),
      plus: AccountMenuAction(
        elementId: 'fixture.plus',
        kind: AccountMenuActionKind.plus,
        label: s.accountMenuPlus,
        onPressed: action('plus'),
      ),
      accountLinks: AccountMenuGroup(
        elementId: 'fixture.account-links',
        kind: AccountMenuGroupKind.accountLinks,
        children: [
          for (final kind in AccountMenuItemKind.values.take(7)) row(kind),
        ],
      ),
      appLinks: AccountMenuGroup(
        elementId: 'fixture.app-links',
        kind: AccountMenuGroupKind.appLinks,
        children: [
          for (final kind in AccountMenuItemKind.values.skip(7)) row(kind),
        ],
      ),
      legal: AccountMenuLegalLinks(
        elementId: 'fixture.legal',
        terms: s.accountMenuTerms,
        privacy: s.accountMenuPrivacy,
        separator: s.accountMenuLegalSeparator,
        onTerms: action('terms'),
        onPrivacy: action('privacy'),
      ),
    );
  }
}

void main() {
  for (final (height, locale, scale) in [
    (1130.0, 'en', 1.0),
    (874.0, 'en', 1.0),
    (874.0, 'en', 2.0),
    (874.0, 'fa', 2.0),
  ]) {
    testWidgets('full source composition $height $locale $scale', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(402, height);
      addTearDown(tester.view.reset);
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final actions = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: const EdgeInsets.only(top: 54, bottom: 12),
              textScaler: TextScaler.linear(scale),
            ),
            child: child!,
          ),
          home: UiIdentityScope(
            routeName: 'account.menu.fixture',
            child: RepaintBoundary(
              key: const ValueKey('view.capture'),
              child: _SourceComposition(controller, actions.add),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      if (scale == 1) {
        expect(tester.getRect(find.byType(AccountMenuClose)).top, 66);
        expect(
          tester.getRect(find.byType(AccountMenuIdentityCard)),
          const Rect.fromLTWH(14, 118, 374, 76),
        );
        expect(
          tester.getRect(find.byType(StatTile).first),
          const Rect.fromLTWH(14, 204, 118, 90),
        );
        expect(controller.position.maxScrollExtent, height == 1130 ? 0 : 256);
        await captureProductEvidence(
          tester,
          find.byKey(const ValueKey('view.capture')),
          'settings-phase02-menu-${height.toInt()}-$locale-${scale.toInt()}x',
          configuration: {
            'fixture':
                'isolated Figma source inputs; no server/navigation verdict',
            'sourceNode': height == 1130 ? '23168:224112' : '23168:224050',
            'locale': locale,
            'textScale': scale,
            'osInsets': {'top': 54, 'bottom': 12},
            'osChrome':
                'reserved blank; native OS chrome is excluded from comparison',
          },
        );
      }
      await tester.tap(find.byType(AccountMenuClose));
      await tester.pumpAndSettle();
      expect(actions, ['close']);
      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pumpAndSettle();
      final s = AppLocalizations.of(
        tester.element(find.byType(AccountMenuView)),
      );
      await tester.ensureVisible(find.text(s.accountMenuPrivacy));
      await tester.tap(find.text(s.accountMenuPrivacy));
      await tester.pumpAndSettle();
      expect(actions.last, 'privacy');
      await tester.ensureVisible(find.text(s.accountMenuHelpFaq));
      await tester.tap(find.text(s.accountMenuHelpFaq));
      await tester.pumpAndSettle();
      expect(actions.last, 'privacy');
      for (final deferred in [
        s.accountMenuAddresses,
        s.accountMenuVerification,
      ]) {
        controller.jumpTo(0);
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text(deferred),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text(deferred));
        await tester.pumpAndSettle();
        expect(actions.last, 'privacy');
      }
      expect(tester.takeException(), isNull);
    });
  }
}
