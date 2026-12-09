import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:mygame_p2e/shared/widgets/cash_currency_glyph.dart';
import 'package:p2e_design_system/design_system.dart';

import 'mission_header_artwork.dart';
import 'mission_panel.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Shared source receipt for task sheets and survey outcomes.
enum MissionReceiptSurface { base, high }

class MissionReceipt extends StatelessWidget {
  const MissionReceipt({
    super.key,
    required this.rows,
    required this.reward,
    required this.rewardLabel,
    this.surface = MissionReceiptSurface.base,
    this.cashReward,
  });
  final List<({String label, String value})> rows;
  final String reward, rewardLabel;
  final MissionReceiptSurface surface;
  final String? cashReward;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final cash = cashReward;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: roles.color(
          surface == MissionReceiptSurface.high
              ? 'Surface Container/High'
              : 'Surface Container/Base',
        ),
        borderRadius: BorderRadiusDirectional.circular(
          MissionMetrics.panelRadius,
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.all(MissionMetrics.cardRadius),
            child: Column(
              children: [
                for (final (index, row) in rows.indexed) ...[
                  if (index > 0)
                    const SizedBox(height: MissionMetrics.receiptRowGap),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          row.label,
                          style: ShopText.inventoryCaption.copyWith(
                            color: roles.color('On Surface/Variant'),
                          ),
                        ),
                      ),
                      const SizedBox(width: MissionMetrics.gap),
                      Flexible(
                        child: Align(
                          alignment: AlignmentDirectional.topEnd,
                          child: _ReceiptValue(row.value),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              CustomPaint(
                size: const Size(double.infinity, 0),
                painter: _ReceiptRule(roles.color('Surface Container/Highest')),
              ),
              // PHYSICAL: symmetric tear notches belong to both paper edges.
              for (final end in [false, true])
                Positioned(
                  top: -MissionMetrics.ticketNotch,
                  left: end ? null : -MissionMetrics.ticketNotch,
                  right: end ? -MissionMetrics.ticketNotch : null,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: roles.color('Surface/Base'),
                      shape: BoxShape.circle,
                    ),
                    child: const SizedBox.square(
                      dimension: MissionMetrics.ticketNotch * 2,
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: MissionMetrics.cardRadius,
              vertical: MissionMetrics.receiptFooterVertical,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: MissionMetrics.receiptFooterHeight,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      rewardLabel,
                      style: ShopText.inventoryCaption.copyWith(
                        color: roles.color('On Surface/Variant'),
                      ),
                    ),
                  ),
                  const SizedBox(width: MissionMetrics.gap),
                  Flexible(
                    flex: cash == null ? 1 : 2,
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: cash != null
                          ? _CampaignReward(points: reward, cash: cash)
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox.square(
                                  dimension: MissionMetrics.rewardIcon,
                                  child: MissionRewardArtwork(token: false),
                                ),
                                const SizedBox(
                                  width: MissionMetrics.rewardPadding,
                                ),
                                Flexible(child: _ReceiptValue(reward)),
                              ],
                            ),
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
}

class _CampaignReward extends StatelessWidget {
  const _CampaignReward({required this.points, required this.cash});

  final String points;
  final String cash;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: MissionMetrics.innerGap,
      runSpacing: MissionMetrics.rewardPadding,
      children: [
        MissionRewardRow(points: points),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: MissionMetrics.rewardIcon,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: ShopPaints.badgeMint.resolve(context),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: FractionallySizedBox(
                    widthFactor: ShopMetrics.coinPriceGlyph / ShopMetrics.notch,
                    heightFactor:
                        ShopMetrics.coinPriceGlyph / ShopMetrics.notch,
                    child: CashCurrencyGlyph(),
                  ),
                ),
              ),
            ),
            const SizedBox(width: MissionMetrics.rewardPadding),
            Flexible(child: _ReceiptValue(cash)),
          ],
        ),
      ],
    );
  }
}

/// Keep the source numeric emphasis and regular unit without parsing amounts.
class _ReceiptValue extends StatelessWidget {
  const _ReceiptValue(this.value);
  final String value;
  @override
  Widget build(BuildContext context) {
    final match = RegExp(
      r'^(.*[0-9\u0660-\u0669\u06f0-\u06f9])\s+([^0-9\u0660-\u0669\u06f0-\u06f9\s]+)$',
    ).firstMatch(value);
    return Text.rich(
      TextSpan(
        style: ShopText.bodyStrong,
        children: match == null
            ? [TextSpan(text: value)]
            : [
                TextSpan(text: match.group(1)),
                TextSpan(text: ' ${match.group(2)}', style: ShopText.body),
              ],
      ),
      textAlign: TextAlign.end,
    );
  }
}

class _ReceiptRule extends CustomPainter {
  _ReceiptRule(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = MissionMetrics.choiceStroke;
    for (double x = 0; x < size.width; x += MissionMetrics.gap) {
      canvas.drawLine(
        Offset(x, 0),
        Offset((x + MissionMetrics.ticketNotch).clamp(0, size.width), 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_ReceiptRule oldDelegate) => color != oldDelegate.color;
}
