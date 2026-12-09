import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:mygame_p2e/shared/tour/tour_layout_scope.dart';
import 'package:mygame_p2e/shared/tour/tour_replay.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'page_tour_plan.dart';
import 'widgets/source_tour_placement.dart';
import 'widgets/games_tour_focus_shape.dart';
import 'widgets/tour_spotlight.dart';
import 'widgets/games_tour_message.dart';

export 'widgets/tour_spotlight.dart' show TourSpotlight;

import 'package:mygame_p2e/features/tour/src/presentation/tokens/generated/games_tour_motion.g.dart';
import 'package:mygame_p2e/features/tour/src/presentation/tokens/generated/mission_tours.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';

final gamesTourAccountProvider = FutureProvider<String?>((ref) async {
  if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
    return null;
  }
  return (await ref.watch(profileProvider.future)).username;
});

class GuidedPageTour extends ConsumerStatefulWidget {
  const GuidedPageTour({
    super.key,
    required this.plan,
    required this.child,
    this.contentReady = true,
  });

  final PageTourPlan plan;
  final Widget child;
  final bool contentReady;

  @override
  ConsumerState<GuidedPageTour> createState() => _GuidedPageTourState();
}

class _GuidedPageTourState extends ConsumerState<GuidedPageTour>
    with TickerProviderStateMixin {
  final _content = GlobalKey();
  final _overlay = GlobalKey();
  final _hole = ValueNotifier<Rect?>(null);
  late final AnimationController _movement;
  late final AnimationController _message;
  String? _account;
  SessionScope? _scope;
  String? _replayAccount;
  int? _replayGeneration;
  int _revision = 0;
  int _operation = 0;
  int _step = -1;
  Rect? _messageHole;
  bool _moving = false;
  bool _checked = false;
  bool _ready = false;
  bool _shown = false;
  bool _waitingForLayout = false;
  bool _resumePending = false;
  ScrollPosition? _activeScroll;
  GamesTourFocusShape _focusFrom = GamesTourFocusShape.section;
  GamesTourFocusShape _focusTo = GamesTourFocusShape.section;

  @override
  void initState() {
    super.initState();
    _movement = AnimationController(
      vsync: this,
      duration: GamesTourMotion.move,
    );
    _message = AnimationController(
      vsync: this,
      duration: GamesTourMotion.messageIn,
      reverseDuration: GamesTourMotion.messageOut,
    );
  }

  @override
  void didUpdateWidget(covariant GuidedPageTour oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.plan.id != widget.plan.id) {
      _cancel();
      _revision++;
      _step = -1;
      _hole.value = null;
      _messageHole = null;
      _message.value = 0;
      _checked = _ready = _shown = _waitingForLayout = _resumePending = false;
    }
    if (oldWidget.contentReady != widget.contentReady) {
      _waitingForLayout = false;
    }
  }

  @override
  void dispose() {
    _cancel();
    _movement.dispose();
    _message.dispose();
    _hole.dispose();
    super.dispose();
  }

  void _cancel() {
    _operation++;
    _movement.stop();
    _message.stop();
    final scrolling = _activeScroll;
    _activeScroll = null;
    if (scrolling is ScrollPositionWithSingleContext &&
        scrolling.context.notificationContext?.mounted == true) {
      scrolling.goIdle();
    }
    _moving = false;
  }

  String _preference(String account) =>
      'pref.${widget.plan.preferenceNamespace}.${sha256.convert(utf8.encode(account))}.${widget.plan.id}';

  bool get _onPage {
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    if (widget.plan.routePath == null) return true;
    final router = GoRouter.maybeOf(context);
    return router == null ||
        router.routeInformationProvider.value.uri.path == widget.plan.routePath;
  }

  Future<void> _check(String account, int revision) async {
    if (_replayGeneration != null) {
      setState(() => _ready = true);
      return;
    }
    try {
      final store = await SharedPreferences.getInstance();
      if (!mounted || revision != _revision) return;
      setState(() => _ready = !(store.getBool(_preference(account)) ?? false));
    } on Exception {
      if (mounted && revision == _revision) setState(() => _ready = true);
    }
  }

  Future<void> _finish() async {
    final account = _account;
    final replayGeneration = _replayGeneration;
    final accountId = _replayAccount;
    final replayPage = widget.plan.replayPage;
    final replay = replayGeneration != null && accountId != null
        ? ref.read(tourReplayProvider(accountId).notifier)
        : null;
    _cancel();
    setState(() {
      _step = -1;
      _hole.value = null;
      _messageHole = null;
      _ready = false;
    });
    if (account == null) return;
    try {
      await (await SharedPreferences.getInstance()).setBool(
        _preference(account),
        true,
      );
    } on Exception {
      // Dismissal remains effective in this route when storage is unavailable.
    }
    if (replay != null) {
      try {
        await replay.consume(replayPage, replayGeneration!);
      } catch (_) {
        // The allowance remains available when its write fails.
      }
    }
  }

  Element? _target(String id) {
    Element? match;
    final prefix = id.endsWith('*') ? id.substring(0, id.length - 1) : null;
    bool matches(String candidate) =>
        prefix == null ? candidate == id : candidate.startsWith(prefix);
    void walk(Element node) {
      if (match != null) return;
      final widget = node.widget;
      final key = widget.key;
      if ((key is ValueKey<String> && matches(key.value)) ||
          (widget is ElementIdentity && matches(widget.elementId))) {
        match = node;
      } else {
        node.visitChildren(walk);
      }
    }

    _content.currentContext?.visitChildElements(walk);
    return match;
  }

  RenderBox? get _root {
    final root = _overlay.currentContext?.findRenderObject();
    return root is RenderBox && root.attached && root.hasSize ? root : null;
  }

  Rect? _measure(Element target) {
    final box = target.mounted ? target.findRenderObject() : null;
    final root = _root;
    if (box is! RenderBox || !box.attached || !box.hasSize || root == null) {
      return null;
    }
    return root.globalToLocal(box.localToGlobal(Offset.zero)) & box.size;
  }

  Rect _safeHole(Rect raw) {
    final bounds = (Offset.zero & _root!.size).deflate(
      HtmlJourneyTokens.trHoleEdge,
    );
    return raw
        .inflate(GamesComponentMetrics.tourFocusPadding)
        .intersect(bounds);
  }

  Future<void> _advance({bool restoreCurrent = false}) async {
    if (_moving || !_onPage || !_ready || !widget.contentReady) return;
    final operation = ++_operation;
    final revision = _revision;
    bool valid() =>
        mounted &&
        operation == _operation &&
        revision == _revision &&
        _onPage &&
        widget.contentReady;
    final stops = widget.plan.stops(AppLocalizations.of(context));
    final reduced = MediaQuery.disableAnimationsOf(context);
    final statusInset = MediaQuery.paddingOf(context).top;
    setState(() => _moving = true);
    void Function()? tick;
    try {
      // TourLayoutScope lays out finite sections before this frame. Targets can
      // be found offscreen without exploratory jumpTo calls or moving shelves.
      await WidgetsBinding.instance.endOfFrame;
      if (!valid()) return;
      for (
        var index = restoreCurrent ? _step : _step + 1;
        index < stops.length && valid();
        index++
      ) {
        final target = _target(stops[index].$1);
        if (target == null) continue;
        final raw = _measure(target);
        if (raw == null || raw.isEmpty) continue;
        final position = Scrollable.maybeOf(
          target,
          axis: Axis.vertical,
        )?.position;
        final startOffset = position?.pixels ?? 0;
        final viewportHeight =
            position?.viewportDimension ?? _root!.size.height;
        final source = widget.plan.sourceAt(index);
        final readableTop = source == null
            ? viewportHeight * GamesTourMotion.targetAlignment
            : source.focus.top +
                  GamesComponentMetrics.tourFocusPadding +
                  statusInset -
                  MissionTourSources.statusInset;
        final readableBottom = _root!.size.height - HtmlJourneyTokens.trMargin;
        final needsScroll =
            position != null &&
            (source != null ||
                raw.top < readableTop ||
                raw.bottom > readableBottom);
        final destination = needsScroll
            ? (startOffset + raw.top - readableTop)
                  .clamp(position.minScrollExtent, position.maxScrollExtent)
                  .toDouble()
            : startOffset;
        final startHole = _hole.value;
        final shape = source?.focusShape == 'control'
            ? GamesTourFocusShape.control
            : widget.plan.compactFocusStep == index
            ? GamesTourFocusShape.compactCard
            : GamesTourFocusShape.section;
        setState(() {
          _focusFrom = startHole == null ? shape : _focusTo;
          _focusTo = shape;
        });
        if (_step < 0) {
          setState(() {
            _step = index;
            _messageHole = _safeHole(raw);
            _hole.value = _messageHole;
            _shown = true;
          });
        }
        if (!reduced) {
          // Fade the outgoing message in parallel, not before the movement.
          _message.reverse();
          _activeScroll = position;
          void stopMovement() {
            final scrolling = _activeScroll;
            if (operation == _operation &&
                scrolling is ScrollPositionWithSingleContext &&
                scrolling.context.notificationContext?.mounted == true) {
              scrolling.goIdle();
            }
            _movement.stop(canceled: true);
          }

          tick = () {
            if (!valid() || !target.mounted || _root == null) {
              stopMovement();
              return;
            }
            final live = _measure(target);
            if (live == null) {
              stopMovement();
              return;
            }
            // Project the live anchor to the final scroll position. Sticky
            // layout/image changes are incorporated without rebuilding content.
            final projected = live.shift(
              Offset(0, (position?.pixels ?? startOffset) - destination),
            );
            final endHole = _safeHole(projected);
            final progress = GamesTourMotion.curve.transform(_movement.value);
            _hole.value = startHole == null
                ? endHole
                : Rect.lerp(startHole, endHole, progress);
          };
          _movement.addListener(tick);
          // Both native scroll and spotlight share the same start, duration and
          // curve. Native scroll activity avoids jump/start/end per frame.
          final scroll = position != null && destination != startOffset
              ? position.animateTo(
                  destination,
                  duration: GamesTourMotion.move,
                  curve: GamesTourMotion.curve,
                )
              : Future<void>.value();
          await Future.wait<void>([
            _movement.forward(from: 0).orCancel,
            scroll,
          ]);
          _movement.removeListener(tick);
          tick = null;
          _activeScroll = null;
        } else if (position != null && destination != startOffset) {
          position.jumpTo(destination);
          await WidgetsBinding.instance.endOfFrame;
        }
        if (!valid()) return;
        final live = _measure(target);
        if (live == null) continue;
        final hole = _safeHole(live);
        if (hole.isEmpty) continue;
        setState(() {
          _step = index;
          _hole.value = hole;
          _messageHole = hole;
          _shown = true;
        });
        if (reduced) {
          _movement.value = 1;
          _message.value = 1;
        } else {
          await _message.forward(from: 0).orCancel;
        }
        return;
      }
      if (valid()) {
        if (_shown) {
          await _finish();
        } else {
          // Campaign/readiness can precede its first scroll layout. Do not
          // consume the account's first-visit tour or spin a frame loop.
          _waitingForLayout = true;
        }
      }
    } on TickerCanceled {
      // Route/account/Skip invalidates the operation; never commit its result.
      if (valid() && _step >= 0) _resumePending = true;
    } finally {
      if (tick != null && mounted) _movement.removeListener(tick);
      if (operation == _operation) _activeScroll = null;
      if (mounted && operation == _operation) {
        setState(() => _moving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final signedIn =
        ref.watch(sessionControllerProvider) == SessionStatus.signedIn;
    final username = signedIn
        ? ref
              .watch(gamesTourAccountProvider)
              .asData
              ?.value
              ?.trim()
              .toLowerCase()
        : null;
    final account = username == null || username.isEmpty ? null : username;
    final scope = ref.watch(sessionScopeProvider);
    final replayAccount = ref.watch(tourReplayAccountProvider);
    final replay = replayAccount == null
        ? null
        : ref.watch(tourReplayProvider(replayAccount));
    final replayGeneration = replay?.value?.forPage(widget.plan.replayPage);
    if (account != _account ||
        scope != _scope ||
        replayAccount != _replayAccount ||
        replayGeneration != _replayGeneration) {
      _cancel();
      _account = account;
      _scope = scope;
      _replayAccount = replayAccount;
      _replayGeneration = replayGeneration;
      _revision++;
      _step = -1;
      _hole.value = null;
      _messageHole = null;
      _message.value = 0;
      _checked = _ready = _shown = _waitingForLayout = _resumePending = false;
    }
    final router = GoRouter.maybeOf(context);
    void schedule() {
      if (!mounted ||
          account == null ||
          !_onPage ||
          replay?.isLoading == true) {
        return;
      }
      if (!_checked) {
        _checked = true;
        _check(account, _revision);
      } else if (_ready && widget.contentReady && !_moving) {
        if (_resumePending) {
          _resumePending = false;
          _advance(restoreCurrent: true);
        } else if (_step < 0 && !_shown && !_waitingForLayout) {
          _advance();
        } else if (_step >= 0) {
          final stops = widget.plan.stops(AppLocalizations.of(context));
          final target = _target(stops[_step].$1);
          final raw = target == null ? null : _measure(target);
          if (raw != null) {
            _hole.value = _safeHole(raw);
            if (_messageHole != _hole.value) {
              setState(() => _messageHole = _hole.value);
            }
            if (_message.value < 1) _message.value = 1;
          }
        }
      }
    }

    Widget surface() {
      final onPage = _onPage;
      if ((!onPage || !widget.contentReady) && _moving) {
        _cancel();
        _resumePending = _step >= 0;
        _message.value = 0;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) => schedule());
      return TourLayoutScope(
        active: _ready && widget.contentReady && onPage,
        child: Stack(
          key: _overlay,
          fit: StackFit.expand,
          children: [
            KeyedSubtree(key: _content, child: widget.child),
            if (_step >= 0 &&
                _messageHole != null &&
                onPage &&
                widget.contentReady)
              UiIdentityScope(
                routeName: '${widget.plan.elementPrefix}.${widget.plan.id}',
                child: _TourOverlay(
                  plan: widget.plan,
                  step: _step,
                  hole: _hole,
                  messageHole: _messageHole!,
                  opacity: _message,
                  movement: _movement,
                  focusFrom: _focusFrom,
                  focusTo: _focusTo,
                  onSkip: _finish,
                  onNext: _moving ? null : _advance,
                ),
              ),
          ],
        ),
      );
    }

    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (_) {
        _waitingForLayout = false;
        WidgetsBinding.instance.addPostFrameCallback((_) => schedule());
        return false;
      },
      child: router == null
          ? surface()
          : ListenableBuilder(
              listenable: router.routeInformationProvider,
              builder: (_, _) => surface(),
            ),
    );
  }
}

