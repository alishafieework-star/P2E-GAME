import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/cover_image.dart';

class HomeEventSlideView {
  const HomeEventSlideView({
    required this.id,
    required this.image,
    required this.label,
    this.onOpen,
  });

  final String id, label;
  final ImageProvider image;
  final VoidCallback? onOpen;
}

/// Image-only pager. A slide without [HomeEventSlideView.onOpen] is not a button.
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

class _HomeEventBannerState extends State<HomeEventBanner> {
  final _page = PageController();
  var _index = 0;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slides = widget.slides;
    if (slides.isEmpty) return const SizedBox.shrink();
    final index = _index.clamp(0, slides.length - 1);
    return Column(
      children: [
        SizedBox(
          height: HomeTokens.v2EventSlideHeight,
          child: PageView.builder(
            controller: _page,
            itemCount: slides.length,
            onPageChanged: (value) => setState(() => _index = value),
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
              return Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: HomeTokens.v2PageInset,
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadiusDirectional.all(
                    Radius.circular(HomeTokens.expandRadius),
                  ),
                  child: slide.onOpen == null
                      ? image
                      : PressAction(
                          onPressed: slide.onOpen,
                          style: const ButtonStyle(),
                          child: image,
                        ),
                ),
              );
            },
          ),
        ),
        if (slides.length > 1)
          AppPageIndicator(
            elementId: '${widget.elementId}.pages',
            count: slides.length,
            index: index,
            semanticLabel: widget.pageLabel(index + 1, slides.length),
          ),
      ],
    );
  }
}
