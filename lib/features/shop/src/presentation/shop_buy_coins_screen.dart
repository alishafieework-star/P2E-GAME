import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/shared/navigation/app_locations.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/formatting/numbers.dart';
import 'package:mygame_p2e/shared/formatting/dates.dart';
import 'package:p2e_design_system/design_system.dart';

import '../domain/shop_checkout.dart';
import 'widgets/shop_source_artwork.dart';
import 'shop_catalog.dart';
import 'shop_pack_checkout.dart';
import 'shop_providers.dart';
import 'widgets/shop_bill_verification.dart';
import 'widgets/shop_discount_field.dart';
import 'widgets/shop_identity.dart';
import 'widgets/shop_marks.dart';

import 'package:mygame_p2e/shared/widgets/price_tag_icon.dart';

import 'widgets/shop_payment_method_row.dart';
import 'widgets/shop_receipt.dart';
import 'widgets/shop_receipt_machine.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Buy Coins. The four frames are the same page with a different method
/// selected: points `106:27642`, wallet `106:27833`, bank `106:28024`,
/// mobile bill `106:28215`. Continue opens the shared receipt machine.
/// Mobile bill asks for the existing OTP field first (`106:28406`).
class ShopBuyCoinsScreen extends ConsumerStatefulWidget {
  const ShopBuyCoinsScreen({super.key, required this.packIndex});

  final int packIndex;

  @override
  ConsumerState<ShopBuyCoinsScreen> createState() => _ShopBuyCoinsScreenState();
}

class _ShopBuyCoinsScreenState extends ConsumerState<ShopBuyCoinsScreen> {
  final _discount = TextEditingController();
  var _method = ShopPaymentMethodKind.points;
  var _busy = false;
  var _requestFailed = false;
  var _discountBusy = false;
  var _discountFeedback = const FieldFeedback.neutral();
  ShopDiscountQuote? _quote;
  String? _appliedCode;

