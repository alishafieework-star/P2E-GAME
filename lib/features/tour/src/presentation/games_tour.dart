import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'games_tour_steps.dart';
import 'home_tour.dart' show TourSpotlight;

final gamesTourAccountProvider = FutureProvider<String?>((ref) async {
  if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn)
    return null;
  return (await ref.watch(profileProvider.future)).username;
});

class GamesTour extends ConsumerStatefulWidget {
  const GamesTour({
    super.key,
    required this.page,
    required this.child,
    this.contentReady = true,
  });

  final GamesTourPage page;
  final Widget child;
  final bool contentReady;

  @override
  ConsumerState<GamesTour> createState() => _GamesTourState();
}

class _GamesTourState extends ConsumerState<GamesTour> {
  final _content = GlobalKey();
  final _overlay = GlobalKey();
  String? _account;
  int _revision = 0;
  int _step = -1;
  Rect? _hole;
  bool _moving = false;
  bool _checked = false;
  bool _ready = false;
  bool _shown = false;

  String _preference(String account) =>
      'pref.gamesTour.${sha256.convert(utf8.encode(account))}.${widget.page.name}';

  bool get _onPage {
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    if (widget.page != GamesTourPage.games) return true;
    final router = GoRouter.maybeOf(context);
    return router == null ||
        router.routeInformationProvider.value.uri.path == '/games';
  }

  Future<void> _check(String account, int revision) async {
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
    setState(() {
      _step = -1;
      _hole = null;
      _ready = false;
    });
    if (account == null) return;
    try {
      await (await SharedPreferences.getInstance()).setBool(
        _preference(account),
        true,
      );
    } on Exception {
      // The tour stays dismissed in this route even if preferences are unavailable.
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

  ScrollableState? _verticalScroll() {
    ScrollableState? match;
    void walk(Element node) {
      if (match != null) return;
      if (node is StatefulElement && node.state is ScrollableState) {
        final state = node.state as ScrollableState;
        if (axisDirectionToAxis(state.axisDirection) == Axis.vertical &&
            state.position.hasContentDimensions) {
          match = state;
          return;
        }
      }
      node.visitChildren(walk);
    }

    _content.currentContext?.visitChildElements(walk);
    return match;
  }

  Future<void> _advance() async {
    if (_moving || !_onPage || !_ready || !widget.contentReady) return;
    final revision = _revision;
    final stops = gamesTourStops(widget.page, AppLocalizations.of(context));
    final reduced = MediaQuery.disableAnimationsOf(context);
    _moving = true;
    bool valid() =>
        mounted && revision == _revision && _onPage && widget.contentReady;
    try {
      for (var index = _step + 1; index < stops.length && valid(); index++) {
        final id = stops[index].$1;
        var target = _target(id);
        final position = _verticalScroll()?.position;
        if (target == null && position != null && _canSearchScroll) {
          final previous = position.pixels;
          position.jumpTo(position.minScrollExtent);
          await WidgetsBinding.instance.endOfFrame;
          while (valid() && position.hasContentDimensions) {
            target = _target(id);
            if (target != null || position.pixels >= position.maxScrollExtent)
              break;
            final next = math.min(
              position.maxScrollExtent,
              position.pixels + position.viewportDimension / 2,
            );
            if (next <= position.pixels) break;
            position.jumpTo(next);
            await WidgetsBinding.instance.endOfFrame;
          }
          if (!valid()) return;
          if (target == null) {
            position.jumpTo(
              previous
                  .clamp(position.minScrollExtent, position.maxScrollExtent)
                  .toDouble(),
            );
            await WidgetsBinding.instance.endOfFrame;
          }
        }
        if (target == null || !target.mounted || !valid()) continue;
        await Scrollable.ensureVisible(
          target,
          alignment: 0.15,
          duration: reduced ? Duration.zero : HtmlJourneyTokens.tourIntro,
          alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
        );
        if (!valid()) return;
        final current = _target(id);
        if (current == null || !current.mounted) continue;
        final box = current.findRenderObject();
        final root = _overlay.currentContext?.findRenderObject();
        if (box is! RenderBox ||
            !box.attached ||
            !box.hasSize ||
            root is! RenderBox ||
            !root.hasSize)
          continue;
        final raw =
            root.globalToLocal(box.localToGlobal(Offset.zero)) & box.size;
        final bounds = Offset.zero & root.size;
        final hole = raw.inflate(HtmlJourneyTokens.trPadCard).intersect(bounds);
        if (hole.isEmpty) continue;
        setState(() {
          _step = index;
          _hole = hole;
          _shown = true;
        });
        return;
      }
      if (valid() && _shown) await _finish();
    } finally {
      if (mounted && revision == _revision) _moving = false;
    }
  }

  bool get _canSearchScroll =>
      widget.page == GamesTourPage.games ||
      widget.page == GamesTourPage.studio ||
      widget.page == GamesTourPage.downloads ||
      widget.page == GamesTourPage.campaign;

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
    if (account != _account) {
      _account = account;
      _revision++;
      _step = -1;
      _hole = null;
      _checked = _ready = _moving = _shown = false;
    }
    final router = GoRouter.maybeOf(context);
    final page = Stack(
      key: _overlay,
      fit: StackFit.expand,
      children: [
        KeyedSubtree(key: _content, child: widget.child),
        if (_step >= 0 && _hole != null && _onPage && widget.contentReady)
          UiIdentityScope(
            routeName: 'tour.${widget.page.name}',
            child: _TourOverlay(
              page: widget.page,
              step: _step,
              hole: _hole!,
              onSkip: _finish,
              onNext: _advance,
            ),
          ),
      ],
    );
    void schedule() {
      if (account == null || !_onPage) return;
      if (!_checked) {
        _checked = true;
        _check(account, _revision);
      } else if (_ready &&
          widget.contentReady &&
          _step < 0 &&
          !_moving &&
          !_shown) {
        _advance();
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) schedule();
    });
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (_) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) schedule();
        });
        return false;
      },
      child: router == null
          ? page
          : ListenableBuilder(
              listenable: router.routeInformationProvider,
              builder: (_, _) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) schedule();
                });
                return page;
              },
            ),
    );
  }
}

