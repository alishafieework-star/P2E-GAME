import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../core/time/clock.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/formatting/address.dart';
import '../../../../shared/formatting/digits.dart';
import '../../../../shared/navigation/push_once.dart';
import '../../../../shared/session/session.dart';
import '../../../../shared/widgets/reveal_focused_field.dart';
import '../domain/account_deletion.dart';
import 'account_deletion_controller.dart';
import 'account_deletion_reason_screen.dart';
import 'account_menu_providers.dart';
import 'widgets/account_sheet_host.dart';
import 'widgets/account_sheet_surface.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'widgets/deletion_page_layout.dart';
import 'widgets/deletion_result_surface.dart';
import 'widgets/settings_group.dart';
import 'widgets/prefixed_code_controller.dart';
import 'widgets/settings_password_text_link.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;

abstract final class AccountDeletionLocations {
  static const reason = '/account/delete-reason';
  static const confirm = '/account/delete-confirm';
  static const code = '/account/delete-code';
  static const deleted = '/account/deleted';
  static const settings = '/account/settings';
}

void _back(BuildContext context, String fallback) {
  if (ModalRoute.of(context)?.isCurrent != true) return;
  final router = GoRouter.of(context);
  if (router.canPop()) {
    router.pop();
  } else {
    router.go(fallback);
  }
}

/// A masked phone or e-mail from the server, kept in its own order inside
/// right-to-left text and shown with the digits of the locale.
String _contact(BuildContext context, String value) => isolateLtr(
  localizedDigits(
    value,
    languageCode: Localizations.localeOf(context).languageCode,
  ),
  Directionality.of(context),
);

String _error(AppLocalizations s, AccountDeletionState state) =>
    state.confirmationUncertain
    ? s.accountDeletionUnknown
    : switch (state.error) {
        'wrong_code' => s.accountDeletionWrongCode,
        'expired' || 'used' || 'unauthorized' => s.accountPasswordExpired,
        'locked' || 'resend_wait' => s.accountPasswordLocked,
        'pending_operations' => s.accountDeletionPending,
        _ => s.accountDetailError,
      };

class AccountDeletionSheet extends ConsumerStatefulWidget {
  const AccountDeletionSheet({super.key});
  @override
  ConsumerState<AccountDeletionSheet> createState() => _DeletionSheetState();
}

class _DeletionSheetState extends ConsumerState<AccountDeletionSheet> {
  bool _advancing = false;
  Future<void> _continue() async {
    final controller = ref.read(accountDeletionControllerProvider.notifier);
    final scope = ref.read(sessionScopeProvider);
    if (await controller.begin() &&
        mounted &&
        ref.read(sessionScopeProvider) == scope &&
        ModalRoute.of(context)?.isCurrent == true) {
      _advancing = true;
      GoRouter.of(context).pushReplacement(AccountDeletionLocations.reason);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final state = ref.watch(accountDeletionControllerProvider);
    final available = ref.watch(accountDeletionGatewayProvider) != null;
    return PopScope(
      canPop: state.canLeave || _advancing,
      child: AccountSheetHost(
        child: AccountSheetSurface(
          elementId: 'account.deletion.intro',
          usage: AccountSheetUsage.deleteAccount,
          title: s.accountDeletionIntroTitle,
          subtitle: s.accountDeletionIntroNote,
          primaryLabel: state.error == null
              ? s.accountFlowContinue
              : s.accountDetailRetry,
          secondaryLabel: s.accountDevicesCancel,
          onPrimary: available && !state.busy ? _continue : null,
          onSecondary: state.canLeave
              ? () => _back(context, AccountDeletionLocations.settings)
              : null,
          loading: state.busy,
          loadingLabel: s.accountDeletionLoading,
          body: state.error == null
              ? null
              : SettingsGroupNote(_error(s, state)),
        ),
      ),
    );
  }
}

class AccountDeletionReasonPage extends ConsumerStatefulWidget {
  const AccountDeletionReasonPage({super.key});
  @override
  ConsumerState<AccountDeletionReasonPage> createState() => _ReasonPageState();
}

class _ReasonPageState extends ConsumerState<AccountDeletionReasonPage> {
  late final SessionScope _scope;
  late final AccountDeletionController _controller;
  late final AccountDeletionOptions? _options;
  @override
  void initState() {
    super.initState();
    _scope = ref.read(sessionScopeProvider);
    _controller = ref.read(accountDeletionControllerProvider.notifier);
    _options = ref.read(accountDeletionControllerProvider).options;
  }

