import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/platform/managed_cache.dart';
import '../../../../shared/session/session.dart';
import 'account_menu_providers.dart';
import 'account_storage_controller.dart';
import 'widgets/settings_group.dart';

enum StorageRetentionTarget {
  reels('reel', '23168:228167'),
  images('image', '23168:228169'),
  downloads('download', '23168:228171');

  const StorageRetentionTarget(this.id, this.sourceNode);
  final String id;
  final String sourceNode;

  Provider<CacheRetentionPort?> get provider => switch (this) {
    reels => reelCacheRetentionPortProvider,
    images => imageCacheRetentionPortProvider,
    downloads => downloadCacheRetentionPortProvider,
  };

  String get elementId => 'account.storage.$id-retention';
}

String cacheRetentionLabel(AppLocalizations s, CacheRetention value) =>
    switch (value) {
      CacheRetention.never => s.accountStorageKeepNever,
      CacheRetention.week => s.accountStorageKeepWeek,
      CacheRetention.month => s.accountStorageKeepMonth,
    };

class AccountCacheRetentionSheet extends ConsumerStatefulWidget {
  const AccountCacheRetentionSheet({
    super.key,
    required this.target,
    required this.value,
  }) : media = false;
  const AccountCacheRetentionSheet.media({super.key, required this.value})
    : target = StorageRetentionTarget.images,
      media = true;
  final StorageRetentionTarget target;
  final CacheRetention? value;
  final bool media;

  @override
  ConsumerState<AccountCacheRetentionSheet> createState() => _RetentionState();
}

class _RetentionState extends ConsumerState<AccountCacheRetentionSheet> {
  late final _scope = ref.read(sessionScopeProvider);
  late final _ports = {
    for (final target
        in widget.media
            ? [StorageRetentionTarget.images, StorageRetentionTarget.reels]
            : [widget.target])
      target: ref.read(target.provider),
  };
  late CacheRetention? _draft = widget.value;
  String get _elementId => widget.media
      ? 'account.storage.media-retention'
      : widget.target.elementId;
  bool _busy = false;
  bool _failed = false;
  bool get _current =>
      mounted &&
      ref.read(sessionScopeProvider) == _scope &&
      ref.read(sessionControllerProvider) == SessionStatus.signedIn &&
      _ports.entries.every(
        (entry) => identical(entry.value, ref.read(entry.key.provider)),
      );

  Future<void> _save() async {
    final draft = _draft;
    if (_busy || !_current || draft == null || _ports.values.contains(null)) {
      return;
    }
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      // D-361: each owner may evict expired files as it saves. A partial failure
      // retains the draft for Retry and re-reads both persisted choices.
      for (final port in _ports.values) {
        if (!_current) return;
        await port!.saveRetention(draft);
      }
      if (!_current) return;
      await ref.read(accountStorageControllerProvider.notifier).refresh();
      if (mounted && _current && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop();
      }
    } on Object {
      if (_current) {
        setState(() => _failed = true);
        await ref.read(accountStorageControllerProvider.notifier).refresh();
      }
    } finally {
      if (_current) {
        if (_ports.containsKey(StorageRetentionTarget.images)) {
          ref.invalidate(accountCachedProfileAvatarProvider);
          ref.invalidate(accountCachedInviteMediaProvider);
        }
        for (final target in _ports.keys) {
          ref.invalidate(cacheRetentionProvider(target.provider));
        }
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(sessionScopeProvider);
    ref.watch(sessionControllerProvider);
    if (!_current) {
      final route = ModalRoute.of(context);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (route?.isActive == true) route!.navigator?.removeRoute(route);
      });
      return const SizedBox.shrink();
    }
    final s = AppLocalizations.of(context);
    final target = widget.target;
    final sourceNode = widget.media ? '23168:228043' : target.sourceNode;
    return PopScope(
      canPop: !_busy,
      child: SettingsGroupsLayout(
        children: [
          SettingsGroupNote(
            widget.media
                ? s.accountStorageMediaRetentionHint
                : switch (target) {
                    StorageRetentionTarget.reels =>
                      s.accountStorageReelRetentionHint,
                    StorageRetentionTarget.images =>
                      s.accountStorageImageRetentionHint,
                    StorageRetentionTarget.downloads =>
                      s.accountStorageDownloadRetentionHint,
                  },
          ),
          SettingsGroup(
            elementId: '$_elementId.choices',
            sourceNode: sourceNode,
            title: widget.media
                ? s.accountStorageKeep
                : switch (target) {
                    StorageRetentionTarget.reels => s.accountStorageReels,
                    StorageRetentionTarget.images => s.accountStorageImages,
                    StorageRetentionTarget.downloads =>
                      s.accountStorageDownloads,
                  },
            rows: [
              for (final value in CacheRetention.values)
                SettingsRow(
                  elementId: '$_elementId.${value.name}',
                  sourceNode: sourceNode,
                  label: cacheRetentionLabel(s, value),
                  selected: _draft == value,
                  showChevron: false,
                  onPressed: _busy
                      ? null
                      : () => setState(() => _draft = value),
                ),
            ],
          ),
          if (_failed)
            SettingsGroupNote(
              widget.media
                  ? s.accountStorageMediaRetentionError
                  : switch (target) {
                      StorageRetentionTarget.reels =>
                        s.accountStorageReelRetentionError,
                      StorageRetentionTarget.images =>
                        s.accountStorageRetentionError,
                      StorageRetentionTarget.downloads =>
                        s.accountStorageDownloadRetentionError,
                    },
            ),
          AppButton(
            elementId: '$_elementId.save',
            label: _failed ? s.accountDetailRetry : s.accountEditSaveV2,
            loading: _busy,
            loadingSemanticsLabel: s.accountStorageSavingRetention,
            tone: AppButtonTone.accent,
            onPressed: _busy || _draft == null ? null : _save,
          ),
        ],
      ),
    );
  }
}
