import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/details_card_tokens.dart';
import 'package:p2e_design_system/design_system.dart';

export 'package:mygame_p2e/shared/tokens/details_card_tokens.dart'
    show DetailsCardSurface;

/// One Master row: label, value, optional "· note" and optional unit.
class DetailsCardRow {
  const DetailsCardRow({
    required this.label,
    required this.value,
    this.note,
    this.unit,
  });

  final String label, value;
  final String? note, unit;
}

/// Master Details Card (`20207:2683`): up to six rows, a dashed cut line and a
/// price footer. Presentational (L2): all text arrives localized and display
/// ready. Additive: existing receipts and summaries migrate separately.
class DetailsCard extends StatelessWidget {
  const DetailsCard({
    super.key,
    required this.elementId,
    required this.rows,
    this.surface = DetailsCardSurface.base,
    this.footerLabel,
    this.footerPrices = const [],
    this.orLabel,
    this.runtimeLocator,
  }) : assert(rows.length <= 6, 'Master Details Card has at most 6 rows'),
       assert(
         footerPrices.length < 2 || orLabel != null,
         'Several footer prices need the localized "or" separator',
       );

  final String elementId;
  final List<DetailsCardRow> rows;
  final DetailsCardSurface surface;
  final String? footerLabel, orLabel;

  /// Price tags shown in the footer (for example `PriceTag` small pills).
  final List<Widget> footerPrices;
  final UiRuntimeLocator? runtimeLocator;

  @override
  Widget build(BuildContext context) => _CardBody(
    elementId: elementId,
    rows: rows,
    surface: surface,
    footerLabel: footerLabel,
    footerPrices: footerPrices,
    orLabel: orLabel,
    runtimeLocator: runtimeLocator,
    receipt: false,
  );
}

/// Master Receipt Card (`20278:86`): the Details Card with two half-circle
/// notches on the cut line for payment summaries.
class ReceiptCard extends StatelessWidget {
  const ReceiptCard({
    super.key,
    required this.elementId,
    required this.rows,
    this.surface = DetailsCardSurface.base,
    this.footerLabel,
    this.footerPrices = const [],
    this.orLabel,
    this.runtimeLocator,
  }) : assert(rows.length <= 6, 'Master Receipt Card has at most 6 rows'),
       assert(
         footerPrices.length < 2 || orLabel != null,
         'Several footer prices need the localized "or" separator',
       );

  final String elementId;
  final List<DetailsCardRow> rows;
  final DetailsCardSurface surface;
  final String? footerLabel, orLabel;
  final List<Widget> footerPrices;
  final UiRuntimeLocator? runtimeLocator;

  @override
  Widget build(BuildContext context) => _CardBody(
    elementId: elementId,
    rows: rows,
    surface: surface,
    footerLabel: footerLabel,
    footerPrices: footerPrices,
    orLabel: orLabel,
    runtimeLocator: runtimeLocator,
    receipt: true,
  );
}

class _CardBody extends StatelessWidget {
  const _CardBody({
    required this.elementId,
    required this.rows,
    required this.surface,
    required this.footerLabel,
    required this.footerPrices,
    required this.orLabel,
    required this.runtimeLocator,
    required this.receipt,
  });

  final String elementId;
  final List<DetailsCardRow> rows;
  final DetailsCardSurface surface;
  final String? footerLabel, orLabel;
  final List<Widget> footerPrices;
  final UiRuntimeLocator? runtimeLocator;
  final bool receipt;

