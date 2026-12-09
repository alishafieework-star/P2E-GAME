import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/formatting/numbers.dart';
import '../../../../shared/platform/responsible_break.dart';
import '../../../../shared/session/session.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';

import 'widgets/settings_group.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _T = SettingsProfileInstanceText;

final _breakState = FutureProvider.autoDispose<ResponsibleBreakState?>(
  retry: (_, _) => null,
  (ref) async {
    ref.watch(sessionScopeProvider);
    if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
      return null;
    }
    return ref.watch(responsibleBreakGatewayProvider)?.read();
  },
);

class AccountTakeBreakEntry extends ConsumerWidget {
  const AccountTakeBreakEntry({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context);
    final gateway = ref.watch(responsibleBreakGatewayProvider);
    final state = ref.watch(_breakState);
    return SettingsGroup(
      elementId: 'account.responsible-play.break',
      sourceNode: '23168:228791',
      rows: [
        SettingsRow(
          elementId: 'account.responsible-play.take-break',
          sourceNode: '23168:228792',
          label: s.accountFlowTakeBreak,
          detail: state.asData?.value?.activeUntil != null
              ? s.accountResponsibleBreakActive
              : s.accountResponsibleBreakEntryHint,
          icon: const AssetAppIcon(AppIconId.pauseCircle, decorative: true),
          onPressed: gateway == null
              ? null
              : () {
                  ref.invalidate(_breakState);
                  onOpen();
                },
        ),
      ],
    );
  }
}

class AccountTakeBreakSheet extends ConsumerStatefulWidget {
  const AccountTakeBreakSheet({super.key});

  @override
  ConsumerState<AccountTakeBreakSheet> createState() =>
      _AccountTakeBreakSheetState();
}

