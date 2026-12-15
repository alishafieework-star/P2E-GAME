import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/widgets/page_back_app_bar.dart';

import '../../../../shared/formatting/text_direction.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/platform/managed_cache.dart';
import '../../../../shared/navigation/app_locations.dart';
import '../../../../shared/navigation/push_once.dart';
import '../../../../shared/session/session.dart';
import '../../../../shared/widgets/settings_request_feedback.dart';
import 'account_menu_providers.dart';
import 'account_storage_controller.dart';
import 'account_cache_retention_sheet.dart';
import 'account_cache_size_sheet.dart';
import 'account_data_usage.dart';
import 'storage_ring_motion.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'widgets/settings_group.dart';
import 'widgets/storage_category_row.dart';
import 'widgets/storage_summary.dart';
import 'widgets/storage_usage_ring.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;

({String amount, String unit}) _size(BuildContext context, int bytes) {
  final s = AppLocalizations.of(context);
  final units = [
    s.accountStorageUnitBytes,
    s.accountStorageUnitKb,
    s.accountStorageUnitMb,
    s.accountStorageUnitGb,
    s.accountStorageUnitTb,
  ];
  var value = bytes.toDouble();
  var index = 0;
  while (value >= 1000 && index < units.length - 1) {
    value /= 1000;
    index++;
  }
  final format = NumberFormat.decimalPattern(
    Localizations.localeOf(context).toString(),
  )..maximumFractionDigits = index < 2 ? 1 : 0;
  return (amount: format.format(value), unit: units[index]);
}

String _sizeLabel(BuildContext context, int bytes) {
  final size = _size(context, bytes);
  return '${size.amount} ${size.unit}';
}

/// Keeps a size such as "568 MB" in one run next to the "·" separator in RTL.
String _isolateInRtl(BuildContext context, String value) =>
    AppLocaleProfile.of(context).usesArabicScript
    ? isolatedServerText(value)
    : value;

