import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/cover_image.dart';
import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';

/// Cube depth cue (D-453, provisional: not a Master value).
const double _perspective = 0.0012;

/// Page-turn time and the dwell used when the backend sends none (D-453,
/// provisional: Master draws the bar but no durations).
const Duration _turn = Duration(milliseconds: 450);
const Duration _defaultDwell = Duration(seconds: 5);

class HomeEventSlideView {
  const HomeEventSlideView({
    required this.id,
    required this.image,
    required this.label,
    this.displayFor,
    this.onOpen,
  });

  final String id, label;
  final ImageProvider image;

  /// Backend dwell before the slider advances.
  final Duration? displayFor;
  final VoidCallback? onOpen;
}

/// Event slider (D-453): the whole image is the control with no text or CTA.
/// It advances on a backend timer shown as the progress fill of the active
/// pager bar, pages turn like a cube, and one slide shows no pager.
class HomeEventBanner extends StatefulWidget {
  const HomeEventBanner({
    super.key,
    required this.elementId,
    required this.slides,
    required this.pageLabel,
  });

  final String elementId;
  final List<HomeEventSlideView> slides;
  final String Function(int index, int count) pageLabel;

  @override
  State<HomeEventBanner> createState() => _HomeEventBannerState();
}

class _HomeEventBannerState extends State<HomeEventBanner>
    with SingleTickerProviderStateMixin {
  final _page = PageController();
  late final AnimationController _clock = AnimationController(vsync: this)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) _advance();
    });
  var _index = 0;
  var _reduced = false;

  bool get _auto => widget.slides.length > 1 && !_reduced;

  Duration get _dwell =>
      widget.slides[_index.clamp(0, widget.slides.length - 1)].displayFor ??
      _defaultDwell;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = MediaQuery.disableAnimationsOf(context);
    _restart();
  }

  @override
  void didUpdateWidget(HomeEventBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.slides.length != widget.slides.length) {
      _index = _index.clamp(0, math.max(0, widget.slides.length - 1));
      _restart();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    _page.dispose();
    super.dispose();
  }

  void _restart() {
    _clock.stop();
    _clock.value = 0;
    if (!_auto) return;
    _clock.duration = _dwell;
    _clock.forward();
  }

  void _advance() {
    if (!mounted || !_auto || !_page.hasClients) return;
    final next = (_index + 1) % widget.slides.length;
    _page.animateToPage(next, duration: _turn, curve: Curves.easeInOut);
  }

  bool _onScroll(ScrollNotification note) {
    if (note is ScrollStartNotification && note.dragDetails != null) {
      _clock.stop();
    } else if (note is ScrollEndNotification && note.depth == 0) {
      if (!_clock.isAnimating) _restart();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final slides = widget.slides;
    if (slides.isEmpty) return const SizedBox.shrink();
    final index = _index.clamp(0, slides.length - 1);
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Column(
      children: [
        SizedBox(
          height: HomeTokens.v2EventSlideHeight,
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: PageView.builder(
              controller: _page,
              itemCount: slides.length,
              onPageChanged: (value) {
                setState(() => _index = value);
                _restart();
              },
              itemBuilder: (context, i) {
                final slide = slides[i];
                final image = Image(
                  image: resizedCover(
                    context,
                    slide.image,
                    HomeTokens.v2EventSlideWidth,
                  ),
                  fit: BoxFit.cover,
                  width: HomeTokens.v2EventSlideWidth,
                  height: HomeTokens.v2EventSlideHeight,
                  semanticLabel: slide.label,
                  errorBuilder: (_, _, _) => const SizedBox.expand(),
                );
                // Master Event Card `19866:52803` is Container/Base.
                final card = ColoredBox(
                  color: roles.color('Surface Container/Base'),
                  child: image,
                );
                final tappable = slide.onOpen == null
                    ? card
                    : PressAction(
                        onPressed: slide.onOpen,
                        style: const ButtonStyle(),
                        child: card,
                      );
                final face = Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: HomeTokens.v2PageInset,
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadiusDirectional.all(
                      Radius.circular(HomeTokens.expandRadius),
                    ),
                    child: tappable,
                  ),
                );
                if (_reduced || slides.length == 1) return face;
                return AnimatedBuilder(
                  animation: _page,
                  child: face,
                  builder: (context, child) {
                    final current =
                        _page.hasClients && _page.position.haveDimensions
                        ? (_page.page ?? _index.toDouble())
                        : _index.toDouble();
                    var delta = (i - current).clamp(-1.0, 1.0);
                    // PageView mirrors its axis in RTL, so the turn mirrors.
                    if (rtl) delta = -delta;
                    return Transform(
                      alignment: delta > 0
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, _perspective)
                        ..rotateY(delta * math.pi / 2),
                      child: child,
                    );
                  },
                );
              },
            ),
          ),
        ),
        if (slides.length > 1)
          AnimatedBuilder(
            animation: _clock,
            builder: (context, _) => AppPageIndicator(
              elementId: '${widget.elementId}.pages',
              style: AppPageIndicatorStyle.timer,
              count: slides.length,
              index: index,
              progress: _auto ? _clock.value : 1,
              semanticLabel: widget.pageLabel(index + 1, slides.length),
            ),
          ),
      ],
    );
  }
}
