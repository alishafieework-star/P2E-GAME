import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_identity.dart';
import 'shop_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Source media placeholder. Playback remains deferred under D-187. It is
/// decorative and does not expose a fake interactive play control.
class ShopPhysicalMedia extends StatelessWidget {
  const ShopPhysicalMedia({super.key});
  @override
  Widget build(BuildContext context) => SizedBox(
    height: ShopMetrics.prizeVideoHeight,
    child: ClipRRect(
      borderRadius: BorderRadiusDirectional.all(
        Radius.circular(ShopMetrics.prizeVideoRadius),
      ),
      child: CustomPaint(
        painter: _PhysicalMediaPaint(
          ShopRoles.surface.resolve(context),
          ShopRoles.outlineVariant.resolve(context),
          ShopRoles.outline.resolve(context),
          ShopRoles.canvas.resolve(context),
        ),
        child: Center(
          child: SizedBox.square(
            dimension: ShopMetrics.prizeVideoPlaySize,
            child: const SourceShopIcon(ShopSourceArtwork.prizeVideoPlay),
          ),
        ),
      ),
    ),
  );
}

class _PhysicalMediaPaint extends CustomPainter {
  const _PhysicalMediaPaint(
    this.surface,
    this.lines,
    this.border,
    this.canvasColor,
  );
  final Color surface, lines, border, canvasColor;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = canvasColor);
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(
        (Offset.zero & size).deflate(ShopMetrics.prizeVideoInset),
        Radius.circular(
          ShopMetrics.prizeVideoRadius - ShopMetrics.prizeVideoInset,
        ),
      ),
    );
    canvas.drawRect(Offset.zero & size, Paint()..color = surface);
    final line = Paint()
      ..color = lines
      ..strokeWidth = ShopMetrics.strokeHairline;
    for (double x = -size.height; x < size.width; x += ShopMetrics.gapSm) {
      // PHYSICAL: diagonal hatching is decorative media artwork.
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), line);
    }
    canvas.restore();
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(ShopMetrics.strokeSelected / 2),
          Radius.circular(
            ShopMetrics.prizeVideoRadius - ShopMetrics.strokeSelected / 2,
          ),
        ),
      );
    final stroke = Paint()
      ..color = border
      ..style = PaintingStyle.stroke
      ..strokeWidth = ShopMetrics.strokeSelected;
    for (final metric in path.computeMetrics()) {
      for (
        double x = 0;
        x < metric.length;
        x += ShopMetrics.gapXl + ShopMetrics.gapSm
      ) {
        canvas.drawPath(metric.extractPath(x, x + ShopMetrics.gapXl), stroke);
      }
    }
  }

  @override
  bool shouldRepaint(_PhysicalMediaPaint old) =>
      old.surface != surface ||
      old.lines != lines ||
      old.border != border ||
      old.canvasColor != canvasColor;
}

enum ShopPhysicalArtwork {
  verified,
  rejected,
  reviewing,
  email,
  link,
  phone,
  lock,
  warning,
  selected,
  onway,
  gift,
  active,
  discount,
  expiring,
  mintCheck,
  complete,
  bag,
  giftInstruction,
  chain,
  timer,
  code,
}

class ShopPhysicalIcon extends AppIcon {
  const ShopPhysicalIcon(this.artwork, {super.key});
  final ShopPhysicalArtwork artwork;
  @override
  String get iconId => 'shop.physical.${artwork.name}';
  @override
  AppIcon withStyle(AppIconStyle style) => this;
  @override
  AppIcon forControl(AppIconStyle style) => this;
  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/images/shop/figma/physical_${artwork.name}.svg',
    excludeFromSemantics: true,
  );
}

/// Display-only pieces shared by the supplied physical-flow frames. No routing,
/// providers, repositories, localization or domain objects enter this layer.
enum ShopPhysicalHeaderLayout { standard, inventory }

enum ShopPhysicalFooterLayout { standard, review }

