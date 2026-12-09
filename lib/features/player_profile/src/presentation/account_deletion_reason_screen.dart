import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/widgets/page_back_app_bar.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../domain/account_deletion.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';

import 'widgets/settings_group.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _T = SettingsProfileInstanceText;

/// Phase10 source229193. The owning flow supplies server-supported choices and
/// the continuation. This screen never calls deleteAccount or fabricates ACKs.
class AccountDeletionReasonScreen extends StatefulWidget {
  const AccountDeletionReasonScreen({
    super.key,
    required this.reasons,
    required this.onBack,
    required this.onContinue,
    required this.hasUnread,
    this.initial,
    this.barElementId = 'account.deletion.reason.back',
  });
  final List<AccountDeletionReason> reasons;
  final AccountDeletionReason? initial;
  final VoidCallback? onBack;
  final ValueChanged<AccountDeletionReason>? onContinue;
  final bool hasUnread;
  final String barElementId;
  @override
  State<AccountDeletionReasonScreen> createState() =>
      _AccountDeletionReasonScreenState();
}

class _AccountDeletionReasonScreenState
    extends State<AccountDeletionReasonScreen> {
  late AccountDeletionReason? _reason = widget.reasons.contains(widget.initial)
      ? widget.initial
      : null;
  @override
  void didUpdateWidget(covariant AccountDeletionReasonScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.reasons.contains(_reason)) _reason = null;
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    String label(AccountDeletionReason reason) => switch (reason) {
      AccountDeletionReason.noLongerUsed => s.accountDeletionReasonUnused,
      AccountDeletionReason.anotherAccount => s.accountDeletionReasonAnother,
      AccountDeletionReason.privacy => s.accountDeletionReasonPrivacy,
      AccountDeletionReason.notifications =>
        s.accountDeletionReasonNotifications,
      AccountDeletionReason.rewards => s.accountDeletionReasonRewards,
      AccountDeletionReason.somethingElse => s.accountDeletionReasonOther,
    };
    return PageScaffold(
      elementId: 'account.deletion.reason.page',
      layout: PageScaffoldLayout.viewport,
      appBar: PageBackAppBar.notifications(
        elementId: widget.barElementId,
        backLabel: s.shellBack,
        notificationsLabel: s.accountDetailNotifications,
        onBack: widget.onBack,
        hasUnread: widget.hasUnread,
      ),
      child: SafeArea(
        top: false,
        child: Align(
          alignment: AlignmentDirectional.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AdaptiveTokens.contentMaxWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppPageHeader(
                          elementId: 'account.deletion.reason.heading',
                          title: s.accountDeletionReasonTitle,
                          subtitle: s.accountDeletionReasonNote,
                        ),
                        SettingsGroupsLayout(
                          children: [
                            SettingsGroup(
                              elementId: 'account.deletion.reason.options',
                              sourceNode: '23168:229203',
                              title: s.accountDeletionPickOne,
                              rows: [
                                for (final reason in widget.reasons)
                                  _ReasonRow(
                                    reason: reason,
                                    label: label(reason),
                                    selected: _reason == reason,
                                    onPressed: () =>
                                        setState(() => _reason = reason),
                                  ),
                              ],
                            ),
                            SettingsGroupNote(s.accountDeletionWithdrawNote),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    _M.sectionPadding,
                    _M.sectionPadding,
                    _M.sectionPadding,
                    _M.sectionPadding,
                  ),
                  child: AppButton(
                    elementId: 'account.deletion.reason.continue',
                    label: s.accountFlowContinue,
                    family: AppButtonFamily.fill,
                    backgroundColor:
                        _reason != null && widget.onContinue != null
                        ? SettingsAccountInstanceColors.primary
                        : null,
                    foregroundColor:
                        _reason != null && widget.onContinue != null
                        ? SettingsAccountInstanceColors.onPrimary
                        : null,
                    onPressed: _reason != null && widget.onContinue != null
                        ? () => widget.onContinue!(_reason!)
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReasonRow extends StatelessWidget {
  const _ReasonRow({
    required this.reason,
    required this.label,
    required this.selected,
    required this.onPressed,
  });
  final AccountDeletionReason reason;
  final String label;
  final bool selected;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    const nodes = ['229204', '229206', '229208', '229210', '229212', '229214'];
    return accountInstanceIdentity(
      context,
      elementId:
          'account.deletion.reason.${reason.name.replaceAllMapped(RegExp('[A-Z]'), (match) => '-${match[0]!.toLowerCase()}')}',
      componentId: 'account.deletion-reason-row',
      sourceNode: '23168:${nodes[reason.index]}',
      rawName: 'Choice Row',
      variants: {'selected': selected.toString()},
      child: Semantics(
        label: label,
        checked: selected,
        inMutuallyExclusiveGroup: true,
        onTap: onPressed,
        child: ExcludeSemantics(
          child: PressAction(
            onPressed: onPressed,
            pressedScale: ButtonMotion.rowPressedScale,
            style: const ButtonStyle(
              padding: WidgetStatePropertyAll(EdgeInsetsDirectional.zero),
              minimumSize: WidgetStatePropertyAll(Size.zero),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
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
                                  Directionality.of(context) ==
                                  TextDirection.rtl,
                            )
                            .copyWith(color: roles.onSurfaceBase),
                      ),
                    ),
                    AppRadioMark(
                      elementId:
                          'account.deletion.reason.${reason.name.replaceAllMapped(RegExp('[A-Z]'), (match) => '-${match[0]!.toLowerCase()}')}.mark',
                      selected: selected,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
