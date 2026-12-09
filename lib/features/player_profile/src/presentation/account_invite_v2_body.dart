import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/formatting/digits.dart';
import '../../../../shared/formatting/numbers.dart';
import '../../../../shared/session/session.dart';
import '../../../../shared/widgets/confirmation_toast.dart';
import '../domain/account_invite_data.dart';
import 'account_menu_providers.dart';
import 'widgets/profile_invite_card.dart';
import 'widgets/profile_invite_groups.dart';
import 'widgets/account_sheet_host.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'widgets/settings_group.dart';

import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

class AccountInviteV2Body extends ConsumerStatefulWidget {
  const AccountInviteV2Body({super.key});

  @override
  ConsumerState<AccountInviteV2Body> createState() => _InviteBodyState();
}

class _InviteBodyState extends ConsumerState<AccountInviteV2Body> {
  bool _working = false;
  bool _failed = false;
  bool _sheetOpen = false;

  Future<void> _run(Future<void> Function() action, {String? feedback}) async {
    if (_working) return;
    final scope = ref.read(sessionScopeProvider);
    setState(() {
      _working = true;
      _failed = false;
    });
    bool canReport() =>
        mounted &&
        ref.read(sessionScopeProvider) == scope &&
        ref.read(sessionControllerProvider) == SessionStatus.signedIn;
    try {
      await action();
      if (mounted && canReport() && feedback != null) {
        ConfirmationToast.show(context, message: feedback, onDismiss: () {});
      }
    } on Exception {
      if (canReport()) setState(() => _failed = true);
    } finally {
      if (canReport()) setState(() => _working = false);
    }
  }

