import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/balance/balance.dart';
import '../../../../shared/formatting/digits.dart';
import '../../../../shared/formatting/phone_input.dart';
import '../../../../shared/formatting/initials.dart';
import '../../../../shared/formatting/numbers.dart';
import '../../../../shared/navigation/app_locations.dart';
import '../../../../shared/navigation/push_once.dart';
import '../../../../shared/profile/profile.dart';
import '../../../../shared/session/session.dart';
import '../../../../shared/tokens/stat_verify_tokens.dart';
import '../../../../shared/widgets/stat_tile.dart';
import 'account_destinations.dart';
import 'account_menu_providers.dart';
import 'identity_verification_controller.dart';
import 'widgets/account_menu_action.dart';
import 'widgets/account_menu_close.dart';
import 'widgets/account_menu_group.dart';
import 'widgets/account_menu_identity_card.dart';
import 'widgets/account_menu_item.dart';
import 'widgets/account_menu_legal_links.dart';

import 'widgets/account_menu_status_view.dart';
import 'widgets/account_menu_view.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';

/// Dark v2 composition. Legacy Light remains in AccountMenuScreen (D-231).
/// Prepared user values come only from current server-backed read models.
class AccountMenuV2Screen extends ConsumerWidget {
  const AccountMenuV2Screen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final state = ref.watch(accountMenuContentProvider);
    final profileState = ref.watch(profileProvider);
    final balanceState = ref.watch(balanceProvider);
    // Do not reuse AsyncValue's retained previous-account data during reloads.
    final profile = profileState.isLoading || profileState.hasError
        ? null
        : profileState.value;
    final balance = balanceState.isLoading || balanceState.hasError
        ? null
        : balanceState.value;
    final data = state.isLoading || state.hasError ? null : state.value;
    final addressBookAvailable = ref.watch(accountMenuGatewayProvider) != null;
    final verificationAvailable =
        ref.watch(identityVerificationGatewayProvider) != null;
    void open(String path) =>
        pushOnce<void>(context, path, origin: RouteOrigin.account);
    void close() {
      final router = GoRouter.of(context);
      router.canPop() ? router.pop() : router.go(AppLocations.home);
    }

    final closeControl = AccountMenuClose(
      key: const ValueKey('account.menu.close'),
      elementId: 'account.menu.close',
      label: MaterialLocalizations.of(context).closeButtonLabel,
      onPressed: close,
    );
    if (state.isLoading || state.hasError || data == null) {
      return AccountMenuStatusView(
        close: closeControl,
        loading: state.isLoading,
        message: state.isLoading
            ? s.accountMenuLoading
            : state.error is OfflineFailure
            ? s.shopOffline
            : state.hasError
            ? s.accountDetailError
            : s.accountDetailEmpty,
        retryLabel: s.accountDetailRetry,
        onRetry: () => ref.invalidate(accountMenuDataProvider),
        logoutLabel: s.accountDetailLogout,
        onLogout:
            state.isLoading || ref.watch(accountMenuLogoutProvider) == null
            ? null
            : () => open(AppLocations.accountDestination('signout')),
      );
    }
    Future<void> verifyIdentity() async {
      final scope = ref.read(sessionScopeProvider);
      await pushOnce<void>(
        context,
        AppLocations.identityVerification,
        origin: RouteOrigin.account,
      );
      if (context.mounted && scope == ref.read(sessionScopeProvider)) {
        ref.invalidate(accountMenuDataProvider);
      }
    }

    final unknown = s.homeValueUnknown;
    String amount(int? value) =>
        value == null ? unknown : formatCount(value, languageCode: language);
    String display(String? value) => value == null || value.trim().isEmpty
        ? unknown
        : localizedDigits(value, languageCode: language);
    // D-503: a phone is grouped and shown in the locale numerals; any other
    // contact (an email) is shown exactly as the server sent it.
    String contactText(String? value) {
      final text = value?.trim();
      if (text == null || text.isEmpty) return unknown;
      final grouped = formatPhoneInput(text, languageCode: language);
      return grouped == text ? text : grouped;
    }

