import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/balance/balance.dart';
import '../../../../shared/formatting/numbers.dart';
import '../../../../shared/navigation/app_locations.dart';
import '../../../../shared/navigation/push_once.dart';
import '../../../../shared/profile/profile.dart';
import '../../../../shared/widgets/player_avatar.dart';
import 'account_destinations.dart';
import 'account_menu_providers.dart';
import 'account_menu_v2_screen.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';

typedef _Tokens = AccountMenuTokens;

class AccountMenuScreen extends StatelessWidget {
  const AccountMenuScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const AccountMenuV2Screen()
      : const _LegacyAccountMenuScreen();
}

/// D-231: retain existing Light until the matching v2 source is supplied.
class _LegacyAccountMenuScreen extends ConsumerWidget {
  const _LegacyAccountMenuScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final profile = ref.watch(profileProvider).value;
    final balance = ref.watch(balanceProvider).value;
    final data = ref.watch(accountMenuDataProvider).value;
    void open(String path) =>
        pushOnce<void>(context, path, origin: RouteOrigin.account);
    final username = profile?.username.trim() ?? '';
    final name = username.isEmpty
        ? profile?.displayName.trim() ?? ''
        : username;
    final unknown = strings.homeValueUnknown;
    String amount(int? value) =>
        value == null ? unknown : formatCount(value, languageCode: language);
    final theme = Theme.of(context);
    final roles = SkinTheme.of(context).valuesFor(theme.brightness);
    final palette = _MenuPalette(
      panel: roles.color('Surface Container/Base'),
      raised: roles.color('Surface Container/High'),
      ink: roles.color('On Surface/Emphasis'),
      muted: roles.color('On Surface/Base'),
      line: roles.color('Outline/Variant'),
      accent: theme.brightness == Brightness.light
          ? _Tokens.languageLightInk
          : _Tokens.languageInk,
      accentPanel: _Tokens.languageFill,
      danger: theme.brightness == Brightness.light
          ? _Tokens.signOutLightInk
          : _Tokens.signOutInk,
      light: theme.brightness == Brightness.light,
    );