class AccountStorageScreen extends ConsumerWidget {
  const AccountStorageScreen({super.key, this.overview = false});
  final bool overview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context);
    final scope = ref.watch(sessionScopeProvider);
    final state = ref.watch(accountStorageControllerProvider);
    final actions = ref.read(accountStorageControllerProvider.notifier);
    final account = ref.watch(accountMenuDataProvider);
    return SettingsRequestFeedback(
      layout: SettingsRequestLayout.page,
      busy: state.busy,
      failed:
          state.problem != null && state.problem != StorageProblem.unavailable,
      loadingLabel: s.accountMenuLoading,
      failureMessage: s.accountRequestFailedRetry,
      child: PageScaffold(
        elementId: overview
            ? 'account.data-storage.page'
            : 'account.storage.page',
        layout: PageScaffoldLayout.viewport,
        appBar: PageBackAppBar.notifications(
          elementId: overview
              ? 'account.data-storage.app-bar'
              : 'account.storage-usage.app-bar',
          backLabel: s.shellBack,
          notificationsLabel: s.accountDetailNotifications,
          onBack: () {
            if (GoRouter.of(context).canPop()) {
              context.pop();
            } else {
              context.go(AppLocations.accountDestination('settings'));
            }
          },
          hasUnread:
              !account.isLoading &&
              !account.hasError &&
              account.value?['hasUnreadNotifications'] == true,
        ),
        child: SafeArea(
          top: false,
          child: Align(
            alignment: AlignmentDirectional.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AdaptiveTokens.contentMaxWidth,
              ),
              child: SingleChildScrollView(
                key: PageStorageKey((
                  overview ? 'data-storage' : 'storage',
                  scope,
                )),
                child: overview
                    ? _Overview(state: state)
                    : _Storage(state: state, actions: actions),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Storage extends ConsumerWidget {
  const _Storage({required this.state, required this.actions});
  final AccountStorageState state;
  final AccountStorageController actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context);
    final inventory = state.inventory;
    final measured = {
      for (final entry in inventory?.categories ?? const <ManagedCacheUsage>[])
        entry.category: entry.bytes,
    };
    final complete = ManagedCacheCategory.values.every(measured.containsKey);
    final selected = {
      for (final entry in measured.entries)
        if (state.selected.contains(entry.key)) entry.key: entry.value,
    };
    final selectedTotal = state.selectedBytes;
    final partial = measured.isNotEmpty && !complete;
    final size = measured.isEmpty ? null : _size(context, selectedTotal);
    final reveal = measured.isNotEmpty
        ? StorageRingReveal({
            for (final entry in measured.entries)
              entry.key: selected[entry.key] ?? 0,
          })
        : null;
    final targets = reveal?.fractions(1);
    final values = targets == null
        ? null
        : StorageRingValues({
            for (final entry in targets.entries)
              StorageRingSlice.values.byName(entry.key.name): entry.value,
          });
    final percent = NumberFormat.percentPattern(
      Localizations.localeOf(context).toString(),
    );
    final usage = ref.watch(accountDeviceStorageProvider).asData?.value;
    final retention = {
      for (final target in StorageRetentionTarget.values)
        target: ref
            .watch(cacheRetentionProvider(target.provider))
            .asData
            ?.value,
    };
    final phoneFraction = usage == null
        ? null
        : usage.appBytes / usage.volumeBytes;
    final phonePercent = NumberFormat.percentPattern(percent.locale)
      ..maximumFractionDigits = 1;
    final capacityNote = switch (phoneFraction) {
      null => s.accountStorageCapacityUnknown,
      > 0 && < 0.001 => s.accountStoragePhoneBelow(phonePercent.format(0.001)),
      final fraction => s.accountStoragePhoneUsage(
        phonePercent.format(fraction),
      ),
    };
    String label(ManagedCacheCategory category) => switch (category) {
      ManagedCacheCategory.gamesData => s.accountStorageGames,
      ManagedCacheCategory.reelsAndVideos => s.accountStorageReels,
      ManagedCacheCategory.images => s.accountStorageImages,
      ManagedCacheCategory.cache => s.accountStorageCache,
      ManagedCacheCategory.other => s.accountStorageOther,
    };
    final problem = switch (state.problem) {
      StorageProblem.partialCleanup => s.accountStoragePartialError,
      StorageProblem.cleanup => s.accountStorageClearError,
      StorageProblem.measurement => s.accountStorageMeasureError,
      StorageProblem.unavailable => s.accountFlowUnavailable,
      null => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StorageSummary(
          values: values,
          amount: size?.amount ?? s.homeValueUnknown,
          unit: size?.unit ?? '',
          title: partial
              ? s.accountStorageMeasuredSubtotal
              : s.accountStorageTitle,
          capacityNote: capacityNote,
          phoneFraction: phoneFraction,
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(top: _M.storageGroupsTop),
          child: SettingsGroupsLayout(
            children: [
              if (state.loading) Text(s.accountStorageLoading),
              if (problem != null) ...[
                SettingsGroupNote(problem),
                AppButton(
                  elementId: 'account.storage.retry',
                  label: s.accountDetailRetry,
                  onPressed: state.busy
                      ? null
                      : () async {
                          if (state.problem == StorageProblem.partialCleanup &&
                              state.selectedBytes > 0) {
                            await actions.clearSelected();
                          } else {
                            ref.invalidate(accountDeviceStorageProvider);
                            await actions.refresh();
                          }
                        },
                ),
              ],
              if (inventory != null && !complete)
                SettingsGroupNote(s.accountStorageIncomplete),
              SettingsGroup(
                elementId: 'account.storage.categories',
                sourceNode: '23168:228121',
                rows: [
                  for (final category in ManagedCacheCategory.values)
                    StorageCategoryRow(
                      slice: StorageRingSlice.values.byName(category.name),
                      label: label(category),
                      share:
                          measured.containsKey(category) &&
                              selectedTotal > 0 &&
                              state.selected.contains(category)
                          ? percent.format(measured[category]! / selectedTotal)
                          : '',
                      sizeLabel: measured.containsKey(category)
                          ? _sizeLabel(context, measured[category]!)
                          : s.homeValueUnknown,
                      selected: state.selected.contains(category),
                      onPressed: !state.busy && measured.containsKey(category)
                          ? () => actions.toggle(category)
                          : null,
                    ),
                ],
              ),
              AppButton(
                elementId: 'account.storage.clear',
                backgroundColor: SettingsAccountInstanceColors.primary,
                foregroundColor: SettingsAccountInstanceColors.onPrimary,
                label: s.accountStorageClear(
                  inventory == null
                      ? s.homeValueUnknown
                      : _isolateInRtl(
                          context,
                          _sizeLabel(context, state.selectedBytes),
                        ),
                ),
                loading: state.clearing,
                onPressed: !state.busy && state.selectedBytes > 0
                    ? actions.clearSelected
                    : null,
              ),
              SettingsGroupNote(s.accountStorageClearNote),
              SettingsGroup(
                elementId: 'account.storage.retention',
                sourceNode: '23168:228166',
                title: s.accountStorageAutoRemove,
                rows:
                    [
                      (
                        id: 'reels',
                        node: 228167,
                        label: s.accountStorageReels,
                        icon: SettingsAccountArtwork.storageReelsIcon,
                        target: StorageRetentionTarget.reels,
                      ),
                      (
                        id: 'images',
                        node: 228169,
                        label: s.accountStorageImages,
                        icon: SettingsAccountArtwork.storageImagesIcon,
                        target: StorageRetentionTarget.images,
                      ),
                      (
                        id: 'downloads',
                        node: 228171,
                        label: s.accountStorageDownloads,
                        icon: SettingsAccountArtwork.storageDownloadsIcon,
                        target: StorageRetentionTarget.downloads,
                      ),
                    ].map((row) {
                      final target = row.target;
                      final value = retention[target];
                      return SettingsRow(
                        elementId: 'account.storage.retention.${row.id}',
                        sourceNode: '23168:${row.node}',
                        label: row.label,
                        value: value != null
                            ? cacheRetentionLabel(s, value)
                            : s.homeValueUnknown,
                        icon: AccountSourceArtwork(row.icon),
                        onPressed: value == null || state.busy
                            ? null
                            : () => AppSheet.show<void>(
                                context: context,
                                elementId: target.elementId,
                                child: AccountCacheRetentionSheet(
                                  target: target,
                                  value: value,
                                ),
                              ),
                      );
                    }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Overview extends ConsumerWidget {
  const _Overview({required this.state});
  final AccountStorageState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context);
    final limit = ref.watch(cacheSizeLimitProvider).asData?.value;
    final dataUsage = ref.watch(accountDeviceDataUsageProvider).asData?.value;
    final images = ref
        .watch(cacheRetentionProvider(imageCacheRetentionPortProvider))
        .asData
        ?.value;
    final reels = ref
        .watch(cacheRetentionProvider(reelCacheRetentionPortProvider))
        .asData
        ?.value;
    final mediaReady = images != null && reels != null;
    final complete =
        state.inventory?.measuredCategories.length ==
        ManagedCacheCategory.values.length;
    SettingsRow row(
      String id,
      int node,
      String label,
      SettingsAccountArtwork icon, {
      String? detail,
      bool toggle = false,
      VoidCallback? open,
      String? value,
    }) => SettingsRow(
      elementId: 'account.data-storage.$id',
      sourceNode: '23168:$node',
      label: label,
      icon: AccountSourceArtwork(icon),
      valueLayout: SettingsValueLayout.sourceIntrinsic,
      detail: detail,
      hasSwitch: toggle,
      value: toggle ? null : value ?? s.homeValueUnknown,
      onPressed: open,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
          elementId: 'account.data-storage.heading',
          title: s.accountDataStorageTitle,
          subtitle: s.accountDataStorageNote,
        ),
        SettingsGroupsLayout(
          children: [
            SettingsGroup(
              elementId: 'account.data-storage.usage',
              sourceNode: '23168:228020',
              title: s.accountStorageUsageGroup,
              rows: [
                row(
                  'storage',
                  228021,
                  s.accountStorageTitle,
                  SettingsAccountArtwork.storageUsageIcon,
                  detail: !complete && state.inventory != null
                      ? s.accountStorageMeasuredSubtotal
                      : s.accountStorageUsageNote,
                  value: state.inventory?.categories.isNotEmpty == true
                      ? _sizeLabel(context, state.inventory!.measuredBytes)
                      : null,
                  open: () => pushOnce<void>(
                    context,
                    AppLocations.accountDestination('storage-usage'),
                    origin: RouteOrigin.account,
                  ),
                ),
                row(
                  'data',
                  228023,
                  s.accountStorageDataUsage,
                  SettingsAccountArtwork.storageDataIcon,
                  value: dataUsage == null
                      ? null
                      : _sizeLabel(
                          context,
                          dataUsage.receivedBytes + dataUsage.sentBytes,
                        ),
                  open: dataUsage == null
                      ? null
                      : () => AppSheet.show<void>(
                          context: context,
                          elementId: 'account.data-storage.data-usage',
                          child: SettingsGroupsLayout(
                            children: [
                              SettingsGroupNote(s.accountStorageDataScope),
                              SettingsGroup(
                                elementId:
                                    'account.data-storage.data-usage.totals',
                                sourceNode: '23168:228023',
                                title: s.accountStorageDataUsage,
                                rows: [
                                  SettingsRow(
                                    elementId: 'account.data-storage.received',
                                    sourceNode: '23168:228023',
                                    label: s.accountStorageDataReceived,
                                    value: _sizeLabel(
                                      context,
                                      dataUsage.receivedBytes,
                                    ),
                                    showChevron: false,
                                  ),
                                  SettingsRow(
                                    elementId: 'account.data-storage.sent',
                                    sourceNode: '23168:228023',
                                    label: s.accountStorageDataSent,
                                    value: _sizeLabel(
                                      context,
                                      dataUsage.sentBytes,
                                    ),
                                    showChevron: false,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
            SettingsGroup(
              elementId: 'account.data-storage.automatic',
              sourceNode: '23168:228026',
              title: s.accountStorageAutomatic,
              rows: [
                row(
                  'game-wifi',
                  228027,
                  s.accountStorageGameWifi,
                  SettingsAccountArtwork.storageWifiIcon,
                  detail: s.accountStorageGameWifiNote,
                  toggle: true,
                ),
                row(
                  'game-mobile',
                  228029,
                  s.accountStorageGameMobile,
                  SettingsAccountArtwork.storageMobileIcon,
                  toggle: true,
                ),
                row(
                  'media-wifi',
                  228031,
                  s.accountStorageMediaWifi,
                  SettingsAccountArtwork.storageImagesIcon,
                  detail: s.accountStorageMediaWifiNote,
                  toggle: true,
                ),
                row(
                  'media-mobile',
                  228033,
                  s.accountStorageMediaMobile,
                  SettingsAccountArtwork.storageImagesIcon,
                  toggle: true,
                ),
              ],
            ),
            SettingsGroup(
              elementId: 'account.data-storage.saver',
              sourceNode: '23168:228036',
              title: s.accountStorageSaver,
              rows: [
                row(
                  'saver',
                  228037,
                  s.accountStorageSaver,
                  SettingsAccountArtwork.storageDataIcon,
                  detail: s.accountStorageSaverNote,
                  toggle: true,
                ),
                row(
                  'hd',
                  228039,
                  s.accountStorageHd,
                  SettingsAccountArtwork.storageReelsIcon,
                  detail: s.accountStorageHdNote,
                  toggle: true,
                ),
              ],
            ),
            SettingsGroup(
              elementId: 'account.data-storage.cache',
              sourceNode: '23168:228042',
              title: s.accountStorageCache,
              rows: [
                row(
                  'keep',
                  228043,
                  s.accountStorageKeep,
                  SettingsAccountArtwork.storageRetentionIcon,
                  value: !mediaReady
                      ? null
                      : images == reels
                      ? cacheRetentionLabel(s, images)
                      : s.accountSettingsCustom,
                  open: !mediaReady || state.busy
                      ? null
                      : () => AppSheet.show<void>(
                          context: context,
                          elementId: 'account.storage.media-retention',
                          child: AccountCacheRetentionSheet.media(
                            value: images == reels ? images : null,
                          ),
                        ),
                ),
                row(
                  'maximum',
                  228045,
                  s.accountStorageMaximum,
                  SettingsAccountArtwork.storageMaximumIcon,
                  value: limit == null
                      ? null
                      : _sizeLabel(context, limit.bytes),
                  open: limit == null || state.busy
                      ? null
                      : () => AppSheet.show<void>(
                          context: context,
                          elementId: 'account.data-storage.cache-size',
                          child: AccountCacheSizeSheet(
                            value: limit,
                            label: (context, value) =>
                                _sizeLabel(context, value.bytes),
                          ),
                        ),
                ),
              ],
            ),
            SettingsGroupNote(s.accountStorageSafeNote),
          ],
        ),
      ],
    );
  }
}