class _TourOverlay extends StatelessWidget {
  const _TourOverlay({
    required this.plan,
    required this.step,
    required this.hole,
    required this.messageHole,
    required this.opacity,
    required this.movement,
    required this.focusFrom,
    required this.focusTo,
    required this.onSkip,
    required this.onNext,
  });

  final PageTourPlan plan;
  final int step;
  final ValueListenable<Rect?> hole;
  final Rect messageHole;
  final Animation<double> opacity;
  final Animation<double> movement;
  final GamesTourFocusShape focusFrom, focusTo;
  final VoidCallback onSkip;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final stops = plan.stops(strings);
    final source = plan.sourceAt(step);
    final (_, title, body) = stops[step];
    final message = AnimatedBuilder(
      animation: opacity,
      child: GamesTourMessage(
        elementPrefix: plan.elementPrefix,
        sourceNodeId: source?.tipNodeId,
        title: title,
        body: body,
        step: step,
        count: stops.length,
        progressSize: plan.compactProgress
            ? GamesTourProgressSize.compact
            : source == null
            ? GamesTourProgressSize.regular
            : GamesTourProgressSize.mission,
        skipLabel: strings.onboardingSkip,
        nextLabel: step == stops.length - 1
            ? strings.tourGotIt
            : strings.onboardingNext,
        onSkip: onSkip,
        onNext: onNext,
      ),
      builder: (_, message) => IgnorePointer(
        ignoring: opacity.value == 0,
        child: ExcludeSemantics(
          excluding: opacity.value == 0,
          child: FadeTransition(
            key: ValueKey('${plan.elementPrefix}.message-fade'),
            opacity: opacity,
            child: message,
          ),
        ),
      ),
    );
    return Semantics(
      onDismiss: onSkip,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ModalBarrier(dismissible: false),
          IgnorePointer(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: Listenable.merge([hole, movement]),
                builder: (_, _) {
                  final t = GamesTourMotion.curve.transform(movement.value);
                  // Shared Master focus ring (D-403); the scrim hole is the
                  // grey frame, 4 inside the measured outer bounds.
                  return TourSpotlight(
                    elementId: '${plan.elementPrefix}.focus',
                    hole: hole.value?.deflate(TourSpotlight.ringGap),
                    radius:
                        focusFrom.greyRadius +
                        (focusTo.greyRadius - focusFrom.greyRadius) * t,
                  );
                },
              ),
            ),
          ),
          if (source == null)
            CustomSingleChildLayout(
              delegate: _TourPlacement(messageHole, wide: plan.wide),
              child: message,
            )
          else
            CustomSingleChildLayout(
              delegate: SourceTourPlacement(
                hole: messageHole,
                source: source,
                direction: Directionality.of(context),
              ),
              child: message,
            ),
        ],
      ),
    );
  }
}

class _TourPlacement extends SingleChildLayoutDelegate {
  const _TourPlacement(this.hole, {required this.wide});
  final Rect hole;
  final bool wide;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    const margin = HtmlJourneyTokens.trMargin;
    final available = math.max(0.0, constraints.maxWidth - 2 * margin);
    final width = wide
        ? available
        : math.min(available, HtmlJourneyTokens.tourTooltipWidth);
    return BoxConstraints.tightFor(width: width)
        .copyWith(maxHeight: math.max(0.0, constraints.maxHeight - 2 * margin));
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    const margin = HtmlJourneyTokens.trMargin;
    const gap = GamesComponentMetrics.tourFocusTipGap;
    final below = hole.bottom + gap;
    final above = hole.top - gap - childSize.height;
    final maxY = math.max(margin, size.height - childSize.height - margin);
    final y = below <= maxY
        ? below
        : above >= margin
        ? above
        : below.clamp(margin, maxY).toDouble();
    return Offset((size.width - childSize.width) / 2, y);
  }

  @override
  bool shouldRelayout(_TourPlacement oldDelegate) =>
      oldDelegate.hole != hole || oldDelegate.wide != wide;
}