class ShopPhysicalContent extends StatelessWidget {
  const ShopPhysicalContent({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.actions = const [],
    this.outcome,
    this.inlineActions = false,
    this.busy = false,
    this.error,
    this.onRetry,
    this.retryLabel = '',
    this.headerLayout = ShopPhysicalHeaderLayout.standard,
    this.sectionStarts = const {},
    this.footerLayout = ShopPhysicalFooterLayout.standard,
  });
  final String title, subtitle, retryLabel;
  final Set<int> sectionStarts;
  final ShopPhysicalFooterLayout footerLayout;
  final List<Widget> children, actions;
  final ShopPhysicalArtwork? outcome;
  final bool inlineActions, busy;
  final String? error;
  final VoidCallback? onRetry;
  final ShopPhysicalHeaderLayout headerLayout;

  @override
  Widget build(BuildContext context) {
    final heading = Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        outcome == null ? ShopMetrics.catalogHeaderInset : ShopMetrics.padSheet,
        outcome == null ? ShopMetrics.padMd : ShopMetrics.padSheet,
        outcome == null ? ShopMetrics.catalogHeaderInset : ShopMetrics.padSheet,
        outcome == null ? ShopMetrics.padMd : ShopMetrics.padSheet,
      ),
      child: Column(
        crossAxisAlignment: outcome == null
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          if (outcome != null) ...[
            SizedBox.square(
              dimension: ShopMetrics.physicalOutcomeIcon,
              child: ShopPhysicalIcon(outcome!),
            ),
            SizedBox(height: ShopMetrics.gapMd),
          ],
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: outcome == null
                  ? 0
                  : ShopMetrics.physicalOutcomeTitleSlot,
            ),
            child: Align(
              heightFactor: 1,
              alignment: outcome == null
                  ? AlignmentDirectional.centerStart
                  : AlignmentDirectional.center,
              child: Text(
                title,
                textAlign: outcome == null ? TextAlign.start : TextAlign.center,
                style: shopText(
                  context,
                  outcome == null
                      ? ShopText.page
                      : ShopText.physicalOutcomeTitle,
                ),
              ),
            ),
          ),
          if (headerLayout == ShopPhysicalHeaderLayout.inventory)
            SizedBox(height: ShopMetrics.transactionStatusGap),
          if (subtitle.isNotEmpty)
            _PhysicalSubtitleSlot(
              compact:
                  outcome == null &&
                  headerLayout == ShopPhysicalHeaderLayout.standard,
              text: subtitle,
              style: shopText(
                context,
                outcome == null ? ShopText.catalogSubtitle : ShopText.body,
                muted: true,
              ),
              child: Align(
                alignment: outcome == null
                    ? AlignmentDirectional.centerStart
                    : AlignmentDirectional.center,
                child: Text(
                  subtitle,
                  textAlign: outcome == null
                      ? TextAlign.start
                      : TextAlign.center,
                  style: shopText(
                    context,
                    outcome == null ? ShopText.catalogSubtitle : ShopText.body,
                    muted: true,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    final footer = Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        ShopMetrics.padSheet,
        inlineActions
            ? ShopMetrics.padSheet + ShopMetrics.padMd
            : ShopMetrics.padSheet,
        ShopMetrics.padSheet,
        footerLayout == ShopPhysicalFooterLayout.review
            ? ShopMetrics.padSheet
            : ShopMetrics.gapXs,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ShopSizeTransition(
            child: AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : ShopMotion.duration(ShopMetrics.transitionMs),
              child: error != null
                  ? Column(
                      key: const ValueKey('error'),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          error!,
                          style: shopText(context, ShopText.bodyRegular),
                        ),
                        AppButton(
                          elementId: 'shop.physical.retry',
                          label: retryLabel,
                          onPressed: onRetry,
                        ),
                      ],
                    )
                  : busy
                  ? const LinearProgressIndicator(key: ValueKey('busy'))
                  : const SizedBox.shrink(key: ValueKey('idle')),
            ),
          ),
          if (actions.isNotEmpty) ShopPhysicalActions(actions: actions),
        ],
      ),
    );
    final scroll = CustomScrollView(
      key: const PageStorageKey('shop.physical.scroll'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverToBoxAdapter(child: heading),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: ShopMetrics.padSheet,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0)
                    SizedBox(
                      height: headerLayout == ShopPhysicalHeaderLayout.inventory
                          ? i == 1
                                ? 0
                                : i == children.length - 1
                                ? ShopMetrics.padSheet
                                : ShopMetrics.gapLg
                          : sectionStarts.contains(i)
                          ? ShopMetrics.padSheet
                          : ShopMetrics.gapXl,
                    ),
                  children[i],
                ],
              ],
            ),
          ),
        ),
        if (inlineActions) SliverToBoxAdapter(child: footer),
      ],
    );
    return Column(
      children: [
        Expanded(child: scroll),
        if (!inlineActions) footer,
      ],
    );
  }
}

