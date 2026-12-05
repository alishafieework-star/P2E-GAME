import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/session/session.dart';
import '../domain/account_device_session.dart';
import '../domain/account_menu_data.dart';
import 'account_menu_providers.dart';
import 'widgets/account_sheet_host.dart';
import 'widgets/settings_confirmation_surface.dart';

class AccountSettingsConfirmationSheet extends ConsumerStatefulWidget {
  const AccountSettingsConfirmationSheet.device({
    super.key,
    required AccountDeviceSession this.session,
    required this.scope,
  }) : kind = SettingsConfirmationKind.device;

  const AccountSettingsConfirmationSheet.twoStep({
    super.key,
    required this.scope,
  }) : kind = SettingsConfirmationKind.twoStep,
       session = null;

  final AccountDeviceSession? session;
  final SessionScope scope;
  final SettingsConfirmationKind kind;

  @override
  ConsumerState<AccountSettingsConfirmationSheet> createState() =>
      _AccountSettingsConfirmationSheetState();
}

class _AccountSettingsConfirmationSheetState
    extends ConsumerState<AccountSettingsConfirmationSheet> {
  bool _busy = false;
  Object? _failure;

  bool get _isCurrentAccount =>
      mounted &&
      ref.read(sessionScopeProvider) == widget.scope &&
      ref.read(sessionControllerProvider) == SessionStatus.signedIn;

  Future<void> _confirm() async {
    final operations = ref.read(accountOperationsProvider);
    if (_busy || !_isCurrentAccount || operations == null) {
      return;
    }
    final session = widget.session;
    final action = switch (widget.kind) {
      SettingsConfirmationKind.twoStep => (
        AccountOperation.disableTwoStep,
        const <String, Object?>{},
      ),
      SettingsConfirmationKind.device => switch (session) {
        AccountDeviceSession(current: false, id: final id?) => (
          AccountOperation.signOutDevice,
          <String, Object?>{'id': id},
        ),
        _ => null,
      },
    };
    if (action == null) return;
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await operations.submit(action.$1, action.$2);
      if (!_isCurrentAccount) return;
      ref.invalidate(accountMenuDataProvider);
      if (route?.isCurrent == true && navigator.mounted) {
        navigator.pop();
      }
    } on Exception catch (failure) {
      if (_isCurrentAccount) setState(() => _failure = failure);
    } on StateError catch (failure) {
      if (_isCurrentAccount) setState(() => _failure = failure);
    } finally {
      if (_isCurrentAccount) setState(() => _busy = false);
    }
  }

  void _dismissStaleSheet() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          !_isCurrentAccount &&
          ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(sessionScopeProvider);
    ref.watch(sessionControllerProvider);
    if (!_isCurrentAccount) {
      _dismissStaleSheet();
      return const SizedBox.shrink();
    }
    final s = AppLocalizations.of(context);
    final session = widget.session;
    return PopScope(
      canPop: !_busy,
      child: AccountSheetHost(
        child: SettingsConfirmationSurface(
          kind: widget.kind,
          title: session == null
              ? s.accountTwoStepTurnOffTitle
              : s.accountDevicesSignOutTitle(session.label),
          subtitle: session == null
              ? s.accountTwoStepTurnOffNote
              : s.accountDevicesSignOutNote,
          confirmLabel: _failure == null
              ? (session == null
                    ? s.accountTwoStepDisable
                    : s.accountMenuSignOut)
              : s.accountDetailRetry,
          cancelLabel: session == null
              ? s.accountTwoStepKeep
              : s.accountDevicesCancel,
          loadingLabel: s.accountMenuLoading,
          failureMessage: switch (_failure) {
            null => null,
            OfflineFailure() => s.shopOffline,
            _ => s.accountDetailError,
          },
          busy: _busy,
          onConfirm: _busy || ref.watch(accountOperationsProvider) == null
              ? null
              : _confirm,
          onCancel: _busy ? null : () => Navigator.of(context).pop(),
        ),
      ),
    );
  }
}
