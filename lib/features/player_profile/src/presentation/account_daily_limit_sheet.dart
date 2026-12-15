import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/formatting/numbers.dart';
import '../../../../shared/platform/daily_play_limit.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'widgets/daily_limit_controls.dart';
import 'widgets/settings_group.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _T = SettingsProfileInstanceText;

String dailyLimitLabel(
  BuildContext context,
  Duration value, {
  bool stepper = false,
}) {
  final s = AppLocalizations.of(context);
  final language = Localizations.localeOf(context).languageCode;
  String digits(int number) => formatCount(number, languageCode: language);
  final hours = value.inHours;
  final minutes = value.inMinutes.remainder(Duration.minutesPerHour);
  if (value == Duration.zero) return s.accountResponsibleLimitOff;
  if (stepper) {
    final numericMinutes = minutes < 10
        ? '${digits(0)}${digits(minutes)}'
        : digits(minutes);
    return s.accountResponsibleHoursMinutes(digits(hours), numericMinutes);
  }
  if (hours == 0) return s.accountResponsibleMinutes(digits(minutes));
  if (minutes == 0) return s.accountResponsibleHours(digits(hours));
  return s.accountResponsibleHoursMinutes(digits(hours), digits(minutes));
}

class AccountDailyLimitSheet extends StatefulWidget {
  const AccountDailyLimitSheet({
    super.key,
    required this.settings,
    required this.save,
  });

  final DailyPlayLimitSettings settings;
  final Future<bool> Function(DailyPlayLimit draft) save;

  @override
  State<AccountDailyLimitSheet> createState() => _AccountDailyLimitSheetState();
}

class _AccountDailyLimitSheetState extends State<AccountDailyLimitSheet> {
  late DailyPlayLimit _draft = widget.settings.value;
  bool _saving = false;
  bool _failed = false;

  void _setMinutes(int value) => setState(() {
    _draft = (duration: Duration(minutes: value), action: _draft.action);
    _failed = false;
  });

  void _setAction(DailyPlayLimitAction action) => setState(() {
    _draft = (duration: _draft.duration, action: action);
    _failed = false;
  });

  void _close() {
    if (ModalRoute.of(context)?.isCurrent == true) Navigator.of(context).pop();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    final confirmed = await widget.save(_draft);
    if (!mounted) return;
    if (confirmed) {
      _close();
    } else {
      setState(() {
        _saving = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final settings = widget.settings;
    final minutes = _draft.duration.inMinutes;
    final lower = minutes <= settings.minimumMinutes
        ? 0
        : minutes - settings.stepMinutes;
    final upper = minutes == 0
        ? settings.minimumMinutes
        : minutes + settings.stepMinutes;
    return PopScope(
      canPop: !_saving,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: _M.inviteLabelInset,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AccountMenuTokens.detailPanelPadding,
          children: [
            Semantics(
              header: true,
              child: Text(
                s.accountResponsibleLimit,
                style: _T
                    .pageTitle(persian: rtl)
                    .copyWith(color: roles.onSurfaceEmphasis),
              ),
            ),
            Text(
              s.accountResponsibleLimitExplanation,
              style: _T
                  .inviteSection(persian: rtl)
                  .copyWith(color: roles.onSurfaceVariant),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: roles.surfaceContainerHigh,
                borderRadius: BorderRadiusDirectional.circular(_M.statRadius),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: _M.bioGap,
                  vertical: _M.bioGap,
                ),
                child: Row(
                  spacing: AccountMenuTokens.sectionGap,
                  children: [
                    DailyLimitStepButton(
                      id: 'down',
                      description: s.accountResponsibleLimitDecrease,
                      symbol: s.accountResponsibleLimitMinus,
                      onPressed: !_saving && minutes > 0
                          ? () => _setMinutes(lower)
                          : null,
                    ),
                    Expanded(
                      child: Text(
                        dailyLimitLabel(
                          context,
                          _draft.duration,
                          stepper: true,
                        ),
                        key: const ValueKey('daily-limit.draft'),
                        textAlign: TextAlign.center,
                        style: _T
                            .responsibleAverage(persian: rtl)
                            .copyWith(color: roles.onSurfaceEmphasis),
                      ),
                    ),
                    DailyLimitStepButton(
                      id: 'up',
                      description: s.accountResponsibleLimitIncrease,
                      symbol: s.accountResponsibleLimitPlus,
                      onPressed: !_saving && upper <= settings.maximumMinutes
                          ? () => _setMinutes(upper)
                          : null,
                    ),
                  ],
                ),
              ),
            ),
            // Figma Quick picks: one clipped, horizontally scrolling row.
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(
                spacing: AccountMenuTokens.sectionGap,
                children: [
                  for (final pick in settings.quickMinutes)
                    DailyLimitQuickPick(
                      key: ValueKey(
                        'account.responsible-play.daily-limit.option:$pick',
                      ),
                      label: dailyLimitLabel(context, Duration(minutes: pick)),
                      selected: minutes == pick,
                      onSelect: _saving ? null : () => _setMinutes(pick),
                    ),
                ],
              ),
            ),
            SettingsGroup(
              elementId: 'account.responsible-play.daily-limit.actions',
              sourceNode: '23168:228909',
              rows: [
                SettingsRow(
                  elementId: 'account.responsible-play.daily-limit.remind',
                  sourceNode: '23168:228910',
                  label: s.accountResponsibleLimitRemind,
                  detail: s.accountResponsibleLimitRemindHint,
                  icon: const AssetAppIcon(
                    AppIconId.notifications,
                    decorative: true,
                  ),
                  selected: _draft.action == DailyPlayLimitAction.remind,
                  onPressed: _saving
                      ? null
                      : () => _setAction(DailyPlayLimitAction.remind),
                ),
                SettingsRow(
                  elementId: 'account.responsible-play.daily-limit.lock',
                  sourceNode: '23168:228912',
                  label: s.accountResponsibleLimitLock,
                  detail: s.accountResponsibleLimitLockHint,
                  icon: const AccountSourceArtwork(
                    SettingsAccountArtwork.kycLock,
                  ),
                  selected: _draft.action == DailyPlayLimitAction.lock,
                  onPressed: _saving
                      ? null
                      : () => _setAction(DailyPlayLimitAction.lock),
                ),
              ],
            ),
            if (_failed)
              Semantics(liveRegion: true, child: Text(s.accountDetailError)),
            AppButton(
              elementId: 'account.responsible-play.daily-limit.save',
              label: _failed
                  ? s.accountDetailRetry
                  : s.accountResponsibleSaveLimit,
              tone: AppButtonTone.accent,
              onPressed: _saving || _draft == settings.value ? null : _save,
            ),
            AppButton(
              elementId: 'account.responsible-play.daily-limit.cancel',
              label: s.accountDevicesCancel,
              type: AppButtonType.text,
              onPressed: _saving ? null : _close,
            ),
          ],
        ),
      ),
    );
  }
}