/// Source actions hug the secondary control and fill the remaining primary slot.
class ShopPhysicalActions extends StatelessWidget {
  const ShopPhysicalActions({super.key, required this.actions});
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) {
    if (MediaQuery.textScalerOf(context).scale(1) > 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < actions.length; i++) ...[
            if (i > 0) SizedBox(height: ShopMetrics.gapXl),
            actions[i],
          ],
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (var i = 0; i < actions.length; i++) ...[
          if (i > 0) SizedBox(width: ShopMetrics.gapXl),
          if (i == 0 && actions.length > 1)
            actions[i]
          else
            Expanded(child: actions[i]),
        ],
      ],
    );
  }
}

/// Source subtitles have a32px slot even when two20px lines extend beyond it.
/// Longer content and scaled text grow normally rather than overlapping fields.
class _PhysicalSubtitleSlot extends StatelessWidget {
  const _PhysicalSubtitleSlot({
    required this.compact,
    required this.text,
    required this.style,
    required this.child,
  });
  final bool compact;
  final String text;
  final TextStyle style;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (!compact) return child;
    return LayoutBuilder(
      builder: (context, constraints) {
        final scaler = MediaQuery.textScalerOf(context);
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: Directionality.of(context),
          textScaler: scaler,
        )..layout(maxWidth: constraints.maxWidth);
        final fits =
            scaler.scale(1) == 1 && painter.computeLineMetrics().length <= 2;
        painter.dispose();
        if (!fits) {
          return ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: ShopMetrics.mciSubtitleHeight,
            ),
            child: child,
          );
        }
        return SizedBox(
          height: ShopMetrics.mciSubtitleHeight,
          child: OverflowBox(
            minHeight: 0,
            maxHeight: double.infinity,
            child: child,
          ),
        );
      },
    );
  }
}

class ShopPhysicalDetails extends StatelessWidget {
  const ShopPhysicalDetails({
    super.key,
    required this.rows,
    this.high = false,
    this.units = const {},
  });
  final List<(String, String)> rows;
  final Map<int, String> units;
  final bool high;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: shopSurface(context, radius: ShopMetrics.radiusLg, high: high),
    child: Padding(
      padding: EdgeInsetsDirectional.all(ShopMetrics.physicalRowInset),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) SizedBox(height: ShopMetrics.prizeDetailRowGap),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    rows[i].$1,
                    style: ShopText.prizeDetailCaption.copyWith(
                      color: ShopRoles.onSurfaceMuted.resolve(context),
                    ),
                  ),
                ),
                SizedBox(width: ShopMetrics.gapLg),
                Flexible(
                  flex: 3,
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(end: ShopMetrics.gapXs),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: rows[i].$2),
                          if (units[i] case final unit?)
                            TextSpan(
                              text: ' $unit',
                              style: shopText(
                                context,
                                ShopText.body,
                                muted: true,
                              ),
                            ),
                        ],
                      ),
                      textAlign: TextAlign.end,
                      style: shopText(context, ShopText.numberMedium),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    ),
  );
}