    final name =
        data.username ??
        profile?.username ??
        data.displayName ??
        profile?.displayName;
    VoidCallback? destination(AccountMenuItemKind kind) => switch (kind) {
      AccountMenuItemKind.profile => () => open(AppLocations.profile),
      AccountMenuItemKind.wallet => () => open(
        AppLocations.accountDestination('wallet'),
      ),
      AccountMenuItemKind.inventory => () => open(AppLocations.shopInventory),
      AccountMenuItemKind.games => () => open(
        AppLocations.accountDestination('games'),
      ),
      AccountMenuItemKind.invite => () => open(
        AppLocations.accountDestination('invite'),
      ),
      AccountMenuItemKind.settings => () => open(
        AppLocations.accountDestination('settings'),
      ),
      AccountMenuItemKind.signOut => () => open(
        AppLocations.accountDestination('signout'),
      ),
      AccountMenuItemKind.addresses =>
        addressBookAvailable && data.savedAddressCount != null
            ? () => open(AppLocations.accountDestination('addresses'))
            : null,
      AccountMenuItemKind.verification =>
        verificationAvailable && data.verificationNeeded == true
            ? verifyIdentity
            : null,
      AccountMenuItemKind.help => () => open(AppLocations.help),
    };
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
        AccountMenuItemKind.verification when data.verificationNeeded == true =>
          s.accountMenuVerifyNow,
        AccountMenuItemKind.addresses when data.savedAddressCount != null =>
          s.accountMenuSavedCount(amount(data.savedAddressCount)),
        AccountMenuItemKind.inventory when data.activeInventoryCount != null =>
          s.accountMenuActiveCount(amount(data.activeInventoryCount)),
        AccountMenuItemKind.wallet
            when data.walletMinor != null && data.walletCurrency != null =>
          accountWalletLabel(context, {
            'walletMinor': data.walletMinor,
            'walletCurrency': data.walletCurrency,
          }),
        _ => null,
      };
      return AccountMenuItem(
        elementId: 'account.menu.${kind.name.toLowerCase()}',
        kind: kind,
        label: labels[kind]!,
        leadingIcon: AccountSourceArtwork(
          SettingsAccountArtwork.values.byName(kind.name),
        ),
        onPressed: destination(kind),
        badge: badge,
      );
    }

    return AccountMenuView(
      close: closeControl,
      identity: AccountMenuIdentityCard(
        elementId: 'account.menu.identity',
        name: display(name),
        contact: contactText(data.contact),
        initial: profileInitial(name ?? ''),
        editLabel: s.accountDetailEdit,
        switchLabel: s.accountMenuSwitch,
        onEdit: () => open(AppLocations.accountDestination('edit')),
        onSwitch: () => open(AppLocations.accountDestination('switch')),
      ),
      statistics: IntrinsicHeight(
        child: Row(
          spacing: SettingsAccountInstanceMetrics.accountGap,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // D-412: Master Stats `20433:222668`, three Stat Tile instances.
            for (final (tone, artwork, value, label) in [
              (
                StatTileTone.pink,
                SettingsAccountArtwork.points,
                balance?.points,
                s.accountMenuPoints,
              ),
              (
                StatTileTone.emerald,
                SettingsAccountArtwork.coins,
                balance?.coins,
                s.accountMenuCoins,
              ),
              (
                StatTileTone.purple,
                SettingsAccountArtwork.level,
                data.level,
                s.accountMenuLevel,
              ),
            ])
              Expanded(
                child: StatTile(
                  elementId: 'account.menu.stat.${artwork.name}',
                  tone: tone,
                  artwork: AccountSourceArtwork(artwork),
                  value: amount(value),
                  label: label,
                ),
              ),
          ],
        ),
      ),
      manageAccount: AccountMenuAction(
        elementId: 'account.menu.manage',
        kind: AccountMenuActionKind.manageAccount,
        label: s.accountMenuManage,
        onPressed: () => open(AppLocations.accountDestination('edit')),
      ),
      plus: AccountMenuAction(
        elementId: 'account.menu.plus',
        kind: AccountMenuActionKind.plus,
        label: s.accountMenuPlus,
        onPressed: () => open(AppLocations.accountDestination('plus')),
      ),
      accountLinks: AccountMenuGroup(
        elementId: 'account.menu.account-links',
        kind: AccountMenuGroupKind.accountLinks,
        children: [
          for (final kind in AccountMenuItemKind.values.take(7)) row(kind),
        ],
      ),
      appLinks: AccountMenuGroup(
        elementId: 'account.menu.app-links',
        kind: AccountMenuGroupKind.appLinks,
        children: [
          for (final kind in AccountMenuItemKind.values.skip(7)) row(kind),
        ],
      ),
      legal: AccountMenuLegalLinks(
        elementId: 'account.menu.legal',
        terms: s.accountMenuTerms,
        privacy: s.accountMenuPrivacy,
        separator: s.accountMenuLegalSeparator,
        onTerms: () => open('/legal/terms'),
        onPrivacy: () => open('/legal/privacy'),
      ),
    );
  }
}
