/// Result of a shop checkout. The screen owns the receipt words.
class ShopCheckoutResult {
  const ShopCheckoutResult({
    required this.succeeded,
    required this.orderId,
    this.subtotal,
    this.tax,
    this.total,
    this.date,
  });

  final bool succeeded;
  final String orderId;
  final int? subtotal, tax, total;
  final DateTime? date;
}

class ShopDiscountQuote {
  const ShopDiscountQuote({
    required this.accepted,
    required this.points,
    required this.cash,
  });
  final bool accepted;
  final int points, cash;
}

class ShopBillChallenge {
  const ShopBillChallenge({required this.id, required this.resendAfter});
  final String id;
  final int resendAfter;
}