class ShopPhysicalReceipt extends StatelessWidget {
  const ShopPhysicalReceipt({
    super.key,
    required this.rows,
    required this.costLabel,
    required this.cost,
    this.costUnit,
    this.rowUnits = const {},
    required this.icon,
  });
  final List<(String, String)> rows;
  final String costLabel, cost;
  final String? costUnit;
  final Map<int, String> rowUnits;
  final AppIcon icon;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: shopSurface(context, radius: ShopMetrics.radiusLg, high: true),
    child: Column(
      children: [
        ShopPhysicalDetails(rows: rows, high: true, units: rowUnits),
        CustomPaint(
          painter: _PhysicalReceiptCut(
            ShopRoles.surface.resolve(context),
            ShopRoles.outline.resolve(context),
          ),
          child: const SizedBox(width: double.infinity),
        ),
        Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: ShopMetrics.physicalRowInset,
            vertical: ShopMetrics.padXl,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: ShopMetrics.mark),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    costLabel,
                    style: ShopText.prizeDetailCaption.copyWith(
                      color: ShopRoles.onSurfaceMuted.resolve(context),
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: ShopMetrics.gapXs,
                    children: [
                      SizedBox.square(
                        dimension: ShopMetrics.notch,
                        child: icon,
                      ),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: cost),
                            if (costUnit case final unit?)
                              TextSpan(
                                text: ' $unit',
                                style: shopText(
                                  context,
                                  ShopText.bodyRegular,
                                  muted: true,
                                ),
                              ),
                          ],
                        ),
                        style: shopText(context, ShopText.numberMedium),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _PhysicalReceiptCut extends CustomPainter {
  const _PhysicalReceiptCut(this.hole, this.line);
  final Color hole, line;
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = line
      ..strokeWidth = ShopMetrics.transactionDividerStroke;
    for (
      double x = ShopMetrics.padXl;
      x < size.width - ShopMetrics.padXl;
      x += ShopMetrics.gapXl
    ) {
      canvas.drawLine(Offset(x, 0), Offset(x + ShopMetrics.gapSm, 0), stroke);
    }
    final fill = Paint()..color = hole;
    canvas.drawCircle(Offset.zero, ShopMetrics.notch / 2, fill);
    canvas.drawCircle(Offset(size.width, 0), ShopMetrics.notch / 2, fill);
  }

  @override
  bool shouldRepaint(_PhysicalReceiptCut old) =>
      old.hole != hole || old.line != line;
}

class ShopPhysicalMessageBubble extends StatelessWidget {
  const ShopPhysicalMessageBubble({
    super.key,
    required this.author,
    required this.initials,
    required this.time,
    required this.text,
    required this.menuLabel,
    this.onMenu,
  });
  final String author, initials, time, text, menuLabel;
  final VoidCallback? onMenu;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: ShopMetrics.physicalMessageHeader,
        ),
        child: Row(
          children: [
            Container(
              width: ShopMetrics.physicalAvatar,
              height: ShopMetrics.physicalAvatar,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ShopRoles.purplePlate.resolve(context),
              ),
              alignment: AlignmentDirectional.center,
              child: Text(
                initials,
                style: ShopText.physicalAvatar.copyWith(
                  color: ShopRoles.physicalAvatarInk.resolve(context),
                ),
              ),
            ),
            SizedBox(width: ShopMetrics.gapXl),
            Expanded(
              child: Text(author, style: shopText(context, ShopText.title)),
            ),
            Semantics(
              button: true,
              label: menuLabel,
              child: PressAction(
                onPressed: onMenu,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.square(ShopMetrics.physicalMessageHeader),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: SizedBox.square(
                  dimension: ShopMetrics.physicalMessageHeader,
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: AssetAppIcon(
                      AppIconId.moreVertical,
                      size: ShopMetrics.noteIconSize,
                      color: ShopRoles.onSurface.resolve(context),
                      decorative: true,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      Padding(
        padding: EdgeInsetsDirectional.symmetric(vertical: ShopMetrics.padMd),
        child: Text(
          time,
          style: shopText(context, ShopText.numberMedium, muted: true),
        ),
      ),
      Text(text, style: shopText(context, ShopText.bodyRegular, muted: true)),
    ],
  );
}

enum ShopPhysicalPlate { neutral, purple, pink, mint, black }

class ShopPhysicalNoticeGroup extends StatelessWidget {
  const ShopPhysicalNoticeGroup({
    super.key,
    required this.rows,
    this.lastDivider = false,
  });
  final List<ShopPhysicalNotice> rows;
  final bool lastDivider;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadiusDirectional.all(
      Radius.circular(ShopMetrics.radiusLg),
    ),
    child: Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          rows[i]._build(
            context,
            joined: true,
            divider: lastDivider || i < rows.length - 1,
          ),
        ],
      ],
    ),
  );
}

