import 'package:mygame_p2e/shared/widgets/price_tag_icon.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/core/time/clock.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/formatting/numbers.dart';
import 'package:mygame_p2e/shared/formatting/dates.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_browse_page.dart';
import 'shop_catalog.dart';
import 'shop_pack_checkout.dart';
import 'widgets/shop_history_filter.dart';
import 'widgets/shop_history_filters.dart';
import 'widgets/shop_identity.dart';
import 'widgets/shop_receipt_machine.dart';
import 'widgets/shop_transaction_card.dart';
import 'widgets/shop_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Shop history. Frame `106:25342` is the phone page. Filter opens
/// `106:25402`. A row opens one receipt machine (D-168). Filter applies to
/// the sample rows (D-173).
class ShopHistoryScreen extends ConsumerStatefulWidget {
  const ShopHistoryScreen({super.key});

  @override
  ConsumerState<ShopHistoryScreen> createState() => _ShopHistoryScreenState();
}

class _ShopHistoryScreenState extends ConsumerState<ShopHistoryScreen> {
  var _query = const ShopHistoryQuery();
  var _kind = true;
  var _time = true;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    String count(int value) => formatCount(value, languageCode: language);
    final history = ref.watch(shopHistoryProvider);
    final result = history.value;
    final entries = result is Success<List<ShopHistoryEntry>>
        ? result.value
        : const <ShopHistoryEntry>[];
    return ShopBrowsePage(
      elementId: 'shop.history.page',
      rawSetName: 'Shop Page - History',
      variantId: '106:25342',
      child: ListView(
        key: const ValueKey('shop.history.page'),
        padding: EdgeInsetsDirectional.only(bottom: ShopMetrics.padSheet),
        children: [
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              ShopMetrics.padSheet,
              0,
              ShopMetrics.padSheet,
              ShopMetrics.gapSm,
            ),
            child: ShopHistoryFilters(
              title: strings.shopHistory,
              filterLabel: strings.shopFilter,
              kindLabel: _categoryLabel(strings, _query.category),
              timeLabel: _dateLabel(strings, _query.date),
              showKind: _kind,
              showTime: _time,
              dismissLabel: strings.shopDismiss,
              onDismissKind: () => setState(() {
                _kind = false;
                _query = _query.copyWith(category: ShopFilterCategory.all);
              }),
              onDismissTime: () => setState(() {
                _time = false;
                _query = _query.copyWith(date: ShopFilterDate.all);
              }),
              onFilter: () async {
                final next = await ShopHistoryFilterSheet.show(
                  context,
                  initial: _query,
                  labels: _filterLabels(strings),
                );
                if (!mounted || next == null) return;
                setState(() {
                  _query = next;
                  _kind = true;
                  _time = true;
                });
              },
            ),
          ),
          for (final section in ShopHistorySection.values)
            ..._section(strings, section, count, language, entries),
          if (history.isLoading)
            Padding(
              padding: EdgeInsetsDirectional.all(ShopMetrics.padSheet),
              child: Semantics(
                label: strings.shopLoading,
                child: const LinearProgressIndicator(),
              ),
            ),
          if (history.hasError || result is Failure)
            Padding(
              padding: EdgeInsetsDirectional.all(ShopMetrics.padSheet),
              child: Column(
                children: [
                  Text(strings.shopError),
                  AppButton(
                    elementId: 'shop.history.retry',
                    label: strings.shopRetry,
                    onPressed: () => ref.invalidate(shopHistoryProvider),
                  ),
                ],
              ),
            ),
          if (!history.isLoading &&
              result is Success &&
              !entries.any((e) => _matches(e, _query)))
            Padding(
              padding: EdgeInsetsDirectional.all(ShopMetrics.padSheet),
              child: Text(strings.shopEmpty),
            ),
        ],
      ),
    );
  }

  List<Widget> _section(
    AppLocalizations strings,
    ShopHistorySection section,
    String Function(int value) count,
    String language,
    List<ShopHistoryEntry> entries,
  ) {
    final visible = [
      for (final (index, entry) in entries.indexed)
        if (entry.section == section && _matches(entry, _query))
          (index: index, entry: entry),
    ];
    final rows = [
      for (final (position, item) in visible.indexed)
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            ShopMetrics.padSheet,
            0,
            ShopMetrics.padSheet,
            position < visible.length - 1 ? ShopMetrics.transactionRowGap : 0,
          ),
          child: _row(strings, item.entry, item.index, count, language),
        ),
    ];
    if (rows.isEmpty) return const [];
    return [
      Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          ShopMetrics.padSheet + ShopMetrics.padMd,
          ShopMetrics.padSheet,
          ShopMetrics.padSheet + ShopMetrics.padMd,
          ShopMetrics.gapXl,
        ),
        child: Text(
          section == ShopHistorySection.recent
              ? strings.shopRecent
              : strings.shopAllTransactions,
          style: shopText(context, ShopText.bodyStrong, muted: true),
        ),
      ),
      ...rows,
    ];
  }

  bool _matches(ShopHistoryEntry entry, ShopHistoryQuery query) {
    final category = switch (query.category) {
      ShopFilterCategory.all => true,
      ShopFilterCategory.coins => entry.kind == ShopHistoryKind.coins,
      ShopFilterCategory.packages =>
        entry.kind == ShopHistoryKind.internet ||
            entry.kind == ShopHistoryKind.calls,
      ShopFilterCategory.prizes => false,
    };
    if (!category) return false;
    if (query.category == ShopFilterCategory.packages) {
      final pack = switch (query.package) {
        ShopFilterPackage.all => true,
        ShopFilterPackage.internet => entry.kind == ShopHistoryKind.internet,
        ShopFilterPackage.calls => entry.kind == ShopHistoryKind.calls,
        ShopFilterPackage.messages || ShopFilterPackage.combo => false,
      };
      if (!pack) return false;
    }
    final tender = switch (query.tender) {
      ShopFilterTender.all => true,
      ShopFilterTender.cash => entry.tender == ShopHistoryTender.cash,
      ShopFilterTender.points => entry.tender == ShopHistoryTender.points,
      ShopFilterTender.coins => false,
    };
    if (!tender) return false;
    if (query.category != ShopFilterCategory.packages &&
        query.method != ShopFilterMethod.all &&
        entry.method != query.method.name) {
      return false;
    }
    if (query.date == ShopFilterDate.all) return true;
    final now = ref.read(clockProvider).now();
    final today = DateTime(now.year, now.month, now.day);
    final date = entry.createdAt.toLocal();
    final end = today.add(const Duration(days: 1));
    final start = switch (query.date) {
      ShopFilterDate.today => today,
      ShopFilterDate.yesterday => today.subtract(const Duration(days: 1)),
      ShopFilterDate.week => now.subtract(const Duration(days: 7)),
      ShopFilterDate.month => now.subtract(const Duration(days: 30)),
      ShopFilterDate.year => now.subtract(const Duration(days: 365)),
      ShopFilterDate.all => throw StateError('Handled above'),
    };
    final until = query.date == ShopFilterDate.yesterday ? today : end;
    return !date.isBefore(start) && date.isBefore(until);
  }

  Widget _row(
    AppLocalizations strings,
    ShopHistoryEntry entry,
    int index,
    String Function(int value) count,
    String language,
  ) {
    final cash = entry.tender == ShopHistoryTender.cash;
    return ShopTransactionCard(
      elementId: 'shop.history.row-$index',
      coinArtwork: entry.kind == ShopHistoryKind.coins,
      icon: switch (entry.kind) {
        ShopHistoryKind.coins => ShopCoinArtwork(entry.amount),
        ShopHistoryKind.calls => const AssetAppIcon(
          AppIconId.phoneEnabled,
          decorative: true,
        ),
        ShopHistoryKind.internet => const SourceShopIcon(
          ShopSourceArtwork.wifi,
        ),
      },
      title: switch (entry.kind) {
        ShopHistoryKind.coins => strings.shopHistoryCoins(count(entry.amount)),
        ShopHistoryKind.internet => strings.shopHistoryInternet(
          strings.shopGigabytes(count(entry.amount)),
        ),
        ShopHistoryKind.calls => strings.shopHistoryCalls(count(entry.amount)),
      },
      subtitle: _when(strings, entry.when),
      amount: count(entry.price),
      titleEmphasis: count(entry.amount),
      amountUnit: cash ? strings.shopCashUnit : strings.homePointsUnit,
      amountIcon: cash
          ? null
          : const PriceTagIcon(
              PriceTagIconType.points,
              size: PriceTagIconSize.medium,
            ),
      status: entry.succeeded
          ? ShopTransactionStatus.success
          : ShopTransactionStatus.failed,
      statusLabel: entry.succeeded ? strings.shopSuccess : strings.shopFailed,
      onPressed: () => ShopReceiptMachine.show(
        context,
        slip: _slip(strings, entry, count, language),
        copy: shopReceiptCopy(strings),
        onExport: (bytes, origin) =>
            exportShopReceipt(context, bytes, origin, entry.orderId),
      ),
    );
  }

  /// Token shown on real-goods receipts. The 1 GB frame prints +25 T.
  static const _packToken = 25;

  ShopReceiptSlip _slip(
    AppLocalizations strings,
    ShopHistoryEntry entry,
    String Function(int value) count,
    String language,
  ) {
    final cash = entry.tender == ShopHistoryTender.cash;
    final pack = entry.kind == ShopHistoryKind.coins
        ? _coinPack(entry.amount)
        : null;
    final tax = cash ? (entry.price * 10) ~/ 110 : 0;
    final unit = cash ? strings.shopCashUnit : strings.authPoints;
    final bonus = pack?.bonus ?? 0;
    final added = strings.shopReceiptCoinsAdded(count(entry.amount));
    final detail = !entry.succeeded
        ? strings.shopReceiptFailedBody
        : entry.kind == ShopHistoryKind.coins
        ? bonus > 0
              ? '$added ${strings.shopReceiptBonusPoints(count(bonus))}'
              : added
        : strings.shopReceiptPackReady;
    return ShopReceiptSlip(
      succeeded: entry.succeeded,
      points: !cash,
      track: entry.kind == ShopHistoryKind.coins
          ? ShopReceiptTrack.historyCoins
          : ShopReceiptTrack.historyGoods,
      emphasis: switch (entry.kind) {
        ShopHistoryKind.coins || ShopHistoryKind.calls => count(entry.amount),
        ShopHistoryKind.internet => strings.shopGigabytes(count(entry.amount)),
      },
      kind: switch (entry.kind) {
        ShopHistoryKind.coins => strings.shopReceiptCoin,
        ShopHistoryKind.internet => strings.shopReceiptInternet,
        ShopHistoryKind.calls => strings.shopReceiptCalls,
      },
      priceLabel: entry.kind == ShopHistoryKind.coins
          ? strings.shopTotalPrice
          : strings.shopReceiptPackPrice,
      price: count(entry.price),
      unit: unit,
      reward: formatGain(pack?.token ?? _packToken, languageCode: language),
      rewardUnit: strings.shopReceiptToken,
      headline: entry.succeeded
          ? strings.shopReceiptConfirmed
          : strings.shopReceiptFailed,
      detail: detail,
      bonus: bonus > 0 ? strings.shopReceiptBonus(count(bonus)) : '',
      subtotal: '${count(entry.price - tax)} $unit',
      tax: '${count(tax)} $unit',
      total: '${count(entry.price)} $unit',
      orderId: entry.orderId,
      methodValue: cash
          ? '${strings.shopReceiptBank} ${strings.shopReceiptCard}'
          : strings.shopPayPoints,
      date: formatReceiptDate(entry.createdAt, languageCode: language),
      status: entry.succeeded ? strings.shopSuccess : strings.shopFailed,
    );
  }

  ShopCoinPack? _coinPack(int coins) {
    for (final pack in ShopCatalog.sample.coins) {
      if (pack.coins == coins) return pack;
    }
    return null;
  }

  ShopFilterLabels _filterLabels(AppLocalizations strings) {
    return ShopFilterLabels(
      title: strings.shopFilterTitle,
      categories: strings.shopFilterCategories,
      categoryLabels: [
        for (final category in ShopFilterCategory.values)
          _categoryLabel(strings, category),
      ],
      packages: strings.shopMciPackages,
      packageLabels: [
        strings.shopFilterAllPackages,
        strings.shopFilterInternet,
        strings.shopFilterMessages,
        strings.shopFilterCalls,
        strings.shopFilterCombo,
      ],
      paymentWith: strings.shopFilterPaymentWith,
      tenderLabels: [
        strings.shopFilterAll,
        strings.shopFilterCash,
        strings.shopFilterCoins,
        strings.shopFilterPoints,
      ],
      cashDetail: strings.shopFilterIrr,
      paymentMethod: strings.shopPaymentMethod,
      methodLabels: [
        strings.shopFilterAllMethods,
        strings.shopPayWallet,
        strings.shopPayBank,
        strings.shopPayBill,
      ],
      dateTitle: strings.shopFilterDate,
      dateLabels: [
        for (final date in ShopFilterDate.values) _dateLabel(strings, date),
      ],
      clear: strings.shopFilterClear,
      apply: strings.shopFilter,
    );
  }

  String _categoryLabel(AppLocalizations strings, ShopFilterCategory category) {
    return switch (category) {
      ShopFilterCategory.all => strings.shopAllTransactions,
      ShopFilterCategory.coins => strings.shopCoinPacks,
      ShopFilterCategory.packages => strings.shopMciPackages,
      ShopFilterCategory.prizes => strings.shopFilterPrizes,
    };
  }

  String _dateLabel(AppLocalizations strings, ShopFilterDate date) {
    return switch (date) {
      ShopFilterDate.all => strings.shopAllTime,
      ShopFilterDate.today => strings.shopFilterToday,
      ShopFilterDate.yesterday => strings.shopFilterYesterday,
      ShopFilterDate.week => strings.shopFilterLastWeek,
      ShopFilterDate.month => strings.shopFilterLastMonth,
      ShopFilterDate.year => strings.shopFilterLastYear,
    };
  }

  String _when(AppLocalizations strings, ShopHistoryWhen when) {
    return switch (when) {
      ShopHistoryWhen.dec16 => strings.shopWhen5gb,
      ShopHistoryWhen.dec14Late => strings.shopWhen2800,
      ShopHistoryWhen.dec14 => strings.shopWhen1300,
      ShopHistoryWhen.nov10 => strings.shopWhen220,
      ShopHistoryWhen.nov4 => strings.shopWhenCalls,
      ShopHistoryWhen.oct28 => strings.shopWhen100,
      ShopHistoryWhen.oct24 => strings.shopWhen1gb,
      ShopHistoryWhen.oct24Late => strings.shopWhen1gbFailed,
      ShopHistoryWhen.oct5 => strings.shopWhen1300Oct,
    };
  }
}
