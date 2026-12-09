import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/widgets/page_back_app_bar.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';

import '../../../../core/time/clock.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/formatting/digits.dart';
import '../../../../shared/platform/one_time_code.dart';
import '../../../../shared/preferences/device_preferences.dart';
import '../../../../shared/session/session.dart';
import '../../../../shared/widgets/reveal_focused_field.dart';
import '../domain/account_password.dart';
import 'account_menu_providers.dart';
import 'account_password_controller.dart';
import 'widgets/account_sheet_host.dart';
import 'widgets/settings_password_surfaces.dart';
import 'widgets/prefixed_code_controller.dart';
import 'widgets/settings_password_text_link.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

part 'account_password_page.dart';

abstract final class AccountPasswordLocations {
  static const current = '/account/change-password';
  static const reset = '/account/password/reset';
  static const verify = '/account/password/verify';
  static const newPassword = '/account/password/new';
  static const security = '/account/security';
}

String _failure(AppLocalizations s, String? error) => switch (error) {
  'wrong_password' => s.accountPasswordWrong,
  'wrong_code' => s.authOtpInvalid,
  'expired' || 'used' || 'unauthorized' => s.accountPasswordExpired,
  'locked' || 'resend_wait' => s.accountPasswordLocked,
  'reused_password' => s.accountPasswordReused,
  'invalid_password' => s.accountPasswordInvalid,
  _ => s.accountDetailError,
};

Future<void> _preparePhoneSms(WidgetRef ref, BuildContext context) async {
  final scope = ref.read(sessionScopeProvider);
  bool active() =>
      context.mounted &&
      ModalRoute.of(context)?.isCurrent == true &&
      ref.read(sessionScopeProvider) == scope &&
      ref.read(sessionControllerProvider) == SessionStatus.signedIn;
  final controller = ref.read(accountPasswordControllerProvider.notifier);
  controller.stopSms();
  final access = ref.read(oneTimeCodeAccessProvider);
  try {
    var granted = await access.granted();
    if (!active()) return;
    if (!granted) {
      final preferences = await ref.read(devicePreferencesProvider.future);
      if (!active()) return;
      if (preferences.smsAccessAsked) return;
      final offer = ref.read(accountPasswordSmsExplanationProvider);
      if (offer == null || !context.mounted) return;
      final allowed = await offer(context);
      if (!active()) return;
      final current = ref.read(devicePreferencesProvider).value;
      if (current != null) {
        await ref
            .read(devicePreferencesProvider.notifier)
            .save(current.copyWith(smsAccessAsked: true));
      }
      if (!active() || !allowed) return;
      granted = await access.request();
    }
    if (granted && active()) controller.armSms();
  } catch (_) {
    // Consent and OS failures leave manual code entry available.
  }
}

class AccountPasswordSheet extends ConsumerStatefulWidget {
  const AccountPasswordSheet({super.key, this.reset = false});
  final bool reset;
  @override
  ConsumerState<AccountPasswordSheet> createState() =>
      _AccountPasswordSheetState();
}

