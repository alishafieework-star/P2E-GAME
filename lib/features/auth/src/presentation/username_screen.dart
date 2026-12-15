import 'latin_field_align.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../domain/models.dart';
import 'account_setup.dart';
import 'auth_flow.dart';
import 'journey_support.dart';
import 'widgets/journey_layout.dart';

import 'package:mygame_p2e/shared/tokens/generated/auth_entry_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';

enum _NameState { empty, invalid, short, checking, available, taken, unknown }

/// Choose a Username (HTML `screens.username`, D-140).
class UsernameScreen extends ConsumerStatefulWidget {
  const UsernameScreen({super.key});
  @override
  ConsumerState<UsernameScreen> createState() => _UsernameScreenState();
}

class _UsernameScreenState extends ConsumerState<UsernameScreen> {
  final name = TextEditingController();
  var status = _NameState.empty;
  var ideas = const <String>[];
  Timer? timer;
  var serial = 0;

  var primed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (primed) return;
    primed = true;
    final previous = currentJourney(context);
    if (previous != null && previous.username.isNotEmpty) {
      name.text = previous.username;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) changed(name.text);
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    name.dispose();
    super.dispose();
  }

  void changed(String value) {
    timer?.cancel();
    final ticket = ++serial;
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      setState(() {
        status = _NameState.empty;
        ideas = const [];
      });
      return;
    }
    if (trimmed.length < UsernamePolicy.minLength) {
      setState(() {
        status = _NameState.short;
        ideas = const [];
      });
      return;
    }
    if (!UsernamePolicy.hasLegalShape(trimmed)) {
      setState(() {
        status = _NameState.invalid;
        ideas = const [];
      });
      return;
    }
    setState(() {
      status = _NameState.checking;
      ideas = const [];
    });
    timer = Timer(HtmlJourneyTokens.unCheckMs, () async {
      final checked = await _lookup(trimmed);
      if (!mounted || ticket != serial) return;
      if (name.text.trim().toLowerCase() != trimmed.toLowerCase()) return;
      if (checked == null) {
        setState(() {
          status = _NameState.unknown;
          ideas = const [];
        });
        return;
      }
      setState(() {
        status = checked.available ? _NameState.available : _NameState.taken;
        ideas = checked.available
            ? const []
            : List<String>.from(checked.suggestions);
      });
    });
  }

  /// Only a `CheckUserName` Success may mark the name available (D-161).
  Future<UsernameCheck?> _lookup(String value) async {
    try {
      final result = await ProviderScope.containerOf(context)
          .read(accountSetupRepositoryProvider)
          .checkUsername(value);
      if (result is Success<UsernameCheck>) return result.value;
    } catch (_) {
      // Missing composition or a thrown provider: never claim available.
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    // Auto-dispose flow state must stay alive or the router returns to /entry.
    ref.watch(authFlowProvider);
    final strings = AppLocalizations.of(context);
    final feedback = switch (status) {
      _NameState.invalid => FieldFeedback.error(strings.authUsernameInvalid),
      _NameState.short => FieldFeedback.error(strings.authUsernameShort),
      _ => const FieldFeedback.neutral(),
    };
    final badge = switch (status) {
      _NameState.checking => const UsernameStatusBadge(
        key: ValueKey('wait'),
        state: UsernameBadgeState.checking,
      ),
      _NameState.available => const UsernameStatusBadge(
        key: ValueKey('ok'),
        state: UsernameBadgeState.available,
      ),
      _NameState.taken => const UsernameStatusBadge(
        key: ValueKey('no'),
        state: UsernameBadgeState.taken,
      ),
      _ => null,
    };
    return JourneyStep(
      elementId: 'auth.username.page',
      title: strings.authUsernameTitle,
      body: strings.authUsernameBody,
      action: strings.authContinue,
      enabled: status == _NameState.available,
      onNext: () {
        final journey = currentJourney(context);
        final container = ProviderScope.containerOf(context);
        container
            .read(authFlowProvider.notifier)
            .accept(
              AccountJourney(
                AuthStep.createPassword,
                email: journey?.email,
                challenge: journey?.challenge,
                username: name.text.trim(),
                phoneRaw: journey?.phoneRaw ?? '',
                rememberDevice:
                    container.read(authFlowProvider)?.rememberDevice ?? false,
              ),
            );
        context.go(authStepPath(AuthStep.createPassword));
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            elementId: 'auth.username.field',
            label: strings.authUsernameLabel,
            options: FieldInputOptions(
              // PHYSICAL: usernames use Latin letters and digits.
              textDirection: TextDirection.ltr,
              textAlign: latinFieldAlign(context),
              controller: name,
              hint: strings.authUsernameHint,
              supportingText: strings.authUsernameRule,
              feedback: feedback,
              trailing: badge,
              autocorrect: false,
              enableSuggestions: false,
              inputFormatters: [
                LengthLimitingTextInputFormatter(UsernamePolicy.maxLength),
              ],
              onChanged: changed,
            ),
          ),
          AnimatedSize(
            duration: HtmlJourneyTokens.badgePop,
            curve: HtmlJourneyTokens.ease,
            alignment: Alignment.topCenter,
            child: ideas.isEmpty
                ? const SizedBox(width: double.infinity)
                : UsernameIdeas(
                    key: ValueKey(ideas.join(',')),
                    names: ideas,
                    onPick: (idea) {
                      name.value = TextEditingValue(
                        text: idea,
                        selection: TextSelection.collapsed(offset: idea.length),
                      );
                      changed(idea);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// HTML `.ideas`: "Need ideas?" and up to three pill buttons.
class UsernameIdeas extends StatelessWidget {
  const UsernameIdeas({super.key, required this.names, required this.onPick});
  final List<String> names;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final label = AuthTextTokens.byName['English/Baseline/Label-Medium']!;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        vertical: HtmlJourneyTokens.unIdeasPadV,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          JourneyRise(
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 4),
              child: Text(
                strings.authUsernameIdeas,
                style: label.copyWith(color: roles.onSurfaceVariant),
              ),
            ),
          ),
          const SizedBox(height: HtmlJourneyTokens.unIdeasGap),
          Row(
            children: [
              for (final (i, idea) in names.indexed) ...[
                if (i > 0) const SizedBox(width: HtmlJourneyTokens.unChipGap),
                Expanded(
                  child: JourneyRise(
                    delay: Duration(milliseconds: 50 * i),
                    // D-406: Master Small Fill Button (Tonal, primary).
                    child: AppButton(
                      key: ValueKey('auth.username.idea$i'),
                      elementId: 'auth.username.idea$i',
                      family: AppButtonFamily.fill,
                      size: AppButtonSize.small,
                      type: AppButtonType.tonal,
                      tone: AppButtonTone.primary,
                      label: idea,
                      onPressed: () => onPick(idea),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

enum UsernameBadgeState { checking, available, taken }

/// HTML `.status-badge`: spinner while checking, then a spring-in pill.
class UsernameStatusBadge extends StatefulWidget {
  const UsernameStatusBadge({super.key, required this.state});
  final UsernameBadgeState state;

  @override
  State<UsernameStatusBadge> createState() => _UsernameStatusBadgeState();
}

class _UsernameStatusBadgeState extends State<UsernameStatusBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController clock;

  bool get _checking => widget.state == UsernameBadgeState.checking;

  @override
  void initState() {
    super.initState();
    clock = AnimationController(
      vsync: this,
      duration: HtmlJourneyTokens.badgePop,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      clock.value = 1;
    } else if (_checking) {
      if (!clock.isAnimating) clock.repeat();
    } else if (clock.value == 0 || clock.isAnimating) {
      clock.forward(from: 0);
    }
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    if (_checking) {
      return Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: HtmlJourneyTokens.unBadgePadH,
          vertical: HtmlJourneyTokens.unBadgePadV,
        ),
        child: RotationTransition(
          turns: clock,
          child: AssetAppIcon(
            AppIconId.timer,
            size: HtmlJourneyTokens.unBadgeLine,
            color: roles.onSurfaceVariant,
          ),
        ),
      );
    }
    final ok = widget.state == UsernameBadgeState.available;
    return AnimatedBuilder(
      animation: clock,
      builder: (context, child) => Transform.scale(
        scale: HtmlJourneyTokens.spring.transform(clock.value.clamp(0.0, 1.0)),
        child: child,
      ),
      // D-406: Master Base Text Field Trailing Status.
      child: AppFieldStatus(
        elementId: 'auth.username.status',
        label: ok ? strings.authUsernameAvailable : strings.authUsernameTaken,
        tone: ok ? AppFieldStatusTone.success : AppFieldStatusTone.error,
      ),
    );
  }
}
