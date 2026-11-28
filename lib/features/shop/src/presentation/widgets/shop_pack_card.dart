import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_identity.dart';
import 'shop_marks.dart';
import 'shop_pack_divider.dart';
import 'shop_money_icon.dart';
import 'shop_artwork_image.dart';

/// The two published pack components share one widget (D-163, D-164).
enum ShopPackKind { coin, data }

enum ShopCoinCardPresentation { stacked, inline }

/// Coin pack or data pack. Callers pass display-ready amounts and the artwork.
class ShopPackCard extends StatelessWidget {
  const ShopPackCard.coin({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required this.valueLabel,
    required this.detailLabel,
    required this.pointsAmount,
    required this.pointsUnit,
    required this.cashAmount,
    required String this.cashUnit,
    this.tokenLabel,
    required this.coinText,
    this.image,
    this.imageRetryLabel,
    this.pointsIcon = const AssetAppIcon(AppIconId.crown, decorative: true),
    this.cashIcon = const AssetAppIcon(AppIconId.pokerChip, decorative: true),
    this.valueCaption,
    this.priceCaption,
    this.showCta = false,
    this.ctaLabel,
    this.onCta,
    this.onPressed,
    this.presentation = ShopCoinCardPresentation.stacked,
  }) : kind = ShopPackKind.coin,
       icon = null,
       dataText = null,
       previousPoints = null,
       claimable = false,
       inProgress = false,
       progress = null,
       progressLabel = null,
       assert(!showCta || (ctaLabel != null && ctaLabel.length > 0));

  const ShopPackCard.data({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required this.valueLabel,
    required this.detailLabel,
    required this.pointsAmount,
    required this.pointsUnit,
    this.icon,
    this.previousPoints,
    this.dataText,
    this.pointsIcon = const AssetAppIcon(AppIconId.crown, decorative: true),
    this.valueCaption,
    this.priceCaption,
    this.showCta = false,
    this.ctaLabel,
    this.onCta,
    this.claimable = false,
    this.inProgress = false,
    this.progress,
    this.progressLabel,
    this.onPressed,
    this.cashAmount,
    this.cashUnit,
    this.cashIcon = const AssetAppIcon(AppIconId.pokerChip, decorative: true),
  }) : kind = ShopPackKind.data,
       presentation = ShopCoinCardPresentation.stacked,
       tokenLabel = null,
       coinText = null,
       image = null,
       imageRetryLabel = null,
       assert(!inProgress || progress != null),
       assert(!(inProgress && showCta)),
       assert(!showCta || (ctaLabel != null && ctaLabel.length > 0));

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final ShopPackKind kind;
  final String valueLabel;
  final String detailLabel;
  final String pointsAmount;
  final String pointsUnit;
  final String? cashAmount;
  final String? cashUnit;
  final String? tokenLabel;
  final ShopCoinCardText? coinText;
  final ShopDataCardText? dataText;
  final String? previousPoints;
  final String? valueCaption;
  final String? priceCaption;
  final ImageProvider? image;
  final String? imageRetryLabel;
  final AppIcon? icon;
  final AppIcon pointsIcon;
  final AppIcon? cashIcon;
  final bool showCta;
  final String? ctaLabel;
  final VoidCallback? onCta;

  /// Tap on the card body. The buy button keeps [onCta].
  final VoidCallback? onPressed;
  final bool claimable;
  final bool inProgress;
  final ShopCoinCardPresentation presentation;
  final double? progress;
  final String? progressLabel;

