import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/session/session.dart';
import '../domain/identity_assessment.dart';
import '../domain/identity_verification.dart';
import 'identity_result_screen.dart';
import 'identity_verification_controller.dart';
import 'widgets/identity_result_surfaces.dart';

/// Keeps one scheduled authenticated status request for the active checking
/// draft. A timer can ask for a result. It cannot choose the result or retry an
/// uncertain mutation.
class IdentityAssessmentScreen extends ConsumerStatefulWidget {
  const IdentityAssessmentScreen({
    super.key,
    required this.initial,
    required this.hasUnread,
    required this.onBack,
    required this.onReturn,
    this.image,
    this.onRetakeReady,
  });
  final String initial;
  final bool hasUnread;
  final VoidCallback onBack;
  final ValueChanged<IdentityVerificationSnapshot> onReturn;
  final VoidCallback? onRetakeReady;
  final ImageProvider<Object>? image;
  @override
  ConsumerState<IdentityAssessmentScreen> createState() =>
      _IdentityAssessmentScreenState();
}

class _IdentityAssessmentScreenState
    extends ConsumerState<IdentityAssessmentScreen>
    with WidgetsBindingObserver {
  Timer? _timer;
  bool _visible = true;
  Object? _pollIdentity;

  @override
  void initState() {
    super.initState();
    final binding = WidgetsBinding.instance;
    final lifecycle = binding.lifecycleState;
    _visible = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    binding.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _visible = state == AppLifecycleState.resumed;
    if (!_visible) {
      _cancelTimer();
      if (mounted) {
        ref
            .read(identityVerificationControllerProvider.notifier)
            .suspendStatusRead();
      }
      return;
    }
    if (mounted) setState(() {});
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
    _pollIdentity = null;
  }

  @override
  void dispose() {
    _cancelTimer();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _schedule(
    IdentityVerificationState state,
    SessionScope scope,
    Duration? delay,
  ) {
    final snapshot = state.snapshot;
    if (!_visible ||
        state.busy ||
        state.operationUncertain ||
        state.error != null ||
        snapshot == null ||
        delay == null) {
      _cancelTimer();
      return;
    }
    final identity = (
      scope,
      snapshot.id,
      snapshot.attemptId,
      snapshot.revision,
      delay,
    );
    if (_pollIdentity == identity) return;
    _cancelTimer();
    _pollIdentity = identity;
    _timer = Timer(delay, () {
      _cancelTimer();
      if (!mounted || !_visible || scope != ref.read(sessionScopeProvider)) {
        return;
      }
      final current = ref.read(identityVerificationControllerProvider);
      if (current.snapshot?.id != snapshot.id ||
          current.snapshot?.attemptId != snapshot.attemptId ||
          current.snapshot?.step != IdentityVerificationStep.checking ||
          current.busy ||
          current.operationUncertain ||
          current.error != null) {
        return;
      }
      unawaited(
        ref.read(identityVerificationControllerProvider.notifier).refresh(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(identityVerificationControllerProvider);
    final scope = ref.watch(sessionScopeProvider);
    final snapshot = state.snapshot;
    final assessment = snapshot?.assessment;
    _schedule(state, scope, assessment?.pollAfter);
    if (snapshot == null || assessment == null) return const SizedBox.shrink();
    final s = AppLocalizations.of(context);
    final commands = ref.read(identityVerificationControllerProvider.notifier);
    final error = state.error == null ? null : s.accountDetailError;
    final canAct = !state.busy && _visible;
    VoidCallback? onPrimary = switch (assessment.action) {
      IdentityAssessmentAction.wait when state.error != null => () => unawaited(
        commands.refresh(),
      ),
      IdentityAssessmentAction.wait => null,
      IdentityAssessmentAction.returnToCaller => () => widget.onReturn(
        snapshot,
      ),
      IdentityAssessmentAction.retakeBack => () {
        final result = snapshot.resultReference!;
        final onReady = widget.onRetakeReady;
        final retry = state.operationUncertain
            ? commands.retry()
            : commands.send(IdentityVerificationAction.retakeBack, {
                'resultReference': result,
              });
        unawaited(
          retry.then((accepted) {
            if (accepted &&
                mounted &&
                scope == ref.read(sessionScopeProvider)) {
              onReady?.call();
            }
          }),
        );
      },
    };
    if (!canAct) onPrimary = null;
    return IdentityResultScreen(
      step: snapshot.step,
      initial: widget.initial,
      image: widget.image,
      note: assessment.note,
      primaryLabel: error == null
          ? assessment.actionLabel
          : s.accountDetailRetry,
      rows: [
        for (final row in assessment.rows)
          (
            visual: IdentityResultRowVisual.values.byName(row.kind.name),
            label: row.label,
          ),
      ],
      hasUnread: widget.hasUnread,
      onBack: widget.onBack,
      onPrimary: onPrimary,
      statusError: error,
      busy: state.busy && snapshot.step != IdentityVerificationStep.checking,
    );
  }
}
