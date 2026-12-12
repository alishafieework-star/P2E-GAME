import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/formatting/numbers.dart';
import '../../../../shared/platform/notification_delivery.dart';
import '../../../../shared/platform/notification_permission.dart';
import '../../../../shared/preferences/device_notification_preferences.dart';
import '../../../../shared/widgets/list_row.dart';
import '../../../../shared/widgets/page_back_app_bar.dart';
import '../application/notification_providers.dart';
import '../domain/notification_models.dart';
import '../domain/notification_preferences.dart';
import 'widgets/notification_artwork.dart';
import 'widgets/notification_group.dart';
import 'widgets/notification_option_sheet.dart';
import 'widgets/notification_quiet_hours_sheet.dart';
import 'widgets/notification_summary_card.dart';

/// Notification settings (Figma Master `20689:197692`). Account values live on
/// the server; sound, vibration, banners and badge live on this device (D-455).
class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends ConsumerState<NotificationSettingsScreen>
    with WidgetsBindingObserver {
  bool _saveFailed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Returning from the phone's settings re-reads what the OS allows.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(notificationOsStatusProvider);
    }
  }

  String get _language => Localizations.localeOf(context).languageCode;

  String _clock(int minutes) =>
      '${formatTwoDigits(minutes ~/ 60, languageCode: _language)}:'
      '${formatTwoDigits(minutes % 60, languageCode: _language)}';

  Future<void> _saveAccount(
    AccountNotificationPreferences Function(AccountNotificationPreferences)
    change,
  ) async {
    if (_saveFailed) setState(() => _saveFailed = false);
    try {
      await ref
          .read(accountNotificationPreferencesProvider.notifier)
          .apply(change);
    } on Object {
      if (mounted) setState(() => _saveFailed = true);
    }
  }

  Future<void> _saveDevice({
    NotificationSound? sound,
    NotificationVibration? vibration,
    bool? banners,
    bool? badge,
  }) async {
    if (_saveFailed) setState(() => _saveFailed = false);
    try {
      await ref
          .read(deviceNotificationSettingsProvider.notifier)
          .setSettings(
            sound: sound,
            vibration: vibration,
            bannersWhilePlaying: banners,
            badge: badge,
          );
    } on Object {
      if (mounted) setState(() => _saveFailed = true);
    }
  }

  Future<void> _setMaster(bool on) async {
    if (on) {
      final port = ref.read(notificationPermissionPortProvider);
      if (await port.status() == NotificationPermissionStatus.denied) {
        await port.request();
        if (mounted) ref.invalidate(notificationOsStatusProvider);
      }
      if (!mounted) return;
    }
    await _saveAccount((value) => value.copyWith(enabled: on));
  }

  Future<void> _openPhoneSettings() async {
    await ref.read(notificationPermissionPortProvider).openSettings();
  }

  Future<void> _chooseSound(DeviceNotificationSettings device) async {
    final s = AppLocalizations.of(context);
    final delivery = ref.read(notificationDeliveryPortProvider);
    final chosen = await AppSheet.show<NotificationSound>(
      context: context,
      elementId: 'notifications.sound.sheet',
      child: NotificationOptionSheet<NotificationSound>(
        idPrefix: 'notifications.sound',
        title: s.notifSound,
        save: s.notifSave,
        cancel: s.notifCancel,
        initial: device.sound,
        onPreview: (sound) => delivery.previewSound(sound),
        options: [
          for (final sound in NotificationSound.values)
            NotificationOption(
              sound,
              _soundName(s, sound),
              caption: sound == NotificationSound.chime ? s.notifDefault : null,
            ),
        ],
      ),
    );
    if (chosen != null && mounted) await _saveDevice(sound: chosen);
  }

  Future<void> _chooseVibration(DeviceNotificationSettings device) async {
    final s = AppLocalizations.of(context);
    final delivery = ref.read(notificationDeliveryPortProvider);
    final chosen = await AppSheet.show<NotificationVibration>(
      context: context,
      elementId: 'notifications.vibration.sheet',
      child: NotificationOptionSheet<NotificationVibration>(
        idPrefix: 'notifications.vibration',
        title: s.notifVibration,
        save: s.notifSave,
        cancel: s.notifCancel,
        initial: device.vibration,
        onPreview: (pattern) => delivery.vibrate(pattern),
        options: [
          for (final pattern in NotificationVibration.values)
            NotificationOption(
              pattern,
              _vibrationName(s, pattern),
              caption: pattern == NotificationVibration.short
                  ? s.notifDefault
                  : null,
            ),
        ],
      ),
    );
    if (chosen != null && mounted) await _saveDevice(vibration: chosen);
  }

  Future<void> _editQuietHours(AccountNotificationPreferences account) async {
    final s = AppLocalizations.of(context);
    final quiet = account.quietHours;
    final edit = await AppSheet.show<QuietHoursEdit>(
      context: context,
      elementId: 'notifications.quiet.sheet',
      child: NotificationQuietHoursSheet(
        title: s.notifQuiet,
        description: s.notifQuietSheetHint,
        fromLabel: s.notifFrom,
        toLabel: s.notifTo,
        hourLabel: s.notifHour,
        minuteLabel: s.notifMinute,
        dayLetters: [
          s.notifDay0,
          s.notifDay1,
          s.notifDay2,
          s.notifDay3,
          s.notifDay4,
          s.notifDay5,
          s.notifDay6,
        ],
        dayNames: _dayNames(),
        urgentLabel: s.notifUrgent,
        urgentHint: s.notifUrgentHint,
        save: s.notifSave,
        cancel: s.notifCancel,
        turnOff: s.notifQuietOff,
        formatTime: _clock,
        formatNumber: (value) =>
            formatTwoDigits(value, languageCode: _language),
        initialFrom: quiet.fromMinutes,
        initialTo: quiet.toMinutes,
        initialDays: quiet.days,
        initialUrgent: quiet.allowUrgent,
        initiallyEnabled: quiet.enabled,
      ),
    );
    if (edit == null || !mounted) return;
    await _saveAccount(
      (value) => value.copyWith(
        quietHours: value.quietHours.copyWith(
          enabled: edit.enabled,
          fromMinutes: edit.from,
          toMinutes: edit.to,
          days: edit.days,
          allowUrgent: edit.urgent,
        ),
      ),
    );
  }

  List<String> _dayNames() {
    // 2024-01-07 is a Sunday; index 0 = Sunday like QuietHours.days.
    final format = DateFormat.EEEE(_language);
    return [
      for (var day = 0; day < 7; day++)
        format.format(DateTime.utc(2024, 1, 7 + day)),
    ];
  }

  Future<void> _choosePause(AccountNotificationPreferences account) async {
    final s = AppLocalizations.of(context);
    const off = Duration.zero;
    final choices = <Duration>[
      off,
      const Duration(hours: 1),
      const Duration(hours: 8),
      const Duration(hours: 24),
    ];
    final labels = [
      s.notifQuietOff,
      s.notifPauseOneHour,
      s.notifPauseEightHours,
      s.notifPauseOneDay,
    ];
    final paused = account.isPaused(DateTime.now());
    final chosen = await AppSheet.show<Duration>(
      context: context,
      elementId: 'notifications.pause.sheet',
      child: NotificationOptionSheet<Duration>(
        idPrefix: 'notifications.pause',
        title: s.notifPauseTitle,
        save: s.notifSave,
        cancel: s.notifCancel,
        initial: off,
        options: [
          for (final (index, duration) in choices.indexed)
            NotificationOption(duration, labels[index]),
        ],
      ),
    );
    if (chosen == null || !mounted) return;
    if (chosen == off && !paused) return;
    await _saveAccount(
      (value) => chosen == off
          ? value.copyWith(clearPause: true)
          : value.copyWith(pausedUntil: DateTime.now().toUtc().add(chosen)),
    );
  }

  static String _soundName(AppLocalizations s, NotificationSound sound) =>
      switch (sound) {
        NotificationSound.chime => s.notifSoundChime,
        NotificationSound.coinDrop => s.notifSoundCoinDrop,
        NotificationSound.levelUp => s.notifSoundLevelUp,
        NotificationSound.softPop => s.notifSoundSoftPop,
        NotificationSound.none => s.notifSoundNone,
      };

  static String _vibrationName(
    AppLocalizations s,
    NotificationVibration pattern,
  ) => switch (pattern) {
    NotificationVibration.off => s.notifVibrationOff,
    NotificationVibration.short => s.notifVibrationShort,
    NotificationVibration.long => s.notifVibrationLong,
    NotificationVibration.heartbeat => s.notifVibrationHeartbeat,
  };

  static (String, NotificationArtworkId) _type(
    AppLocalizations s,
    NotificationType type,
  ) => switch (type) {
    NotificationType.missions => (
      s.notifTypeMissions,
      NotificationArtworkId.missions,
    ),
    NotificationType.rewards => (
      s.notifTypeRewards,
      NotificationArtworkId.rewards,
    ),
    NotificationType.friends => (
      s.notifTypeFriends,
      NotificationArtworkId.friends,
    ),
    NotificationType.clan => (s.notifTypeClan, NotificationArtworkId.clan),
    NotificationType.events => (
      s.notifTypeEvents,
      NotificationArtworkId.tournaments,
    ),
    NotificationType.updates => (
      s.notifTypeUpdates,
      NotificationArtworkId.gameUpdates,
    ),
    NotificationType.shop => (s.notifTypeShop, NotificationArtworkId.shop),
    NotificationType.wallet => (
      s.notifTypeWallet,
      NotificationArtworkId.wallet,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final account = ref.watch(accountNotificationPreferencesProvider);
    final device = ref.watch(deviceNotificationSettingsProvider);
    final os = ref.watch(notificationOsStatusProvider).value;
    final Widget body;
    if (account.value == null || device.value == null) {
      body = account.hasError || device.hasError
          ? Padding(
              padding: const EdgeInsetsDirectional.all(14),
              child: Column(
                spacing: 12,
                children: [
                  Text(s.notifLoadFailed),
                  AppButton(
                    elementId: 'notifications.settings.retry',
                    label: s.notifRetry,
                    onPressed: () {
                      ref.invalidate(accountNotificationPreferencesProvider);
                      ref.invalidate(deviceNotificationSettingsProvider);
                    },
                  ),
                ],
              ),
            )
          : const Center(child: CircularProgressIndicator());
    } else {
      body = _content(s, account.requireValue, device.requireValue, os);
    }
    return Theme(
      data: Theme.of(context)
          .copyWith(scaffoldBackgroundColor: roles.color('Surface/Base')),
      child: PageScaffold(
        elementId: 'notifications.settings.page',
        appBar: PageBackAppBar(
          elementId: 'notifications.settings.app-bar',
          configuration: BackAppBar.backOnly(
            back: AppBarAction(
              label: s.shellBack,
              onPressed: () => context.pop(),
            ),
          ),
        ),
        child: body,
      ),
    );
  }

  Widget _content(
    AppLocalizations s,
    AccountNotificationPreferences account,
    DeviceNotificationSettings device,
    NotificationPermissionStatus? os,
  ) {
    final now = DateTime.now();
    final blocked = os == NotificationPermissionStatus.denied;
    final paused = account.isPaused(now);
    final mutedCount = account.mutedTypes.length;
    final String detail;
    if (paused) {
      detail = s.notifSummaryPaused(
        _clock(_localMinutes(account.pausedUntil!)),
      );
    } else if (blocked) {
      detail = s.notifSummaryBlocked;
    } else if (mutedCount == 0) {
      detail = s.notifSummaryAllowed;
    } else {
      detail = s.notifSummaryAllowedMuted(mutedCount);
    }
    final quiet = account.quietHours;
    ListRow toggleRow(
      String id,
      String label,
      NotificationArtworkId icon, {
      required bool value,
      required ValueChanged<bool> onChanged,
      String? hint,
    }) => ListRow(
      elementId: 'notifications.settings.$id',
      label: label,
      detail: hint,
      artwork: NotificationArtwork(icon),
      trailing: ListRowTrailing.toggle,
      toggled: value,
      onToggle: onChanged,
    );
    ListRow valueRow(
      String id,
      String label,
      NotificationArtworkId icon,
      String value,
      VoidCallback onPressed, {
      String? hint,
    }) => ListRow(
      elementId: 'notifications.settings.$id',
      label: label,
      detail: hint,
      artwork: NotificationArtwork(icon),
      trailing: ListRowTrailing.chevron,
      value: value,
      onPressed: onPressed,
    );
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppPageHeader(
            elementId: 'notifications.settings.heading',
            title: s.notifSettingsTitle,
            subtitle: s.notifSettingsSubtitle,
          ),
          NotificationGroupsLayout(
            children: [
              NotificationSummaryCard(
                icon: const NotificationArtwork(NotificationArtworkId.summary),
                title: account.enabled ? s.notifSummaryOn : s.notifSummaryOff,
                detail: detail,
                on: account.enabled,
                onChanged: _setMaster,
                onDetailTap: blocked && !paused ? _openPhoneSettings : null,
              ),
              // With the master switch off nothing below it applies, so none of
              // it is shown.
              if (account.enabled) ...[
                NotificationGroup(
                  title: s.notifGroupTypes,
                  rows: [
                    for (final type in NotificationType.values)
                      if (type.alwaysOn)
                        ListRow(
                          elementId: 'notifications.settings.type.${type.name}',
                          label: _type(s, type).$1,
                          artwork: NotificationArtwork(_type(s, type).$2),
                          trailing: ListRowTrailing.value,
                          value: s.notifAlwaysOn,
                        )
                      else
                        toggleRow(
                          'type.${type.name}',
                          _type(s, type).$1,
                          _type(s, type).$2,
                          value: !account.isMuted(type),
                          onChanged: (on) => _saveAccount(
                            (value) => value.copyWith(
                              mutedTypes: {
                                for (final t in value.mutedTypes)
                                  if (t != type) t,
                                if (!on) type,
                              },
                            ),
                          ),
                        ),
                  ],
                ),
                NotificationNote(s.notifWalletNote),
                NotificationGroup(
                  title: s.notifGroupSound,
                  rows: [
                    valueRow(
                      'sound',
                      s.notifSound,
                      NotificationArtworkId.sound,
                      _soundName(s, device.sound),
                      () => _chooseSound(device),
                    ),
                    valueRow(
                      'vibration',
                      s.notifVibration,
                      NotificationArtworkId.vibration,
                      _vibrationName(s, device.vibration),
                      () => _chooseVibration(device),
                    ),
                    toggleRow(
                      'banners',
                      s.notifBanners,
                      NotificationArtworkId.banners,
                      hint: s.notifBannersHint,
                      value: device.bannersWhilePlaying,
                      onChanged: (on) => _saveDevice(banners: on),
                    ),
                    toggleRow(
                      'badge',
                      s.notifBadge,
                      NotificationArtworkId.badge,
                      value: device.badge,
                      onChanged: (on) {
                        _saveDevice(badge: on);
                        if (!on) {
                          ref
                              .read(notificationDeliveryPortProvider)
                              .setBadge(0);
                        }
                      },
                    ),
                  ],
                ),
                NotificationGroup(
                  title: s.notifGroupQuiet,
                  rows: [
                    valueRow(
                      'quiet',
                      s.notifQuiet,
                      NotificationArtworkId.quietHours,
                      quiet.enabled
                          ? s.notifQuietRange(
                              _clock(quiet.fromMinutes),
                              _clock(quiet.toMinutes),
                            )
                          : s.notifQuietOff,
                      () => _editQuietHours(account),
                      hint: s.notifQuietHint,
                    ),
                    valueRow(
                      'pause',
                      s.notifPause,
                      NotificationArtworkId.pauseAll,
                      paused
                          ? s.notifPauseUntil(
                              _clock(_localMinutes(account.pausedUntil!)),
                            )
                          : s.notifQuietOff,
                      () => _choosePause(account),
                    ),
                  ],
                ),
                NotificationGroup(
                  title: s.notifGroupDelivery,
                  rows: [
                    toggleRow(
                      'push',
                      s.notifDeliveryPush,
                      NotificationArtworkId.push,
                      value: account.push,
                      onChanged: (on) =>
                          _saveAccount((value) => value.copyWith(push: on)),
                    ),
                    toggleRow(
                      'email',
                      s.notifDeliveryEmail,
                      NotificationArtworkId.email,
                      hint: s.notifDeliveryEmailHint,
                      value: account.email,
                      onChanged: (on) =>
                          _saveAccount((value) => value.copyWith(email: on)),
                    ),
                    toggleRow(
                      'sms',
                      s.notifDeliverySms,
                      NotificationArtworkId.sms,
                      hint: s.notifDeliverySmsHint,
                      value: account.sms,
                      onChanged: (on) =>
                          _saveAccount((value) => value.copyWith(sms: on)),
                    ),
                  ],
                ),
              ],
              if (_saveFailed)
                Semantics(
                  liveRegion: true,
                  child: NotificationNote(s.notifSaveFailed),
                ),
            ],
          ),
        ],
      ),
    );
  }

  int _localMinutes(DateTime utc) {
    final local = utc.toLocal();
    return local.hour * 60 + local.minute;
  }
}