  @override
  void dispose() {
    _discount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final catalog = ref.watch(shopCatalogProvider);
    final pack =
        widget.packIndex < 0 || widget.packIndex >= catalog.coins.length
        ? null
        : catalog.coins[widget.packIndex];
    final top = MediaQuery.paddingOf(context).top;
    final surface = SkinTheme.of(context)
        .valuesFor(Theme.of(context).brightness)
        .color('Surface/Base');
    final page = ShopFrame(
      elementId: 'shop.buy.page',
      componentId: 'shop.buy.page',
      rawSetName: 'Shop Page - Coin Packs - Buy Coins',
      rawVariantName: _method.name,
      variantId: switch (_method) {
        ShopPaymentMethodKind.points => '106:27642',
        ShopPaymentMethodKind.wallet => '106:27833',
        ShopPaymentMethodKind.bankCard => '106:28024',
        ShopPaymentMethodKind.mobileBill => '106:28215',
      },
      variants: {'method': _method.name},
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(top: top),
            child: AppBarContent(
              elementId: 'shop.buy.app-bar',
              configuration: BackAppBar(
                back: AppBarAction(
                  label: strings.shellBack,
                  onPressed: () => GoRouter.maybeOf(context)?.pop(),
                ),
                help: AppBarAction(
                  label: strings.homeHelp,
                  onPressed: () =>
                      GoRouter.maybeOf(context)
                          ?.push(AppLocations.helpFor(department: 'payments')),
                ),
              ),
            ),
          ),
          Expanded(
            child: pack == null
                ? Center(
                    child: Text(
                      strings.shopError,
                      style: shopText(context, ShopText.body),
                    ),
                  )
                : _form(strings, pack),
          ),
        ],
      ),
    );
    final canvas = Material(color: surface, child: page);
    if (SizeClass.of(context) == SizeClass.compact) return canvas;
    return ColoredBox(
      color: surface,
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(width: AdaptiveTokens.contentMaxWidth, child: canvas),
      ),
    );
  }

  Widget _form(AppLocalizations strings, ShopCoinPack pack) {
    final language = Localizations.localeOf(context).languageCode;
    String count(int value) => formatCount(value, languageCode: language);
    final balance = ref.watch(balanceProvider).asData?.value;
    final points = balance == null
        ? strings.homeValueUnknown
        : count(balance.points);
    return ListView(
      key: const ValueKey('shop.buy.page'),
      padding: EdgeInsetsDirectional.only(bottom: ShopMetrics.padSheet),
      children: [
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            ShopMetrics.padSheet,
            0,
            ShopMetrics.padSheet,
            ShopMetrics.padSheet,
          ),
          child: ShopReceipt(
            elementId: 'shop.buy.receipt',
            icon: ShopCoinArtwork(pack.coins),
            title: strings.shopBuyCoin(count(pack.coins)),
            lines: [
              ShopReceiptLine(
                label: strings.shopPackValue,
                value: strings.shopCoinCount(count(pack.coins)),
                emphasis: count(pack.coins),
              ),
              ShopReceiptLine(
                label: strings.shopBonusLabel,
                value: strings.shopBonus(count(pack.bonus)),
                emphasis: '+${count(pack.bonus)}',
              ),
              ShopReceiptLine(
                label: strings.shopLeaderboardTokens,
                value: strings.shopTokenCount(count(pack.token)),
                emphasis: '+${count(pack.token)}',
                icon: const PriceTagIcon(PriceTagIconType.token),
                reward: true,
              ),
            ],
            totalLabel: strings.shopTotalPrice,
            pointsAmount: count(_quote?.points ?? pack.points),
            pointsUnit: strings.homePointsUnit,
            cashAmount: count(_quote?.cash ?? pack.cash),
            cashUnit: strings.shopCashUnit,
            alternativeLabel: strings.shopOr,
          ),
        ),
        Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: ShopMetrics.padSheet,
          ),
          child: ShopDiscountField(
            elementId: 'shop.buy.discount',
            label: strings.shopDiscountCode,
            hint: strings.shopDiscountHint,
            applyLabel: strings.shopApply,
            controller: _discount,
            feedback: _discountFeedback,
            busy: _discountBusy,
            onChanged: (_) => setState(() {
              _quote = null;
              _appliedCode = null;
              _discountFeedback = const FieldFeedback.neutral();
            }),
            onApply: _busy || _discountBusy || _discount.text.trim().isEmpty
                ? null
                : () => _applyDiscount(pack, strings),
          ),
        ),
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            ShopMetrics.padSheet,
            ShopMetrics.padSheet,
            ShopMetrics.padSheet,
            ShopMetrics.gapXl,
          ),
          child: Text(
            strings.shopPaymentMethod,
            style: shopText(context, ShopText.body),
          ),
        ),
        Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: ShopMetrics.padSheet,
          ),
          child: Column(
            children: [
              ShopPaymentMethodRow(
                elementId: 'shop.buy.points',
                kind: ShopPaymentMethodKind.points,
                icon: const SourceShopIcon(ShopSourceArtwork.crown),
                title: strings.shopPayPoints,
                subtitleEmphasis: points,
                subtitle: strings.shopBalance(
                  strings.shopPointsLine(points, strings.homePointsUnit),
                ),
                selected: _method == ShopPaymentMethodKind.points,
                onSelected: () => _selectMethod(ShopPaymentMethodKind.points),
              ),
              SizedBox(height: ShopMetrics.gapLg),
              ShopPaymentMethodRow(
                elementId: 'shop.buy.wallet',
                kind: ShopPaymentMethodKind.wallet,
                icon: const SourceShopIcon(ShopSourceArtwork.wallet),
                title: strings.shopPayWallet,
                subtitleEmphasis: count(ShopPaymentSample.walletCash),
                subtitle: strings.shopBalance(
                  strings.shopPointsLine(
                    count(ShopPaymentSample.walletCash),
                    strings.shopCashUnit,
                  ),
                ),
                selected: _method == ShopPaymentMethodKind.wallet,
                onSelected: () => _selectMethod(ShopPaymentMethodKind.wallet),
              ),
              SizedBox(height: ShopMetrics.gapLg),
              ShopPaymentMethodRow(
                elementId: 'shop.buy.bank',
                kind: ShopPaymentMethodKind.bankCard,
                icon: const SourceShopIcon(ShopSourceArtwork.bank),
                title: strings.shopPayBank,
                subtitle: strings.shopBankDetail,
                badgeLabel: strings.shopPopular,
                badgeTone: ShopMethodBadgeTone.popular,
                selected: _method == ShopPaymentMethodKind.bankCard,
                onSelected: () => _selectMethod(ShopPaymentMethodKind.bankCard),
              ),
              SizedBox(height: ShopMetrics.gapLg),
              ShopPaymentMethodRow(
                elementId: 'shop.buy.bill',
                kind: ShopPaymentMethodKind.mobileBill,
                icon: const SourceShopIcon(ShopSourceArtwork.bill),
                title: strings.shopPayBill,
                subtitle: strings.shopBillDetail(strings.shopBillNumber),
                badgeLabel: strings.shopMci,
                badgeTone: ShopMethodBadgeTone.mci,
                limitLabel: strings.shopLimitLeft,
                limitAmount: strings.shopLimitAmount(
                  count(ShopPaymentSample.billSpent),
                  count(ShopPaymentSample.billTotal),
                  strings.shopCashUnit,
                ),
                limitEmphasis: count(ShopPaymentSample.billSpent),
                limitValue: ShopPaymentSample.billLimit,
                selected: _method == ShopPaymentMethodKind.mobileBill,
                onSelected: () =>
                    _selectMethod(ShopPaymentMethodKind.mobileBill),
              ),
            ],
          ),
        ),
        if (_requestFailed)
          Padding(
            padding: EdgeInsetsDirectional.all(ShopMetrics.padSheet),
            child: Text(strings.shopRequestFailed),
          ),
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            ShopMetrics.padSheet,
            ShopMetrics.padSheet,
            ShopMetrics.padSheet,
            0,
          ),
          child: Row(
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: ShopMetrics.buyCancelWidth,
                ),
                child: AppButton(
                  elementId: 'shop.buy.cancel',
                  family: AppButtonFamily.hug,
                  size: AppButtonSize.medium,
                  tone: AppButtonTone.quiet,
                  label: strings.shopCancel,
                  onPressed: () => GoRouter.maybeOf(context)?.pop(),
                ),
              ),
              SizedBox(width: ShopMetrics.gapXl),
              Expanded(
                child: AppButton(
                  elementId: 'shop.buy.continue',
                  family: AppButtonFamily.fill,
                  size: AppButtonSize.medium,
                  backgroundColor: ShopPaints.plusHeroStart.resolve(context),
                  foregroundColor: ShopRoles.emphasis.resolve(context),
                  loading: _busy,
                  loadingSemanticsLabel: strings.shopContinueWallet,
                  label: strings.shopContinueWallet,
                  onPressed: _busy
                      ? null
                      : () => _continue(strings, pack, count, language),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _selectMethod(ShopPaymentMethodKind method) {
    if (_busy) return;
    setState(() => _method = method);
  }

  Future<void> _continue(
    AppLocalizations strings,
    ShopCoinPack pack,
    String Function(int value) count,
    String language,
  ) async {
    if (_busy || _discountBusy) return;
    setState(() {
      _busy = true;
      _requestFailed = false;
    });
    try {
      if (_method == ShopPaymentMethodKind.mobileBill) {
        final shop = ref.read(shopRepositoryProvider);
        final request = await shop.requestBillCode();
        if (!mounted) return;
        if (request is! Success<ShopBillChallenge>) {
          setState(() => _requestFailed = true);
          return;
        }
        var challenge = request.value;
        final accepted = await ShopBillVerification.show(
          context,
          copy: _billCopy(strings),
          clock: (seconds) => _clock(count, seconds),
          resendAfter: challenge.resendAfter,
          resend: () async {
            final next = await shop.requestBillCode();
            if (next is! Success<ShopBillChallenge>) {
              throw StateError('Request unavailable');
            }
            challenge = next.value;
            return challenge.resendAfter;
          },
          accept: (code) async {
            final result = await shop.verifyBillCode(
              challengeId: challenge.id,
              code: code,
            );
            if (result is! Success<bool>) {
              throw StateError('Verification unavailable');
            }
            return result.value;
          },
        );
        if (!accepted || !mounted) return;
      }
      if (!mounted) return;
      final tender = switch (_method) {
        ShopPaymentMethodKind.points => 'points',
        ShopPaymentMethodKind.wallet => 'wallet',
        ShopPaymentMethodKind.bankCard => 'bank',
        ShopPaymentMethodKind.mobileBill => 'bill',
      };
      final result = await ref
          .read(shopRepositoryProvider)
          .checkout(sku: pack.sku, tender: tender, discountCode: _appliedCode);
      if (!mounted) return;
      if (result is Failure) {
        setState(() => _requestFailed = true);
        return;
      }
      final succeeded = switch (result) {
        Success(:final value) => value.succeeded,
        Failure() => false,
      };
      final orderId = switch (result) {
        Success(:final value) => value.orderId,
        Failure() => strings.shopReceiptOrderId,
      };
      await ShopReceiptMachine.show(
        context,
        slip: _slip(
          strings,
          pack,
          count,
          language,
          succeeded: succeeded,
          orderId: orderId,
          snapshot: (result as Success<ShopCheckoutResult>).value,
        ),
        copy: shopReceiptCopy(strings),
        onExport: (bytes, origin) =>
            exportShopReceipt(context, bytes, origin, orderId),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  ShopBillVerifyCopy _billCopy(AppLocalizations strings) {
    return ShopBillVerifyCopy(
      title: strings.shopBillTitle,
      lead: strings.shopBillLead,
      phone: strings.shopBillPhone,
      stop: strings.shopBillStop,
      prompt: strings.authOtpResendPrompt,
      resend: strings.authOtpResend,
      cancel: strings.shopCancel,
      continueLabel: strings.shopBillContinue,
      invalid: strings.authOtpInvalid,
      codeLabel: strings.authOtpLabel,
      requestError: strings.shopRequestFailed,
    );
  }

  String _clock(String Function(int value) count, int total) {
    String pad(int value) {
      final text = count(value);
      if (text.length >= 2) return text;
      return '${count(0)}$text';
    }

    return '${pad(total ~/ 60)}:${pad(total % 60)}';
  }

  ShopReceiptSlip _slip(
    AppLocalizations strings,
    ShopCoinPack pack,
    String Function(int value) count,
    String language, {
    required bool succeeded,
    required String orderId,
    required ShopCheckoutResult snapshot,
  }) {
    final cash = _method != ShopPaymentMethodKind.points;
    final price =
        snapshot.total ??
        (cash ? _quote?.cash ?? pack.cash : _quote?.points ?? pack.points);
    final unit = cash ? strings.shopCashUnit : strings.authPoints;
    final subtotal = snapshot.subtotal ?? price;
    final tax = snapshot.tax ?? 0;
    final added = strings.shopReceiptCoinsAdded(count(pack.coins));
    final detail = !succeeded
        ? strings.shopReceiptFailedBody
        : pack.token > 0
        ? '$added ${strings.shopReceiptBonusPoints(count(pack.token))}'
        : added;
    return ShopReceiptSlip(
      succeeded: succeeded,
      points: !cash,
      track: ShopReceiptTrack.coinCheckout,
      emphasis: count(pack.coins),
      kind: strings.shopReceiptCoin,
      priceLabel: strings.shopTotalPrice,
      price: count(price),
      unit: unit,
      reward: formatGain(pack.token, languageCode: language),
      rewardUnit: strings.shopReceiptToken,
      headline: succeeded
          ? strings.shopReceiptConfirmed
          : strings.shopReceiptFailed,
      detail: detail,
      bonus: pack.bonus > 0 ? strings.shopReceiptBonus(count(pack.bonus)) : '',
      subtotal: '${count(subtotal)} $unit',
      tax: '${count(tax)} $unit',
      total: '${count(price)} $unit',
      orderId: orderId,
      methodValue: switch (_method) {
        ShopPaymentMethodKind.points => strings.shopPayPoints,
        ShopPaymentMethodKind.wallet => strings.shopPayWallet,
        ShopPaymentMethodKind.bankCard =>
          '${strings.shopReceiptBank} ${strings.shopReceiptCard}',
        ShopPaymentMethodKind.mobileBill => strings.shopPayBill,
      },
      date: snapshot.date == null
          ? strings.shopReceiptCheckoutDate
          : formatReceiptDate(snapshot.date!, languageCode: language),
      status: succeeded ? strings.shopSuccess : strings.shopFailed,
    );
  }

  Future<void> _applyDiscount(
    ShopCoinPack pack,
    AppLocalizations strings,
  ) async {
    if (_discountBusy || _busy) return;
    final code = _discount.text.trim();
    if (code.isEmpty) return;
    setState(() => _discountBusy = true);
    final result = await ref
        .read(shopRepositoryProvider)
        .applyDiscount(sku: pack.sku, code: code);
    if (!mounted) return;
    setState(() {
      _discountBusy = false;
      switch (result) {
        case Success(:final value):
          _quote = value.accepted ? value : null;
          _appliedCode = value.accepted ? code : null;
          _discountFeedback = value.accepted
              ? FieldFeedback.success(message: strings.shopDiscountApplied)
              : FieldFeedback.error(strings.shopDiscountInvalid);
        case Failure():
          _discountFeedback = FieldFeedback.error(strings.shopRequestFailed);
      }
    });
  }
}
