import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../domain/account_device_session.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'widgets/settings_device_card.dart';
import 'widgets/settings_group.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _Metrics = SettingsProfileInstanceMetrics;

class AccountDevicesBody extends StatelessWidget {
  const AccountDevicesBody({
    super.key,
    required this.sessions,
    required this.inactivityMonths,
    required this.onCurrent,
    this.onOther,
    this.onOthers,
    this.onInactivity,
  });

  final List<AccountDeviceSession> sessions;
  final int? inactivityMonths;
  final VoidCallback onCurrent;
  final ValueChanged<AccountDeviceSession>? onOther;
  final VoidCallback? onOthers, onInactivity;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final current = sessions.where((session) => session.current).firstOrNull;
    final others = sessions.where((session) => !session.current);
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        _Metrics.invitePageInline,
        0,
        _Metrics.invitePageInline,
        _Metrics.invitePageBottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _Metrics.bioGap,
        children: [
          SettingsDeviceCard(
            title: s.accountDevicesLinkTitle,
            detail: s.accountDevicesLinkDetail,
            scanLabel: s.accountDevicesScan,
          ),
          if (current != null)
            SettingsGroup(
              elementId: 'account.devices.current-group',
              sourceNode: '23168:228275',
              title: s.accountDevicesCurrent,
              rows: [
                SettingsRow(
                  elementId: 'account.devices.current',
                  sourceNode: '23168:228276',
                  label: current.label,
                  icon: _deviceIcon(current.kind),
                  detail: current.detail,
                  value: s.accountDevicesOnline,
                  showChevron: false,
                  onPressed: onCurrent,
                ),
                SettingsRow(
                  elementId: 'account.devices.sign-out-others',
                  sourceNode: '23168:228278',
                  label: s.accountDevicesSignOutOthers,
                  icon: const AccountSourceArtwork(
                    SettingsAccountArtwork.deviceSignOutOthers,
                  ),
                  detail: s.accountDevicesSignOutOthersNote,
                  destructive: true,
                  showChevron: false,
                  onPressed: others.isEmpty ? null : onOthers,
                ),
              ],
            ),
          if (others.isEmpty)
            Text(s.accountDevicesNoOtherSessions)
          else
            SettingsGroup(
              elementId: 'account.devices.active-group',
              sourceNode: '23168:228281',
              title: s.accountDevicesActive,
              rows: [
                for (final (index, session) in others.indexed)
                  SettingsRow(
                    elementId: 'account.devices.session-$index',
                    sourceNode: session.kind == AccountDeviceKind.tablet
                        ? '23168:228284'
                        : '23168:228282',
                    label: session.label,
                    icon: _deviceIcon(session.kind),
                    detail: session.detail,
                    onPressed: session.id == null || onOther == null
                        ? null
                        : () => onOther!(session),
                  ),
              ],
            ),
          SettingsGroup(
            elementId: 'account.devices.automatic-group',
            sourceNode: '23168:228287',
            title: s.accountDevicesAutomatic,
            rows: [
              SettingsRow(
                elementId: 'account.devices.inactivity',
                sourceNode: '23168:228288',
                label: s.accountDevicesInactiveFor,
                icon: const AccountSourceArtwork(
                  SettingsAccountArtwork.deviceInactive,
                ),
                value: inactivityMonths == null
                    ? null
                    : s.accountDevicesMonths(inactivityMonths!),
                onPressed: onInactivity,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: _Metrics.inviteLabelInset,
            ),
            child: Text(
              s.accountDevicesInactiveNote,
              style: SettingsProfileInstanceText.inviteNote(persian: persian)
                  .copyWith(color: roles.color('On Surface/Muted')),
            ),
          ),
        ],
      ),
    );
  }

  AppIcon? _deviceIcon(AccountDeviceKind? kind) => switch (kind) {
    AccountDeviceKind.phone => const AccountSourceArtwork(
      SettingsAccountArtwork.devicePhone,
    ),
    AccountDeviceKind.desktop => const AccountSourceArtwork(
      SettingsAccountArtwork.deviceDesktop,
    ),
    AccountDeviceKind.tablet => const AccountSourceArtwork(
      SettingsAccountArtwork.deviceTablet,
    ),
    null => null,
  };
}
