import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/formatting/numbers.dart';
import '../../../../shared/formatting/digits.dart';
import '../domain/account_destination_models.dart';
import '../domain/account_menu_data.dart';
import 'account_destinations.dart';
import 'widgets/account_status_parts.dart';

typedef _Tokens = AccountMenuTokens;
typedef AccountSubmit = Future<bool> Function(
  AccountOperation operation,
  AccountMenuData values, {
  bool close,
});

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
  bool get available => widget.submit != null && !widget.busy;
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
            available
                ? () => _run(AccountOperation.linkedAccount, {'id': id})
                : null,
            tonal: true,
          ),
        ),
  ];

  List<Widget> _responsible() => [
    Text(s.accountFlowLimitsIntro),
    _limit(
      'playLimit',
      s.accountFlowDailyTime,
      _options('playLimits'),
      (value) =>
          value == 0 ? s.accountFlowNone : s.accountFlowHours(number(value)),
    ),
    _limit(
      'spendingLimit',
      s.accountFlowSpending,
      _options('spendingLimits'),
      (value) => value == 0 ? s.accountFlowNone : number(value),
    ),
    for (final (key, label) in [
      ('breakReminders', s.accountFlowBreakReminders),
      ('nightMode', s.accountFlowNightMode),
    ])
      if (data[key] case final bool value)
        AccountToggleRow(
          label,
          value,
          available
              ? (next) => _run(AccountOperation.responsiblePlay, {
                  'key': key,
                  'value': next,
                })
              : null,
        ),
    _button(
      'take-break',
      s.accountFlowTakeBreak,
      () => widget.open(AccountDestination.takeBreak),
      tonal: true,
    ),
  ];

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
