import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/section_error.dart';
import '../domain/account_sessions.dart';
import 'account_contact_text.dart';
import 'account_menu_providers.dart';
import 'account_switcher_controller.dart';
import 'widgets/account_sheet_host.dart';
import 'widgets/account_sheet_surface.dart';
import 'widgets/account_switcher_list.dart';

/// Source-specific composition; the host owns navigation and the composition
/// root owns credential adoption/teardown. No sample account is supplied here.
class AccountSwitcherSheet extends ConsumerWidget {
  const AccountSwitcherSheet({
    super.key,
    required this.onClose,
    required this.onAddAccount,
    required this.onSelected,
  });
  final VoidCallback onClose, onAddAccount;
  final ValueChanged<AccountSelectionResult> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context);
    final state = ref.watch(accountSwitcherControllerProvider);
    final value = state.isLoading || state.hasError ? null : state.value;
    final busy = value?.selectingId != null;
    final canAdd = ref.watch(accountAdditionAvailableProvider);
    Future<void> select(String id) async {
      final result = await ref
          .read(accountSwitcherControllerProvider.notifier)
          .select(id);
      if (context.mounted && result != null) onSelected(result);
    }

    Widget error(Object? failure, VoidCallback? retry) => Semantics(
      liveRegion: true,
      child: SectionError(
        elementId: 'account.switch.error',
        message: failure is OfflineFailure
            ? s.shopOffline
            : s.accountDetailError,
        retryLabel: s.accountDetailRetry,
        onRetry: retry,
      ),
    );
    final Widget body;
    if (state.isLoading) {
      body = Semantics(
        label: s.accountMenuLoading,
        liveRegion: true,
        child: const Center(child: CircularProgressIndicator()),
      );
    } else if (value == null) {
      body = error(
        state.error,
        ref.watch(accountSessionsProvider) == null
            ? null
            : () => ref.invalidate(accountSwitcherControllerProvider),
      );
    } else {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AccountSwitcherList(
            elementId: 'account.switch.accounts',
            accounts: [
              for (var i = 0; i < value.roster.accounts.length; i++)
                AccountSwitcherRow(
                  elementId: 'account.switch.row:$i',
                  name: value.roster.accounts[i].username,
                  contact: accountContactText(
                    value.roster.accounts[i].contact,
                    languageCode: Localizations.localeOf(context).languageCode,
                    unknown: s.homeValueUnknown,
                  ),
                  initial:
                      value
                          .roster
                          .accounts[i]
                          .username
                          .characters
                          .firstOrNull ??
                      '',
                  selected:
                      value.roster.accounts[i].id == value.roster.activeId,
                  image: value.roster.accounts[i].id == value.roster.activeId
                      ? ref.watch(accountProfileAvatarImageProvider)
                      : null,
                  onPressed: busy
                      ? null
                      : () => select(value.roster.accounts[i].id),
                ),
            ],
            addAccount: AccountSwitcherAdd(
              elementId: 'account.switch.add',
              label: s.accountDetailAddAccount,
              onPressed: canAdd && !busy ? onAddAccount : null,
            ),
          ),
          if (busy)
            Semantics(
              label: s.accountMenuLoading,
              liveRegion: true,
              child: const CircularProgressIndicator(),
            ),
          if (value.failure != null)
            error(
              value.failure,
              busy || value.retryId == null
                  ? null
                  : () => select(value.retryId!),
            ),
        ],
      );
    }
    return PopScope(
      canPop: !busy,
      child: AccountSheetHost(
        child: AccountSheetSurface(
          elementId: 'account.switch.sheet',
          usage: AccountSheetUsage.switchAccount,
          title: s.accountMenuSwitch,
          subtitle: s.accountMenuSwitchBodyV2,
          primaryLabel: MaterialLocalizations.of(context).closeButtonLabel,
          onPrimary: busy ? null : onClose,
          body: body,
        ),
      ),
    );
  }
}
