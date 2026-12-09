import 'shop_sheet.dart';

import 'package:flutter/widgets.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// What the History filter can narrow. Applying this filters the sample rows
/// (D-173).
enum ShopFilterCategory { all, coins, packages, prizes }

enum ShopFilterTender { all, cash, coins, points }

enum ShopFilterMethod { all, wallet, bank, bill }

enum ShopFilterDate { all, today, yesterday, week, month, year }

enum ShopFilterPackage { all, internet, messages, calls, combo }

class ShopHistoryQuery {
  const ShopHistoryQuery({
    this.category = ShopFilterCategory.all,
    this.tender = ShopFilterTender.all,
    this.method = ShopFilterMethod.all,
    this.date = ShopFilterDate.all,
    this.package = ShopFilterPackage.all,
  });

  final ShopFilterCategory category;
  final ShopFilterTender tender;
  final ShopFilterMethod method;
  final ShopFilterDate date;
  final ShopFilterPackage package;

  bool get packages => category == ShopFilterCategory.packages;

  ShopHistoryQuery copyWith({
    ShopFilterCategory? category,
    ShopFilterTender? tender,
    ShopFilterMethod? method,
    ShopFilterDate? date,
    ShopFilterPackage? package,
  }) {
    return ShopHistoryQuery(
      category: category ?? this.category,
      tender: tender ?? this.tender,
      method: method ?? this.method,
      date: date ?? this.date,
      package: package ?? this.package,
    );
  }
}

/// Display-ready copy. Lists follow the enum declaration order.
class ShopFilterLabels {
  const ShopFilterLabels({
    required this.title,
    required this.categories,
    required this.categoryLabels,
    required this.packages,
    required this.packageLabels,
    required this.paymentWith,
    required this.tenderLabels,
    required this.cashDetail,
    required this.paymentMethod,
    required this.methodLabels,
    required this.dateTitle,
    required this.dateLabels,
    required this.clear,
    required this.apply,
  }) : assert(categoryLabels.length == 4),
       assert(packageLabels.length == 5),
       assert(tenderLabels.length == 4),
       assert(methodLabels.length == 4),
       assert(dateLabels.length == 6);

  final String title;
  final String categories;
  final List<String> categoryLabels;
  final String packages;
  final List<String> packageLabels;
  final String paymentWith;
  final List<String> tenderLabels;
  final String cashDetail;
  final String paymentMethod;
  final List<String> methodLabels;
  final String dateTitle;
  final List<String> dateLabels;
  final String clear;
  final String apply;
}

/// Transaction History Filter. `106:25402` is All Transactions, `106:25637`
/// is Coin Packs, and `106:25875` is MCI Packages.
class ShopHistoryFilterSheet extends StatefulWidget {
  const ShopHistoryFilterSheet({
    super.key,
    required this.initial,
    required this.labels,
  });

  final ShopHistoryQuery initial;
  final ShopFilterLabels labels;

  static Future<ShopHistoryQuery?> show(
    BuildContext context, {
    required ShopHistoryQuery initial,
    required ShopFilterLabels labels,
  }) {
    return ShopSheet.show<ShopHistoryQuery>(
      context,
      elementId: 'shop.history.filter.sheet',
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          ShopMetrics.padSheet,
          ShopMetrics.padSheet,
          ShopMetrics.padSheet,
          ShopMetrics.padSheet,
        ),
        child: ShopHistoryFilterSheet(initial: initial, labels: labels),
      ),
    );
  }

  @override
  State<ShopHistoryFilterSheet> createState() => _ShopHistoryFilterSheetState();
}

class _ShopHistoryFilterSheetState extends State<ShopHistoryFilterSheet> {
  late ShopHistoryQuery _query = widget.initial;

