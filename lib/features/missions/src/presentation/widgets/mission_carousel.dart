import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

/// Manual paging. The payload owns the number/order of children and dots.
class MissionCarousel extends StatefulWidget {
  const MissionCarousel({
    super.key,
    required this.elementId,
    required this.children,
  });
  final String elementId;
  final List<Widget> children;
  @override
  State<MissionCarousel> createState() => _MissionCarouselState();
}

class _MissionCarouselState extends State<MissionCarousel>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  final _pages = PageController();
  var _index = 0;
  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(MissionCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_index >= widget.children.length) {
      _index = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pages.hasClients) _pages.jumpToPage(0);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (widget.children.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        SizedBox(
          key: ValueKey('${widget.elementId}.hero'),
          height:
              MissionMetrics.bannerHeight *
              MediaQuery.textScalerOf(context).scale(1).clamp(1, 2),
          child: PageView(
            controller: _pages,
            onPageChanged: (i) => setState(() => _index = i),
            children: widget.children,
          ),
        ),
        const SizedBox(height: MissionMetrics.carouselGap),
        AppPageIndicator(
          elementId: '${widget.elementId}.dots',
          count: widget.children.length,
          index: _index,
        ),
      ],
    );
  }
}