  @override
  Widget build(BuildContext context) {
    final width = kind == ShopPackKind.coin
        ? presentation == ShopCoinCardPresentation.inline
              ? ShopMetrics.coinInlineWidth
              : ShopMetrics.coinCardWidth
        : ShopMetrics.dataCardWidth;
    final card = DecoratedBox(
      decoration: shopSurface(context, radius: ShopMetrics.radiusMd),
      child: kind == ShopPackKind.coin
          ? _CoinPackContents(card: this)
          : ClipRRect(
              borderRadius: BorderRadiusDirectional.all(
                Radius.circular(ShopMetrics.radiusMd),
              ),
              child: _DataPackContents(card: this),
            ),
    );
    return ShopFrame(
      elementId: elementId,
      runtimeLocator: runtimeLocator,
      componentId: 'shop.pack-card',
      rawSetName: 'Pack Card',
      rawVariantName: kind.name,
      fileKey: presentation == ShopCoinCardPresentation.inline
          ? shopRevisionFileKey
          : shopFileKey,
      variantId: kind == ShopPackKind.coin
          ? presentation == ShopCoinCardPresentation.inline
                ? '19200:25547'
                : '106:25208'
          : '106:25222',
      variants: {
        'kind': kind.name,
        'presentation': presentation.name,
        'cta': showCta.toString(),
        'claimable': claimable.toString(),
        'inProgress': inProgress.toString(),
      },
      declared: {'value': valueLabel},
      child: onPressed == null
          ? SizedBox(width: width, child: card)
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onPressed,
              child: SizedBox(width: width, child: card),
            ),
    );
  }
}

/// Display-ready numeric runs. No numeric parsing or localization in the card.
class ShopCoinCardText {
  const ShopCoinCardText({
    required this.amount,
    required this.unit,
    required this.bonus,
    required this.bonusUnit,
    required this.plus,
    this.tokenAmount,
    this.tokenUnit,
  });
  final String amount, unit, bonus, bonusUnit, plus;
  final String? tokenAmount, tokenUnit;
}

class _CoinPackContents extends StatelessWidget {
  const _CoinPackContents({required this.card});
  final ShopPackCard card;
  @override
  Widget build(BuildContext context) {
    final copy = card.coinText!;
    return ClipRRect(
      borderRadius: BorderRadiusDirectional.all(
        Radius.circular(ShopMetrics.radiusMd),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CoinArt(
            inline: card.presentation == ShopCoinCardPresentation.inline,
            image: card.image,
            copy: copy,
            tokenLabel: card.tokenLabel,
            retryLabel: card.imageRetryLabel,
          ),
          Padding(
            padding: EdgeInsetsDirectional.all(ShopMetrics.coinInfoPad),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (card.valueCaption != null) _Caption(card.valueCaption!),
                    if (card.presentation == ShopCoinCardPresentation.inline)
                      _InlineCoinValue(
                        copy: copy,
                        label:
                            '${copy.amount} ${copy.unit} ${copy.plus} ${copy.bonus} ${copy.bonusUnit}',
                      )
                    else ...[
                      _CoinValue(
                        label: card.valueLabel,
                        amount: copy.amount,
                        unit: copy.unit,
                        large: true,
                      ),
                      _SourceRow(
                        minHeight: ShopMetrics.coinBonusRow,
                        child: Text(
                          copy.plus,
                          style: ShopText.body.copyWith(
                            color: ShopRoles.variant.resolve(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      _CoinValue(
                        label: card.detailLabel,
                        amount: copy.bonus,
                        unit: copy.bonusUnit,
                      ),
                    ],
                  ],
                ),
                SizedBox(height: ShopMetrics.gapXl),
                _CoinDivider(
                  inline: card.presentation == ShopCoinCardPresentation.inline,
                ),
                SizedBox(height: ShopMetrics.gapXl),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (card.priceCaption != null) _Caption(card.priceCaption!),
                    _CoinPrice(
                      icon: card.pointsIcon,
                      amount: card.pointsAmount,
                      unit: card.pointsUnit,
                      inline:
                          card.presentation == ShopCoinCardPresentation.inline,
                    ),
                    _CoinPrice(
                      icon: card.cashIcon!,
                      amount: card.cashAmount!,
                      unit: card.cashUnit!,
                      inline:
                          card.presentation == ShopCoinCardPresentation.inline,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (card.showCta)
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: ShopMetrics.padSm,
                end: ShopMetrics.padSm,
                bottom: ShopMetrics.padSm,
              ),
              child: ShopGradientButton(
                label: card.ctaLabel!,
                onPressed: card.onCta,
                gradient: ShopGradient.coin,
                size: ShopGradientButtonSize.compact,
              ),
            ),
        ],
      ),
    );
  }
}

class _InlineCoinValue extends StatelessWidget {
  const _InlineCoinValue({required this.copy, required this.label});
  final ShopCoinCardText copy;
  final String label;
  @override
  Widget build(BuildContext context) {
    final unitStyle = shopText(context, ShopText.body, muted: true);
    final text = TextSpan(
      children: [
        TextSpan(
          text: copy.amount,
          style: shopText(context, ShopText.packNumber),
        ),
        TextSpan(text: ' ${copy.unit}', style: unitStyle),
        TextSpan(
          text: ' ${copy.plus} ',
          style: ShopText.numberMedium.copyWith(
            color: ShopRoles.variant.resolve(context),
          ),
        ),
        TextSpan(
          text: copy.bonus,
          style: shopText(context, ShopText.numberMedium),
        ),
        TextSpan(text: ' ${copy.bonusUnit}', style: unitStyle),
      ],
    );
    return Semantics(
      label: label,
      child: ExcludeSemantics(child: _FittedPackLine(text: text)),
    );
  }
}

// D-217: keep the row height while fitting long amounts to the column.
class _FittedPackLine extends StatelessWidget {
  const _FittedPackLine({required this.text});