  @override
  void dispose() {
    // Only the reason route owns the draft lifetime. Covering it with a later
    // step must not cancel it; removing it cannot reset a newer account draft.
    final controller = _controller, scope = _scope, options = _options;
    scheduleMicrotask(() => controller.cancelFor(scope, options: options));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(accountDeletionControllerProvider);
    return PopScope(
      canPop: state.canLeave,
      child: AccountDeletionReasonScreen(
        reasons: state.options?.reasons ?? const [],
        initial: state.reason,
        barElementId: 'account.delete-reason.app-bar',
        hasUnread:
            ref
                .watch(accountMenuDataProvider)
                .value?['hasUnreadNotifications'] ==
            true,
        onBack: state.canLeave
            ? () => _back(context, AccountDeletionLocations.settings)
            : null,
        onContinue: state.canLeave
            ? (reason) {
                _controller.selectReason(reason);
                unawaited(pushOnce(context, AccountDeletionLocations.confirm));
              }
            : null,
      ),
    );
  }
}

class AccountDeletionConfirmPage extends ConsumerWidget {
  const AccountDeletionConfirmPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context);
    final state = ref.watch(accountDeletionControllerProvider);
    final controller = ref.read(accountDeletionControllerProvider.notifier);
    Future<void> send() async {
      final scope = ref.read(sessionScopeProvider);
      final existing = state.challenge;
      final reusable =
          existing != null &&
          existing.channel == state.channel &&
          existing.reason == state.reason &&
          existing.expiresAt.isAfter(ref.read(clockProvider).now());
      if ((reusable || await controller.sendCode()) &&
          context.mounted &&
          ref.read(sessionScopeProvider) == scope &&
          ModalRoute.of(context)?.isCurrent == true) {
        unawaited(pushOnce(context, AccountDeletionLocations.code));
      }
    }

    return PopScope(
      canPop: state.canLeave,
      child: DeletionPageLayout(
        elementId: 'account.delete-confirm',
        backLabel: s.shellBack,
        notificationsLabel: s.accountDetailNotifications,
        hasUnread:
            ref
                .watch(accountMenuDataProvider)
                .value?['hasUnreadNotifications'] ==
            true,
        onBack: state.canLeave
            ? () => _back(context, AccountDeletionLocations.reason)
            : null,
        top: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppPageHeader(
              elementId: 'account.deletion.confirm.heading',
              title: s.accountDeletionConfirmTitle,
              subtitle: s.accountDeletionConfirmNote,
            ),
            SettingsGroupsLayout(
              children: [
                SettingsGroup(
                  elementId: 'account.deletion.contacts',
                  sourceNode: '23168:229235',
                  title: s.accountDeletionSendTo,
                  rows: [
                    for (final contact
                        in state.options?.contacts ??
                            <AccountDeletionContact>[])
                      SettingsRow(
                        elementId:
                            'account.deletion.contact.${contact.channel.name}',
                        sourceNode:
                            contact.channel == AccountDeletionChannel.phone
                            ? '23168:229236'
                            : '23168:229238',
                        label: contact.channel == AccountDeletionChannel.phone
                            ? s.accountDeletionTextMessage
                            : s.accountPasswordEmailOption,
                        detail: _contact(context, contact.label),
                        icon: AccountSourceArtwork(
                          contact.channel == AccountDeletionChannel.phone
                              ? SettingsAccountArtwork.deletionPhone
                              : SettingsAccountArtwork.deletionEmail,
                        ),
                        showChevron: false,
                        selected: state.channel == contact.channel,
                        onPressed: state.canLeave
                            ? () => controller.selectChannel(contact.channel)
                            : null,
                      ),
                  ],
                ),
                if (state.error != null) SettingsGroupNote(_error(s, state)),
              ],
            ),
          ],
        ),
        footer: AppButton(
          elementId: 'account.deletion.send',
          label: s.accountDeletionSendCode,
          loading: state.busy,
          loadingSemanticsLabel: s.accountPasswordSending,
          onPressed: !state.busy && state.channel != null ? send : null,
          backgroundColor: state.busy || state.channel == null
              ? null
              : SettingsAccountInstanceColors.primary,
          foregroundColor: state.busy || state.channel == null
              ? null
              : SettingsAccountInstanceColors.onPrimary,
        ),
      ),
    );
  }
}

