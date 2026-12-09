import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/balance/balance.dart';
import '../../../../shared/formatting/numbers.dart';
import '../domain/account_destination_models.dart';
import '../domain/account_menu_data.dart';
import 'widgets/account_chrome.dart';
import 'widgets/profile_games_list.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';

typedef _T = AccountMenuTokens;

TextStyle detailText(
  BuildContext context,
  double size, {
  Color? color,
  FontWeight weight = FontWeight.w500,
}) => TextStyle(
  fontFamily: BundledTypography.family(
    persian: Localizations.localeOf(context).languageCode == 'fa',
  ),
  fontFamilyFallback: BundledTypography.persianFallback,
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: _T.fieldLineHeight,
  letterSpacing: Localizations.localeOf(context).languageCode == 'fa'
      ? null
      : size * _T.detailTracking,
);

Color _role(BuildContext context, String name) =>
    SkinTheme.of(context).valuesFor(Theme.of(context).brightness).color(name);

Widget _intro(BuildContext context, String label) => Padding(
  padding: const EdgeInsetsDirectional.symmetric(
    horizontal: _T.detailTitleInset,
  ),
  child: Text(
    label,
    style: detailText(
      context,
      _T.introSize,
      color: _role(context, 'On Surface/Base'),
      weight: FontWeight.w600,
    ),
  ),
);

Widget _heading(BuildContext context, String label) => Padding(
  padding: const EdgeInsetsDirectional.only(start: _T.sectionHeadingInset),
  child: Text(
    label,
    style: detailText(context, _T.headingSize, weight: FontWeight.w700),
  ),
);

Widget _section(BuildContext context, String label, Widget body, {Key? key}) =>
    Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _T.headingGap,
      children: [_heading(context, label), body],
    );

Widget _surface(
  BuildContext context,
  Widget child, {
  double radius = _T.detailPanelRadius,
}) => DecoratedBox(
  decoration: BoxDecoration(
    color: _role(context, 'Surface Container/Base'),
    borderRadius: BorderRadiusDirectional.all(Radius.circular(radius)),
  ),
  child: child,
);

Widget _stack(List<Widget> children, {double gap = _T.sectionGap}) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: gap,
  children: children,
);

Widget _rows(
  BuildContext context,
  List<Widget> children, {
  double radius = _T.detailPanelRadius,
}) => _surface(
  context,
  _stack([
    for (final (index, child) in children.indexed) ...[
      if (index > 0)
        Divider(
          height: _T.divider,
          thickness: _T.divider,
          color: _role(context, 'Outline/Variant'),
        ),
      child,
    ],
  ], gap: 0),
  radius: radius,
);

Widget _row(
  BuildContext context, {
  required Widget icon,
  required String title,
  String? subtitle,
  Widget? trailing,
  double horizontal = _T.inset,
  double titleSize = _T.bodySize,
  FontWeight titleWeight = FontWeight.w700,
  Color? titleColor,
}) => Padding(
  padding: EdgeInsetsDirectional.symmetric(
    horizontal: horizontal,
    vertical: _T.topInset,
  ),
  child: Row(
    spacing: _T.topInset,
    children: [
      icon,
      Expanded(
        child: _stack([
          Text(
            title,
            style: detailText(
              context,
              titleSize,
              color: titleColor,
              weight: titleWeight,
            ),
          ),
          if (subtitle != null)
            Text(
              subtitle,
              style: detailText(
                context,
                _T.badgeSize,
                color: _role(context, 'On Surface/Base'),
              ),
            ),
        ], gap: _T.badgeVertical),
      ),
      ?trailing,
    ],
  ),
);

Widget _plate(
  Widget icon,
  Color color, {
  double size = _T.methodIcon,
  double radius = _T.methodRadius,
}) => SizedBox.square(
  dimension: size,
  child: DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadiusDirectional.all(Radius.circular(radius)),
    ),
    child: Center(child: icon),
  ),
);

Widget _badge(BuildContext context, String value, Color paint, Color ink) =>
    DecoratedBox(
      decoration: BoxDecoration(
        color: paint,
        borderRadius: const BorderRadiusDirectional.all(
          Radius.circular(_T.badgeRadius),
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: _T.badgeHorizontal,
          vertical: _T.badgeVertical,
        ),
        child: Text(
          value,
          style: detailText(
            context,
            _T.badgeSize,
            color: ink,
            weight: FontWeight.w600,
          ),
        ),
      ),
    );

