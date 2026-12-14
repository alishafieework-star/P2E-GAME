import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

/// Server skeleton shapes, drawn at the size of the module they stand for
/// (audit 4, M1). Provisional until Figma defines loading (D-494).
enum HomeSkeletonShape { stories, banner, row, carousel, ranked, streak, quest }

class HomeSkeletonBlock extends StatelessWidget {
  const HomeSkeletonBlock({
    super.key,
    required this.shape,
    required this.label,
    this.count = 1,
  });

  final HomeSkeletonShape shape;
  final int count;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = SkinTheme.of(context)
        .valuesFor(Theme.of(context).brightness)
        .color('Surface Container/Base');
    final unit = MediaQuery.textScalerOf(context).scale(1);
    const gap = CollectionTokens.sectionContentGap;
    Widget block(double width, double height, {bool circle = false}) =>
        Container(
          width: width,
          height: height * unit,
          decoration: BoxDecoration(
            color: color,
            shape: circle ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: circle
                ? null
                : const BorderRadiusDirectional.all(
                    Radius.circular(CollectionTokens.sectionPadding),
                  ),
          ),
        );
    const side = CollectionTokens.sectionPadding;
    final width = MediaQuery.sizeOf(context).width - side * 2;
    // Skeleton geometry reuses spacing tokens scaled by the shape.
    const unitSize = CollectionTokens.sectionPadding;
    final child = switch (shape) {
      HomeSkeletonShape.stories => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        child: Row(
          spacing: gap,
          children: [
            for (var i = 0; i < count; i++)
              block(unitSize * 4, unitSize * 4, circle: true),
          ],
        ),
      ),
      HomeSkeletonShape.banner => block(width, unitSize * 11),
      HomeSkeletonShape.streak => block(width, unitSize * 9),
      HomeSkeletonShape.quest => block(width, unitSize * 12),
      HomeSkeletonShape.ranked => Column(
        spacing: gap,
        children: [for (var i = 0; i < count; i++) block(width, unitSize * 3)],
      ),
      HomeSkeletonShape.row ||
      HomeSkeletonShape.carousel => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        child: Row(
          spacing: gap,
          children: [
            for (var i = 0; i < count; i++) block(unitSize * 7, unitSize * 10),
          ],
        ),
      ),
    };
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: side,
            vertical: side,
          ),
          child: child,
        ),
      ),
    );
  }
}