  Future<void> _showQr() async {
    if (_sheetOpen) return;
    _sheetOpen = true;
    try {
      final scope = ref.read(sessionScopeProvider);
      final reduced =
          MediaQuery.disableAnimationsOf(context) ||
          MediaQuery.accessibleNavigationOf(context);
      await Navigator.of(context).push<void>(
        PageRouteBuilder<void>(
          opaque: false,
          barrierDismissible: true,
          barrierLabel: MaterialLocalizations.of(context)
              .modalBarrierDismissLabel,
          barrierColor: SettingsProfileInstanceColors.inviteSheetScrim,
          transitionDuration: reduced
              ? Duration.zero
              : HtmlJourneyTokens.sheetEnter,
          reverseTransitionDuration: reduced
              ? Duration.zero
              : HtmlJourneyTokens.sheetExit,
          transitionsBuilder: (context, animation, _, child) =>
              AppSheet.routeTransition(context, animation, child),
          pageBuilder: (_, _, _) => UiIdentityScope(
            routeName: 'account.invite.qr',
            child: AccountSheetHost(child: _InviteQrContent(scope: scope)),
          ),
        ),
      );
    } finally {
      _sheetOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final state = ref.watch(accountInviteDataProvider);
    final share = ref.watch(accountInviteShareProvider);
    final data = state.value;
    if (state.hasError) {
      return Column(
        children: [
          Text(s.accountDetailError),
          AppButton(
            elementId: 'account.invite.retry',
            label: s.accountDetailRetry,
            onPressed: () => ref.invalidate(accountMenuDataProvider),
          ),
        ],
      );
    }
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (data == null || data.sections.isEmpty) {
      return Padding(
        padding: const EdgeInsetsDirectional.all(
          SettingsProfileInstanceMetrics.sectionPadding,
        ),
        child: Text(s.accountFlowEmpty),
      );
    }
    final link = data.link;
    final png = data.qrPng;
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    String count(int? n) => n == null
        ? s.homeValueUnknown
        : formatCount(n, languageCode: s.localeName);
    String display(String text) =>
        localizedDigits(text, languageCode: s.localeName);
    String? note(String? text) => text == null ? null : display(text);
    Widget? reward(InviteRow row) {
      final amount = row.amount;
      final unit = row.unit;
      if (amount == null || unit == null) return null;
      final coins = unit == InviteRewardUnit.coins;
      return ProfileInviteReward(
        kind: coins
            ? ProfileInviteRewardKind.coins
            : ProfileInviteRewardKind.points,
        amount: formatGain(amount, languageCode: s.localeName),
        unit: coins ? s.accountDetailCoinsUnit : s.homePointsUnit,
      );
    }

    AppIcon outlineIcon(AppIconId asset, {bool muted = false}) => AssetAppIcon(
      asset,
      style: AppIconStyle.outline,
      size: SettingsProfileInstanceMetrics.preferenceIcon,
      decorative: true,
      color: muted ? roles.onSurfaceBase : roles.onSurfaceEmphasis,
    );

    InviteLine row(InviteRow row) => (
      title: display(row.title),
      detail: note(row.detail),
      icon: switch (row.kind) {
        InviteRowKind.signup => const AccountSourceArtwork(
          SettingsAccountArtwork.invite,
        ),
        InviteRowKind.mission => outlineIcon(AppIconId.targetCheck),
        InviteRowKind.milestone => outlineIcon(AppIconId.pokerChip),
        InviteRowKind.person => outlineIcon(AppIconId.person),
        InviteRowKind.pending => outlineIcon(AppIconId.person, muted: true),
        InviteRowKind.badge => const AccountSourceArtwork(
          SettingsAccountArtwork.inviteRecruiter,
        ),
      },
      trailing: row.kind == InviteRowKind.pending
          ? const _PendingInviteLabel()
          : reward(row),
    );
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        SettingsProfileInstanceMetrics.invitePageInline,
        0,
        SettingsProfileInstanceMetrics.invitePageInline,
        SettingsProfileInstanceMetrics.invitePageBottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SettingsProfileInstanceMetrics.bioGap,
        children: [
          if (data.isCached) ...[
            SettingsGroupNote(s.accountInviteSavedOffline),
            AppButton(
              elementId: 'account.invite.offline-refresh',
              label: s.accountDetailRetry,
              onPressed: () => ref.invalidate(accountMenuDataProvider),
            ),
          ],
          for (final section in data.sections)
            switch (section) {
              InviteSection.invite => ProfileInviteCard(
                image: png == null ? null : MemoryImage(png),
                qrLabel: png == null
                    ? s.homeValueUnknown
                    : s.accountInviteQrTitleV2,
                link:
                    link?.toString().substring('https://'.length) ??
                    s.homeValueUnknown,
                copyLabel: s.accountInviteCopyLinkV2,
                shareLabel: s.accountDetailShare,
                showLabel: s.accountInviteShowQrV2,
                onCopy: link == null || _working
                    ? null
                    : () => _run(
                        () => Clipboard.setData(
                          ClipboardData(text: link.toString()),
                        ),
                        feedback: s.accountDetailCopied,
                      ),
                onShare: link == null || share == null || _working
                    ? null
                    : (anchor) => _run(() => share(link, _origin(anchor))),
                onShow: png == null ? null : _showQr,
              ),
              InviteSection.stats => ProfileInviteStats(
                stats: [
                  (
                    label: s.accountDetailInvited,
                    value: count(data.invited),
                    artwork: null,
                  ),
                  (
                    label: s.accountDetailJoined,
                    value: count(data.joined),
                    artwork: null,
                  ),
                  (
                    label: s.accountInvitePointsEarnedV2,
                    value: count(data.earned),
                    artwork: data.earned == null
                        ? null
                        : ProfileInviteReward(
                            kind: ProfileInviteRewardKind.total,
                            amount: count(data.earned),
                            unit: s.homePointsUnit,
                          ),
                  ),
                ],
              ),
              InviteSection.rewards => ProfileInviteGroup(
                kind: ProfileInviteGroupKind.rewards,
                heading: s.accountInviteRewardsV2,
                items: data.rewards.map(row).toList(),
                emptyLabel: s.accountFlowEmpty,
                note: note(data.rewardNote),
              ),
              InviteSection.activity => ProfileInviteGroup(
                kind: ProfileInviteGroupKind.activity,
                heading: s.accountDetailInvites,
                items: data.activity.map(row).toList(),
                emptyLabel: s.accountFlowEmpty,
                seeAll:
                    data.invited == null ||
                        data.invited! <= data.activity.length
                    ? null
                    : s.accountInviteSeeAllV2(count(data.invited)),
              ),
              InviteSection.instructions => ProfileInviteInstructions(
                heading: s.accountDetailHow,
                note: note(data.policyNote),
                steps: [
                  for (final (index, step) in data.steps.indexed)
                    (
                      number: count(index + 1),
                      title: display(step.title),
                      detail: display(step.detail),
                    ),
                ],
              ),
            },
          if (_failed) Text(s.accountDetailError),
        ],
      ),
    );
  }
}