Widget _empty(BuildContext context, String message) => Padding(
  padding: const EdgeInsetsDirectional.all(_T.detailPanelPadding),
  child: Text(
    message,
    style: detailText(
      context,
      _T.detailSize,
      color: _role(context, 'On Surface/Variant'),
    ),
  ),
);

class AccountGamesBody extends StatelessWidget {
  const AccountGamesBody({
    super.key,
    required this.installed,
    required this.bookmarks,
    required this.openable,
    required this.onOpen,
    this.sections = const [],
  });
  final List<LibraryGame> installed, bookmarks;
  final List<String> sections;
  final Set<String> openable;
  final ValueChanged<LibraryGame>? onOpen;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    if (Theme.of(context).brightness == Brightness.dark) {
      ProfileLibraryEntry entry(LibraryGame game, {required bool installed}) =>
          (
            title: game.title,
            category: game.category,
            rating: game.rating == null
                ? null
                : formatRating(game.rating!, languageCode: s.localeName),
            size: game.sizeMb == null
                ? null
                : s.accountReferenceGameSize(
                    formatCount(game.sizeMb!, languageCode: s.localeName),
                  ),
            status: installed ? s.accountDetailInstalled : null,
            action: s.accountReferenceOpen,
            image: game.artwork.startsWith('assets/')
                ? AssetImage(game.artwork)
                : (game.artwork.startsWith('https://') ||
                      game.artwork.startsWith('http://'))
                ? NetworkImage(game.artwork)
                : null,
            onOpen: installed && onOpen != null && openable.contains(game.id)
                ? () => onOpen!(game)
                : null,
          );
      return ProfileGamesList(
        elementId: 'account.games.library',
        order: sections,
        installedLabel: s.accountDetailInstalled,
        bookmarksLabel: s.accountDetailSaved,
        installedEmpty: s.accountReferenceNoInstalled,
        bookmarksEmpty: s.accountGamesBookmarkHintV2,
        installed: [for (final game in installed) entry(game, installed: true)],
        bookmarks: [
          for (final game in bookmarks) entry(game, installed: false),
        ],
      );
    }
    Widget library(
      String label,
      List<LibraryGame> games,
      String empty,
      bool installed,
    ) => _section(
      context,
      label,
      _rows(context, [
        if (games.isEmpty) _empty(context, empty),
        for (final (index, game) in games.indexed)
          _row(
            context,
            horizontal: _T.detailPanelPadding,
            icon: ClipRRect(
              borderRadius: const BorderRadiusDirectional.all(
                Radius.circular(_T.methodRadius),
              ),
              child: SizedBox.square(
                dimension: _T.gameIcon,
                child: game.artwork.startsWith('assets/')
                    ? Image.asset(
                        game.artwork,
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                        errorBuilder: (_, _, _) =>
                            const AssetAppIcon(AppIconId.sportsEsports),
                      )
                    : game.artwork.startsWith('https://') ||
                          game.artwork.startsWith('http://')
                    ? Image.network(
                        game.artwork,
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                        errorBuilder: (_, _, _) =>
                            const AssetAppIcon(AppIconId.sportsEsports),
                      )
                    : const AssetAppIcon(AppIconId.sportsEsports),
              ),
            ),
            title: game.title,
            titleSize: _T.badgeSize,
            titleWeight: FontWeight.w600,
            titleColor: _role(context, 'On Surface/Base'),
            subtitle: [
              if (game.category.isNotEmpty) game.category,
              if (game.rating case final rating?) '$rating ★',
              if (game.sizeMb case final size?)
                s.accountReferenceGameSize(
                  formatCount(size, languageCode: s.localeName),
                ),
            ].join(' · '),
            trailing: installed
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppButton(
                        elementId: 'account.games.installed-$index.open',
                        size: AppButtonSize.small,
                        label: s.accountReferenceOpen,
                        backgroundColor: _role(context, 'Surface/Base'),
                        foregroundColor: _role(context, 'On Surface/Emphasis'),
                        onPressed: onOpen != null && openable.contains(game.id)
                            ? () => onOpen!(game)
                            : null,
                      ),
                      Text(
                        s.accountDetailInstalled,
                        style: detailText(
                          context,
                          _T.statLabelSize,
                          color: _role(context, 'On Surface/Variant'),
                        ),
                      ),
                    ],
                  )
                : null,
          ),
      ], radius: _T.gameRadius),
    );
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: _T.detailGap),
      child: _stack([
        library(
          s.accountDetailInstalled,
          installed,
          s.accountReferenceNoInstalled,
          true,
        ),
        library(
          s.accountDetailSaved,
          bookmarks,
          s.accountReferenceNoBookmarks,
          false,
        ),
      ], gap: _T.surfaceGap),
    );
  }
}

