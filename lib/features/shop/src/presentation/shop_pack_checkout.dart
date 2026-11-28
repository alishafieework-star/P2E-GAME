import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/shared/platform/receipt_export.dart';
import 'package:flutter/widgets.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/formatting/numbers.dart';
import 'package:mygame_p2e/shared/formatting/dates.dart';

import '../domain/shop_repository.dart';
import '../domain/shop_checkout.dart';
import 'shop_catalog.dart';
import 'widgets/shop_receipt_machine.dart';
import 'widgets/shop_redeem_sheet.dart';

/// Shared Redeem sheet then checkout for a points-only data pack (D-173).
Future<void> redeemShopPack({
  required BuildContext context,
  required ShopRepository shop,
  required AppLocalizations strings,
  required String language,
  required String sku,
  required String title,
  required int days,
  required int points,
  required String emphasis,
  required String kind,
}) async {
  String count(int value) => formatCount(value, languageCode: language);
  final duration = strings.shopReceiptDays(count(days));
  final price = count(points);
  final unit = strings.homePointsUnit;
  ShopCheckoutResult? receipt;
  final accepted = await ShopRedeemSheet.show(
    context,
    requestError: strings.shopRequestFailed,
    onRedeem: () async {
      final result = await shop.checkout(sku: sku, tender: 'points');
      if (result case Success(:final value)) {
        receipt = value;
        return true;
      }
      return false;
    },
    copy: ShopRedeemCopy(
      title: title,
      packValueLabel: strings.shopPackValue,
      packValue: title,
      durationLabel: strings.shopReceiptDuration,
      duration: duration,
      totalLabel: strings.shopTotalPrice,
      total: strings.shopPointsLine(price, unit),
      cancel: strings.shopCancel,
      redeem: strings.shopRedeemPack,
    ),
  );
  if (!accepted || !context.mounted || receipt == null) return;
  final snapshot = receipt!;
  final succeeded = snapshot.succeeded;
  final orderId = snapshot.orderId;
  final total = count(snapshot.total ?? points);
  await ShopReceiptMachine.show(
    context,
    copy: shopReceiptCopy(strings),
    onExport: (bytes, origin) =>
        exportShopReceipt(context, bytes, origin, orderId),
    slip: ShopReceiptSlip(
      succeeded: succeeded,
      points: true,
      track: ShopReceiptTrack.packCheckout,
      emphasis: emphasis,
      kind: kind,
      priceLabel: strings.shopReceiptPackPrice,
      price: total,
      unit: unit,
      reward: formatGain(
        ShopCatalog.internetRewardToken,
        languageCode: language,
      ),
      rewardUnit: strings.shopReceiptToken,
      headline: succeeded
          ? strings.shopReceiptConfirmed
          : strings.shopReceiptFailed,
      detail: succeeded
          ? strings.shopReceiptPackAdded(title, strings.shopReceiptPackLine)
          : strings.shopReceiptFailedBody,
      bonus: '',
      durationLabel: strings.shopReceiptDuration,
      duration: duration,
      subtotal: '${count(snapshot.subtotal ?? points)} $unit',
      tax: '${count(snapshot.tax ?? 0)} $unit',
      total: '$total $unit',
      orderId: orderId,
      methodValue: strings.shopPayPoints,
      date: snapshot.date == null
          ? strings.shopReceiptCheckoutDate
          : formatReceiptDate(snapshot.date!, languageCode: language),
      status: succeeded ? strings.shopSuccess : strings.shopFailed,
    ),
  );
}

ShopReceiptCopy shopReceiptCopy(AppLocalizations strings) {
  return ShopReceiptCopy(
    buy: strings.shopReceiptBuy,
    processing: strings.shopReceiptProcessing,
    printing: strings.shopReceiptPrinting,
    complete: strings.shopReceiptComplete,
    failed: strings.shopReceiptOrderFailed,
    brand: strings.shopReceiptBrand,
    title: strings.shopReceiptTitle,
    subtotal: strings.shopReceiptSubtotal,
    tax: strings.shopReceiptTax,
    total: strings.shopReceiptTotal,
    order: strings.shopReceiptOrder,
    method: strings.shopReceiptMethod,
    date: strings.shopReceiptDate,
    status: strings.shopReceiptStatus,
    save: strings.shopReceiptSave,
    close: strings.shopReceiptClose,
    exportError: strings.shopReceiptExportError,
  );
}

/// Feature composition, outside presentational widgets.
Future<void> exportShopReceipt(
  BuildContext context,
  Uint8List bytes,
  Rect origin,
  String orderId,
) {
  final safeId = orderId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
  return ProviderScope.containerOf(context, listen: false)
      .read(receiptExportPortProvider)
      .savePng(bytes, fileName: 'receipt-$safeId.png', origin: origin);
}
