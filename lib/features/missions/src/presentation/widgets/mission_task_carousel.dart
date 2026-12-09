import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_motion.g.dart';
import 'package:p2e_design_system/design_system.dart';

enum MissionTaskCarouselPresentation { ready, waiting }

/// Manual source task paging with measured height for enlarged/localized copy.
class MissionTaskCarousel extends StatefulWidget {
  const MissionTaskCarousel({
    super.key,
    required this.elementId,
    required this.presentation,
    required this.children,
  });
  final String elementId;
  final MissionTaskCarouselPresentation presentation;
  final List<Widget> children;
  @override
  State<MissionTaskCarousel> createState() => _MissionTaskCarouselState();
}

class _MissionTaskCarouselState extends State<MissionTaskCarousel>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  final _pages = PageController();
  final _heights = <int, double>{};
  int _index = 0;
  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(MissionTaskCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.children.length != widget.children.length) {
      _heights.removeWhere((i, _) => i >= widget.children.length);
      if (_index >= widget.children.length) {
        _index = 0;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _pages.hasClients) _pages.jumpToPage(0);
        });
      }
    }
  }

  void _measure(int index, double height) {
    if (!mounted || height <= 0 || _heights[index] == height) return;
    setState(() => _heights[index] = height);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (widget.children.isEmpty) return const SizedBox.shrink();
    final initial = widget.presentation == MissionTaskCarouselPresentation.ready
        ? MissionMetrics.readyCardHeight
        : MissionMetrics.waitingCardHeight;
    final height = _heights.isEmpty
        ? initial
        : _heights.values.reduce(math.max);
    return Column(
      children: [
        _HeightTransition(
          alignment: AlignmentDirectional.topCenter,
          curve: Curves.easeOutCubic,
          child: SizedBox(
            height: height,
            child: PageView.builder(
              controller: _pages,
              itemCount: widget.children.length,
              onPageChanged: (value) => setState(() => _index = value),
              itemBuilder: (_, index) => OverflowBox(
                minHeight: 0,
                maxHeight: double.infinity,
                alignment: AlignmentDirectional.topCenter,
                child: _MeasuredHeight(
                  onHeight: (value) => _measure(index, value),
                  child: widget.children[index],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: MissionMetrics.gap),
        AppPageIndicator(
          elementId: '${widget.elementId}.dots',
          count: widget.children.length,
          index: _index,
        ),
      ],
    );
  }
}

class _HeightTransition extends StatelessWidget {
  const _HeightTransition({
    required this.child,
    required this.alignment,
    required this.curve,
  });
  final Widget child;
  final AlignmentGeometry alignment;
  final Curve curve;
  @override
  Widget build(BuildContext context) => MediaQuery.disableAnimationsOf(context)
      ? child
      : AnimatedSize(
          duration: MissionMotion.gamesTabCrossfade,
          alignment: alignment,
          curve: curve,
          child: child,
        );
}

class _MeasuredHeight extends SingleChildRenderObjectWidget {
  const _MeasuredHeight({required this.onHeight, required super.child});
  final ValueChanged<double> onHeight;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _HeightObserver(onHeight);
  @override
  void updateRenderObject(BuildContext context, _HeightObserver renderObject) =>
      renderObject.onHeight = onHeight;
}

class _HeightObserver extends RenderProxyBox {
  _HeightObserver(this.onHeight);
  ValueChanged<double> onHeight;
  double? _previous;
  @override
  void performLayout() {
    super.performLayout();
    final height = size.height;
    if (height == _previous) return;
    _previous = height;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (attached) onHeight(height);
    });
  }
}