class ShopPhysicalNotice extends StatelessWidget {
  const ShopPhysicalNotice({
    super.key,
    required this.text,
    this.icon,
    this.onPressed,
    this.trailing,
    this.plate = ShopPhysicalPlate.neutral,
    this.divider = false,
  });
  final String text;
  final AppIcon? icon, trailing;
  final VoidCallback? onPressed;
  final ShopPhysicalPlate plate;
  final bool divider;
  @override
  Widget build(BuildContext context) => _build(context, divider: divider);
  Widget _build(
    BuildContext context, {
    bool joined = false,
    bool divider = false,
  }) {
    final body = Container(
      padding: EdgeInsetsDirectional.all(ShopMetrics.padXl),
      decoration: shopSurface(
        context,
        radius: joined ? 0 : ShopMetrics.radiusLg,
      ),
      foregroundDecoration: divider
          ? BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: ShopRoles.outlineVariant.resolve(context),
                  width: ShopMetrics.transactionDividerStroke,
                ),
              ),
            )
          : null,
      child: Row(
        children: [
          if (icon != null) ...[
            Container(
              width: ShopMetrics.prizeDetailIconPlate,
              height: ShopMetrics.prizeDetailIconPlate,
              decoration: BoxDecoration(
                color: switch (plate) {
                  ShopPhysicalPlate.neutral => ShopRoles.surfaceHigh.resolve(
                    context,
                  ),
                  ShopPhysicalPlate.purple => ShopRoles.purplePlate.resolve(
                    context,
                  ),
                  ShopPhysicalPlate.pink => ShopPaints.badgePink.resolve(
                    context,
                  ),
                  ShopPhysicalPlate.mint => ShopPaints.badgeMint.resolve(
                    context,
                  ),
                  ShopPhysicalPlate.black => ShopRoles.canvas.resolve(context),
                },
                borderRadius: BorderRadiusDirectional.all(
                  Radius.circular(ShopMetrics.gapLg),
                ),
              ),
              child: Center(
                child: SizedBox.square(
                  dimension: ShopMetrics.mark,
                  child: icon,
                ),
              ),
            ),
            SizedBox(width: ShopMetrics.physicalIconGap),
          ],
          Expanded(child: Text(text, style: shopText(context, ShopText.title))),
          if (trailing != null) ...[
            SizedBox(width: ShopMetrics.physicalIconGap),
            SizedBox.square(
              dimension: ShopMetrics.prizeDetailIconPlate,
              child: Center(
                child: SizedBox.square(
                  dimension: ShopMetrics.mark,
                  child: trailing,
                ),
              ),
            ),
          ],
        ],
      ),
    );
    if (onPressed == null) return body;
    return PressAction(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: body,
    );
  }
}
