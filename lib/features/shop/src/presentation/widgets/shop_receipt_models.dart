/// Display-ready slip. The screen owns the words and the numbers.
class ShopReceiptSlip {
  const ShopReceiptSlip({
    required this.succeeded,
    required this.points,
    required this.emphasis,
    required this.kind,
    required this.priceLabel,
    required this.price,
    required this.unit,
    required this.reward,
    required this.rewardUnit,
    required this.headline,
    required this.detail,
    required this.bonus,
    required this.subtotal,
    required this.tax,
    required this.total,
    required this.orderId,
    required this.methodValue,
    required this.date,
    required this.status,
    this.durationLabel = '',
    this.duration = '',
    this.track = ShopReceiptTrack.coinCheckout,
  });

  final bool succeeded;

  /// Points tender uses the crown disc. Cash uses the mint chip.
  final bool points;
  final String emphasis;
  final String kind;
  final String priceLabel;
  final String price;
  final String unit;
  final String reward;
  final String rewardUnit;
  final String headline;
  final String detail;

  /// Empty hides the bonus line on the slip.
  final String bonus;
  final String subtotal;
  final String tax;
  final String total;
  final String orderId;
  final String methodValue;
  final String date;
  final String status;

  /// Empty hides the duration row. Internet receipts print the selected days.
  final String durationLabel;
  final String duration;

  /// Which Figma printer family this slip belongs to (D-173).
  final ShopReceiptTrack track;
}

/// Checkout printers vs History printers. Fail uses the fail frame, not success.
enum ShopReceiptTrack { coinCheckout, packCheckout, historyGoods, historyCoins }

/// Shared receipt words. One machine serves every purchase (D-168).
class ShopReceiptCopy {
  const ShopReceiptCopy({
    required this.buy,
    required this.processing,
    required this.printing,
    required this.complete,
    required this.failed,
    required this.brand,
    required this.title,
    required this.subtotal,
    required this.tax,
    required this.total,
    required this.order,
    required this.method,
    required this.date,
    required this.status,
    required this.save,
    required this.close,
    this.exportError,
  });

  final String buy;
  final String processing;
  final String printing;
  final String complete;
  final String failed;
  final String brand;
  final String title;
  final String subtotal;
  final String tax;
  final String total;
  final String order;
  final String method;
  final String date;
  final String status;
  final String save;
  final String close;
  final String? exportError;
}