  final TextSpan text;

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final locale = Localizations.maybeLocaleOf(context);
    final painter = TextPainter(
      text: text,
      textDirection: direction,
      textScaler: textScaler,
      locale: locale,
      maxLines: 1,
    )..layout();
    final lineHeight = painter.height;
    painter.dispose();
    return SizedBox(
      height: lineHeight,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: RichText(
          text: text,
          textDirection: direction,
          textScaler: textScaler,
          locale: locale,
          maxLines: 1,
          softWrap: false,
        ),
      ),
    );
  }
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({required this.minHeight, required this.child});
  final double minHeight;
  final Widget child;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: minHeight),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: child,
    ),
  );
}

class _Caption extends StatelessWidget {
  const _Caption(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => _SourceRow(
    minHeight: ShopMetrics.coinCaptionRow,
    child: Text(
      label,
      style: ShopText.packCaption.copyWith(
        color: ShopRoles.onSurfaceMuted.resolve(context),
      ),
    ),
  );
}

class _CoinValue extends StatelessWidget {
  const _CoinValue({
    required this.label,
    required this.amount,
    required this.unit,
    this.large = false,
  });
  final String label, amount, unit;
  final bool large;
  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: ExcludeSemantics(
      child: _SourceRow(
        minHeight: large ? ShopMetrics.coinValueRow : ShopMetrics.coinBonusRow,
        child: Wrap(
          spacing: ShopMetrics.coinUnitGap,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              amount,
              style: shopText(
                context,
                large ? ShopText.packNumber : ShopText.numberMedium,
              ),
            ),
            Text(unit, style: shopText(context, ShopText.body, muted: true)),
          ],
        ),
      ),
    ),
  );
}