class _AccountPasswordSheetState extends ConsumerState<AccountPasswordSheet> {
  final _current = TextEditingController();
  late final SessionScope _scope;
  var _channel = AccountPasswordChannel.email;
  bool _advancing = false, _preparing = false;
  @override
  void initState() {
    super.initState();
    _scope = ref.read(sessionScopeProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          (!widget.reset ||
              ref.read(accountPasswordControllerProvider).options == null)) {
        unawaited(ref.read(accountPasswordControllerProvider.notifier).start());
      }
    });
  }

  @override
  void dispose() {
    _current.dispose();
    super.dispose();
  }

  void _clear() {
    if (ref.read(sessionScopeProvider) == _scope) {
      ref.read(accountPasswordControllerProvider.notifier).clear();
    }
  }

  void _leave() {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    _clear();
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(AccountPasswordLocations.security);
    }
  }

  void _advance(String location) {
    if (!mounted ||
        ref.read(sessionScopeProvider) != _scope ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    _advancing = true;
    _current.clear();
    unawaited(GoRouter.of(context).pushReplacement<void>(location));
  }

  Future<void> _continue() async {
    if (_preparing) return;
    final controller = ref.read(accountPasswordControllerProvider.notifier);
    if (!widget.reset) {
      if (await controller.verifyCurrent(_current.text) && mounted) {
        _advance(AccountPasswordLocations.newPassword);
      }
      return;
    }
    final options = ref.read(accountPasswordControllerProvider).options;
    if (options == null || options.contacts.isEmpty) return;
    final channel = options.contacts.any((c) => c.channel == _channel)
        ? _channel
        : options.contacts.first.channel;
    setState(() => _preparing = true);
    if (channel == AccountPasswordChannel.phone) {
      await _preparePhoneSms(ref, context);
    }
    if (!mounted ||
        ref.read(sessionScopeProvider) != _scope ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    final sent = await controller.requestCode(channel);
    if (!mounted) return;
    setState(() => _preparing = false);
    if (sent) _advance(AccountPasswordLocations.verify);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(accountPasswordControllerProvider);
    final valid =
        ref.watch(sessionScopeProvider) == _scope &&
        ref.watch(sessionControllerProvider) == SessionStatus.signedIn;
    if (!valid) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _leave();
      });
      return const SizedBox.shrink();
    }
    final s = AppLocalizations.of(context);
    final busy = state.busy || _preparing;
    final options = state.options;
    final contacts = options?.contacts ?? const <AccountPasswordContact>[];
    final selected = contacts.any((c) => c.channel == _channel)
        ? _channel
        : contacts.firstOrNull?.channel;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && !_advancing) _clear();
      },
      child: AccountSheetHost(
        child: SettingsPasswordSheetSurface(
          title: widget.reset
              ? s.accountPasswordResetTitle
              : s.accountFlowChangePassword,
          subtitle: widget.reset
              ? s.accountPasswordResetNote
              : s.accountPasswordCurrentNote,
          sourceNode: widget.reset
              ? '23168:229644'
              : MediaQuery.viewInsetsOf(context).bottom > 0
              ? '23168:229594'
              : '23168:229545',
          actions: SettingsPasswordActions(
            loadingLabel: widget.reset
                ? s.accountPasswordSending
                : s.accountPasswordChecking,
            cancelLabel: s.accountDevicesCancel,
            primaryLabel: widget.reset
                ? s.accountPasswordSendCode
                : s.accountFlowContinue,
            onCancel: _leave,
            busy: busy,
            onPrimary:
                busy ||
                    options == null ||
                    (widget.reset ? contacts.isEmpty : _current.text.isEmpty)
                ? null
                : _continue,
          ),
          footer: widget.reset
              ? null
              : Padding(
                  padding: EdgeInsetsDirectional.only(
                    top: MediaQuery.viewInsetsOf(context).bottom > 0
                        ? SettingsProfileInstanceMetrics.passwordLinkSmallInset
                        : 0,
                    bottom: SettingsProfileInstanceMetrics.bioGap,
                  ),
                  child: SettingsPasswordTextLink(
                    elementId: 'account.password.forgot',
                    kind: SettingsPasswordLinkKind.forgot,
                    label: s.accountTwoStepForgot,
                    onPressed: busy
                        ? null
                        : () => _advance(AccountPasswordLocations.reset),
                  ),
                ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: SettingsProfileInstanceMetrics.themeOptionGap,
            children: [
              if (widget.reset) ...[
                for (final contact in contacts)
                  SettingsRecoveryOption(
                    elementId:
                        'account.password.channel.${contact.channel.name}',
                    email: contact.channel == AccountPasswordChannel.email,
                    selected: selected == contact.channel,
                    label: contact.channel == AccountPasswordChannel.email
                        ? s.accountPasswordEmailOption
                        : s.accountPasswordPhoneOption,
                    destination: contact.destination,
                    onPressed: busy
                        ? null
                        : () => setState(() => _channel = contact.channel),
                  ),
              ] else
                AppPasswordField(
                  elementId: 'account.password.current',
                  label: s.accountFlowCurrentPassword,
                  showPasswordLabel: s.accountFlowShowPassword,
                  hidePasswordLabel: s.accountFlowHidePassword,
                  options: FieldInputOptions(
                    controller: _current,
                    hint: s.accountPasswordCurrentHint,
                    enabled: !busy,
                    inputFormatters: [
                      if (options?.maxLength != null)
                        LengthLimitingTextInputFormatter(options?.maxLength),
                    ],
                    keyboardType: TextInputType.visiblePassword,
                    textInputAction: TextInputAction.done,
                    // PHYSICAL: passwords retain LTR editing regardless of UI locale.
                    textDirection: TextDirection.ltr,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) {
                      if (!busy &&
                          options != null &&
                          _current.text.isNotEmpty) {
                        unawaited(_continue());
                      }
                    },
                  ),
                ).keepVisibleAboveKeyboard(),
              if (state.error != null)
                Semantics(
                  liveRegion: true,
                  child: SettingsPasswordMessage(
                    text: _failure(s, state.error),
                  ),
                ),
              if (options == null)
                AppButton(
                  elementId: 'account.password.load-options',
                  label: ref.watch(accountPasswordGatewayProvider) == null
                      ? s.accountPasswordUnavailable
                      : s.accountDetailRetry,
                  type: AppButtonType.text,
                  loading: busy,
                  loadingSemanticsLabel: s.accountPasswordLoading,
                  onPressed:
                      busy || ref.watch(accountPasswordGatewayProvider) == null
                      ? null
                      : () => ref
                            .read(accountPasswordControllerProvider.notifier)
                            .start(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
