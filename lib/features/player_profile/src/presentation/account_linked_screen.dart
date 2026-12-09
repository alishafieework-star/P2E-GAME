import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/widgets/page_back_app_bar.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/session/session.dart';
import '../../../../shared/widgets/settings_request_feedback.dart';
import '../domain/account_linked_data.dart';
import '../domain/account_link_authorization.dart';
import 'account_linked_actions.dart';
import 'account_menu_providers.dart';
import 'widgets/account_sheet_host.dart';
import 'widgets/account_sheet_surface.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'widgets/settings_group.dart';
import 'widgets/settings_linked_card.dart';
import 'widgets/settings_password_toast.dart';

import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

final accountLinkAuthorizationProvider = Provider<AccountLinkAuthorization?>(
  (_) => null,
);
typedef _M = SettingsProfileInstanceMetrics;

/// Layer3: server roster and scoped sheet orchestration, not provider login UI.
class AccountLinkedScreen extends ConsumerStatefulWidget {
  const AccountLinkedScreen({super.key});
  @override
  ConsumerState<AccountLinkedScreen> createState() =>
      _AccountLinkedScreenState();
}

class _AccountLinkedScreenState extends ConsumerState<AccountLinkedScreen> {
  bool sheetOpen = false;
  String? linkedName;
  SessionScope? linkedScope;
  SessionScope? dataScope;
  List<LinkedAccountService>? retainedServices;
  Future<void> showSheet(
    List<LinkedAccountService> services, {
    LinkedAccountService? disconnect,
  }) async {
    if (sheetOpen) return;
    sheetOpen = true;
    final scope = ref.read(sessionScopeProvider);
    final reduced =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    try {
      final name = await Navigator.of(context).push<String>(
        PageRouteBuilder<String>(
          opaque: false,
          barrierDismissible: true,
          barrierLabel: MaterialLocalizations.of(context)
              .modalBarrierDismissLabel,
          barrierColor: SettingsProfileInstanceColors.passwordSheetScrim,
          transitionDuration: reduced
              ? Duration.zero
              : HtmlJourneyTokens.sheetEnter,
          reverseTransitionDuration: reduced
              ? Duration.zero
              : HtmlJourneyTokens.sheetExit,
          transitionsBuilder: (context, animation, _, child) =>
              AppSheet.routeTransition(context, animation, child),
          pageBuilder: (_, _, _) => UiIdentityScope(
            routeName: 'account.linked.sheet',
            child: _LinkedSheet(
              scope: scope,
              services: services,
              disconnect: disconnect,
            ),
          ),
        ),
      );
      if (mounted && name != null && ref.read(sessionScopeProvider) == scope) {
        setState(() {
          linkedName = name;
          linkedScope = scope;
        });
      }
    } finally {
      sheetOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final data = ref.watch(accountMenuDataProvider);
    final signedIn =
        ref.watch(sessionControllerProvider) == SessionStatus.signedIn;
    final scope = ref.watch(sessionScopeProvider);
    if (scope != dataScope || !signedIn) {
      dataScope = scope;
      retainedServices = null;
    }
    List<LinkedAccountService>? services = retainedServices;
    Object? failure = data.isLoading ? null : data.error;
    if (!data.isLoading && !data.hasError && signedIn) {
      try {
        services = LinkedAccountService.read(data.value?['linkedAccounts']);
        retainedServices = services;
      } on FormatException catch (error) {
        failure = error;
      }
    }
    final heading = AppPageHeader(
      elementId: 'account.linked.heading',
      title: strings.accountLinkedTitle,
      subtitle: strings.accountLinkedSubtitle,
    );
    return SettingsRequestFeedback(
      layout: SettingsRequestLayout.page,
      busy: signedIn && data.isLoading,
      failed: failure != null,
      loadingLabel: strings.accountMenuLoading,
      failureMessage: strings.accountRequestFailedRetry,
      child: PageScaffold(
        elementId: 'account.linked.page',
        layout: PageScaffoldLayout.viewport,
        appBar: PageBackAppBar.notifications(
          elementId: 'account.linked-accounts.app-bar',
          backLabel: strings.shellBack,
          notificationsLabel: strings.accountDetailNotifications,
          onBack: (GoRouter.maybeOf(context)?.canPop() ?? false)
              ? () => context.pop()
              : null,
          hasUnread:
              signedIn &&
              !data.isLoading &&
              !data.hasError &&
              data.value?['hasUnreadNotifications'] == true,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              top: false,
              child: Align(
                alignment: AlignmentDirectional.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: SizeClass.of(context) == SizeClass.compact
                        ? double.infinity
                        : AdaptiveTokens.contentMaxWidth,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        heading,
                        if (services == null) ...[
                          SettingsGroupNote(
                            failure == null
                                ? strings.accountMenuLoading
                                : failure is OfflineFailure
                                ? strings.shopOffline
                                : strings.accountDetailError,
                          ),
                          if (failure != null)
                            AppButton(
                              elementId: 'account.linked.retry',
                              label: strings.accountDetailRetry,
                              onPressed: () =>
                                  ref.invalidate(accountMenuDataProvider),
                            ),
                        ] else
                          Padding(
                            padding: const EdgeInsetsDirectional.all(
                              _M.sectionPadding,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: _M.bioGap,
                              children: [
                                if (services.every((row) => !row.connected))
                                  SettingsGroupNote(strings.accountLinkedEmpty),
                                Column(
                                  spacing: _M.themeOptionGap,
                                  children: [
                                    for (final row in services.where(
                                      (row) => row.connected,
                                    ))
                                      SettingsLinkedCard(
                                        id: row.id,
                                        name: row.name,
                                        accountLabel: row.accountLabel,
                                        connectedLabel:
                                            strings.accountFlowConnected,
                                        disconnectLabel:
                                            strings.accountFlowDisconnect,
                                        icon: AccountSourceArtwork(switch (row
                                            .artwork) {
                                          LinkedAccountArtwork.link =>
                                            SettingsAccountArtwork.linkedGoogle,
                                          LinkedAccountArtwork.xbox =>
                                            SettingsAccountArtwork.linkedXbox,
                                          LinkedAccountArtwork.controller =>
                                            SettingsAccountArtwork
                                                .linkedController,
                                        }),
                                        onDisconnect:
                                            ref.watch(
                                                  accountLinkedActionsProvider,
                                                ) ==
                                                null
                                            ? null
                                            : () => showSheet(
                                                services!,
                                                disconnect: row,
                                              ),
                                      ),
                                  ],
                                ),
                                AppButton(
                                  elementId: 'account.linked.add',
                                  label: strings.accountLinkedAdd,
                                  foregroundColor: SkinTheme.of(context)
                                      .valuesFor(Theme.of(context).brightness)
                                      .onSurfaceEmphasis,
                                  backgroundColor: SkinTheme.of(context)
                                      .valuesFor(Theme.of(context).brightness)
                                      .surfaceContainerHigh,
                                  icon: const AccountSourceArtwork(
                                    SettingsAccountArtwork.linkedAdd,
                                  ),
                                  iconMode: ButtonIconMode.outline,
                                  family: AppButtonFamily.fill,
                                  onPressed:
                                      services.every((row) => row.connected)
                                      ? null
                                      : () => showSheet(
                                          services!
                                              .where((row) => !row.connected)
                                              .toList(),
                                        ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (linkedName != null &&
                linkedScope == ref.watch(sessionScopeProvider) &&
                signedIn)
              SettingsPasswordToast(
                key: ValueKey((linkedScope, linkedName)),
                kind: SettingsSourceToastKind.linked,
                message: strings.accountLinkedSuccess(linkedName!),
                closeLabel: strings.authHelpClose,
                onDismiss: () {
                  if (mounted) setState(() => linkedName = null);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _LinkedSheet extends ConsumerStatefulWidget {
  const _LinkedSheet({
    required this.scope,
    required this.services,
    required this.disconnect,
  });
  final SessionScope scope;
  final List<LinkedAccountService> services;
  final LinkedAccountService? disconnect;
  @override
  ConsumerState<_LinkedSheet> createState() => _LinkedSheetState();
}

class _LinkedSheetState extends ConsumerState<_LinkedSheet> {
  late String? selected;
  @override
  void initState() {
    super.initState();
    final pending = ref
        .read(accountLinkAuthorizationProvider)
        ?.pendingProviderId;
    selected = widget.services.any((row) => row.id == pending)
        ? pending
        : widget.services.firstOrNull?.id;
  }

  bool busy = false;
  Object? failure;
  bool get current =>
      mounted &&
      ref.read(sessionScopeProvider) == widget.scope &&
      ref.read(sessionControllerProvider) == SessionStatus.signedIn;
  Future<void> confirm() async {
    if (busy || !current) return;
    final actions = ref.read(accountLinkedActionsProvider);
    final authorization = ref.read(accountLinkAuthorizationProvider);
    final gateway = ref.read(accountMenuGatewayProvider);
    final accountIsCurrent = actions?.current ?? () => current;
    if (widget.disconnect != null
        ? actions == null
        : authorization == null || gateway == null || selected == null) {
      return;
    }
    setState(() {
      busy = true;
      failure = null;
    });
    try {
      String? confirmedName;
      bool confirmed;
      if (widget.disconnect case final service?) {
        confirmed = await actions!.disconnect(service.id);
      } else {
        await authorization!.authorize(selected!);
        if (!accountIsCurrent()) return;
        final readback = await gateway!.load();
        if (!accountIsCurrent()) return;
        final matching = LinkedAccountService.read(readback['linkedAccounts'])
            .where((row) => row.id == selected);
        if (matching.length != 1 || !matching.single.connected) {
          throw const FormatException('Link not confirmed');
        }
        confirmedName = matching.single.name;
        authorization.acknowledge(selected!);
        actions?.onConfirmed?.call();
        confirmed = true;
      }
      if (!mounted || !current || !confirmed) return;
      if (widget.disconnect == null && actions == null) {
        ref.invalidate(accountMenuDataProvider);
      }
      if (ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop(confirmedName);
      }
    } on AccountLinkCancelled {
      if (mounted && current && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop();
      }
    } on Object catch (error) {
      if (current) setState(() => failure = error);
    } finally {
      if (current) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(sessionScopeProvider);
    ref.watch(sessionControllerProvider);
    if (!current) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ModalRoute.of(context)?.isCurrent == true) {
          Navigator.of(context).pop();
        }
      });
      return const SizedBox.shrink();
    }
    final strings = AppLocalizations.of(context);
    final service = widget.disconnect;
    final pendingProvider = ref
        .watch(accountLinkAuthorizationProvider)
        ?.pendingProviderId;
    final enabled =
        !busy &&
        (service != null
            ? ref.watch(accountLinkedActionsProvider) != null
            : ref.watch(accountLinkAuthorizationProvider) != null &&
                  selected != null);
    return PopScope(
      canPop: true,
      child: SettingsRequestFeedback(
        busy: busy,
        failed: failure != null,
        blockInteraction: false,
        loadingLabel: strings.accountMenuLoading,
        failureMessage: strings.accountRequestFailedRetry,
        child: AccountSheetHost(
          child: AccountSheetSurface(
            elementId: service == null
                ? 'account.linked.choose'
                : 'account.linked.disconnect',
            usage: service == null
                ? AccountSheetUsage.linkAccount
                : AccountSheetUsage.disconnectAccount,
            title: service == null
                ? strings.accountLinkedChooseTitle
                : strings.accountLinkedDisconnectTitle(service.name),
            subtitle: service == null
                ? strings.accountLinkedChooseNote
                : strings.accountLinkedDisconnectNote(service.name),
            primaryLabel: failure != null
                ? strings.accountDetailRetry
                : service == null
                ? strings.authContinue
                : strings.accountFlowDisconnect,
            secondaryLabel: strings.accountDevicesCancel,
            onPrimary: enabled ? confirm : null,
            onSecondary: () => Navigator.of(context).pop(),
            loading: busy,
            loadingLabel: strings.accountMenuLoading,
            body: service == null || failure != null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (service == null &&
                          ref.watch(accountLinkAuthorizationProvider) == null)
                        SettingsGroupNote(strings.accountLinkedUnavailable),
                      if (service == null)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: _M.sectionPadding,
                            end: _M.sectionPadding,
                            bottom: _M.inviteSheetBottom,
                          ),
                          child: Column(
                            children: [
                              for (final row in widget.services)
                                LinkedServiceChoice(
                                  id: row.id,
                                  name: row.name,
                                  detail: row.detail,
                                  selected: selected == row.id,
                                  onPressed:
                                      busy ||
                                          (pendingProvider != null &&
                                              pendingProvider != row.id)
                                      ? null
                                      : () => setState(() {
                                          selected = row.id;
                                          failure = null;
                                        }),
                                ),
                            ],
                          ),
                        ),
                      if (failure != null)
                        Semantics(
                          liveRegion: true,
                          child: SettingsGroupNote(
                            failure is OfflineFailure
                                ? strings.shopOffline
                                : strings.accountDetailError,
                          ),
                        ),
                    ],
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