  @override
  Widget build(BuildContext context) {
    final persian = AppLocaleProfile.of(context).usesArabicScript;
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final family = BundledTypography.family(persian: persian);
    TextStyle text(
      double size,
      FontWeight weight,
      Color color, {
      required double line,
      required double tracking,
    }) => BundledTypography.resolve(
      TextStyle(
        fontFamily: family,
        fontFamilyFallback: BundledTypography.fallbackFor(persian: persian),
        fontSize: size,
        fontWeight: weight,
        height: line / size,
        letterSpacing: tracking,
        color: color,
        decoration: TextDecoration.none,
      ),
    );
    final labelStyle = text(
      DetailsCardTokens.labelSize,
      FontWeight.w500,
      roles.color('On Surface/Variant'),
      line: DetailsCardTokens.labelLine(persian: persian),
      tracking: DetailsCardTokens.labelTracking(persian: persian),
    );
    final tracking = DetailsCardTokens.valueTracking(persian: persian);
    final valueStyle = text(
      DetailsCardTokens.valueFont(persian: persian),
      FontWeight.w600,
      roles.color('On Surface/Emphasis'),
      line: DetailsCardTokens.valueLine,
      tracking: 0,
    );
    final noteStyle = text(
      DetailsCardTokens.noteSize,
      FontWeight.w600,
      roles.color('On Surface/Emphasis'),
      line: DetailsCardTokens.valueLine,
      tracking: tracking,
    );
    final unitStyle = text(
      DetailsCardTokens.unitSize,
      FontWeight.w500,
      roles.color('On Surface/Base'),
      line: DetailsCardTokens.valueLine,
      tracking: tracking,
    );
    final mutedStyle = text(
      DetailsCardTokens.unitSize,
      FontWeight.w400,
      roles.color('On Surface/Muted'),
      line: DetailsCardTokens.valueLine,
      tracking: tracking,
    );
    final bright = surface == DetailsCardSurface.bright;
    final cardColor = roles.color(
      bright ? 'Surface Container/High' : 'Surface Container/Base',
    );
    // Notch fill is the background behind the card (Master description).
    final notchColor = roles.color(
      bright ? 'Surface Container/Base' : 'Surface/Base',
    );
    final cut = roles.color('Outline/Base');

    Widget row(DetailsCardRow r) => Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(r.label, key: const ValueKey('details-label'), style: labelStyle),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: DetailsCardTokens.valueInline,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: DetailsCardTokens.valueUnitGap,
            children: [
              Text(
                r.value,
                key: const ValueKey('details-value'),
                textDirection: TextDirection.ltr,
                style: valueStyle,
              ),
              if (r.note case final note?) ...[
                const SizedBox(width: DetailsCardTokens.valueNoteGap - 2),
                Text('·', style: noteStyle),
                const SizedBox(width: DetailsCardTokens.valueNoteGap - 2),
                Text(
                  note,
                  key: const ValueKey('details-note'),
                  style: noteStyle,
                ),
              ],
              if (r.unit case final unit?)
                Text(
                  unit,
                  key: const ValueKey('details-unit'),
                  style: unitStyle,
                ),
            ],
          ),
        ),
      ],
    );

    final prices = <Widget>[
      for (final (i, p) in footerPrices.indexed) ...[
        if (i > 0) Text(orLabel!, style: mutedStyle),
        p,
      ],
    ];
    final hasFooter = footerLabel != null || prices.isNotEmpty;
    final footer = Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: DetailsCardTokens.footerInline,
      ),
      // Master footer is w-full with justify-between: label at start, prices
      // at end (D-449). A hugging Wrap centred both in the card column.
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: double.infinity,
          minHeight: receipt
              ? DetailsCardTokens.receiptFooterHeight(persian: persian)
              : 0,
        ),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: DetailsCardTokens.footerRunSpacing,
          children: [
            if (footerLabel != null)
              Text(
                footerLabel!,
                key: const ValueKey('details-footer-label'),
                style: labelStyle,
              ),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: DetailsCardTokens.priceGap,
              children: prices,
            ),
          ],
        ),
      ),
    );
    final cutLine = SizedBox(
      key: const ValueKey('details-cut-line'),
      height: 0, // Master cut line is h-0; the stroke overflows it.
      width: double.infinity,
      child: CustomPaint(painter: _DashPainter(cut)),
    );

    final column = Column(
      mainAxisSize: MainAxisSize.min,
      spacing: DetailsCardTokens.gap,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.all(
            DetailsCardTokens.rowsPadding,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: DetailsCardTokens.gap,
            children: [for (final r in rows) row(r)],
          ),
        ),
        if (hasFooter) ...[
          if (receipt)
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: DetailsCardTokens.valueInline,
                  ),
                  child: cutLine,
                ),
                PositionedDirectional(
                  start: -DetailsCardTokens.notchOffset,
                  child: _Notch(color: notchColor),
                ),
                PositionedDirectional(
                  end: -DetailsCardTokens.notchOffset,
                  child: _Notch(color: notchColor),
                ),
              ],
            )
          else
            cutLine,
          footer,
        ],
      ],
    );

    final persianTag = persian ? 'FA' : 'EN';
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: receipt ? 'receipt.card' : 'details.card',
      structureRef: receipt ? 'receipt.card' : 'details.card',
      fileKey: DesignSource.masterFileKey,
      variantId: _variantId(receipt, bright, persian),
      componentSetId: receipt ? '20278:86' : '20207:2683',
      rawSetName: receipt ? 'Receipt Card' : 'Details Card',
      rawVariantName:
          'Surface=${bright ? 'Bright' : 'Base'}, Language=$persianTag',
      variants: {'surface': surface.name},
      resolved: const {},
      declared: const {},
      child: Semantics(
        container: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: const BorderRadius.all(
              Radius.circular(DetailsCardTokens.radius),
            ),
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.all(
              Radius.circular(DetailsCardTokens.radius),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(
                DetailsCardTokens.padding,
              ),
              child: column,
            ),
          ),
        ),
      ),
    );
  }

  static String _variantId(bool receipt, bool bright, bool persian) {
    final ids = receipt
        ? (
            base: ('20278:87', '21058:72962'),
            bright: ('20278:175', '21058:73056'),
          )
        : (
            base: ('20207:2600', '21056:56'),
            bright: ('20207:2623', '21056:144'),
          );
    final pair = bright ? ids.bright : ids.base;
    return persian ? pair.$2 : pair.$1;
  }
}

class _Notch extends StatelessWidget {
  const _Notch({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    child: const SizedBox.square(dimension: DetailsCardTokens.notch),
  );
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = DetailsCardTokens.cutThickness;
    // The stroke sits above the h-0 line (Master inset -1.5 top).
    const y = -DetailsCardTokens.cutThickness / 2;
    var x = DetailsCardTokens.dashPhase - DetailsCardTokens.dash;
    while (x < size.width) {
      final start = x.clamp(0, size.width).toDouble();
      final end = (x + DetailsCardTokens.dash).clamp(0, size.width).toDouble();
      if (end > start) {
        canvas.drawLine(Offset(start, y), Offset(end, y), paint);
      }
      x += DetailsCardTokens.dash + DetailsCardTokens.dashGap;
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}
