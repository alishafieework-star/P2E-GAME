import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/formatting/numbers.dart';
import '../../../../shared/formatting/digits.dart';
import '../../../../shared/platform/daily_play_limit.dart';
import '../../../../shared/platform/play_reminders.dart';
import '../../../../shared/platform/play_warnings.dart';
import '../domain/account_destination_models.dart';
import '../domain/account_menu_data.dart';
import 'account_destinations.dart';
import 'account_responsible_usage.dart';
import 'account_daily_limit_sheet.dart';
import 'account_take_break_sheet.dart';
import 'widgets/account_status_parts.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'widgets/settings_group.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _Tokens = AccountMenuTokens;
typedef AccountSubmit = Future<bool> Function(
  AccountOperation operation,
  AccountMenuData values, {
  bool close,
});

class _PlayDurationChoices extends StatefulWidget {
  const _PlayDurationChoices({
    required this.choices,
    required this.confirmed,
    required this.title,
    required this.elementId,
    this.commit,
  });

  final Map<int, String> choices;
  final int? confirmed;
  final String title, elementId;
  final Future<bool> Function(int)? commit;

  @override
  State<_PlayDurationChoices> createState() => _PlayDurationChoicesState();
}

class _PlayDurationChoicesState extends State<_PlayDurationChoices> {
  late int? _draft = widget.confirmed;
  bool _saving = false;
  bool _failed = false;

  Future<void> _save(int selected) async {
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    if (widget.commit case final commit?) {
      setState(() => _saving = true);
      final saved = await commit(selected);
      if (!mounted) return;
      if (!saved) {
        setState(() {
          _saving = false;
          _failed = true;
        });
        return;
      }
    }
    if (route?.isCurrent == true) navigator.pop(selected);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final selected = widget.choices.containsKey(_draft) ? _draft : null;
    return PopScope(
      canPop: !_saving,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AccountMenuTokens.detailPanelPadding,
        children: [
          Semantics(
            header: true,
            child: Text(
              widget.title,
              style: SettingsProfileInstanceText.inviteSheetTitle(
                persian: Directionality.of(context) == TextDirection.rtl,
              ).copyWith(color: roles.onSurfaceEmphasis),
            ),
          ),
          Wrap(
            spacing: AccountMenuTokens.sectionGap,
            runSpacing: AccountMenuTokens.sectionGap,
            children: [
              for (final option in widget.choices.entries)
                AccountLimitOption(
                  elementId: '${widget.elementId}.option:${option.key}',
                  label: option.value,
                  selected: selected == option.key,
                  onSelected: (value) {
                    if (value && !_saving) {
                      setState(() {
                        _draft = option.key;
                        _failed = false;
                      });
                    }
                  },
                ),
            ],
          ),
          AppButton(
            elementId: '${widget.elementId}.save',
            label: _failed
                ? s.accountDetailRetry
                : s.accountResponsibleSaveLimit,
            tone: AppButtonTone.accent,
            onPressed:
                _saving || selected == null || selected == widget.confirmed
                ? null
                : () => _save(selected),
          ),
          if (_failed)
            Semantics(liveRegion: true, child: Text(s.accountDetailError)),
          AppButton(
            elementId: '${widget.elementId}.cancel',
            label: s.accountDevicesCancel,
            type: AppButtonType.text,
            onPressed: _saving
                ? null
                : () {
                    if (route?.isCurrent == true) navigator.pop();
                  },
          ),
        ],
      ),
    );
  }
}

class AccountFollowups extends StatefulWidget {
  const AccountFollowups({
    super.key,
    required this.destination,
    required this.data,
    required this.open,
    required this.back,
    required this.submit,
    required this.saveSettings,
    required this.busy,
  });

  final AccountDestination destination;
  final AccountMenuData data;
  final ValueChanged<AccountDestination> open;
  final VoidCallback back;
  final AccountSubmit? submit;
  final ValueChanged<AccountMenuData>? saveSettings;
  final bool busy;

  @override
  State<AccountFollowups> createState() => _AccountFollowupsState();
}

