import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/session/session.dart';
import '../domain/account_inactivity_policy.dart';
import 'account_inactivity_actions.dart';
import 'account_menu_providers.dart';
import 'widgets/account_choice_sheet_surface.dart';
import 'widgets/account_sheet_host.dart';

class AccountInactivitySheet extends ConsumerStatefulWidget {
  const AccountInactivitySheet({
    super.key,
    required this.initial,
    required this.scope,
  });
  final AccountInactivityPolicy initial;
  final SessionScope scope;
  @override
  ConsumerState<AccountInactivitySheet> createState() =>
      _AccountInactivitySheetState();
}

class _AccountInactivitySheetState
    extends ConsumerState<AccountInactivitySheet> {
  late int _selected = widget.initial.months;
  late AccountInactivityPolicy _policy = widget.initial;
  bool _busy = false;
  Object? _failure;
  bool get _current =>
      mounted &&
      ref.read(sessionScopeProvider) == widget.scope &&
      ref.read(sessionControllerProvider) == SessionStatus.signedIn;

  Future<void> _save() async {
    final actions = ref.read(inactivityActionsProvider);
    if (_busy ||
        !_current ||
        actions == null ||
        !_policy.writable ||
        !_policy.allowedMonths.contains(_selected)) {
      return;
    }
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final confirmed = await actions.setMonths(_selected);
      if (!mounted || !_current || !confirmed) return;
      ref.invalidate(accountMenuDataProvider);
      if (route?.isCurrent == true && navigator.mounted) {
        navigator.pop();
      }
    } on Object catch (error) {
      if (_current) {
        setState(() => _failure = error);
        ref.invalidate(accountMenuDataProvider);
      }
    } finally {
      if (_current) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(sessionScopeProvider);
    ref.watch(sessionControllerProvider);
    final route = ModalRoute.of(context);
    if (!_current) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && route?.isCurrent == true) Navigator.of(context).pop();
      });
      return const SizedBox.shrink();
    }
    final data = ref.watch(accountMenuDataProvider);
    var supported = true;
    if (!data.isLoading && !data.hasError) {
      try {
        final latest = AccountInactivityPolicy.read(data.value ?? {});
        if (latest == null) {
          supported = false;
        } else {
          _policy = latest;
        }
      } on FormatException {
        supported = false;
      }
    }
    final s = AppLocalizations.of(context);
    final valid =
        supported &&
        _policy.writable &&
        _policy.allowedMonths.contains(_selected);
    final enabled = supported && _policy.writable && !_busy;
    return PopScope(
      canPop: !_busy,
      child: AccountSheetHost(
        child: AccountChoiceSheetSurface(
          kind: AccountChoiceSheetKind.deviceInactivity,
          title: s.accountDevicesInactiveFor,
          subtitle: s.accountDevicesInactiveNote,
          busy: _busy,
          provisional: true,
          saveLabel: _failure == null
              ? s.accountDevicesPolicySave
              : s.accountDetailRetry,
          cancelLabel: s.accountDevicesCancel,
          loadingLabel: s.accountMenuLoading,
          failureMessage: !supported || !_policy.writable
              ? s.accountDevicesInactivityUnavailable
              : !valid
              ? s.accountDevicesInactivityChanged
              : switch (_failure) {
                  null => null,
                  OfflineFailure() => s.shopOffline,
                  _ => s.accountDetailError,
                },
          onSave:
              !_busy && valid && ref.watch(inactivityActionsProvider) != null
              ? _save
              : null,
          onCancel: _busy ? null : () => Navigator.of(context).pop(),
          rows: [
            if (supported)
              AppRadioGroup<int>(
                value: _selected,
                onChanged: (value) {
                  if (enabled && value != null) {
                    setState(() {
                      _selected = value;
                      _failure = null;
                    });
                  }
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final months in _policy.allowedMonths)
                      AppRadio<int>(
                        elementId: 'account.devices.inactivity.option-$months',
                        value: months,
                        label: s.accountDevicesMonths(months),
                        enabled: enabled,
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
