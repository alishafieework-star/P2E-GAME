import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/navigation/app_locations.dart';
import '../../../../shared/widgets/section_error.dart';
import 'account_menu_providers.dart';
import 'widgets/account_sheet_host.dart';
import 'widgets/account_sheet_surface.dart';

/// Shared confirmation content; the pushed route preserves its actual host.
/// Session teardown/Authentication redirection remain composition-root duties.
class AccountSignoutSheet extends ConsumerStatefulWidget {
  const AccountSignoutSheet({super.key});
  @override
  ConsumerState<AccountSignoutSheet> createState() =>
      _AccountSignoutSheetState();
}

class _AccountSignoutSheetState extends ConsumerState<AccountSignoutSheet> {
  bool _busy = false;
  Object? _failure;
  void _close() {
    if (_busy) return;
    final router = GoRouter.of(context);
    router.canPop() ? router.pop() : router.go(AppLocations.accountMenu);
  }

  Future<void> _exit() async {
    final logout = ref.read(accountMenuLogoutProvider);
    if (_busy || logout == null) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await logout();
    } on AppFailure catch (failure) {
      if (mounted) setState(() => _failure = failure);
    } on Exception catch (failure) {
      if (mounted) setState(() => _failure = failure);
    } on StateError catch (failure) {
      if (mounted) setState(() => _failure = failure);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final logout = ref.watch(accountMenuLogoutProvider);
    return PopScope(
      canPop: !_busy,
      child: AccountSheetHost(
        child: AccountSheetSurface(
          elementId: 'account.signout.sheet',
          usage: AccountSheetUsage.signOut,
          title: s.accountDetailExitTitle,
          subtitle: s.accountMenuExitBodyV2,
          primaryLabel: s.accountDetailExit,
          onPrimary: logout == null || _busy ? null : _exit,
          loading: _busy,
          loadingLabel: s.accountMenuLoading,
          secondaryLabel: s.accountDetailStay,
          onSecondary: _busy ? null : _close,
          body: _failure == null
              ? null
              : Semantics(
                  liveRegion: true,
                  child: SectionError(
                    elementId: 'account.signout.error',
                    message: _failure is OfflineFailure
                        ? s.shopOffline
                        : s.accountDetailError,
                    retryLabel: s.accountDetailRetry,
                    onRetry: _busy ? null : _exit,
                  ),
                ),
        ),
      ),
    );
  }
}