  @override
  Widget build(BuildContext context) {
    final labels = widget.labels;
    final packages = _query.packages;
    return ShopFrame(
      elementId: 'shop.history.filter.sheet',
      componentId: 'shop.history.filter',
      rawSetName: 'Shop Page - History',
      rawVariantName: packages ? 'MCI Packages' : 'All Transactions',
      variantId: packages
          ? '106:25875'
          : _query.category == ShopFilterCategory.coins
          ? '106:25637'
          : '106:25402',
      variants: {'category': _query.category.name},
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            labels.title,
            style: ShopText.sheet.copyWith(
              color: ShopRoles.emphasis.resolve(context),
            ),
          ),
          SizedBox(height: ShopMetrics.padSheet),
          _group(labels.categories, [
            for (final category in ShopFilterCategory.values)
              _choice(
                id: 'shop.history.filter.category.${category.name}',
                label: labels.categoryLabels[category.index],
                selected: _query.category == category,
                onPressed: () => _selectCategory(category),
              ),
          ]),
          if (packages) ...[
            SizedBox(height: ShopMetrics.padSheet),
            _group(labels.packages, [
              for (final kind in ShopFilterPackage.values)
                _choice(
                  id: 'shop.history.filter.package.${kind.name}',
                  label: labels.packageLabels[kind.index],
                  selected: _query.package == kind,
                  onPressed: () =>
                      setState(() => _query = _query.copyWith(package: kind)),
                ),
            ]),
          ],
          SizedBox(height: ShopMetrics.padSheet),
          _group(
            labels.paymentWith,
            packages
                ? [
                    _choice(
                      id: 'shop.history.filter.tender.points',
                      label: labels.tenderLabels[ShopFilterTender.points.index],
                      icon: const _TenderMark(points: true),
                      selected: true,
                      onPressed: () {},
                    ),
                  ]
                : [
                    for (final tender in ShopFilterTender.values)
                      _choice(
                        id: 'shop.history.filter.tender.${tender.name}',
                        label: labels.tenderLabels[tender.index],
                        detail: tender == ShopFilterTender.cash
                            ? labels.cashDetail
                            : null,
                        icon: switch (tender) {
                          ShopFilterTender.cash ||
                          ShopFilterTender.coins => const _TenderMark(),
                          ShopFilterTender.points => const _TenderMark(
                            points: true,
                          ),
                          ShopFilterTender.all => null,
                        },
                        selected: _query.tender == tender,
                        onPressed: () => setState(
                          () => _query = _query.copyWith(tender: tender),
                        ),
                      ),
                  ],
          ),
          if (!packages) ...[
            SizedBox(height: ShopMetrics.padSheet),
            _group(labels.paymentMethod, [
              for (final method in ShopFilterMethod.values)
                _choice(
                  id: 'shop.history.filter.method.${method.name}',
                  label: labels.methodLabels[method.index],
                  selected: _query.method == method,
                  onPressed: () =>
                      setState(() => _query = _query.copyWith(method: method)),
                ),
            ]),
          ],
          SizedBox(height: ShopMetrics.padSheet),
          _group(labels.dateTitle, [
            for (final date in ShopFilterDate.values)
              _choice(
                id: 'shop.history.filter.date.${date.name}',
                label: labels.dateLabels[date.index],
                selected: _query.date == date,
                onPressed: () =>
                    setState(() => _query = _query.copyWith(date: date)),
              ),
          ]),
          SizedBox(height: ShopMetrics.padSheet),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  key: const ValueKey('shop.history.filter.clear'),
                  elementId: 'shop.history.filter.clear',
                  label: labels.clear,
                  onPressed: () =>
                      setState(() => _query = const ShopHistoryQuery()),
                  family: AppButtonFamily.fill,
                  size: AppButtonSize.medium,
                  backgroundColor: ShopPaints.plusHeroEnd
                      .resolve(context)
                      .withValues(alpha: ShopMetrics.clearAlpha),
                  foregroundColor: ShopPaints.plusHeroEnd.resolve(context),
                ),
              ),
              SizedBox(width: ShopMetrics.gapLg),
              Expanded(
                child: AppButton(
                  key: const ValueKey('shop.history.filter.apply'),
                  elementId: 'shop.history.filter.apply',
                  label: labels.apply,
                  onPressed: () => Navigator.of(context).pop(_query),
                  family: AppButtonFamily.fill,
                  size: AppButtonSize.medium,
                  backgroundColor: ShopPaints.plusHeroStart.resolve(context),
                  foregroundColor: ShopRoles.emphasis.resolve(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _selectCategory(ShopFilterCategory category) {
    if (category == _query.category) return;
    final enteringPackages = category == ShopFilterCategory.packages;
    final leavingPackages = _query.packages && !enteringPackages;
    setState(() {
      _query = _query.copyWith(
        category: category,
        tender: enteringPackages
            ? ShopFilterTender.points
            : leavingPackages
            ? ShopFilterTender.all
            : null,
        method: leavingPackages ? ShopFilterMethod.all : null,
        package: enteringPackages ? ShopFilterPackage.all : null,
      );
    });
  }

  Widget _group(String title, List<Widget> choices) {
    return ShopSizeTransition(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: ShopMetrics.padMd,
            ),
            child: Text(title, style: shopText(context, ShopText.body)),
          ),
          SizedBox(height: ShopMetrics.gapXl),
          Wrap(
            spacing: ShopMetrics.gapSm,
            runSpacing: ShopMetrics.gapSm,
            children: choices,
          ),
        ],
      ),
    );
  }

  Widget _choice({
    required String id,
    required String label,
    String? detail,
    AppIcon? icon,
    required bool selected,
    required VoidCallback onPressed,
  }) {
    // Master Chip 19862:42707 (D-424): the check glyph marks the selected
    // choice and a tender keeps its mark in the icon slot. The currency detail
    // stays part of the label: Master's Count slot is a number (`· 12`).
    return AppFilterChip(
      elementId: id,
      label: detail == null ? label : '$label $detail',
      leadingIcon:
          icon ??
          (selected
              ? const AssetAppIcon(AppIconId.check, decorative: true)
              : null),
      selected: selected,
      presentation: AppFilterChipPresentation.master,
      onSelected: (_) => onPressed(),
    );
  }
}

/// Tender mark in the Master Chip icon slot (20px from the chip's IconTheme).
class _TenderMark extends AppIcon {
  const _TenderMark({this.points = false});

  final bool points;

  @override
  String get iconId => 'source.shop-tender-${points ? 'points' : 'coin'}';

  @override
  AppIcon withStyle(AppIconStyle style) => this;

  @override
  AppIcon forControl(AppIconStyle style) => this;

  @override
  Widget build(BuildContext context) {
    final extent = IconTheme.of(context).size ?? ShopMetrics.notch;
    final disc = points
        ? ShopRoles.accent.resolve(context)
        : ShopPaints.badgeMint.resolve(context);
    return DecoratedBox(
      decoration: BoxDecoration(color: disc, shape: BoxShape.circle),
      child: SizedBox.square(
        dimension: extent,
        child: Center(
          // The glyph keeps its 12-in-16 source proportion inside the slot.
          child: AssetAppIcon(
            points ? AppIconId.crown : AppIconId.pokerChip,
            size: extent * ShopMetrics.gapXl / ShopMetrics.notch,
            color: ShopRoles.ink.resolve(context),
            decorative: true,
          ),
        ),
      ),
    );
  }
}