class _AccountTakeBreakSheetState extends ConsumerState<AccountTakeBreakSheet> {
  late final SessionScope _scope;
  int? _hours;
  ({int hours, String id})? _pending;
  bool _busy = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _scope = ref.read(sessionScopeProvider);
  }

  bool get _current =>
      mounted &&
      ref.read(sessionScopeProvider) == _scope &&
      ref.read(sessionControllerProvider) == SessionStatus.signedIn;

  void _close() {
    if (ModalRoute.of(context)?.isCurrent == true) Navigator.of(context).pop();
  }

  Future<void> _start(int hours) async {
    final gateway = ref.read(responsibleBreakGatewayProvider);
    if (!_current || gateway == null || _busy) return;
    final random = Random.secure();
    final command = _pending ??= (
      hours: hours,
      id: List.generate(
        16,
        (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join(),
    );
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      final result = await gateway.start(
        hours: command.hours,
        requestId: command.id,
      );
      if (!_current ||
          !identical(ref.read(responsibleBreakGatewayProvider), gateway)) {
        return;
      }
      ref.invalidate(_breakState);
      if (result.activeUntil case final until?) {
        ref.read(responsibleBreakStartedProvider.notifier).publish(until);
      }
      _close();
    } on Object {
      if (_current) setState(() => _failed = true);
    } finally {
      if (_current) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(sessionControllerProvider);
    ref.watch(sessionScopeProvider);
    if (!_current) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_current) _close();
      });
      return const SizedBox.shrink();
    }
    final s = AppLocalizations.of(context);
    final read = ref.watch(_breakState);
    final state = read.asData?.value;
    final chosen = _hours ?? state?.defaultHours;
    final activeUntil = state?.activeUntil;
    final locale = Localizations.localeOf(context);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    String number(int value) =>
        formatCount(value, languageCode: locale.languageCode);
    String option(int hours) => switch (hours) {
      1 => s.accountResponsibleBreakHour,
      24 => s.accountResponsibleBreakDay,
      _ when hours.remainder(24) == 0 => s.accountFlowDays(number(hours ~/ 24)),
      _ => s.accountResponsibleBreakHours(number(hours)),
    };
    String start(int hours) => switch (hours) {
      1 => s.accountResponsibleBreakStartHour,
      _ when hours.remainder(24) == 0 => s.accountResponsibleBreakStartDays(
        number(hours ~/ 24),
      ),
      _ => s.accountResponsibleBreakStartHours(number(hours)),
    };

    return PopScope(
      canPop: !_busy,
      child: AppSheet(
        elementId: 'account.take-a-break.sheet',
        runtimeLocator: UiIdentityScope.resolve(context),
        child: accountInstanceIdentity(
          context,
          elementId: 'account.take-a-break.content',
          componentId: 'account.responsible-break',
          sourceNode: '23168:229092',
          rawName: 'Take a break',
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
                    s.accountFlowTakeBreak,
                    style: _T
                        .pageTitle(persian: persian)
                        .copyWith(color: roles.onSurfaceEmphasis),
                  ),
                ),
                Text(
                  activeUntil == null
                      ? s.accountResponsibleBreakBody
                      : s.accountResponsibleBreakUntil(
                          DateFormat.yMMMd(locale.toString())
                              .add_jm()
                              .format(activeUntil.toLocal()),
                        ),
                  style: _T
                      .inviteSection(persian: persian)
                      .copyWith(color: roles.onSurfaceVariant),
                ),
                if (read.isLoading)
                  const Center(child: CircularProgressIndicator()),
                if (read.hasError ||
                    _failed ||
                    (!read.isLoading && state == null))
                  Semantics(
                    liveRegion: true,
                    child: Text(s.accountResponsibleBreakUnavailable),
                  ),
                if (state != null && activeUntil == null) ...[
                  Column(
                    children: [
                      for (final (index, hours)
                          in state.optionsHours.indexed) ...[
                        if (index > 0)
                          Divider(
                            height: AccountMenuTokens.divider,
                            thickness: AccountMenuTokens.divider,
                            color: roles.color('Outline/Variant'),
                          ),
                        _BreakChoice(
                          elementId: 'account.break.choice.h$hours',
                          label: option(hours),
                          selected: hours == chosen,
                          onSelect: _pending == null
                              ? () => setState(() => _hours = hours)
                              : null,
                        ),
                      ],
                    ],
                  ),
                  Text(
                    s.accountResponsibleBreakCannotCancel,
                    style: _T
                        .responsibleCaption(persian: persian)
                        .copyWith(color: roles.onSurfaceMuted),
                  ),
                ],
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _M.storageChartGap,
                  children: [
                    if (chosen != null && state != null && activeUntil == null)
                      AppButton(
                        elementId: 'account.take-a-break.start',
                        label: _failed ? s.accountDetailRetry : start(chosen),
                        tone: AppButtonTone.accent,
                        onPressed: _busy ? null : () => _start(chosen),
                      ),
                    if (read.hasError)
                      AppButton(
                        elementId: 'account.take-a-break.retry',
                        label: s.accountDetailRetry,
                        onPressed: () => ref.invalidate(_breakState),
                      ),
                    AppButton(
                      elementId: 'account.take-a-break.cancel',
                      label: activeUntil == null
                          ? s.accountResponsibleBreakCancel
                          : s.authHelpClose,
                      type: AppButtonType.text,
                      onPressed: _busy ? null : _close,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BreakChoice extends StatelessWidget {
  const _BreakChoice({
    required this.elementId,
    required this.label,
    required this.selected,
    this.onSelect,
  });

  final String elementId, label;
  final bool selected;
  final VoidCallback? onSelect;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onSelect,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: _M.summaryMinimumHeight,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: _M.preferencePaddingInline,
                vertical: _M.preferencePaddingBlock,
              ),
              child: Row(
                spacing: _M.preferenceGap,
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: _T
                          .summaryLabel(
                            persian:
                                Directionality.of(context) == TextDirection.rtl,
                          )
                          .copyWith(color: roles.onSurfaceBase),
                    ),
                  ),
                  AppRadioMark(
                    elementId: '$elementId.mark',
                    selected: selected,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