class _CoinPrice extends StatelessWidget {
  const _CoinPrice({
    required this.icon,
    required this.amount,
    required this.unit,
    this.inline = false,
  });
  final AppIcon icon;
  final String amount, unit;
  final bool inline;
  @override
  Widget build(BuildContext context) => _SourceRow(
    minHeight: ShopMetrics.coinPriceRow,
    child: Row(
      children: [
        SizedBox.square(dimension: ShopMetrics.notch, child: icon),
        SizedBox(width: ShopMetrics.gapXs),
        Expanded(
          child: inline
              ? _FittedPackLine(
                  text: TextSpan(
                    text: amount,
                    style: shopText(context, ShopText.numberMedium),
                    children: [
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
                )
              : _CoinPriceRuns(
                  children: [
                    Text(
                      amount,
                      style: shopText(context, ShopText.numberMedium),
                    ),
                    Text(
                      unit,
                      style: shopText(
                        context,
                        ShopText.bodyRegular,
                        muted: true,
                      ),
                    ),
                  ],
                ),
        ),
      ],
    ),
  );
}

/// Keep the amount and unit inside the information inset at every text scale.
class _CoinPriceRuns extends StatelessWidget {
  const _CoinPriceRuns({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final runs = Wrap(
      spacing: ShopMetrics.coinUnitGap,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );
    if (MediaQuery.textScalerOf(context).scale(1) > 1) return runs;
    // The source uses the trailing information inset for compact cash units.
    // Bound that allowance to the card edge; never allow unbounded overflow.
    return LayoutBuilder(
      builder: (context, constraints) => OverflowBox(
        minWidth: 0,
        maxWidth: constraints.maxWidth + ShopMetrics.padXl,
        alignment: AlignmentDirectional.centerStart,
        fit: OverflowBoxFit.deferToChild,
        child: runs,
      ),
    );
  }
}

class _CoinArt extends StatelessWidget {
  const _CoinArt({
    this.inline = false,
    required this.image,
    required this.copy,
    required this.tokenLabel,
    this.retryLabel,
  });
  final ImageProvider? image;
  final bool inline;
  final ShopCoinCardText copy;
  final String? tokenLabel;
  final String? retryLabel;
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: ShopRoles.surfaceHigh.resolve(context),
    child: SizedBox(
      height: inline
          ? ShopMetrics.coinInlineArtHeight
          : ShopMetrics.coinArtHeight,
      child: Stack(
        children: [
          Center(
            child: SizedBox.square(
              dimension: inline
                  ? ShopMetrics.coinInlineArtSize
                  : ShopMetrics.coinArtSize,
              child: image == null
                  ? null
                  : ShopArtworkImage(
                      image: image!,
                      fit: BoxFit.contain,
                      retryLabel: retryLabel,
                    ),
            ),
          ),
          if (copy.tokenAmount != null && copy.tokenUnit != null)
            PositionedDirectional(
              top: ShopMetrics.gapXs,
              end: ShopMetrics.gapXs,
              child: Semantics(
                label: tokenLabel,
                child: ExcludeSemantics(
                  child: ClipRRect(
                    borderRadius: BorderRadiusDirectional.all(
                      Radius.circular(ShopMetrics.radiusSm),
                    ),
                    child: BackdropFilter(
                      filter: ui.ImageFilter.blur(
                        sigmaX: ShopMetrics.coinRewardBlur,
                        sigmaY: ShopMetrics.coinRewardBlur,
                      ),
                      child: ColoredBox(
                        color: ShopRoles.ink
                            .resolve(context)
                            .withValues(alpha: ShopMetrics.coinRewardAlpha),
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(
                            start: ShopMetrics.gapXs,
                            end: ShopMetrics.padSm,
                          ),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: ShopMetrics.coinRewardHeight,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox.square(
                                  dimension: ShopMetrics.notch,
                                  child: ShopMoneyIcon(
                                    ShopCurrency.token,
                                    presentation: ShopMoneyPresentation.reward,
                                  ),
                                ),
                                SizedBox(width: ShopMetrics.gapXs),
                                Text(
                                  copy.tokenAmount!,
                                  style: shopText(
                                    context,
                                    ShopText.packRewardNumber,
                                  ),
                                ),
                                SizedBox(width: ShopMetrics.coinUnitGap),
                                Text(
                                  copy.tokenUnit!,
                                  style: shopText(
                                    context,
                                    ShopText.body,
                                    muted: true,
                                  ).copyWith(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _CoinDivider extends StatelessWidget {
  const _CoinDivider({this.inline = false});
  final bool inline;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 0,
    width: double.infinity,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        PositionedDirectional(
          start: ShopMetrics.coinUnitGap,
          end: ShopMetrics.coinUnitGap,
          top: -ShopMetrics.strokeSelected / 2,
          child: SvgPicture.asset(
            inline
                ? 'assets/images/shop/figma/pack_divider_inline.svg'
                : 'assets/images/shop/figma/pack_divider.svg',
            height: ShopMetrics.strokeSelected,
            fit: BoxFit.fill,
            colorFilter: inline
                ? null
                : ColorFilter.mode(
                    ShopRoles.outline.resolve(context),
                    BlendMode.srcIn,
                  ),
            excludeFromSemantics: true,
          ),
        ),
        for (final start in [true, false])
          PositionedDirectional(
            start: start ? -ShopMetrics.coinDividerNotchInset : null,
            end: start ? null : -ShopMetrics.coinDividerNotchInset,
            top: -ShopMetrics.coinNotch / 2,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: ShopRoles.canvas.resolve(context),
                shape: BoxShape.circle,
              ),
              child: const SizedBox.square(dimension: ShopMetrics.coinNotch),
            ),
          ),
      ],
    ),
  );
}

/// Display-ready runs; no text or number parsing inside the renderer.
class ShopDataCardText {
  const ShopDataCardText({
    required this.amount,
    required this.unit,
    required this.days,
    required this.durationUnit,
  });
  final String amount, unit, days, durationUnit;
}

class _DataPackContents extends StatelessWidget {
  const _DataPackContents({required this.card});
  final ShopPackCard card;
  @override
  Widget build(BuildContext context) {
    final copy = card.dataText;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ColoredBox(
          color: ShopRoles.surfaceHigh.resolve(context),
          child: SizedBox(
            height: ShopMetrics.dataImageHeight,
            child: Center(
              child: SizedBox.square(
                dimension: ShopMetrics.dataIconSize,
                child: card.icon,
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsetsDirectional.all(ShopMetrics.dataInfoInset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: ShopMetrics.dataTextInset,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (card.valueCaption != null)
                      Text(
                        card.valueCaption!,
                        style: ShopText.packCaption.copyWith(
                          color: ShopRoles.onSurfaceMuted.resolve(context),
                        ),
                      ),
                    Semantics(
                      label: card.valueLabel,
                      child: ExcludeSemantics(
                        child: Text.rich(
                          TextSpan(
                            text: copy?.amount ?? card.valueLabel,
                            style: shopText(context, ShopText.bodyStrong),
                            children: copy == null
                                ? null
                                : [
                                    TextSpan(
                                      text: ' ${copy.unit}',
                                      style: ShopText.body.copyWith(
                                        color: ShopRoles.onSurface.resolve(
                                          context,
                                        ),
                                      ),
                                    ),
                                  ],
                          ),
                        ),
                      ),
                    ),
                    Semantics(
                      label: card.detailLabel,
                      child: ExcludeSemantics(
                        child: Text.rich(
                          TextSpan(
                            text: copy?.days ?? card.detailLabel,
                            style: ShopText.packRewardNumber.copyWith(
                              color: ShopRoles.onSurfaceMuted.resolve(context),
                            ),
                            children: copy == null
                                ? null
                                : [
                                    TextSpan(
                                      text: ' ${copy.durationUnit}',
                                      style: ShopText.dataDuration.copyWith(
                                        color: ShopRoles.onSurfaceMuted.resolve(
                                          context,
                                        ),
                                      ),
                                    ),
                                  ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: ShopMetrics.gapXl),
              const ShopPackDivider(),
              SizedBox(height: ShopMetrics.gapXl),
              Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: ShopMetrics.dataTextInset,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (card.priceCaption != null)
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: ShopMetrics.prizeCaptionRow,
                        ),
                        child: Text(
                          card.priceCaption!,
                          style: ShopText.packCaption.copyWith(
                            color: ShopRoles.onSurfaceMuted.resolve(context),
                          ),
                        ),
                      ),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: ShopMetrics.dataPriceHeight,
                      ),
                      child: Row(
                        children: [
                          SizedBox.square(
                            dimension: ShopMetrics.prizePriceIcon,
                            child: card.pointsIcon,
                          ),
                          SizedBox(width: ShopMetrics.gapXs),
                          Flexible(
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  if (card.previousPoints != null) ...[
                                    TextSpan(
                                      text: card.previousPoints!,
                                      style: shopText(
                                        context,
                                        ShopText.numberMedium,
                                      ),
                                    ),
                                    TextSpan(
                                      text: ' / ',
                                      style: ShopText.bodyRegular.copyWith(
                                        color: ShopRoles.variant.resolve(
                                          context,
                                        ),
                                      ),
                                    ),
                                  ],
                                  TextSpan(
                                    text: card.pointsAmount,
                                    style: ShopText.numberMedium.copyWith(
                                      color: ShopRoles.onSurface.resolve(
                                        context,
                                      ),
                                    ),
                                  ),
                                  TextSpan(
                                    text: ' ${card.pointsUnit}',
                                    style: ShopText.bodyRegular.copyWith(
                                      color: ShopRoles.variant.resolve(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (card.cashAmount != null && card.cashUnit != null)
                      _CoinPrice(
                        icon: card.cashIcon!,
                        amount: card.cashAmount!,
                        unit: card.cashUnit!,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (card.showCta || card.inProgress)
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              ShopMetrics.padSm,
              0,
              ShopMetrics.padSm,
              ShopMetrics.padSm,
            ),
            child: card.inProgress
                ? _DataProgress(
                    value: card.progress!,
                    label: card.progressLabel,
                  )
                : ShopGradientButton(
                    label: card.ctaLabel!,
                    onPressed: card.onCta,
                    gradient: ShopGradient.data,
                    size: ShopGradientButtonSize.compact,
                  ),
          ),
      ],
    );
  }
}

class _DataProgress extends StatelessWidget {
  const _DataProgress({required this.value, this.label});
  final double value;
  final String? label;
  @override
  Widget build(BuildContext context) => Semantics(
    value: label,
    child: SizedBox(
      height: ShopMetrics.coinCompactCtaHeight,
      child: ClipRRect(
        borderRadius: BorderRadiusDirectional.all(
          Radius.circular(ShopMetrics.gapLg),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: ColoredBox(color: ShopRoles.surfaceHigh.resolve(context)),
            ),
            Positioned.fill(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: FractionallySizedBox(
                  // D-182 / E-129: represent server progress, not sample padding.
                  widthFactor: value.clamp(0, 1),
                  child: Opacity(
                    opacity: ShopMetrics.dataProgressAlpha,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadiusDirectional.all(
                          Radius.circular(ShopMetrics.gapLg),
                        ),
                        gradient: shopLinearGradient(
                          context,
                          ShopGradient.data,
                        ),
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
            ),
            if (label != null)
              PositionedDirectional(
                end: ShopMetrics.gapXs,
                top:
                    (ShopMetrics.coinCompactCtaHeight -
                        ShopText.bodyStrong.fontSize! *
                            ShopText.bodyStrong.height! -
                        ShopMetrics.dataProgressLabelPadVertical * 2) /
                    2,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: ShopRoles.canvas
                        .resolve(context)
                        .withValues(alpha: ShopMetrics.dataProgressAlpha),
                    borderRadius: BorderRadiusDirectional.all(
                      Radius.circular(ShopMetrics.dataProgressLabelRadius),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: ShopMetrics.padSm,
                      vertical: ShopMetrics.dataProgressLabelPadVertical,
                    ),
                    child: Text(
                      label!,
                      style: shopText(context, ShopText.bodyStrong),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
