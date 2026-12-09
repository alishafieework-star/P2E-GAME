import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/session/session.dart';
import '../domain/account_privacy_data.dart';
import 'account_menu_providers.dart';
import 'account_privacy_actions.dart';
import 'account_privacy_body.dart';
import 'widgets/account_sheet_host.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'widgets/privacy_audience_surface.dart';
import 'widgets/settings_group.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';

class AccountPrivacySheet extends ConsumerStatefulWidget {
  const AccountPrivacySheet({
    super.key,
    required this.field,
    required this.initial,
    required this.scope,
  });
  final PrivacyField field;
  final PrivacyAudience initial;
  final SessionScope scope;
  @override
  ConsumerState<AccountPrivacySheet> createState() =>
      _AccountPrivacySheetState();
}

class _AccountPrivacySheetState extends ConsumerState<AccountPrivacySheet> {
  late PrivacyAudience _selected = widget.initial;
  bool _busy = false;
  Object? _failure;
  bool get _current =>
      mounted &&
      ref.read(sessionScopeProvider) == widget.scope &&
      ref.read(sessionControllerProvider) == SessionStatus.signedIn;
  Future<void> _save() async {
    final actions = ref.read(privacyActionsProvider);
    if (_busy || !_current || actions == null) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final confirmed = await actions.setAudience(widget.field, _selected);
      if (!mounted || !_current || !confirmed) return;
      ref.invalidate(accountMenuDataProvider);
      if (ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop();
      }
    } on Object catch (failure) {
      if (_current) setState(() => _failure = failure);
    } finally {
      if (_current) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(sessionScopeProvider);
    ref.watch(sessionControllerProvider);
    if (!_current) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ModalRoute.of(context)?.isCurrent == true) {
          Navigator.of(context).pop();
        }
      });
      return const SizedBox.shrink();
    }
    final s = AppLocalizations.of(context);
    return PopScope(
      canPop: !_busy,
      child: AccountSheetHost(
        child: PrivacyAudienceSurface(
          title: privacyFieldLabel(s, widget.field),
          subtitle: widget.field == PrivacyField.points
              ? s.accountPrivacyPointsNote
              : {
                  PrivacyField.friendRequests,
                  PrivacyField.challenges,
                  PrivacyField.clanInvites,
                }.contains(widget.field)
              ? s.accountPrivacyInteractionNote
              : s.accountPrivacyAudienceNote,
          provisional: widget.field != PrivacyField.points,
          busy: _busy,
          failureMessage: switch (_failure) {
            null => null,
            OfflineFailure() => s.shopOffline,
            _ => s.accountDetailError,
          },
          saveLabel: _failure == null
              ? s.accountPrivacySave
              : s.accountDetailRetry,
          cancelLabel: s.accountDevicesCancel,
          loadingLabel: s.accountMenuLoading,
          onSave: _busy || ref.watch(privacyActionsProvider) == null
              ? null
              : _save,
          onCancel: _busy ? null : () => Navigator.of(context).pop(),
          rows: [
            for (final option in widget.field.supported)
              SettingsRow(
                elementId:
                    'account.privacy.audience.${privacyControlId(option)}',
                sourceNode: switch (option) {
                  PrivacyAudience.everybody => '23168:228666',
                  PrivacyAudience.friends => '23168:228668',
                  PrivacyAudience.nobody => '23168:228670',
                  PrivacyAudience.friendsOfFriends => '23168:228668',
                },
                label: privacyAudienceLabel(s, option),
                selected: _selected == option,
                showChevron: false,
                icon: AccountSourceArtwork(switch (option) {
                  PrivacyAudience.everybody =>
                    SettingsAccountArtwork.privacyEverybody,
                  PrivacyAudience.nobody =>
                    SettingsAccountArtwork.privacyNobody,
                  _ => SettingsAccountArtwork.privacyFriends,
                }),
                onPressed: _busy
                    ? null
                    : () => setState(() => _selected = option),
              ),
          ],
        ),
      ),
    );
  }
}