class AccountWalletBody extends StatelessWidget {
  const AccountWalletBody({
    super.key,
    required this.data,
    required this.balance,
    required this.amount,
    required this.now,
    required this.onTopUp,
    required this.onHistory,
  });
  final AccountMenuData data;
  final Balance? balance;
  final String amount;
  final DateTime now;
  final VoidCallback onTopUp;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final currency = data['walletCurrency'] as String?;
    final muted = _role(context, 'On Surface/Base');
    String age(DateTime date) {
      final day = date.toLocal();
      final local = now.toLocal();
      final days = DateTime.utc(
        local.year,
        local.month,
        local.day,
      ).difference(DateTime.utc(day.year, day.month, day.day)).inDays;
      return switch (days) {
        0 => s.accountDetailToday,
        >= 7 => s.accountDetailWeeksAgo(days ~/ 7),
        > 0 => s.accountDetailDaysAgo(days),
        _ => DateFormat.MMMd(locale).format(day),
      };
    }

    Widget balancePill(
      AppIconId icon,
      Color fill,
      Color ink,
      int value,
      String unit,
    ) => DecoratedBox(
      decoration: const BoxDecoration(
        color: _T.walletHeroTile,
        borderRadius: BorderRadiusDirectional.all(
          Radius.circular(_T.statRadius),
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: _T.sectionGap,
          vertical: _T.statHorizontal,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: _T.statGap,
          children: [
            _plate(
              AssetAppIcon(icon, size: _T.statGlyph, color: ink),
              fill,
              size: _T.rowIcon,
              radius: _T.statRadius,
            ),
            Flexible(
              child: Text.rich(
                TextSpan(
                  text: '${formatCount(value, languageCode: s.localeName)}  ',
                  children: [
                    TextSpan(
                      text: unit,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        color: _T.walletHeroCaption,
                      ),
                    ),
                  ],
                ),
                style: detailText(
                  context,
                  _T.detailSize,
                  color: _T.walletHeroInk,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return _stack([
      _intro(context, s.accountReferenceWalletIntro),
      ClipRRect(
        borderRadius: const BorderRadiusDirectional.all(
          Radius.circular(_T.heroRadius),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _T.walletHero,
            border: Border.all(color: _T.walletHeroStroke),
            borderRadius: const BorderRadiusDirectional.all(
              Radius.circular(_T.heroRadius),
            ),
          ),
          child: CustomPaint(
            painter: const _WalletDots(),
            child: Stack(
              children: [
                PositionedDirectional(
                  end: _T.walletWatermarkEnd,
                  bottom: _T.walletWatermarkBottom,
                  child: SvgPicture.asset(
                    'assets/images/shop/figma/wallet.svg',
                    width: _T.walletWatermark,
                    height: _T.walletWatermark,
                    colorFilter: const ColorFilter.mode(
                      _T.walletWatermarkPaint,
                      BlendMode.srcIn,
                    ),
                    excludeFromSemantics: true,
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.all(_T.heroPadding),
                  child: _stack([
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(
                          width: _T.brandWidth,
                          child: SvgPicture.asset(
                            'assets/images/shop/receipt_logo.svg',
                            excludeFromSemantics: true,
                          ),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: _T.walletStatusFill,
                            borderRadius: BorderRadiusDirectional.circular(
                              _T.statRadius,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: _T.badgeHorizontal,
                              vertical: _T.statHorizontal,
                            ),
                            child: Row(
                              spacing: _T.statGap,
                              children: [
                                const AccountGlyph(
                                  'verified_user',
                                  size: _T.badgeSize,
                                  color: _T.walletStatusInk,
                                ),
                                Text(
                                  s.accountDetailActive,
                                  style: detailText(
                                    context,
                                    _T.badgeSize,
                                    color: _T.walletStatusInk,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      s.accountDetailWalletBalance,
                      style: detailText(
                        context,
                        _T.detailSize,
                        color: _T.walletHeroCaption,
                      ),
                    ),
                    Text(
                      amount,
                      style: detailText(
                        context,
                        _T.heroAmount,
                        color: _T.walletHeroInk,
                        weight: FontWeight.w700,
                      ),
                    ),
                    if (balance case final value?)
                      Wrap(
                        spacing: _T.sectionGap,
                        runSpacing: _T.sectionGap,
                        children: [
                          balancePill(
                            AppIconId.crown,
                            _T.pointsPlate,
                            _T.pointsInk,
                            value.points,
                            s.homePointsUnit,
                          ),
                          balancePill(
                            AppIconId.pokerChip,
                            _T.coinsPlate,
                            _T.coinsInk,
                            value.coins,
                            s.accountDetailCoinsUnit,
                          ),
                        ],
                      ),
                    const SizedBox(height: _T.sectionGap),
                    Row(
                      spacing: _T.sectionGap,
                      children: [
                        Expanded(
                          child: AppButton(
                            elementId: 'account.wallet.top-up',
                            label: s.accountReferenceTopUp,
                            family: AppButtonFamily.fill,
                            onPressed: onTopUp,
                          ),
                        ),
                        Flexible(
                          child: AppButton(
                            elementId: 'account.wallet.history',
                            label: s.accountDetailHistory,
                            type: AppButtonType.tonal,
                            onPressed: onHistory,
                          ),
                        ),
                      ],
                    ),
                  ]),
                ),
              ],
            ),
          ),
        ),
      ),
      _section(
        context,
        s.accountDetailPaymentMethods,
        _rows(context, [
          for (final method in data.methods)
            _row(
              context,
              icon: _plate(
                method.kind == 'card'
                    ? const AccountGlyph('credit_card', color: _T.languageInk)
                    : const SizedBox.square(
                        dimension: _T.rowIcon,
                        child: Stack(
                          children: [
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: AccountGlyph(
                                'mobile_2',
                                color: _T.walletGoldInk,
                              ),
                            ),
                            Align(
                              alignment: AlignmentDirectional.bottomEnd,
                              child: ColoredBox(
                                color: _T.walletMethodGold,
                                child: AccountGlyph(
                                  'receipt_long',
                                  size: _T.editGlyph,
                                  color: _T.walletGoldInk,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                method.kind == 'card'
                    ? _T.walletMethodBlue
                    : _T.walletMethodGold,
              ),
              title: [
                method.kind == 'card'
                    ? s.accountDetailCard
                    : s.accountDetailMobileBill,
                ?method.identifier,
              ].join(' '),
              subtitle: method.kind == 'card'
                  ? s.accountReferenceCardProvider
                  : s.accountReferenceBillProvider,
              trailing: method.primary
                  ? _badge(
                      context,
                      s.accountReferenceDefault,
                      _T.languageFill,
                      _T.languageInk,
                    )
                  : null,
            ),
          _row(
            context,
            icon: _plate(
              AssetAppIcon(AppIconId.add, color: muted),
              _role(context, 'Surface Container/High'),
            ),
            title: s.accountDetailAddCard,
            trailing: AssetAppIcon(
              AppIconId.chevronRight,
              size: _T.statGlyph,
              color: muted,
            ),
          ),
        ]),
      ),
      _section(
        context,
        s.accountDetailActivity,
        _rows(context, [
          if (data.activity.isEmpty) _empty(context, s.accountDetailEmpty),
          for (final tx in data.activity)
            _row(
              context,
              titleSize: _T.walletActivityTitle,
              titleWeight: FontWeight.w600,
              icon: _plate(
                AccountGlyph(
                  switch ((tx.kind, tx.method)) {
                    ('topup', 'mobile') => 'sim_card',
                    ('topup', _) => 'credit_card',
                    ('purchase', _) => 'toll',
                    ('seasonReward', _) => 'redeem',
                    _ => 'receipt_long',
                  },
                  size: _T.walletActivityGlyph,
                  color: tx.minor >= 0 ? _T.walletCreditInk : muted,
                ),
                tx.minor >= 0
                    ? _T.walletMethodGreen
                    : _role(context, 'Surface Container/High'),
                size: _T.walletActivityPlate,
              ),
              title: switch ((tx.kind, tx.coinCount)) {
                ('topup', _) => s.accountDetailActivityTopUp,
                ('purchase', final int count) when count > 0 =>
                  s.accountDetailBoughtCoins(
                    formatCount(
                      count,
                      languageCode: Localizations.localeOf(context)
                          .languageCode,
                    ),
                  ),
                ('purchase', _) => s.accountReferenceCoinPurchase,
                ('seasonReward', _) => s.accountDetailSeasonReward,
                _ => s.accountDetailActivityUnknown,
              },
              subtitle: [
                switch (tx.method) {
                  'card' => s.accountDetailActivityBank,
                  'mobile' => s.accountDetailActivityMobile,
                  'store' => s.accountDetailActivityStore,
                  'rewardsPass' => s.accountDetailRewardsPass,
                  _ => s.accountMenuWallet,
                },
                if (tx.date case final date?) age(date),
              ].join(' · '),
              trailing: currency == null
                  ? null
                  : Text(
                      '${tx.minor >= 0 ? '+' : '−'}${NumberFormat.simpleCurrency(locale: locale, name: currency).format(tx.minor.abs() / 100)}',
                      style: detailText(
                        context,
                        _T.detailSize,
                        color: tx.minor >= 0 ? _T.walletCreditInk : null,
                        weight: FontWeight.w700,
                      ),
                    ),
            ),
        ]),
        key: const ValueKey('account.wallet.activity-section'),
      ),
    ], gap: _T.surfaceGap);
  }
}

class _WalletDots extends CustomPainter {
  const _WalletDots();
  @override
  void paint(Canvas canvas, Size size) {
    final dots = Paint()..color = _T.walletHeroDot;
    for (var y = _T.dotPitch; y < size.height; y += _T.dotPitch) {
      for (var x = _T.dotPitch; x < size.width; x += _T.dotPitch) {
        canvas.drawCircle(Offset(x, y), _T.dotRadius, dots);
      }
    }
  }

  @override
  bool shouldRepaint(_WalletDots oldDelegate) => false;
}

class AccountInviteBody extends StatelessWidget {
  const AccountInviteBody({
    super.key,
    required this.data,
    required this.copied,
    this.onCopy,
    this.onShare,
  });
  final AccountMenuData data;
  final bool copied;
  final VoidCallback? onCopy, onShare;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final muted = _role(context, 'On Surface/Base');
    final ink = _role(context, 'On Surface/Emphasis');
    final line = _role(context, 'Outline/Variant');
    String count(Object? number) => number is int
        ? formatCount(number, languageCode: s.localeName)
        : s.homeValueUnknown;
    return _stack([
      _intro(context, s.accountDetailInviteDescription),
      _surface(
        context,
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: _T.heroPadding,
            vertical: _T.heroVertical,
          ),
          child: _stack([
            Align(
              child: _plate(
                SvgPicture.asset(
                  'assets/images/shop/figma/physical_gift.svg',
                  width: _T.methodIcon,
                  height: _T.methodIcon,
                  excludeFromSemantics: true,
                  colorFilter: const ColorFilter.mode(
                    _T.walletHeroInk,
                    BlendMode.srcIn,
                  ),
                ),
                _T.referralGift,
                size: _T.inviteGift,
                radius: _T.inviteGiftRadius,
              ),
            ),
            const SizedBox(height: _T.sectionGap),
            Text(
              s.accountDetailInviteCode,
              textAlign: TextAlign.center,
              style: detailText(context, _T.badgeSize, color: muted),
            ),
            CustomPaint(
              foregroundPainter: _InviteCodeBorder(line),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: _role(context, 'Surface/Base'),
                  borderRadius: const BorderRadiusDirectional.all(
                    Radius.circular(_T.gameRadius),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(_T.cardPadding),
                  child: Text(
                    data['inviteCode'] as String? ?? s.homeValueUnknown,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    style: detailText(
                      context,
                      _T.inviteCodeSize,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            Row(
              spacing: _T.sectionGap,
              children: [
                Expanded(
                  child: AccountAction(
                    elementId: 'account.invite.copy',
                    label: copied
                        ? s.accountDetailCopied
                        : s.accountDetailCopyShort,
                    paint: _T.languageInk,
                    style: detailText(
                      context,
                      _T.bodySize,
                      color: _T.walletHeroInk,
                      weight: FontWeight.w700,
                    ),
                    icon: const AccountGlyph(
                      'content_copy',
                      color: _T.walletHeroInk,
                    ),
                    onPressed: onCopy,
                  ),
                ),
                Expanded(
                  child: AppButton(
                    elementId: 'account.invite.share',
                    label: s.accountDetailShare,
                    backgroundColor: _role(context, 'Surface Container/High'),
                    foregroundColor: ink,
                    icon: const AssetAppIcon(AppIconId.share),
                    iconMode: ButtonIconMode.fill,
                    onPressed: onShare,
                  ),
                ),
              ],
            ),
          ]),
        ),
        radius: _T.heroRadius,
      ),
      _surface(
        context,
        Padding(
          padding: const EdgeInsetsDirectional.all(_T.cardPadding),
          child: Row(
            children: [
              for (final (index, (label, key)) in [
                (s.accountDetailInvited, 'invited'),
                (s.accountDetailJoined, 'inviteJoined'),
                (s.accountDetailEarned, 'inviteEarned'),
              ].indexed)
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: BorderDirectional(
                        start: index == 0
                            ? BorderSide.none
                            : BorderSide(color: line),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          count(data[key]),
                          style: detailText(
                            context,
                            _T.headingSize,
                            color: index == 2 ? _T.walletInk : ink,
                            weight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          style: detailText(
                            context,
                            _T.badgeSize,
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      _section(
        context,
        s.accountDetailMilestones,
        _rows(context, [
          if (data.milestones.isEmpty) _empty(context, s.accountDetailEmpty),
          for (final milestone in data.milestones)
            Padding(
              padding: const EdgeInsetsDirectional.all(_T.detailPanelPadding),
              child: Row(
                spacing: _T.topInset,
                children: [
                  _plate(
                    milestone.progress >= milestone.target
                        ? const AssetAppIcon(
                            AppIconId.check,
                            color: _T.coinsInk,
                          )
                        : AccountGlyph('flag', color: muted),
                    milestone.progress >= milestone.target
                        ? _T.coinsPlate
                        : _role(context, 'Surface Container/High'),
                  ),
                  Expanded(
                    child: _stack([
                      Text(
                        s.accountReferenceMilestone(count(milestone.target)),
                        style: detailText(
                          context,
                          _T.bodySize,
                          weight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        milestone.reward,
                        style: detailText(context, _T.badgeSize, color: muted),
                      ),
                      LinearProgressIndicator(
                        minHeight: _T.progressHeight,
                        borderRadius: const BorderRadiusDirectional.all(
                          Radius.circular(_T.progressHeight),
                        ),
                        value: (milestone.progress / milestone.target).clamp(
                          0.0,
                          1.0,
                        ),
                        backgroundColor: _role(
                          context,
                          'Surface Container/Highest',
                        ),
                        color: _T.languageInk,
                      ),
                    ]),
                  ),
                  Text(
                    '${count(milestone.progress)}/${count(milestone.target)}',
                    style: detailText(
                      context,
                      _T.detailSize,
                      color: muted,
                      weight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
        ]),
      ),
      _section(
        context,
        s.accountDetailInvites,
        _rows(context, [
          if (data.invites.isEmpty) _empty(context, s.accountDetailEmpty),
          for (final invite in data.invites)
            _row(
              context,
              icon: const AssetAppIcon(AppIconId.person),
              title: invite.name,
              subtitle: invite.state,
            ),
        ]),
      ),
      _section(
        context,
        s.accountDetailAmbassador,
        _surface(
          context,
          Padding(
            padding: const EdgeInsetsDirectional.all(_T.detailPanelPadding),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: _T.cardPadding,
              children: [
                const AccountGlyph(
                  'workspace_premium',
                  size: _T.ambassadorGlyph,
                  color: _T.ambassadorAmber,
                ),
                Expanded(
                  child: _stack([
                    Text(
                      data['ambassadorTitle'] as String? ??
                          s.accountDetailAmbassador,
                      style: detailText(
                        context,
                        _T.ambassadorTitleSize,
                        weight: FontWeight.w700,
                      ),
                    ),
                    if (data['ambassadorDescription']
                        case final String description)
                      Text(
                        description,
                        style: detailText(
                          context,
                          _T.ambassadorDescriptionSize,
                          color: muted,
                        ).copyWith(height: _T.ambassadorDescriptionHeight),
                      ),
                    if ((data['ambassadorProgress'], data['ambassadorTarget'])
                        case (final int progress, final int target)
                        when target > 0) ...[
                      LinearProgressIndicator(
                        value: (progress / target).clamp(0.0, 1.0),
                        minHeight: _T.progressHeight,
                        borderRadius: BorderRadiusDirectional.circular(
                          _T.progressHeight,
                        ),
                        backgroundColor: _role(
                          context,
                          'Surface Container/Highest',
                        ),
                        color: _T.ambassadorAmber,
                      ),
                      Text(
                        '${count(progress)}/${count(target)}',
                        style: detailText(context, _T.badgeSize, color: muted),
                      ),
                    ],
                  ]),
                ),
              ],
            ),
          ),
        ),
        key: const ValueKey('account.invite.ambassador-section'),
      ),
      Padding(
        padding: const EdgeInsetsDirectional.only(top: _T.detailPanelPadding),
        child: _section(
          context,
          s.accountDetailHow,
          _stack([
            for (final (index, step) in [
              s.accountDetailHowOne,
              s.accountDetailHowTwo,
              s.accountDetailHowThree,
            ].indexed)
              _surface(
                context,
                _row(
                  context,
                  icon: SizedBox.square(
                    dimension: _T.stepNumber,
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: _T.languageInk,
                      ),
                      child: Center(
                        child: Text(
                          count(index + 1),
                          style: detailText(
                            context,
                            _T.detailSize,
                            color: _T.walletHeroInk,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  title: step,
                  titleWeight: FontWeight.w500,
                ),
                radius: _T.gameRadius,
              ),
          ], gap: _T.stepGap),
        ),
      ),
    ], gap: _T.headingGap);
  }
}

class _InviteCodeBorder extends CustomPainter {
  const _InviteCodeBorder(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(_T.gameRadius),
        ),
      );
    final ink = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _T.divider;
    for (final metric in outline.computeMetrics()) {
      for (double start = 0; start < metric.length; start += _T.sectionGap) {
        canvas.drawPath(
          metric.extractPath(
            start,
            (start + _T.statGap).clamp(0.0, metric.length),
          ),
          ink,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_InviteCodeBorder oldDelegate) =>
      oldDelegate.color != color;
}

class AccountPlusBody extends StatelessWidget {
  const AccountPlusBody({
    super.key,
    required this.benefits,
    required this.prices,
    required this.selected,
    required this.onChanged,
    this.active = false,
  });
  final List<PlusBenefit> benefits;
  final List<({String amount, String? unit})> prices;
  final int selected;
  final ValueChanged<int> onChanged;
  final bool active;

  static const _bannerGradient = LinearGradient(
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
    colors: [_T.plusBlue, _T.plusPurple, _T.plusPink],
  );
  static const _actionGradient = LinearGradient(
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
    colors: [_T.plusPurple, _T.plusBlue, _T.plusTeal],
  );

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return _stack([
      _intro(context, s.accountDetailPlusSubtitle),
      DecoratedBox(
        decoration: const BoxDecoration(
          gradient: _bannerGradient,
          borderRadius: BorderRadiusDirectional.all(
            Radius.circular(_T.plusBannerRadius),
          ),
        ),
        child: Container(
          constraints: const BoxConstraints(minHeight: _T.plusBannerHeight),
          alignment: Alignment.center,
          padding: const EdgeInsetsDirectional.all(_T.plusBannerPadding),
          child: _stack([
            const Align(
              child: AccountGlyph(
                'diamond_shine',
                size: _T.plusBannerIcon,
                color: _T.walletHeroInk,
              ),
            ),
            Text(
              s.accountDetailPlusTitle,
              textAlign: TextAlign.center,
              style: detailText(
                context,
                _T.headingTitleSize,
                color: _T.walletHeroInk,
                weight: FontWeight.w800,
              ),
            ),
            Text(
              active ? s.accountDetailActive : s.accountDetailTrial,
              textAlign: TextAlign.center,
              style: detailText(
                context,
                _T.plusPlanSize,
                color: _T.walletHeroInk,
                weight: FontWeight.w400,
              ),
            ),
          ]),
        ),
      ),
      _rows(context, [
        for (final benefit in benefits)
          _row(
            context,
            icon: _plate(
              switch (benefit.kind) {
                'quest-points' => const AccountGlyph(
                  'bolt',
                  color: _T.plusHero,
                ),
                'season' => const AssetAppIcon(
                  AppIconId.trophy,
                  color: _T.plusHero,
                ),
                'coins' => const AssetAppIcon(
                  AppIconId.crown,
                  color: _T.plusHero,
                ),
                'avatars' => const AssetAppIcon(
                  AppIconId.person,
                  color: _T.plusHero,
                ),
                'no-ads' => const AccountGlyph('ad_off', color: _T.plusHero),
                _ => const AssetAppIcon(AppIconId.verified, color: _T.plusHero),
              },
              _T.plusLavender,
              size: _T.plusPlate,
              radius: _T.badgeRadius,
            ),
            title: benefit.label,
            trailing: AssetAppIcon(
              AppIconId.verified,
              color: _role(context, 'On Surface/Emphasis'),
            ),
          ),
      ]),
      if (!active) ...[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: _T.stepGap,
          children: [
            for (final (index, label) in [
              s.accountDetailMonthly,
              s.accountDetailYearly,
            ].indexed)
              Expanded(
                child: Semantics(
                  selected: selected == index,
                  child: PressAction(
                    style: const ButtonStyle(
                      padding: WidgetStatePropertyAll(EdgeInsets.zero),
                    ),
                    onPressed: () => onChanged(index),
                    child: AnimatedContainer(
                      duration:
                          MediaQuery.disableAnimationsOf(context) ||
                              MediaQuery.accessibleNavigationOf(context)
                          ? Duration.zero
                          : GamesComponentMotion.switchChange,
                      curve: Curves.easeInOutCubic,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: _actionGradient.begin,
                          end: _actionGradient.end,
                          colors: _actionGradient.colors
                              .map(
                                (color) => selected == index
                                    ? color
                                    : _role(context, 'Outline/Variant'),
                              )
                              .toList(),
                        ),
                        borderRadius: const BorderRadiusDirectional.all(
                          Radius.circular(_T.cardPadding),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.all(
                          _T.plusOutline,
                        ),
                        child: _surface(
                          context,
                          Container(
                            constraints: const BoxConstraints(
                              minHeight: _T.plusPlanHeight - 2 * _T.plusOutline,
                            ),
                            padding: const EdgeInsetsDirectional.all(
                              _T.cardPadding,
                            ),
                            child: Row(
                              spacing: _T.statGap,
                              children: [
                                Expanded(
                                  child: _stack([
                                    Text(
                                      label,
                                      style: detailText(
                                        context,
                                        _T.plusPlanSize,
                                        color: _role(
                                          context,
                                          'On Surface/Variant',
                                        ),
                                      ),
                                    ),
                                    Text.rich(
                                      TextSpan(
                                        text: prices[index].amount,
                                        children: [
                                          if (prices[index].unit
                                              case final unit?)
                                            TextSpan(
                                              text: ' $unit',
                                              style: TextStyle(
                                                color: _role(
                                                  context,
                                                  'On Surface/Base',
                                                ),
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                        ],
                                      ),
                                      style: detailText(
                                        context,
                                        _T.plusPlanSize,
                                        weight: FontWeight.w600,
                                      ),
                                    ),
                                  ], gap: _T.badgeVertical),
                                ),
                                SizedBox.square(
                                  dimension: _T.detailGlyph,
                                  child: AnimatedOpacity(
                                    opacity: selected == index ? 1 : 0,
                                    duration:
                                        MediaQuery.disableAnimationsOf(
                                              context,
                                            ) ||
                                            MediaQuery.accessibleNavigationOf(
                                              context,
                                            )
                                        ? Duration.zero
                                        : GamesComponentMotion.switchChange,
                                    child: AccountGlyph(
                                      'check_circle',
                                      size: _T.detailGlyph,
                                      color: _role(
                                        context,
                                        'On Surface/Emphasis',
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          radius: _T.cardPadding - _T.plusOutline,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        AccountAction(
          elementId: 'account.plus.trial',
          label: s.accountDetailTrialAction,
          gradient: _actionGradient,
          style: detailText(
            context,
            _T.bodySize,
            color: _T.walletHeroInk,
            weight: FontWeight.w700,
          ),
          onPressed: null,
        ),
      ],
    ], gap: _T.headingGap);
  }
}