class _AccountFollowupsState extends State<AccountFollowups> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirmation = TextEditingController();
  final _message = TextEditingController();
  int? _amount;
  String? _method;
  int? _days;
  bool _invalidPassword = false;
  bool _confirmed = false;

  AppLocalizations get s => AppLocalizations.of(context);
  AccountMenuData get data => widget.data;
  bool get available =>
      widget.submit != null &&
      (widget.destination == AccountDestination.responsible || !widget.busy);
  String number(int value) => formatCount(
    value,
    languageCode: Localizations.localeOf(context).languageCode,
  );
  List<int> _options(String key) =>
      (data[key] as List?)?.whereType<int>().toList() ?? const [];
  Iterable<Map<String, Object?>> _items(String key) =>
      (data[key] as List?)?.whereType<Map<String, Object?>>() ?? const [];

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirmation.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _run(
    AccountOperation operation,
    AccountMenuData data, {
    bool close = false,
  }) async {
    final success = await widget.submit?.call(operation, data, close: close);
    if (!mounted || success != true) return;
    if (operation == AccountOperation.supportMessage) _message.clear();
    setState(() => _confirmed = true);
  }

  @override
  Widget build(BuildContext context) {
    final destination = widget.destination;
    final children = switch (destination) {
      AccountDestination.achievements => _achievements(),
      AccountDestination.topUp => _topUp(),
      AccountDestination.security => _security(),
      AccountDestination.changePassword => _changePassword(),
      AccountDestination.otherDevices => [
        Text(s.accountFlowOtherDevicesBody),
        _sheetButtons(
          s.accountFlowOtherDevices,
          () => _run(AccountOperation.signOutOtherDevices, {}, close: true),
        ),
      ],
      AccountDestination.linked => _linked(),
      AccountDestination.responsible => _responsible(),
      AccountDestination.takeBreak => _takeBreak(),
      AccountDestination.deleteAccount => [
        Text(s.accountFlowDeleteBody),
        _sheetButtons(
          s.accountDetailDelete,
          () => _run(AccountOperation.deleteAccount, {}, close: true),
        ),
      ],
      AccountDestination.supportChat => _support(),
      _ => throw StateError('Unexpected account destination'),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _Tokens.detailPanelPadding,
      children: [
        ...children,
        if (_confirmed && !destination.sheet)
          Semantics(liveRegion: true, child: Text(s.accountFlowDone)),
      ],
    );
  }

  List<Widget> _achievements() {
    final earned = data['achievementCount'];
    final total = data['achievementTotal'];
    final entries = _items('achievementItems').toList();
    return [
      if (data['achievementGame'] case final String game) Text(game),
      _panel([
        _title(s.accountFlowAchievementProgress),
        if (earned is int && total is int && total > 0) ...[
          Text(s.accountFlowAchievementCount(number(earned), number(total))),
          AppProgressBar(
            elementId: 'account.achievements.progress',
            height: AppProgressHeight.sm,
            value: (earned / total).clamp(0, 1).toDouble(),
          ),
        ],
      ]),
      if (entries.isEmpty) Text(s.accountFlowEmpty),
      for (final status in [true, false])
        if (entries.any((row) => (row['earned'] == true) == status)) ...[
          _title(status ? s.accountFlowEarned : s.accountFlowLocked),
          for (final (index, row) in entries.indexed)
            if ((row['earned'] == true) == status && row['title'] is String)
              _row(
                row['title'] as String,
                subtitle: row['detail'] as String?,
                icon: status ? AppIconId.trophy : AppIconId.bookmark,
                trailing: row['rarity'] is String
                    ? AccountStatus(
                        elementId: 'account.achievements.rarity.item:$index',
                        label: row['rarity'] as String,
                        status: row['rarity'] == 'Rare'
                            ? AppStatusType.warning
                            : AppStatusType.info,
                      )
                    : null,
              ),
        ],
    ];
  }

  List<Widget> _topUp() {
    final amounts = _options('topUpAmounts');
    final methods = data.methods;
    final amount = _amount ?? amounts.firstOrNull;
    final method = _method ?? methods.firstOrNull?.kind;
    final currency = data['walletCurrency'];
    String amountLabel(int value) => localizedDigits(
      currency is String
          ? NumberFormat.simpleCurrency(
              locale: s.localeName,
              name: currency,
            ).format(value / 100)
          : number(value),
      languageCode: Localizations.localeOf(context).languageCode,
    );
    return [
      if (data['walletMinor'] case final int balance)
        Text(s.accountFlowWalletBalance(amountLabel(balance))),
      LayoutBuilder(
        builder: (context, constraints) => Wrap(
          spacing: _Tokens.sectionGap,
          runSpacing: _Tokens.sectionGap,
          children: [
            for (final value in amounts)
              SizedBox(
                width: (constraints.maxWidth - _Tokens.sectionGap) / 2,
                child: Semantics(
                  selected: value == amount,
                  child: AppButton(
                    elementId: 'account.top-up.amount.option:$value',
                    label: amountLabel(value),
                    family: AppButtonFamily.fill,
                    type: value == amount
                        ? AppButtonType.filled
                        : AppButtonType.tonal,
                    onPressed: widget.busy
                        ? null
                        : () => setState(() => _amount = value),
                  ),
                ),
              ),
          ],
        ),
      ),
      _title(s.accountFlowPaymentMethod),
      _choices(
        'payment',
        methods.map((row) => row.kind),
        method,
        (value) =>
            value == 'mobile' ? s.accountFlowMobileBill : s.accountFlowBankCard,
        (value) => setState(() => _method = value),
      ),
      _sheetButtons(
        amount == null
            ? s.accountReferenceTopUp
            : s.accountFlowTopUpAmount(amountLabel(amount)),
        amount == null || method == null
            ? null
            : () => _run(AccountOperation.topUp, {
                'amount': amount,
                'method': method,
              }, close: true),
      ),
    ];
  }

  List<Widget> _security() => [
    _button(
      'change-password',
      s.accountFlowChangePassword,
      () => widget.open(AccountDestination.changePassword),
      tonal: true,
    ),
    if (data['passwordChangedAt'] is String) Text(s.accountFlowPasswordChanged),
    AccountToggleRow(
      elementId: 'account.security.two-step',
      s.accountFlowTwoStep,
      data['twoStepVerification'] == true,
      data['twoStepVerification'] is! bool ||
              widget.saveSettings == null ||
              widget.busy
          ? null
          : (value) => widget.saveSettings!({'twoStepVerification': value}),
    ),
    if (data['signInAlerts'] case final bool alerts)
      AccountToggleRow(
        elementId: 'account.security.sign-in-alerts',
        s.accountFlowSignInAlerts,
        alerts,
        widget.saveSettings == null || widget.busy
            ? null
            : (value) => widget.saveSettings!({'signInAlerts': value}),
      ),
    _title(s.accountFlowDevices),
    if (_items('devices').isEmpty) Text(s.accountFlowEmpty),
    for (final device in _items('devices'))
      if (device['label'] case final String label)
        _row(
          label,
          subtitle: device['current'] == true
              ? s.accountFlowThisDevice
              : device['detail'] as String?,
          icon: device['current'] == true
              ? AppIconId.phoneEnabled
              : AppIconId.extension,
        ),
    _button(
      'other-devices',
      s.accountFlowOtherDevices,
      _items('devices').any((device) => device['current'] != true)
          ? () => widget.open(AccountDestination.otherDevices)
          : null,
      tonal: true,
    ),
  ];

  List<Widget> _changePassword() => [
    _password('current', s.accountFlowCurrentPassword, _current),
    _password('new', s.accountFlowNewPassword, _next),
    _password('confirm', s.accountFlowConfirmPassword, _confirmation),
    if (_invalidPassword) Text(s.accountFlowPasswordMismatch),
    _sheetButtons(s.accountDetailSave, () {
      final next = _next.text;
      if (_current.text.isEmpty ||
          next.length < 8 ||
          next != _confirmation.text ||
          next == _current.text) {
        setState(() => _invalidPassword = true);
        return;
      }
      setState(() => _invalidPassword = false);
      _run(AccountOperation.changePassword, {
        'current': _current.text,
        'next': next,
      }, close: true);
    }),
  ];

  Widget _password(String id, String label, TextEditingController controller) =>
      AppPasswordField(
        elementId: 'account.change-password.$id',
        label: label,
        showPasswordLabel: s.accountFlowShowPassword,
        hidePasswordLabel: s.accountFlowHidePassword,
        options: FieldInputOptions(controller: controller, enabled: available),
      );

  List<Widget> _linked() => [
    Text(s.accountFlowLinkedIntro),
    if (_items('linkedAccounts').isEmpty) Text(s.accountFlowEmpty),
    for (final row in _items('linkedAccounts'))
      if ((row['id'], row['name']) case (final String id, final String name))
        _row(
          name,
          icon: id == 'google' ? AppIconId.link : AppIconId.stadiaController,
          subtitle: row['connected'] == true
              ? s.accountFlowConnected
              : s.accountFlowNotConnected,
          trailing: _button(
            id,
            row['connected'] == true
                ? s.accountFlowDisconnect
                : s.accountFlowConnect,
            // D-274: legacy Light has no provider authorization contract.
            null,
            tonal: true,
          ),
        ),
  ];

  List<Widget> _responsible() => [
    if (Theme.of(context).brightness == Brightness.dark)
      SettingsGroupsLayout(
        children: [
          AccountResponsibleUsage(limit: _limitValue),
          SettingsGroup(
            elementId: 'account.responsible-play.limits',
            sourceNode: '23168:228767',
            title: s.accountResponsibleLimitsGroup,
            rows: [
              SettingsRow(
                elementId: 'account.responsible-play.daily-limit',
                sourceNode: '23168:228768',
                label: s.accountResponsibleLimit,
                valueLayout: SettingsValueLayout.sourceIntrinsic,
                value: switch (_limitValue) {
                  final value? => dailyLimitLabel(context, value),
                  null => s.homeValueUnknown,
                },
                icon: const AccountSourceArtwork(
                  SettingsAccountArtwork.responsibleDailyTimer,
                ),
                onPressed:
                    available &&
                        (_dailySettings != null ||
                            _options('playLimits').isNotEmpty)
                    ? _chooseDailyLimit
                    : null,
              ),
              if (_dailySettings case final settings?)
                SettingsRow(
                  elementId: 'account.responsible-play.limit-action',
                  sourceNode: '23168:228770',
                  label: s.accountResponsibleWhenReached,
                  valueLayout: SettingsValueLayout.sourceIntrinsic,
                  value: settings.value.action == DailyPlayLimitAction.remind
                      ? s.accountResponsibleLimitRemind
                      : s.accountResponsibleLimitLock,
                  icon: const AccountSourceArtwork(
                    SettingsAccountArtwork.responsibleLimitHourglass,
                  ),
                  onPressed: available ? _chooseDailyLimit : null,
                ),
              ..._playReminderRows(),
            ],
          ),
          _reportWarnings(),
          const AccountResponsibleGameRows(),
          AccountTakeBreakEntry(
            onOpen: () => widget.open(AccountDestination.takeBreak),
          ),
        ],
      )
    else ...[
      Text(s.accountFlowLimitsIntro),
      ..._responsibleLimits(),
    ],
  ];

  DailyPlayLimitSettings? get _dailySettings =>
      DailyPlayLimitSettings.parse(data['dailyPlayLimit']);

  Duration? get _limitValue =>
      _dailySettings?.value.duration ??
      switch (data['playLimit']) {
        final int hours when hours >= 0 => Duration(hours: hours),
        _ => null,
      };

  String _playLimitLabel(int hours) => hours == 0
      ? s.accountResponsibleLimitOff
      : s.accountResponsibleHours(number(hours));

  Future<void> _chooseDailyLimit() async {
    if (_dailySettings case final settings?) {
      await AppSheet.show<void>(
        context: context,
        elementId: 'account.responsible-play.daily-limit.sheet',
        child: AccountDailyLimitSheet(
          settings: settings,
          save: (value) async {
            if (!mounted) return false;
            return await widget.submit?.call(AccountOperation.dailyPlayLimit, {
                  'minutes': value.duration.inMinutes,
                  'action': value.action.name,
                  'revision': settings.revision,
                }) ==
                true;
          },
        ),
      );
      return;
    }
    final hours = _options(
      'playLimits',
    ).where((value) => value >= 0).toSet().toList()..sort();
    if (hours.isEmpty) return;
    final confirmed = data['playLimit'];
    final labels = {for (final value in hours) value: _playLimitLabel(value)};
    final chosen = await AppSheet.show<int>(
      context: context,
      elementId: 'account.responsible-play.daily-limit.sheet',
      child: _PlayDurationChoices(
        choices: labels,
        confirmed: confirmed is int ? confirmed : null,
        title: s.accountResponsibleLimit,
        elementId: 'account.responsible-play.daily-limit',
      ),
    );
    if (chosen == null ||
        !mounted ||
        !available ||
        data['playLimit'] != confirmed) {
      return;
    }
    await _run(AccountOperation.responsiblePlay, {
      'key': 'playLimit',
      'value': chosen,
    });
  }

  String _reminderInterval(int minutes) => minutes == 0
      ? s.accountResponsibleLimitOff
      : s.accountResponsibleReminderInterval(number(minutes));

  Iterable<SettingsRow> _playReminderRows() sync* {
    final settings = parsePlayReminderSettings(data['playReminders']);
    final enabled = available && settings != null;
    yield SettingsRow(
      elementId: 'account.responsible-play.break-reminders',
      sourceNode: '23168:228772',
      label: s.accountResponsibleBreakReminders,
      valueLayout: SettingsValueLayout.sourceIntrinsic,
      value: settings == null
          ? s.homeValueUnknown
          : _reminderInterval(settings.value.interval.inMinutes),
      icon: const AccountSourceArtwork(
        SettingsAccountArtwork.responsibleBreakReminder,
      ),
      onPressed: !enabled
          ? null
          : () => AppSheet.show<int>(
              context: context,
              elementId: 'account.responsible-play.break-reminders.sheet',
              child: _PlayDurationChoices(
                choices: {
                  for (final minutes in settings.options)
                    minutes: _reminderInterval(minutes),
                },
                confirmed: settings.value.interval.inMinutes,
                title: s.accountResponsibleBreakReminders,
                elementId: 'account.responsible-play.break-reminders',
                commit: (minutes) => _saveReminders(settings, minutes: minutes),
              ),
            ),
    );
    yield SettingsRow(
      elementId: 'account.responsible-play.late-night',
      sourceNode: '23168:228774',
      label: s.accountResponsibleNightReminder,
      detail: s.accountResponsibleNightReminderHint,
      icon: const AccountSourceArtwork(
        SettingsAccountArtwork.responsibleLateNight,
      ),
      hasSwitch: true,
      switchState: switch (settings?.value.lateNight) {
        true => AppSwitchState.on,
        false => AppSwitchState.off,
        null => null,
      },
      onChanged: !enabled
          ? null
          : (next) =>
                _saveReminders(settings, lateNight: next == AppSwitchState.on),
    );
  }

  Future<bool> _saveReminders(
    PlayReminderSettings settings, {
    int? minutes,
    bool? lateNight,
  }) async =>
      mounted &&
      await widget.submit?.call(AccountOperation.playReminders, {
            'minutes': minutes ?? settings.value.interval.inMinutes,
            'lateNight': lateNight ?? settings.value.lateNight,
            'revision': settings.revision,
            '_changed': lateNight != null ? 'lateNight' : 'minutes',
          }) ==
          true;

  Widget _reportWarnings() {
    final settings = parsePlayWarningSettings(data['playWarnings']);
    final duration = Duration(minutes: settings?.longMinutes ?? 0);
    final longDetail = settings == null
        ? null
        : s.accountResponsibleLongHint(
            duration.inMinutes % Duration.minutesPerHour == 0
                ? s.accountResponsibleWarningHours(duration.inHours)
                : s.accountResponsibleWarningMinutes(duration.inMinutes),
          );
    final enabled = available && settings != null;
    void submit({bool? long, bool? unusual}) {
      _run(AccountOperation.playWarnings, {
        'longSession': long ?? (settings!.value.longSession != null),
        'unusual': unusual ?? (settings!.value.unusualPercent != null),
        'revision': settings!.revision,
        '_changed': long != null ? 'longSession' : 'unusual',
      });
    }

    return SettingsGroup(
      elementId: 'account.responsible-play.reports-and-warnings',
      sourceNode: '23168:228777',
      title: s.accountResponsibleReportsWarnings,
      rows: [
        SettingsRow(
          elementId: 'account.responsible-play.weekly-report',
          sourceNode: '23168:228778',
          label: s.accountResponsibleWeeklyReport,
          detail: s.accountResponsibleWeeklyReportHint,
          icon: const AccountSourceArtwork(
            SettingsAccountArtwork.responsibleWeeklyReport,
          ),
          hasSwitch: true,
          switchState: AppSwitchState.off,
        ),
        SettingsRow(
          elementId: 'account.responsible-play.long-session',
          sourceNode: '23168:228780',
          label: s.accountResponsibleLongSession,
          detail: longDetail,
          icon: const AccountSourceArtwork(
            SettingsAccountArtwork.responsibleLongSession,
          ),
          hasSwitch: true,
          switchState: settings == null
              ? null
              : settings.value.longSession == null
              ? AppSwitchState.off
              : AppSwitchState.on,
          onChanged: !enabled
              ? null
              : (next) => submit(long: next == AppSwitchState.on),
        ),
        SettingsRow(
          elementId: 'account.responsible-play.unusual-play',
          sourceNode: '23168:228782',
          label: s.accountResponsibleUnusualPlay,
          detail: settings == null
              ? null
              : s.accountResponsibleUnusualHint(
                  number(settings.unusualPercent),
                ),
          icon: const AccountSourceArtwork(
            SettingsAccountArtwork.responsibleUnusualPlay,
          ),
          hasSwitch: true,
          switchState: settings == null
              ? null
              : settings.value.unusualPercent == null
              ? AppSwitchState.off
              : AppSwitchState.on,
          onChanged: !enabled
              ? null
              : (next) => submit(unusual: next == AppSwitchState.on),
        ),
      ],
    );
  }

  List<Widget> _responsibleLimits() => [
    _limit(
      'playLimit',
      s.accountFlowDailyTime,
      _options('playLimits'),
      (value) =>
          value == 0 ? s.accountFlowNone : s.accountFlowHours(number(value)),
    ),
    ..._otherResponsibleOptions(),
    _takeBreakAction(),
  ];

  List<Widget> _otherResponsibleOptions() => [
    _limit(
      'spendingLimit',
      s.accountFlowSpending,
      _options('spendingLimits'),
      (value) => value == 0 ? s.accountFlowNone : number(value),
    ),
    for (final (key, id, label) in [
      ('breakReminders', 'break-reminders', s.accountFlowBreakReminders),
      ('nightMode', 'night-mode', s.accountFlowNightMode),
    ])
      if (data[key] case final bool value)
        AccountToggleRow(
          elementId: 'account.responsible.$id',
          label,
          value,
          available
              ? (next) => _run(AccountOperation.responsiblePlay, {
                  'key': key,
                  'value': next,
                })
              : null,
        ),
  ];

  Widget _takeBreakAction() => _button(
    'take-break',
    s.accountFlowTakeBreak,
    () => widget.open(AccountDestination.takeBreak),
    tonal: true,
  );

  Widget _limit<T>(
    String key,
    String label,
    Iterable<T> values,
    String Function(T) text,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: _Tokens.sectionGap,
    children: [
      _title(label),
      Wrap(
        spacing: _Tokens.sectionGap,
        runSpacing: _Tokens.sectionGap,
        children: [
          for (final value in values)
            AccountLimitOption(
              elementId:
                  'account.responsible-play.${key.toLowerCase()}.option:$value',
              label: text(value),
              selected: data[key] == value,
              onSelected: available
                  ? (selected) {
                      if (selected) {
                        _run(AccountOperation.responsiblePlay, {
                          'key': key,
                          'value': value,
                        });
                      }
                    }
                  : null,
            ),
        ],
      ),
    ],
  );

  List<Widget> _takeBreak() {
    final durations = _options('breakDurations');
    final days = _days ?? durations.firstOrNull;
    return [
      Text(s.accountFlowBreakBody),
      _choices(
        'duration',
        durations,
        days,
        (value) => s.accountFlowDays(number(value)),
        (value) => setState(() => _days = value),
      ),
      _sheetButtons(
        s.accountFlowTakeBreak,
        days == null
            ? null
            : () =>
                  _run(AccountOperation.takeBreak, {'days': days}, close: true),
      ),
    ];
  }

  List<Widget> _support() => [
    Text(s.accountFlowSupportIntro),
    for (final message
        in (data['supportMessages'] as List?)?.whereType<String>() ??
            const <String>[])
      _row(message),
    AppTextField(
      elementId: 'account.support-chat.message',
      label: s.accountFlowMessage,
      options: FieldInputOptions(controller: _message, enabled: available),
    ),
    ListenableBuilder(
      listenable: _message,
      builder: (context, _) => _button(
        'send',
        s.accountFlowSend,
        available && _message.text.trim().isNotEmpty
            ? () => _run(AccountOperation.supportMessage, {
                'message': _message.text,
              })
            : null,
      ),
    ),
  ];

  Widget _choices<T>(
    String id,
    Iterable<T> options,
    T? current,
    String Function(T) labelOf,
    ValueChanged<T>? onChanged,
  ) => AppRadioGroup<T>(
    value: current,
    onChanged: (value) {
      if (value != null) onChanged?.call(value);
    },
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _Tokens.sectionGap,
      children: [
        for (final value in options)
          AppRadio<T>(
            elementId:
                'account.${widget.destination.slug}.${id.toLowerCase()}.option:$value',
            value: value,
            label: labelOf(value),
            enabled: onChanged != null && !widget.busy,
          ),
      ],
    ),
  );

  Widget _title(String value) =>
      Text(value, style: Theme.of(context).textTheme.titleMedium);

  Widget _panel(List<Widget> children) => Container(
    padding: const EdgeInsetsDirectional.all(_Tokens.detailPanelPadding),
    decoration: BoxDecoration(
      color: SkinTheme.of(context)
          .valuesFor(Theme.of(context).brightness)
          .surfaceContainerBase,
      borderRadius: BorderRadiusDirectional.circular(_Tokens.detailPanelRadius),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _Tokens.sectionGap,
      children: children,
    ),
  );

  Widget _row(
    String title, {
    String? subtitle,
    Widget? trailing,
    AppIconId? icon,
  }) {
    final theme = Theme.of(context);
    final roles = SkinTheme.of(context).valuesFor(theme.brightness);
    return _panel([
      Row(
        spacing: _Tokens.rowGap,
        children: [
          if (icon != null)
            Container(
              padding: const EdgeInsetsDirectional.all(_Tokens.sectionGap),
              decoration: BoxDecoration(
                borderRadius: BorderRadiusDirectional.circular(
                  _Tokens.badgeRadius,
                ),
                color: roles.color('Surface Container/High'),
              ),
              child: AssetAppIcon(
                icon,
                size: _Tokens.rowIcon,
                decorative: true,
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                if (subtitle != null)
                  Text(subtitle, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          if (trailing != null) Flexible(child: trailing),
        ],
      ),
    ]);
  }

  Widget _button(
    String id,
    String label,
    VoidCallback? action, {
    bool tonal = false,
  }) => AppButton(
    elementId: 'account.${widget.destination.slug}.$id',
    label: label,
    type: tonal ? AppButtonType.tonal : AppButtonType.filled,
    onPressed: action,
  );

  Widget _sheetButtons(String label, VoidCallback? action) => LayoutBuilder(
    builder: (context, constraints) {
      final cancel = _button(
        'cancel',
        MaterialLocalizations.of(context).cancelButtonLabel,
        widget.back,
        tonal: true,
      );
      final danger =
          widget.destination == AccountDestination.takeBreak ||
          widget.destination == AccountDestination.deleteAccount;
      final scheme = Theme.of(context).colorScheme;
      final confirm = AppButton(
        elementId: 'account.${widget.destination.slug}.confirm',
        label: label,
        family: AppButtonFamily.fill,
        tone: danger ? AppButtonTone.source : AppButtonTone.accent,
        backgroundColor: danger ? scheme.error : null,
        foregroundColor: danger ? scheme.onError : null,
        onPressed: available ? action : null,
      );
      if (MediaQuery.textScalerOf(context).scale(_Tokens.bodySize) >
          _Tokens.headingTitleSize) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _Tokens.topInset,
          children: [cancel, confirm],
        );
      }
      return Row(
        spacing: _Tokens.topInset,
        children: [
          cancel,
          Expanded(child: confirm),
        ],
      );
    },
  );
}