    return PageScaffold(
      elementId: 'account.menu.page',
      layout: PageScaffoldLayout.viewport,
      child: ColoredBox(
        color: palette.light
            ? _Tokens.lightBackground
            : roles.color('Surface/Base'),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: SizeClass.of(context) == SizeClass.compact
                    ? double.infinity
                    : AdaptiveTokens.contentMaxWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: _Tokens.topInset,
                      ),
                      child: SizedBox(
                        height: _Tokens.topBar,
                        width: _Tokens.closeTarget,
                        child: Tooltip(
                          message: MaterialLocalizations.of(context)
                              .closeButtonTooltip,
                          child: PressAction(
                            key: const ValueKey('account.menu.close'),
                            onPressed: () {
                              final router = GoRouter.of(context);
                              if (router.canPop()) {
                                router.pop();
                              } else {
                                router.go(AppLocations.home);
                              }
                            },
                            style: const ButtonStyle(
                              padding: WidgetStatePropertyAll(EdgeInsets.zero),
                              shape: WidgetStatePropertyAll(CircleBorder()),
                            ),
                            child: AssetAppIcon(
                              AppIconId.close,
                              size: _Tokens.rowIcon,
                              color: palette.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      key: const ValueKey('account.menu.scroll'),
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        _Tokens.inset,
                        0,
                        _Tokens.inset,
                        _Tokens.footer,
                      ),
                      children: [
                        _IdentityCard(
                          name: name,
                          unknown: unknown,
                          profile: profile,
                          contact: data?['contact'] as String?,
                          avatarTheme: data?['avatarTheme'] as int?,
                          switchLabel: strings.accountMenuSwitch,
                          onSwitch: () =>
                              open(AppLocations.accountDestination('switch')),
                          onEdit: () =>
                              open(AppLocations.accountDestination('edit')),
                          palette: palette,
                        ),
                        const SizedBox(
                          height: _Tokens.sectionGap + _Tokens.badgeVertical,
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: _Tokens.sectionGap,
                          children: [
                            Expanded(
                              child: _Stat(
                                label: strings.accountMenuPoints,
                                value: amount(balance?.points),
                                plate: _Tokens.pointsPlate,
                                ink: _Tokens.pointsInk,
                                icon: AppIconId.crown,
                                palette: palette,
                              ),
                            ),
                            Expanded(
                              child: _Stat(
                                label: strings.accountMenuCoins,
                                value: amount(balance?.coins),
                                plate: _Tokens.coinsPlate,
                                ink: _Tokens.coinsInk,
                                icon: AppIconId.pokerChip,
                                palette: palette,
                              ),
                            ),
                            Expanded(
                              child: _Stat(
                                label: strings.accountMenuLevel,
                                value: amount(data?['level'] as int?),
                                plate: _Tokens.levelPlate,
                                ink: _Tokens.levelInk,
                                artwork: const _AccountArtwork(
                                  'military_tech',
                                  color: _Tokens.levelInk,
                                ),
                                palette: palette,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: _Tokens.sectionGap),
                        _Panel(
                          palette: palette,
                          children: [
                            _MenuRow(
                              label: strings.accountMenuManage,
                              onPressed: () =>
                                  open(AppLocations.accountDestination('edit')),
                              artwork: SvgPicture.asset(
                                'assets/images/shop/receipt_logo.svg',
                                excludeFromSemantics: true,
                              ),
                              palette: palette,
                              standalone: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: _Tokens.sectionGap),
                        _Panel(
                          palette: palette,
                          children: [
                            _MenuRow(
                              label: strings.accountMenuPlus,
                              onPressed: () =>
                                  open(AppLocations.accountDestination('plus')),
                              artwork: _AccountArtwork(
                                'auto_awesome',
                                color: palette.ink,
                              ),
                              palette: palette,
                              standalone: true,
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: _Tokens.sectionGap + _Tokens.groupGap,
                        ),
                        _Panel(
                          palette: palette,
                          children: [
                            _MenuRow(
                              label: strings.accountMenuProfile,
                              onPressed: () => open(AppLocations.profile),
                              icon: AppIconId.person,
                              palette: palette,
                            ),
                            _MenuRow(
                              label: strings.accountMenuWallet,
                              onPressed: () => open(
                                AppLocations.accountDestination('wallet'),
                              ),
                              artwork: SvgPicture.asset(
                                'assets/images/shop/figma/wallet.svg',
                                colorFilter: ColorFilter.mode(
                                  palette.ink,
                                  BlendMode.srcIn,
                                ),
                                excludeFromSemantics: true,
                              ),
                              badge: accountWalletLabel(context, data),
                              wallet: true,
                              palette: palette,
                            ),
                            _MenuRow(
                              label: strings.accountMenuGames,
                              onPressed: () => open(
                                AppLocations.accountDestination('games'),
                              ),
                              icon: AppIconId.sportsEsports,
                              palette: palette,
                            ),
                            _MenuRow(
                              label: strings.accountMenuInvite,
                              onPressed: () => open(
                                AppLocations.accountDestination('invite'),
                              ),
                              artwork: _AccountArtwork(
                                'person_add',
                                color: palette.ink,
                              ),
                              palette: palette,
                            ),
                            _MenuRow(
                              label: strings.accountMenuHistory,
                              onPressed: () => open(AppLocations.shopHistory),
                              artwork: _AccountArtwork(
                                'receipt_long',
                                color: palette.ink,
                              ),
                              palette: palette,
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: _Tokens.sectionGap + _Tokens.groupGap,
                        ),
                        _Panel(
                          palette: palette,
                          children: [
                            _MenuRow(
                              label: strings.accountMenuLanguage,
                              onPressed: () => open(
                                AppLocations.accountDestination('settings'),
                              ),
                              artwork: _AccountArtwork(
                                'translate',
                                color: palette.ink,
                              ),
                              badge: strings.accountMenuCurrentLanguage,
                              palette: palette,
                            ),
                            _MenuRow(
                              label: strings.accountMenuSettings,
                              onPressed: () => open(
                                AppLocations.accountDestination('settings'),
                              ),
                              artwork: _AccountArtwork(
                                'settings',
                                color: palette.ink,
                              ),
                              palette: palette,
                            ),
                            _MenuRow(
                              label: strings.accountMenuHelp,
                              onPressed: () =>
                                  open(AppLocations.accountDestination('help')),
                              artwork: _AccountArtwork(
                                'support_agent',
                                color: palette.ink,
                              ),
                              palette: palette,
                            ),
                            _MenuRow(
                              label: strings.accountMenuSignOut,
                              onPressed: () => open(
                                AppLocations.accountDestination('signout'),
                              ),
                              artwork: _AccountArtwork(
                                'logout',
                                color: palette.danger,
                              ),
                              danger: true,
                              palette: palette,
                            ),
                          ],
                        ),
                        const SizedBox(height: _Tokens.cardPadding),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: _Tokens.sectionGap,
                          children: [
                            for (final (label, doc) in [
                              (strings.accountMenuTerms, 'terms'),
                              (strings.accountMenuPrivacy, 'privacy'),
                            ])
                              PressAction(
                                onPressed: () => open('/legal/$doc'),
                                style: const ButtonStyle(),
                                child: Text(
                                  label,
                                  style: _text(
                                    context,
                                    palette.muted,
                                    _Tokens.detailSize,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

TextStyle _text(
  BuildContext context,
  Color color,
  double size, [
  FontWeight weight = FontWeight.w500,
]) => TextStyle(
  fontFamily: BundledTypography.family(
    persian: Localizations.localeOf(context).languageCode == 'fa',
  ),
  fontFamilyFallback: BundledTypography.persianFallback,
  color: color,
  fontSize: size,
  fontWeight: weight,
);

class _MenuPalette {
  const _MenuPalette({
    required this.panel,
    required this.raised,
    required this.ink,
    required this.muted,
    required this.line,
    required this.accent,
    required this.accentPanel,
    required this.danger,
    required this.light,
  });
  final Color panel, raised, ink, muted, line, accent, accentPanel, danger;
  final bool light;
}

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({
    required this.name,
    required this.unknown,
    required this.profile,
    required this.switchLabel,
    required this.onSwitch,
    required this.onEdit,
    this.contact,
    this.avatarTheme,
    required this.palette,
  });
  final String name, unknown, switchLabel;
  final Profile? profile;
  final VoidCallback onSwitch, onEdit;
  final String? contact;
  final int? avatarTheme;
  final _MenuPalette palette;

  @override
  Widget build(BuildContext context) {
    final avatar = profile?.avatar;
    return _Panel(
      palette: palette,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.all(_Tokens.cardPadding),
          child: Row(
            spacing: _Tokens.rowGap,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  if (name.isNotEmpty ||
                      avatar?.mode == PlayerAvatarMode.character)
                    PlayerAvatar(
                      letter: name,
                      theme: avatarTheme ?? avatar?.theme ?? 0,
                      character: avatar?.mode == PlayerAvatarMode.character
                          ? avatar!.character
                          : null,
                      size: PlayerAvatarSize.medium,
                    )
                  else
                    _Plate(
                      size: PlayerAvatarSize.medium.extent,
                      fill: palette.raised,
                      child: AssetAppIcon(
                        AppIconId.person,
                        size: _Tokens.rowIcon,
                        color: palette.muted,
                      ),
                    ),
                  PositionedDirectional(
                    end: _Tokens.editEnd,
                    bottom: _Tokens.editBottom,
                    child: GestureDetector(
                      onTap: onEdit,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: palette.raised,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: palette.panel,
                            width: _Tokens.editRing,
                          ),
                        ),
                        child: SizedBox.square(
                          dimension: _Tokens.editPlate,
                          child: Center(
                            child: AssetAppIcon(
                              AppIconId.edit,
                              size: _Tokens.editGlyph,
                              color: palette.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isEmpty ? unknown : name,
                      style: _text(
                        context,
                        palette.ink,
                        _Tokens.nameSize,
                        FontWeight.w600,
                      ),
                    ),
                    Text(
                      contact ?? unknown,
                      textDirection: TextDirection.ltr,
                      style: _text(context, palette.muted, _Tokens.detailSize),
                    ),
                  ],
                ),
              ),
              Semantics(
                key: const ValueKey('account.menu.switch'),
                button: true,
                label: switchLabel,
                onTap: onSwitch,
                child: GestureDetector(
                  onTap: onSwitch,
                  child: _Plate(
                    size: _Tokens.switchPlate,
                    fill: palette.raised,
                    child: AssetAppIcon(
                      AppIconId.chevronDown,
                      size: _Tokens.statGlyph,
                      color: palette.ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Plate extends StatelessWidget {
  const _Plate({required this.size, required this.fill, required this.child});
  final double size;
  final Color fill;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
      child: Center(child: child),
    ),
  );
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    required this.plate,
    required this.ink,
    this.icon,
    this.artwork,
    required this.palette,
  });
  final String label, value;
  final Color plate, ink;
  final AppIconId? icon;
  final Widget? artwork;
  final _MenuPalette palette;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: palette.panel,
      borderRadius: const BorderRadiusDirectional.all(
        Radius.circular(_Tokens.statRadius),
      ),
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: _Tokens.statHorizontal,
        vertical: _Tokens.statVertical,
      ),
      child: Column(
        spacing: _Tokens.statGap,
        children: [
          _Plate(
            size: _Tokens.statPlate,
            fill: plate,
            child: SizedBox.square(
              dimension: _Tokens.statGlyph,
              child:
                  artwork ??
                  AssetAppIcon(icon!, size: _Tokens.statGlyph, color: ink),
            ),
          ),
          Text(
            value,
            textAlign: TextAlign.center,
            style: _text(
              context,
              palette.ink,
              _Tokens.bodySize,
              FontWeight.w700,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: _text(context, palette.muted, _Tokens.statLabelSize),
          ),
        ],
      ),
    ),
  );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.palette, required this.children});
  final _MenuPalette palette;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: palette.panel,
      borderRadius: const BorderRadiusDirectional.all(
        Radius.circular(_Tokens.cardRadius),
      ),
    ),
    child: Column(
      children: [
        for (final (index, child) in children.indexed) ...[
          if (index > 0)
            Divider(
              height: _Tokens.divider,
              thickness: _Tokens.divider,
              color: palette.line,
            ),
          child,
        ],
      ],
    ),
  );
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.label,
    required this.onPressed,
    required this.palette,
    this.icon,
    this.artwork,
    this.badge,
    this.standalone = false,
    this.wallet = false,
    this.danger = false,
  });
  final String label;
  final VoidCallback onPressed;
  final _MenuPalette palette;
  final AppIconId? icon;
  final Widget? artwork;
  final String? badge;
  final bool standalone, wallet, danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? palette.danger : palette.ink;
    final glyph = icon;
    final caption = badge;
    return PressAction(
      onPressed: onPressed,
      style: const ButtonStyle(
        padding: WidgetStatePropertyAll(EdgeInsets.zero),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder()),
        minimumSize: WidgetStatePropertyAll(Size.zero),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: standalone ? _Tokens.actionHeight : _Tokens.rowHeight,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: _Tokens.rowPadding,
            vertical: _Tokens.sectionGap,
          ),
          child: Row(
            spacing: _Tokens.rowGap,
            children: [
              SizedBox.square(
                dimension: _Tokens.rowIcon,
                child:
                    artwork ??
                    (glyph == null
                        ? null
                        : AssetAppIcon(
                            glyph,
                            style: AppIconStyle.outline,
                            size: _Tokens.rowIcon,
                            color: color,
                          )),
              ),
              Expanded(
                child: Text(
                  label,
                  style: _text(context, color, _Tokens.bodySize),
                ),
              ),
              if (caption != null)
                Flexible(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: wallet
                            ? _Tokens.walletFill
                            : palette.accentPanel,
                        borderRadius: const BorderRadiusDirectional.all(
                          Radius.circular(_Tokens.badgeRadius),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: _Tokens.badgeHorizontal,
                          vertical: _Tokens.badgeVertical,
                        ),
                        child: Text(
                          caption,
                          textAlign: TextAlign.center,
                          style: _text(
                            context,
                            wallet
                                ? (palette.light
                                      ? _Tokens.walletLightInk
                                      : _Tokens.walletInk)
                                : palette.accent,
                            _Tokens.badgeSize,
                            FontWeight.w600,
                          ),
                        ),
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
}

class _AccountArtwork extends StatelessWidget {
  const _AccountArtwork(this.name, {required this.color});
  final String name;
  final Color color;
  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/images/account_menu/$name.svg',
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    excludeFromSemantics: true,
  );
}