class _PendingInviteLabel extends StatelessWidget {
  const _PendingInviteLabel();
  @override
  Widget build(BuildContext context) => Text(
    AppLocalizations.of(context).accountInvitePendingV2,
    style: SettingsProfileInstanceText.inviteLink(
      persian: Directionality.of(context) == TextDirection.rtl,
    ).copyWith(color: SettingsAccountInstanceColors.primary),
  );
}

class _InviteQrContent extends ConsumerStatefulWidget {
  const _InviteQrContent({required this.scope});
  final SessionScope scope;

  @override
  ConsumerState<_InviteQrContent> createState() => _InviteQrState();
}

class _InviteQrState extends ConsumerState<_InviteQrContent> {
  bool _busy = false;
  bool _failed = false;

  bool get _sameAccount =>
      mounted &&
      ref.read(sessionScopeProvider) == widget.scope &&
      ref.read(sessionControllerProvider) == SessionStatus.signedIn;

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await action();
    } on Exception {
      if (_sameAccount) setState(() => _failed = true);
    } finally {
      if (_sameAccount) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = ref.watch(sessionScopeProvider);
    final signedIn =
        ref.watch(sessionControllerProvider) == SessionStatus.signedIn;
    final state = ref.watch(accountInviteDataProvider);
    final png = state.isLoading || state.hasError ? null : state.value?.qrPng;
    if (!signedIn || scope != widget.scope || png == null) {
      final route = ModalRoute.of(context);
      final navigator = route?.navigator;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (route?.isActive == true && navigator?.mounted == true) {
          navigator!.removeRoute(route!);
        }
      });
      return const SizedBox.shrink();
    }
    final s = AppLocalizations.of(context);
    final share = ref.watch(accountInviteShareImageProvider);
    final gallery = ref.watch(accountInviteGalleryProvider);
    return ProfileInviteQrSheet(
      image: MemoryImage(png),
      title: s.accountInviteQrTitleV2,
      description: s.accountInviteQrDescriptionV2,
      shareLabel: s.accountInviteQrShareV2,
      saveLabel: s.accountInviteQrSaveV2,
      onShare: share == null || _busy
          ? null
          : (anchor) => _run(() => share(png, _origin(anchor))),
      onSave: gallery == null || _busy
          ? null
          : () => _run(() async {
              final route = ModalRoute.of(context);
              final allowed = await gallery.ensureAccess();
              if (!_sameAccount ||
                  route?.isCurrent != true ||
                  !identical(
                    ref.read(accountInviteDataProvider).asData?.value?.qrPng,
                    png,
                  )) {
                return;
              }
              if (!allowed) {
                throw PlatformException(code: 'gallery_access_denied');
              }
              await gallery.savePng(png);
              if (context.mounted && _sameAccount && route?.isCurrent == true) {
                ConfirmationToast.show(
                  context,
                  message: s.accountFlowDone,
                  onDismiss: () {},
                );
              }
            }),
      feedback: _failed ? Text(s.accountDetailError) : null,
    );
  }
}

Rect? _origin(BuildContext context) {
  final render = context.findRenderObject();
  return render is RenderBox && render.hasSize
      ? render.localToGlobal(Offset.zero) & render.size
      : null;
}
