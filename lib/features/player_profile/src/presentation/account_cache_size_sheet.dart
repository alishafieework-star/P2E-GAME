import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/platform/managed_cache.dart';
import '../../../../shared/session/session.dart';
import 'account_menu_providers.dart';
import 'account_storage_controller.dart';
import 'widgets/settings_group.dart';

class AccountCacheSizeSheet extends ConsumerStatefulWidget {
  const AccountCacheSizeSheet({
    super.key,
    required this.value,
    required this.label,
  });

  final CacheSizeLimit value;
  final String Function(BuildContext, CacheSizeLimit) label;

  @override
  ConsumerState<AccountCacheSizeSheet> createState() =>
      _AccountCacheSizeSheetState();
}

class _AccountCacheSizeSheetState extends ConsumerState<AccountCacheSizeSheet> {
  static const _id = 'account.data-storage.cache-size';
  static const _source = '23168:228089';
  late final _scope = ref.read(sessionScopeProvider);
  late final _port = ref.read(cacheSizeLimitPortProvider);
  late CacheSizeLimit _draft = widget.value;
  bool _busy = false;
  bool _failed = false;

  bool get _current =>
      mounted &&
      ref.read(sessionScopeProvider) == _scope &&
      ref.read(sessionControllerProvider) == SessionStatus.signedIn &&
      identical(_port, ref.read(cacheSizeLimitPortProvider));

  Future<void> _save() async {
    final port = _port;
    if (_busy || !_current || port == null) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await port.saveLimit(_draft);
      if (!_current) return;
      ref.invalidate(cacheSizeLimitProvider);
      ref.invalidate(accountCachedProfileAvatarProvider);
      ref.invalidate(accountCachedInviteMediaProvider);
      await ref.read(accountStorageControllerProvider.notifier).refresh();
      if (_current && mounted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop();
      }
    } on Object {
      if (_current) setState(() => _failed = true);
    } finally {
      if (_current) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(sessionScopeProvider);
    ref.watch(sessionControllerProvider);
    ref.watch(cacheSizeLimitPortProvider);
    if (!_current) {
      final route = ModalRoute.of(context);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (route?.isActive == true) route!.navigator?.removeRoute(route);
      });
      return const SizedBox.shrink();
    }
    final s = AppLocalizations.of(context);
    return PopScope(
      canPop: !_busy,
      child: SettingsGroupsLayout(
        children: [
          SettingsGroupNote(s.accountStorageCacheSizeHint),
          SettingsGroup(
            elementId: '$_id.choices',
            sourceNode: _source,
            title: s.accountStorageMaximum,
            rows: [
              for (final value in CacheSizeLimit.values)
                SettingsRow(
                  elementId: '$_id.limit-${value.bytes}',
                  sourceNode: _source,
                  label: widget.label(context, value),
                  selected: value == _draft,
                  showChevron: false,
                  onPressed: _busy
                      ? null
                      : () => setState(() => _draft = value),
                ),
            ],
          ),
          if (_failed) SettingsGroupNote(s.accountStorageCacheSizeError),
          AppButton(
            elementId: '$_id.save',
            label: _failed ? s.accountDetailRetry : s.accountEditSaveV2,
            loading: _busy,
            tone: AppButtonTone.accent,
            onPressed: _busy ? null : _save,
          ),
        ],
      ),
    );
  }
}