class _TourOverlay extends StatelessWidget {
  const _TourOverlay({
    required this.page,
    required this.step,
    required this.hole,
    required this.onSkip,
    required this.onNext,
  });

  final GamesTourPage page;
  final int step;
  final Rect hole;
  final VoidCallback onSkip, onNext;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final stops = gamesTourStops(page, strings);
    final (_, title, body) = stops[step];
    final last = step == stops.length - 1;
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return Stack(
      fit: StackFit.expand,
      children: [
        const ModalBarrier(dismissible: false),
        IgnorePointer(
          child: TourSpotlight(
            hole: hole,
            pulse: 0,
            flat: false,
            radius: HtmlJourneyTokens.trRadius,
          ),
        ),
        CustomSingleChildLayout(
          delegate: _TourPlacement(
            hole,
            wide: page == GamesTourPage.games || page == GamesTourPage.studio,
          ),
          child: Material(
            color: roles.surfaceContainerBase,
            borderRadius: BorderRadiusDirectional.circular(
              HtmlJourneyTokens.trTipRadius,
            ),
            child: SingleChildScrollView(
              primary: false,
              padding: const EdgeInsetsDirectional.all(
                HtmlJourneyTokens.trTipPad,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    liveRegion: true,
                    child: Text(title, style: GameDetailsText.titleSmall),
                  ),
                  const SizedBox(height: HtmlJourneyTokens.trBodyGap),
                  Text(
                    body,
                    style: GameDetailsText.body.copyWith(
                      color: roles.onSurfaceBase,
                    ),
                  ),
                  const SizedBox(height: HtmlJourneyTokens.trFootGap),
                  OverflowBar(
                    alignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ExcludeSemantics(
                        child: Wrap(
                          spacing: HtmlJourneyTokens.trBtnGap,
                          runSpacing: HtmlJourneyTokens.trBtnGap,
                          children: [
                            for (var i = 0; i < stops.length; i++)
                              SizedBox(
                                width: i == step
                                    ? MissionMetrics.cardRadius
                                    : MissionMetrics.choicePadding,
                                height: MissionMetrics.rewardPadding,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        BorderRadiusDirectional.circular(
                                          MissionMetrics.rewardPadding,
                                        ),
                                    color: i <= step
                                        ? HtmlJourneyTokens.splashGradientMid
                                        : roles.surfaceContainerHighest,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Wrap(
                        spacing: HtmlJourneyTokens.trBtnGap,
                        children: [
                          AppButton(
                            elementId: 'tour.games.skip',
                            label: strings.onboardingSkip,
                            size: AppButtonSize.small,
                            type: AppButtonType.tonal,
                            onPressed: onSkip,
                          ),
                          AppButton(
                            elementId: 'tour.games.next',
                            label: last
                                ? strings.tourGotIt
                                : strings.onboardingNext,
                            size: AppButtonSize.small,
                            tone: AppButtonTone.accent,
                            onPressed: onNext,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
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
    const gap = HtmlJourneyTokens.tourTooltipGap;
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
