import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';

import 'package:mygame_p2e/shared/formatting/digits.dart';

import '../../../../shared/formatting/phone_input.dart';
import '../../../../shared/formatting/rewards.dart';
import '../../../../shared/preferences/device_preferences.dart';
import '../../../../shared/platform/external_links.dart';
import '../../../../shared/widgets/complete_tap_envelope.dart';
import '../../../../shared/widgets/reward_pill.dart';
import '../../../../shared/widgets/signed_in_account_card.dart';
import '../domain/identifier.dart';
import '../domain/models.dart';
import 'auth_entry_controller.dart';
import 'auth_flow.dart';
import 'auth_messages.dart';
import 'entry/widgets/auth_entry_widgets.dart';

import 'package:mygame_p2e/shared/tokens/generated/auth_entry_tokens.g.dart';

class AuthEntryScreen extends ConsumerStatefulWidget {
  const AuthEntryScreen({super.key});
  @override
  ConsumerState<AuthEntryScreen> createState() => _AuthEntryScreenState();
}

class _AuthEntryScreenState extends ConsumerState<AuthEntryScreen>
    with SingleTickerProviderStateMixin {
  late final TextEditingController editing;
  final focus = FocusNode();
  // Keep the editor/autofill subtree when the keyboard removes the idle frame.
  final formKey = GlobalKey();
  late final AnimationController _keyboardMotion;
  late final CurvedAnimation _keyboardCurve;
  bool? _keyboardOpen;
  AuthMessage? localToast;
  int toastKey = 0;
  @override
  void initState() {
    super.initState();
    editing = TextEditingController(
      text: ref.read(authEntryControllerProvider).raw,
    );
    focus.addListener(_focusChanged);
    // D-063: engineering duration. Reduced motion jumps without AnimatedSize.
    _keyboardMotion = AnimationController(
      vsync: this,
      duration: AuthEntryMotion.duration,
    );
    _keyboardCurve = CurvedAnimation(
      parent: _keyboardMotion,
      curve: AuthEntryMotion.curve,
    );
    // Per-frame rebuilds happen inside the animated subtrees (AnimatedBuilder
    // below); the screen itself rebuilds only when the transition starts or
    // settles, to flip the static/animated branch.
    _keyboardMotion.addStatusListener(_onKeyboardStatus);
  }

  void _focusChanged() {
    if (mounted) setState(() {});
  }

  void _onKeyboardStatus(AnimationStatus status) {
    if (mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final duration = reduced ? Duration.zero : AuthEntryMotion.duration;
    if (_keyboardMotion.duration != duration) {
      _keyboardMotion.duration = duration;
    }
    if (_keyboardOpen == null) {
      _keyboardOpen = keyboard;
      _keyboardMotion.value = keyboard ? 1 : 0;
      return;
    }
    if (_keyboardOpen == keyboard) return;
    _keyboardOpen = keyboard;
    if (reduced) {
      _keyboardMotion.value = keyboard ? 1 : 0;
      return;
    }
    if (keyboard) {
      _keyboardMotion.forward();
    } else {
      _keyboardMotion.reverse();
    }
  }

  @override
  void dispose() {
    _keyboardMotion.removeStatusListener(_onKeyboardStatus);
    _keyboardCurve.dispose();
    _keyboardMotion.dispose();
    focus.dispose();
    editing.dispose();
    super.dispose();
  }

  void showMessage(AuthMessage message) => setState(() {
    localToast = message;
    toastKey++;
  });
  void openLink(ExternalLink link) {
    context.push('/legal/${link.name}');
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final state = ref.watch(authEntryControllerProvider);
    final controller = ref.read(authEntryControllerProvider.notifier);
    ref.listen(authEntryControllerProvider, (previous, next) {
      if (next.toast != null &&
          next.lockSeconds <= 0 &&
          previous?.toastSerial != next.toastSerial) {
        showMessage(next.toast!);
      }
      if (next.destination != null &&
          previous?.destination != next.destination) {
        TextInput.finishAutofillContext();
        focus.unfocus();
        context.push(authStepPath(next.destination!));
      }
    });
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    final animating =
        !MediaQuery.disableAnimationsOf(context) && _keyboardMotion.isAnimating;
    // Per-tick values resolve inside these frames, not in the screen build.
    Widget revealed(Widget Function(double shown) frame) => AnimatedBuilder(
      animation: _keyboardCurve,
      builder: (context, _) => frame(1 - _keyboardCurve.value),
    );
    final node = keyboard
        ? switch (state.identifier) {
            Phone() => '18618:12126',
            Email() => '18618:12651',
            _ => '18618:12447',
          }
        : '18608:11451';
    final helper = state.identifier is Phone
        ? strings.authPhoneHelper
        : state.identifier is Email
        ? strings.authEmailHelper
        : null;
    final cta = state.identifier is Phone
        ? strings.authContinuePhone
        : state.identifier is Email
        ? strings.authContinueEmail
        : strings.authContinue;
    final remembered =
        ref.watch(devicePreferencesProvider).value?.rememberedRaw ?? '';
    final storedLabel =
        ref.watch(devicePreferencesProvider).value?.rememberedLabel ?? '';
    final rememberedLabel = storedLabel.isEmpty ? remembered : storedLabel;
    final language = Localizations.localeOf(context).languageCode;
    final offer = state.welcomeOffer;
    final amount = offer == null
        ? ''
        : formatWelcomeBonus(offer.points, languageCode: language);
    Widget button({bool semantics = true}) {
      final control = CompleteTapEnvelope(
        child: AppButton(
          elementId: 'auth.entry.continue',
          key: const ValueKey('auth.continue'),
          family: AppButtonFamily.fill,
          tone: AppButtonTone.accent,
          label: cta,
          loading: state.busy,
          loadingSemanticsLabel: strings.authLoading,
          onPressed: state.canSubmit
              ? () => unawaited(controller.submit())
              : null,
        ),
      );
      if (semantics) return control;
      return ExcludeSemantics(child: IgnorePointer(child: control));
    }

    List<Widget> idleFieldChrome({required bool semantics}) => [
      // D-486: no Remember me control. Master: the CTA is 12 under the field.
      const SizedBox(height: AuthEntryMasterTokens.formGap),
      button(semantics: semantics),
    ];
    // D-441: Master Legal Section sits at the body bottom (the Social Auth
    // Gateway flexes), so the settled idle page pins it to the viewport bottom.
    Widget legal() => Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AuthEntryMasterTokens.legalInset,
        vertical: AuthEntryMasterTokens.legalVertical,
      ),
      child: LinkText(
        enabled: !state.busy,
        elementId: 'auth.entry.legal',
        segments: [
          LinkTextSegment(strings.authLegalStart),
          LinkTextSegment(
            strings.authTerms,
            onTap: () => openLink(ExternalLink.terms),
          ),
          LinkTextSegment(strings.authLegalAnd),
          LinkTextSegment(
            strings.authPrivacy,
            onTap: () => openLink(ExternalLink.privacy),
          ),
          LinkTextSegment(strings.authLegalEnd),
        ],
      ),
    );
    List<Widget> idleFooter({bool withLegal = true}) => [
      LabeledDivider(
        elementId: 'auth.entry.divider',
        label: strings.authDivider,
      ),
      Padding(
        padding: const EdgeInsetsDirectional.all(
          AuthEntryMasterTokens.socialInset,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final brand in SocialAuthBrand.values) ...[
              if (brand != SocialAuthBrand.playStation)
                const SizedBox(width: AuthEntryTokens.socialGap),
              Expanded(
                child: SocialAuthTile(
                  elementId: 'auth.entry.social.${brand.name.toLowerCase()}',
                  brand: brand,
                  label: switch (brand) {
                    SocialAuthBrand.playStation => strings.authPlayStation,
                    SocialAuthBrand.xbox => strings.authXbox,
                    SocialAuthBrand.google => strings.authGoogle,
                  },
                  onPressed: state.busy
                      ? null
                      : () => unawaited(
                          controller.socialRequested(
                            SocialProvider.values.byName(brand.name),
                          ),
                        ),
                ),
              ),
            ],
          ],
        ),
      ),
      if (withLegal) legal(),
    ];
    Widget top({required bool idleChrome}) => Column(
      key: formKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
          elementId: 'auth.entry.heading',
          title: strings.authTitle,
          subtitle: strings.authSubtitle,
        ),
        if (offer != null)
          Padding(
            padding: const EdgeInsetsDirectional.all(
              AuthEntryMasterTokens.sectionInset,
            ),
            child: RewardPill(
              amount: amount,
              unit: strings.authPoints,
              label: strings.authWelcome,
            ),
          ),
        Padding(
          padding: const EdgeInsetsDirectional.all(
            AuthEntryMasterTokens.sectionInset,
          ),
          child: ButtonHitRegion(
            child: AutofillGroup(
              onDisposeAction: AutofillContextAction.cancel,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (remembered.isNotEmpty)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        bottom: AuthEntryTokens.fieldGap,
                      ),
                      child: SignedInAccountCard(
                        elementId: 'auth.entry.continue-as',
                        initial: rememberedLabel.isEmpty
                            ? 'A'
                            : String.fromCharCode(rememberedLabel.runes.first),
                        label: strings.authContinueAs,
                        identifier: formatPhoneInput(
                          rememberedLabel,
                          languageCode: Localizations.localeOf(context)
                              .languageCode,
                        ),
                        changeLabel: strings.authNotYou,
                        identifierKey: const ValueKey('auth.continue-as.label'),
                        changeKey: const ValueKey('auth.not-you'),
                        tapLabel: strings.authContinueAs,
                        onTap: state.busy
                            ? null
                            : () {
                                controller.identifierChanged(remembered);
                                unawaited(controller.submit());
                              },
                        onChange: state.busy
                            ? null
                            : () async {
                                final current =
                                    ref.read(devicePreferencesProvider).value ??
                                    const DevicePreferences();
                                await ref
                                    .read(devicePreferencesProvider.notifier)
                                    .save(
                                      current.copyWith(
                                        rememberedRaw: '',
                                        rememberedLabel: '',
                                      ),
                                    );
                              },
                      ),
                    ),
                  AppTextField(
                    elementId: 'auth.entry.identifier',
                    label: strings.authIdentifier,
                    options: FieldInputOptions(
                      controller: editing,
                      focusNode: focus,
                      hint: strings.authHint,
                      supportingText: helper,
                      enabled: !state.busy,
                      inputFormatters: [
                        PhoneInputFormatter(
                          languageCode: Localizations.localeOf(context)
                              .languageCode,
                        ),
                      ],
                      feedback: state.lockSeconds > 0
                          ? FieldFeedback.error(
                              rateLimitCountdown(context, state.lockSeconds),
                            )
                          : state.fieldError == null
                          ? const FieldFeedback.neutral()
                          : FieldFeedback.error(
                              message(strings, state.fieldError!),
                            ),
                      identifierPrivacy: true,
                      wrapHint: true,
                      presentation: state.identifier is Phone
                          ? FieldInputPresentation.phoneNumber
                          : FieldInputPresentation.source,
                      textDirection: TextDirection.ltr,
                      // PHYSICAL: identifiers retain typed LTR editing in every
                      // locale; the empty hint sits at the reading start (R7,
                      // Figma FA 21061:2445).
                      textAlign:
                          state.raw.isEmpty &&
                              Directionality.of(context) == TextDirection.rtl
                          // PHYSICAL: LTR field, hint on the RTL start side.
                          ? TextAlign.right
                          : TextAlign.left,
                      autocorrect: false,
                      enableSuggestions: false,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.go,
                      autofillHints: const [
                        AutofillHints.email,
                        AutofillHints.telephoneNumber,
                        AutofillHints.username,
                      ],
                      onChanged: controller.identifierChanged,
                      onSubmitted: (_) {
                        if (state.canSubmit) unawaited(controller.submit());
                      },
                    ),
                  ),
                  if (idleChrome && !animating)
                    ...idleFieldChrome(semantics: true),
                  if (idleChrome && animating)
                    revealed(
                      (shown) => _Reveal(
                        shown: shown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: idleFieldChrome(semantics: shown >= 0.5),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (idleChrome && !animating) ...idleFooter(withLegal: false),
        if (idleChrome && animating)
          revealed(
            (shown) => _Reveal(
              shown: shown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: idleFooter(),
              ),
            ),
          ),
      ],
    );
    Widget keyboardBar({bool semantics = true}) => SafeArea(
      top: false,
      child: Padding(
        // D-441: Master Login with Phone CTA sits 16 from the sides and keyboard.
        padding: const EdgeInsetsDirectional.all(
          AuthEntryMasterTokens.sectionInset,
        ),
        child: ButtonHitRegion(
          child: Align(
            alignment: AlignmentDirectional.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AdaptiveTokens.contentMaxWidth,
              ),
              child: button(semantics: semantics),
            ),
          ),
        ),
      ),
    );
    return ElementIdentity(
      elementId: 'auth.entry.screen',
      runtimeLocator: UiIdentityScope.resolve(context),
      componentId: 'screen.auth-entry',
      structureRef: 'screen.auth-entry',
      fileKey: DesignSource.legacyDevelopmentFileKey,
      variantId: node,
      componentSetId: null,
      rawSetName: '',
      rawVariantName: '',
      variants: const {},
      declared: {'loading': state.busy},
      resolved: const {},
      child: PageScaffold(
        elementId: 'auth.entry.page',
        layout: PageScaffoldLayout.viewport,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: focus.unfocus,
          child: Stack(
            children: [
              Column(
                children: [
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, viewport) => SingleChildScrollView(
                        key: const ValueKey('auth.scroll'),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: viewport.maxHeight,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (!animating && !keyboard)
                                    SizedBox(
                                      height:
                                          MediaQuery.paddingOf(context).top +
                                          AuthEntryTokens.heroHeight,
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          PositionedDirectional(
                                            top: 0,
                                            start: 0,
                                            end: 0,
                                            child: const HeroBanner(
                                              elementId: 'auth.entry.hero',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  if (!animating && keyboard)
                                    SizedBox(
                                      height: MediaQuery.paddingOf(context).top,
                                    ),
                                  if (animating)
                                    revealed(
                                      (shown) => SizedBox(
                                        height:
                                            MediaQuery.paddingOf(context).top +
                                            AuthEntryTokens.heroHeight * shown,
                                        child: Stack(
                                          clipBehavior: Clip.none,
                                          children: [
                                            PositionedDirectional(
                                              top: 0,
                                              start: 0,
                                              end: 0,
                                              child: Opacity(
                                                opacity: shown.clamp(0.0, 1.0),
                                                child: const HeroBanner(
                                                  elementId: 'auth.entry.hero',
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  Align(
                                    alignment: AlignmentDirectional.topCenter,
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth:
                                            AdaptiveTokens.contentMaxWidth,
                                      ),
                                      child: animating
                                          ? revealed(
                                              (_) => top(idleChrome: true),
                                            )
                                          : keyboard
                                          ? top(idleChrome: false)
                                          : AuthEntryBodyFrame(
                                              elementId: 'auth.entry.body',
                                              child: top(idleChrome: true),
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                              if (!animating && !keyboard)
                                Align(
                                  alignment: AlignmentDirectional.bottomCenter,
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: AdaptiveTokens.contentMaxWidth,
                                    ),
                                    child: legal(),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (!animating && keyboard) keyboardBar(),
                  if (animating)
                    revealed(
                      (shown) => _Reveal(
                        shown: 1 - shown,
                        alignment: AlignmentDirectional.bottomCenter,
                        child: keyboardBar(semantics: (1 - shown) >= 0.5),
                      ),
                    ),
                ],
              ),
              if (localToast != null)
                Align(
                  alignment: AlignmentDirectional.bottomCenter,
                  child: AppToast(
                    key: ValueKey(toastKey),
                    elementId: 'auth.entry.toast',
                    message: message(strings, localToast!),
                    onDismiss: () {
                      if (mounted) setState(() => localToast = null);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Reveal extends StatelessWidget {
  const _Reveal({
    required this.shown,
    required this.child,
    this.alignment = AlignmentDirectional.topCenter,
  });

  final double shown;
  final Widget child;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final factor = shown.clamp(0.0, 1.0);
    return ClipRect(
      child: Align(
        alignment: alignment,
        heightFactor: factor,
        child: Opacity(opacity: factor, child: child),
      ),
    );
  }
}

String message(AppLocalizations strings, AuthMessage value) => switch (value) {
  AuthMessage.offline => strings.authOffline,
  AuthMessage.server => strings.authServer,
  AuthMessage.notConfigured => strings.authNotConfigured,
  AuthMessage.socialUnavailable => strings.authSocialUnavailable,
  AuthMessage.blocked => strings.authBlocked,
  AuthMessage.invalidCode => strings.authOtpInvalid,
  AuthMessage.prefixMismatch => strings.authOtpPrefix,
  AuthMessage.invalidPassword => strings.authPasswordInvalid,
  AuthMessage.rateLimited => strings.authRateLimited,
  AuthMessage.unknown => strings.authUnknown,
  AuthMessage.urlMissing => strings.authUrlMissing,
  AuthMessage.urlFailed => strings.authUrlFailed,
  AuthMessage.credentialsChanged => strings.authCredentialsChanged,
  AuthMessage.onBreak => strings.authOnBreak,
  AuthMessage.codeExpired => strings.authCodeExpired,
  AuthMessage.contactRegistered => strings.authContactRegistered,
  AuthMessage.ambiguousIdentifier => strings.authIdentifierAmbiguous,
  AuthMessage.usernameTaken => strings.authUsernameTaken,
  AuthMessage.passwordRejected => strings.authPasswordRejected,
};

/// D-485: why the button is locked, with the time left as mm:ss.
String rateLimitCountdown(BuildContext context, int seconds) {
  String two(int value) => value.toString().padLeft(2, '0');
  final time = localizedDigits(
    '${two(seconds ~/ 60)}:${two(seconds % 60)}',
    languageCode: Localizations.localeOf(context).languageCode,
  );
  return AppLocalizations.of(context)
      .authRateLimitedCountdown('\u2066$time\u2069');
}