/// Normalizes a complete prefixed code or a digits-only paste. The server
/// supplies the prefix; the editor never treats normalized input as verified.
class DeletionCodeFormatter extends TextInputFormatter {
  const DeletionCodeFormatter(this.prefix);
  final String prefix;
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var value = normalizeDigits(newValue.text)
        .toUpperCase()
        .replaceAll(RegExp(r'[\s-]'), '');
    if (value.isEmpty) return TextEditingValue.empty;
    if (RegExp(r'^\d+$').hasMatch(value)) value = '$prefix$value';
    if (!RegExp('^$prefix[0-9]{0,5}\$').hasMatch(value)) return oldValue;
    return TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }
}

class AccountDeletionCodePage extends ConsumerStatefulWidget {
  const AccountDeletionCodePage({super.key});
  @override
  ConsumerState<AccountDeletionCodePage> createState() => _CodePageState();
}

class _CodePageState extends ConsumerState<AccountDeletionCodePage> {
  final _code = PrefixedCodeController();
  final _focus = FocusNode();
  String? _rejected;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          !ref.read(accountDeletionControllerProvider).confirmationUncertain) {
        _focus.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final submitted = _code.text;
    await ref
        .read(accountDeletionControllerProvider.notifier)
        .confirm(submitted);
    if (mounted &&
        ref.read(accountDeletionControllerProvider).error == 'wrong_code') {
      setState(() => _rejected = submitted);
    }
  }

  Future<void> _send([AccountDeletionChannel? channel]) async {
    final sent = await ref
        .read(accountDeletionControllerProvider.notifier)
        .sendCode(channel);
    if (sent && mounted) {
      _code.clear();
      setState(() => _rejected = null);
      _focus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final state = ref.watch(accountDeletionControllerProvider);
    final challenge = state.challenge;
    final now =
        ref.watch(secondTickerProvider).value ?? ref.read(clockProvider).now();
    final remaining = challenge == null
        ? 0
        : ((challenge.resendAt.difference(now).inMilliseconds + 999) ~/ 1000)
              .clamp(0, 999999);
    final expired = challenge == null || !challenge.expiresAt.isAfter(now);
    final wrong = _rejected != null && _code.text == _rejected;
    final alternate = state.options?.contacts
        .where((c) => c.channel != challenge?.channel)
        .firstOrNull;
    final canSubmit =
        !state.busy &&
        !state.deliveryUncertain &&
        (state.confirmationUncertain ||
            (!expired && !wrong && challenge.completeCode(_code.text)));
    final canEdit =
        !state.busy && !state.confirmationUncertain && !state.deliveryUncertain;
    return PopScope(
      canPop: state.canLeave,
      child: DeletionPageLayout(
        elementId: 'account.delete-code',
        showNotifications: false,
        backLabel: s.shellBack,
        notificationsLabel: s.accountDetailNotifications,
        hasUnread:
            ref
                .watch(accountMenuDataProvider)
                .value?['hasUnreadNotifications'] ==
            true,
        onBack: state.canLeave
            ? () => _back(context, AccountDeletionLocations.confirm)
            : null,
        top: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppPageHeader(
              elementId: 'account.deletion.code.heading',
              title: s.accountDeletionCodeTitle,
              subtitle: challenge == null
                  ? null
                  : s.accountDeletionCodeNote(
                      _contact(context, challenge.destination),
                    ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.all(_M.sectionPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _M.bioGap,
                children: [
                  if (challenge != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: _M.deletionOtpSupportGap,
                      children: [
                        AppOtpField(
                          elementId: 'account.deletion.code',
                          label: s.authOtpLabel,
                          controller: _code,
                          focusNode: _focus,
                          inputFormatters: [
                            DeletionCodeFormatter(challenge.prefix),
                          ],
                          enabled: canEdit && !expired,
                          sourceDivider: true,
                          displayCharacter: (character) => localizedDigits(
                            character,
                            languageCode: Localizations.localeOf(context)
                                .languageCode,
                          ),
                          feedback: wrong
                              ? FieldFeedback.error(s.accountDeletionWrongCode)
                              : const FieldFeedback.neutral(),
                          onChanged: (_) {
                            ControlFeedback.emit(
                              context,
                              ControlFeedbackEvent.textEdit,
                            );
                            setState(() {});
                          },
                        ).keepVisibleAboveKeyboard(),
                      ],
                    ),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SettingsPasswordPrompt(
                        text: s.authOtpResendPrompt,
                        kind: SettingsPasswordPromptKind.resend,
                      ),
                      SettingsPasswordTextLink(
                        elementId: 'account.deletion.resend',
                        kind: SettingsPasswordLinkKind.resend,
                        label: remaining > 0
                            ? '${(remaining ~/ 60).toString().padLeft(2, '0')}:${(remaining % 60).toString().padLeft(2, '0')}'
                            : s.authOtpResend,
                        onPressed: canEdit && remaining == 0 ? _send : null,
                      ),
                    ],
                  ),
                  if (expired && !state.confirmationUncertain)
                    SettingsPasswordMessage(text: s.accountPasswordExpired),
                  if (state.error != null &&
                      !(state.error == 'wrong_code' &&
                          !state.confirmationUncertain))
                    SettingsPasswordMessage(text: _error(s, state)),
                  if (state.deliveryUncertain)
                    AppButton(
                      elementId: 'account.deletion.delivery-retry',
                      label: s.accountDetailRetry,
                      onPressed: !state.busy ? _send : null,
                    ),
                ],
              ),
            ),
          ],
        ),
        footer: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _M.bioGap,
          children: [
            AppButton(
              elementId: 'account.deletion.submit',
              label: state.confirmationUncertain
                  ? s.accountDetailRetry
                  : s.accountDetailDelete,
              loading: state.busy,
              loadingSemanticsLabel: s.accountDeletionConfirming,
              onPressed: canSubmit ? _submit : null,
              backgroundColor: !canSubmit
                  ? null
                  : state.confirmationUncertain
                  ? SettingsAccountInstanceColors.primary
                  : SkinTheme.of(context)
                        .valuesFor(Theme.of(context).brightness)
                        .rose500,
              foregroundColor: canSubmit
                  ? SettingsAccountInstanceColors.onPrimary
                  : null,
            ),
            if (alternate != null)
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SettingsPasswordPrompt(
                    text: alternate.channel == AccountDeletionChannel.email
                        ? s.accountDeletionAlternatePrompt
                        : s.accountDeletionAlternatePhonePrompt,
                    kind: SettingsPasswordPromptKind.alternate,
                  ),
                  SettingsPasswordTextLink(
                    elementId: 'account.deletion.alternate',
                    kind: SettingsPasswordLinkKind.alternate,
                    label: alternate.channel == AccountDeletionChannel.email
                        ? s.accountDeletionUseEmail
                        : s.accountDeletionUsePhone,
                    onPressed: canEdit ? () => _send(alternate.channel) : null,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class AccountDeletedScreen extends ConsumerStatefulWidget {
  const AccountDeletedScreen({super.key});
  @override
  ConsumerState<AccountDeletedScreen> createState() => _DeletedScreenState();
}

class _DeletedScreenState extends ConsumerState<AccountDeletedScreen> {
  bool _retrying = false;
  Future<void> _retry() async {
    if (_retrying) return;
    final retry = ref.read(accountDeletionCleanupRetryProvider);
    if (retry == null) return;
    setState(() => _retrying = true);
    try {
      await retry();
    } catch (_) {
      // Server deletion is already confirmed. Stay on the result and retry
      // only the retained root cleanup receipt, never delete/logout remotely.
    } finally {
      if (mounted) setState(() => _retrying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final completion = ref.watch(accountDeletionCompletionProvider);
    if (!completion.confirmed ||
        Theme.of(context).brightness != Brightness.dark) {
      return PageScaffold(
        elementId: 'account.deletion.unavailable',
        child: SettingsGroupNote(s.accountFlowUnavailable),
      );
    }
    final done = completion.status == DeletionCompletionStatus.complete;
    final failed = completion.status == DeletionCompletionStatus.cleanupFailed;
    return PopScope(
      canPop: false,
      child: PageScaffold(
        elementId: 'account.deletion.result.page',
        layout: PageScaffoldLayout.viewport,
        child: DeletionResultSurface(
          title: s.accountDeletionDeletedTitle,
          note: s.accountDeletionDeletedNote,
          loadingLabel: s.accountDeletionCleaning,
          backLabel: s.accountDeletionBackStart,
          error: failed ? s.accountDeletionCleanupFailed : null,
          retryLabel: failed ? s.accountDetailRetry : null,
          onRetry: failed && !_retrying ? _retry : null,
          busy: _retrying,
          onBack: done
              ? () {
                  ref.read(accountDeletionCompletionProvider.notifier).clear();
                  GoRouter.of(context).go('/entry');
                }
              : null,
        ),
      ),
    );
  }
}
