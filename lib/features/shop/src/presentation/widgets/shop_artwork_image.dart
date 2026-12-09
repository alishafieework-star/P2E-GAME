import 'package:flutter/widgets.dart';

import 'shop_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Keeps the source slot intact while HTTP artwork loads or is retried.
class ShopArtworkImage extends StatefulWidget {
  const ShopArtworkImage({
    super.key,
    required this.image,
    this.fit = BoxFit.contain,
    this.width,
    this.height,
    this.retryLabel,
    this.alignment = Alignment.center,
  });
  final ImageProvider image;
  final BoxFit fit;
  final double? width, height;
  final String? retryLabel;
  final AlignmentGeometry alignment;

  @override
  State<ShopArtworkImage> createState() => _ShopArtworkImageState();
}

class _ShopArtworkImageState extends State<ShopArtworkImage> {
  var _attempt = 0;

  @override
  Widget build(BuildContext context) => Image(
    key: ValueKey((widget.image, _attempt)),
    image: widget.image,
    alignment: widget.alignment,
    width: widget.width,
    height: widget.height,
    fit: widget.fit,
    excludeFromSemantics: true,
    frameBuilder: (context, child, frame, synchronous) => AnimatedOpacity(
      opacity: frame == null ? 0 : 1,
      duration: MediaQuery.disableAnimationsOf(context) || synchronous
          ? Duration.zero
          : ShopMotion.duration(ShopMetrics.transitionMs),
      curve: ShopMotion.ease,
      child: child,
    ),
    errorBuilder: widget.retryLabel == null
        ? null
        : (context, error, stack) => SizedBox(
            width: widget.width,
            height: widget.height,
            child: Center(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () async {
                  await widget.image.evict();
                  if (mounted) setState(() => _attempt++);
                },
                child: Semantics(
                  button: true,
                  child: Text(
                    widget.retryLabel!,
                    style: shopText(context, ShopText.caption),
                  ),
                ),
              ),
            ),
          ),
  );
}
