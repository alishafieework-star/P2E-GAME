import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:p2e_design_system/design_system.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/time/clock.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/navigation/app_locations.dart';
import '../../../../shared/navigation/push_once.dart';
import '../../../../shared/balance/balance.dart';
import '../../../../shared/formatting/digits.dart';
import '../../../../shared/formatting/numbers.dart';
import '../../../../shared/profile/profile.dart';
import '../../../../shared/widgets/player_avatar.dart';
import '../../../../shared/widgets/confirmation_toast.dart';
import '../domain/account_menu_data.dart';
import '../domain/account_sessions.dart';
import 'account_menu_providers.dart';
import 'account_signout_sheet.dart';
import 'account_help_sheet.dart';
import 'account_switcher_sheet.dart';
import 'account_switcher_controller.dart';
import '../../../../shared/session/session.dart';
import 'account_reference_pages.dart';
import '../domain/account_destination_models.dart';
import 'widgets/account_chrome.dart';
import 'widgets/account_edit_field.dart';
import 'account_followups.dart';
import 'account_profile_body.dart';

typedef RecentProfileGame = ({
  String id,
  String title,
  String creator,
  String rating,
  String ratingLabel,
  String reward,
  String rewardUnit,
  ImageProvider image,
  VoidCallback open,
});

typedef RecentProfileGameBuilder = Widget Function(RecentProfileGame game);

typedef _T = AccountMenuTokens;

enum AccountDestination {
  edit,
  plus,
  wallet,
  games,
  invite,
  settings,
  help,
  switchAccount,
  addAccount,
  signout,
  profile,
  achievements,
  topUp,
  security,
  changePassword,
  otherDevices,
  linked,
  responsible,
  takeBreak,
  deleteAccount,
  supportChat;

  String get slug => switch (this) {
    switchAccount => 'switch',
    addAccount => 'add-account',
    topUp => 'top-up',
    changePassword => 'change-password',
    otherDevices => 'other-devices',
    linked => 'linked-accounts',
    responsible => 'responsible-play',
    takeBreak => 'take-a-break',
    deleteAccount => 'delete-account',
    supportChat => 'support-chat',
    _ => name,
  };
  bool get sheet => switch (this) {
    help ||
    switchAccount ||
    signout ||
    topUp ||
    changePassword ||
    otherDevices ||
    takeBreak ||
    deleteAccount => true,
    _ => false,
  };

  String title(AppLocalizations s) => switch (this) {
    edit => s.accountDetailEdit,
    plus => s.accountDetailPlusTitle,
    wallet => s.accountMenuWallet,
    games => s.accountMenuGames,
    invite => s.accountMenuInvite,
    settings => s.accountMenuSettings,
    help => s.accountDetailNeedHelp,
    switchAccount => s.accountMenuSwitch,
    addAccount => s.accountFlowAddAccountTitle,
    signout => s.accountDetailExitTitle,
    profile => s.accountMenuProfile,
    achievements => s.accountFlowAchievements,
    topUp => s.accountFlowTopUpTitle,
    security => s.accountDetailSecurity,
    changePassword => s.accountFlowChangePassword,
    otherDevices => s.accountFlowOtherDevices,
    linked => s.accountDetailLinked,
    responsible => s.accountDetailLimits,
    takeBreak => s.accountFlowTakeBreak,
    deleteAccount => s.accountDetailDelete,
    supportChat => s.accountFlowSupportChat,
  };
}

String accountWalletLabel(BuildContext context, AccountMenuData? data) {
  final minor = data?['walletMinor'];
  final currency = data?['walletCurrency'];
  if (minor is! int || currency is! String) {
    return AppLocalizations.of(context).homeValueUnknown;
  }
  return NumberFormat.simpleCurrency(
    locale: Localizations.localeOf(context).toString(),
    name: currency,
  ).format(minor / 100);
}

class AccountDestinationScreen extends ConsumerStatefulWidget {
  const AccountDestinationScreen(this.destination, {super.key, this.buildGame});
  final AccountDestination destination;
  final RecentProfileGameBuilder? buildGame;

  @override
  ConsumerState<AccountDestinationScreen> createState() => _DestinationState();
}

class _DestinationState extends ConsumerState<AccountDestinationScreen> {
  bool _busy = false;
  bool _failed = false;
  bool _offline = false;
  int _plusPlan = 1;
  bool _copied = false;

  AppLocalizations get s => AppLocalizations.of(context);
  AccountDestination get destination => widget.destination;

  Future<void> _run(Future<void> Function() run) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
      _offline = false;
    });
    try {
      await run();
    } on AppFailure catch (failure) {
      if (mounted) {
        setState(() {
          _failed = true;
          _offline = failure is OfflineFailure;
        });
      }
    } on Exception {
      if (mounted) setState(() => _failed = true);
    } on StateError {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save(
    AccountMenuData values, {
    bool close = false,
  }) => _run(() async {
    final gateway = ref.read(accountMenuGatewayProvider);
    if (gateway == null) return;
    final confirmed = await gateway.save(values);
    if (!mounted) return;
    if ((close ? ref.read(profileProvider).value : null) case final profile?) {
      final theme = confirmed['avatarTheme'] as int;
      final avatar = profile.avatar;
      ref
          .read(profileSelectionProvider.notifier)
          .apply(
            profile.copyWith(
              displayName: confirmed['displayName'] as String,
              avatar: avatar.mode == PlayerAvatarMode.character
                  ? PlayerAvatarSelection.character(
                      avatar.character,
                      theme: theme,
                    )
                  : PlayerAvatarSelection.initial(theme: theme),
            ),
          );
    }
    ref.invalidate(accountMenuDataProvider);
    if (close && ModalRoute.of(context)?.isCurrent == true) _back(force: true);
  });

  void _back({bool force = false}) {
    if (_busy && !force) return;
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(switch (destination) {
        AccountDestination.achievements => AppLocations.profile,
        AccountDestination.profile => AppLocations.home,
        AccountDestination.topUp => _path(AccountDestination.wallet),
        AccountDestination.changePassword ||
        AccountDestination.otherDevices => _path(AccountDestination.security),
        AccountDestination.takeBreak => _path(AccountDestination.responsible),
        AccountDestination.deleteAccount => _path(AccountDestination.settings),
        AccountDestination.supportChat => _path(AccountDestination.help),
        AccountDestination.addAccount => _path(
          AccountDestination.switchAccount,
        ),
        _ => AppLocations.accountMenu,
      });
    }
  }

  String _path(AccountDestination page) =>
      AppLocations.accountDestination(page.slug);

  void _open(AccountDestination page) =>
      pushOnce<void>(context, _path(page), origin: RouteOrigin.account);

  Future<bool> _submit(
    AccountOperation operation,
    AccountMenuData values, {
    bool close = false,
  }) async {
    final service = ref.read(accountOperationsProvider);
    if (_busy || service == null) return false;
    final logout = ref.read(accountMenuLogoutProvider);
    var confirmed = false;
    await _run(() async {
      await service.submit(operation, values);
      if (!mounted) return;
      confirmed = true;
      if (operation == AccountOperation.deleteAccount) {
        await logout?.call();
        return;
      }
      ref.invalidate(accountMenuDataProvider);
      if (close && ModalRoute.of(context)?.isCurrent == true) {
        ConfirmationToast.show(
          context,
          message: s.accountFlowDone,
          onDismiss: () {},
        );
        _back(force: true);
      }
    });
    return confirmed;
  }

  @override
  Widget build(BuildContext context) {
    if (destination == AccountDestination.switchAccount &&
        Theme.of(context).brightness == Brightness.dark &&
        ref.watch(accountSessionsProvider) != null) {
      return AccountSwitcherSheet(
        onClose: () => _back(force: true),
        onAddAccount: () => _open(AccountDestination.addAccount),
        onSelected: (result) {
          if (result == AccountSelectionResult.switched) {
            _back(force: true);
          } else {
            ref
                .read(sessionControllerProvider.notifier)
                .update(SessionStatus.expired);
          }
        },
      );
    }
    if (destination == AccountDestination.signout &&
        Theme.of(context).brightness == Brightness.dark) {
      return const AccountSignoutSheet();
    }
    if (destination == AccountDestination.help &&
        Theme.of(context).brightness == Brightness.dark) {
      return const AccountHelpSheet();
    }
    final state = ref.watch(accountMenuDataProvider);
    final theme = Theme.of(context);
    final roles = SkinTheme.of(context).valuesFor(theme.brightness);
    final values = state.value;
    final needsData =
        destination != AccountDestination.help &&
        destination != AccountDestination.signout &&
        destination != AccountDestination.switchAccount &&
        destination != AccountDestination.addAccount;
    final Widget body;
    if (needsData && values == null && state.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (needsData && values == null && state.hasError) {
      body = Column(
        children: [
          Text(
            state.error is OfflineFailure
                ? s.shopOffline
                : s.accountDetailError,
          ),
          _button(
            'retry',
            s.accountDetailRetry,
            () => ref.invalidate(accountMenuDataProvider),
          ),
        ],
      );
    } else {
      body = _content(values ?? const {});
    }
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: destination.sheet ? _T.sheetContentGap : _T.sectionGap,
      children: [
        if (destination != AccountDestination.profile)
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: destination.sheet ? 0 : _T.detailTitleInset,
            ),
            child: Text(
              destination.title(s),
              style:
                  !destination.sheet &&
                      Localizations.localeOf(context).languageCode == 'en'
                  ? AuthTextTokens.byName['English/Baseline/Headline-Small']
                        ?.copyWith(color: roles.color('On Surface/Emphasis'))
                  : detailText(
                      context,
                      destination.sheet
                          ? _T.sheetTitleSize
                          : _T.headingTitleSize,
                      color: roles.color('On Surface/Emphasis'),
                      weight: FontWeight.w600,
                    ),
            ),
          ),
        body,
        if (_failed || (needsData && values != null && state.hasError))
          Semantics(
            liveRegion: true,
            child: Text(
              _offline || state.error is OfflineFailure
                  ? s.shopOffline
                  : s.accountDetailError,
            ),
          ),
      ],
    );
    if (destination.sheet) {
      return PopScope(
        canPop: !_busy,
        child: AppSheet(
          elementId: 'account.${destination.slug}.sheet',
          runtimeLocator: UiIdentityScope.resolve(context),
          child: content,
        ),
      );
    }
    return Theme(
      data: theme.copyWith(
        scaffoldBackgroundColor: roles.color('Surface/Base'),
      ),
      child: PageScaffold(
        elementId: 'account.${destination.slug}.page',
        appBar: AppBarSpec.lookup(AppBarCategory.back, theme.brightness) != null
            ? AppBarScaffoldAdapter(
                content: AppBarContent(
                  elementId: 'account.${destination.slug}.app-bar',
                  configuration: BackAppBar(
                    back: AppBarAction(label: s.shellBack, onPressed: _back),
                    help: AppBarAction(
                      label: s.accountMenuHelp,
                      onPressed: () => _open(AccountDestination.help),
                    ),
                  ),
                ),
              )
            : PreferredSize(
                preferredSize: const Size.fromHeight(
                  _T.closeTarget + _T.topInset,
                ),
                child: Material(
                  color: roles.color('Surface/Base'),
                  child: SafeArea(
                    bottom: false,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: SizeClass.of(context) == SizeClass.compact
                              ? double.infinity
                              : AdaptiveTokens.contentMaxWidth,
                        ),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            _T.detailInset,
                            _T.topInset,
                            _T.detailInset,
                            0,
                          ),
                          child: AccountSubpageBar(
                            backLabel: s.shellBack,
                            helpLabel: s.accountMenuHelp,
                            onBack: _back,
                            onHelp: () => pushOnce<void>(
                              context,
                              AppLocations.accountDestination('help'),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            _T.detailInset,
            _T.detailHeaderGap,
            _T.detailInset,
            destination == AccountDestination.edit ? _T.footer : _T.topInset,
          ),
          child: content,
        ),
      ),
    );
  }

  Widget _content(AccountMenuData data) {
    final profile = ref.watch(profileProvider).value;
    final unknown = s.homeValueUnknown;
    String field(String key) => data[key]?.toString() ?? unknown;
    ({String amount, String? unit}) price(String key) {
      final minor = data[key];
      final currency = data['plusCurrency'];
      if (minor is! int) return (amount: unknown, unit: null);
      if (currency is! String || currency.isEmpty) {
        return (
          amount: accountWalletLabel(context, {
            'walletMinor': minor,
            'walletCurrency': data['walletCurrency'],
          }),
          unit: null,
        );
      }
      final locale = Localizations.localeOf(context).toString();
      return (
        amount: NumberFormat.currency(
          locale: locale,
          name: currency,
          symbol: '',
          decimalDigits: currency == 'IRR' ? 0 : null,
        ).format(minor / 100).trim(),
        unit: currency,
      );
    }

    switch (destination) {
      case AccountDestination.edit:
        return _EditProfile(
          key: ValueKey(data.isEmpty),
          data: data,
          profile: profile,
          submit: _busy || ref.watch(accountMenuGatewayProvider) == null
              ? null
              : (draft) => _save(draft, close: true),
        );
      case AccountDestination.plus:
        return AccountPlusBody(
          benefits: data.plusBenefits,
          prices: [price('monthlyMinor'), price('yearlyMinor')],
          active: data['plusActive'] == true,
          selected: _plusPlan,
          onChanged: (index) => setState(() => _plusPlan = index),
        );
      case AccountDestination.wallet:
        return AccountWalletBody(
          data: data,
          balance: ref.watch(balanceProvider).value,
          amount: accountWalletLabel(context, data),
          now: ref.watch(clockProvider).now(),
          onTopUp: () => _open(AccountDestination.topUp),
          onHistory: () => pushOnce<void>(
            context,
            AppLocations.shopHistory,
            origin: RouteOrigin.account,
          ),
        );
      case AccountDestination.games:
        final launch = ref.watch(accountGameLaunchProvider);
        final bookmarks =
            ref.watch(accountBookmarksProvider(s.localeName)) ??
            data.library('bookmarked');
        final installed = data.library('installed');
        final openable = {
          for (final game in installed)
            if (game.launchKind == 'html5' ||
                (game.packageName != null &&
                    ref
                            .watch(
                              accountInstalledPackageProvider(
                                game.packageName!,
                              ),
                            )
                            .value ==
                        true))
              game.id,
        };
        return AccountGamesBody(
          installed: installed,
          bookmarks: bookmarks,
          openable: openable,
          onOpen: launch == null || _busy
              ? null
              : (game) => _run(
                  () => launch(game.launchTarget ?? game.id, game.launchKind!),
                ),
        );
      case AccountDestination.invite:
        final share = ref.watch(accountInviteShareProvider);
        final code = data['inviteCode'];
        final link = Uri.tryParse(data['inviteLink'] as String? ?? '');
        return AccountInviteBody(
          data: data,
          copied: _copied,
          onCopy: code is! String
              ? null
              : () => _run(() async {
                  await Clipboard.setData(ClipboardData(text: code));
                  if (mounted) setState(() => _copied = true);
                }),
          onShare: link == null || link.scheme != 'https' || share == null
              ? null
              : () {
                  final render = context.findRenderObject();
                  final origin = render is RenderBox && render.hasSize
                      ? render.localToGlobal(Offset.zero) & render.size
                      : null;
                  _run(() => share(link, origin));
                },
        );
      case AccountDestination.settings:
        return _block([
          _settingsSection(
            s.accountDetailAppearance,
            _card([
              _settingsRow(
                s.accountDetailTheme,
                trailing: const AssetAppIcon(AppIconId.darkMode),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  _T.inset,
                  0,
                  _T.inset,
                  _T.inset,
                ),
                child: AppSegmentedTabs(
                  elementId: 'account.settings.theme',
                  tabs: [
                    AppSegmentedTabItem(label: s.accountDetailSystem),
                    AppSegmentedTabItem(label: s.accountDetailDark),
                    AppSegmentedTabItem(label: s.accountDetailLight),
                  ],
                  selectedIndex: Theme.of(context).brightness == Brightness.dark
                      ? 1
                      : 2,
                ),
              ),
            ]),
            pending: true,
          ),
          _settingsSection(
            s.accountMenuLanguage,
            _card([
              for (final (index, (label, subtitle, code)) in [
                (s.accountDetailEnglish, s.accountDetailEnglishRegion, 'en'),
                (s.accountDetailPersianNative, s.accountDetailPersian, 'fa'),
                (s.accountDetailArabicNative, s.accountDetailArabic, 'ar'),
              ].indexed) ...[
                if (index > 0) _divider(),
                Semantics(
                  checked: Localizations.localeOf(context).languageCode == code,
                  inMutuallyExclusiveGroup: true,
                  enabled: false,
                  child: _settingsRow(
                    label,
                    subtitle: subtitle,
                    trailing: _languageMark(
                      Localizations.localeOf(context).languageCode == code,
                    ),
                  ),
                ),
              ],
            ]),
            pending: true,
          ),
          _settingsSection(
            s.accountDetailNotifications,
            _card([
              for (final (index, (key, label)) in [
                ('missionAlerts', s.accountDetailMissionAlerts),
                ('newQuests', s.accountDetailNewQuests),
                ('friendMessages', s.accountDetailFriendMessages),
                ('offers', s.accountDetailOffers),
              ].indexed) ...[
                if (index > 0) _divider(),
                AccountToggleRow(
                  label,
                  data[key] == true,
                  _busy || data[key] is! bool
                      ? null
                      : (value) => _save({key: value}),
                ),
              ],
            ]),
          ),
          _settingsSection(
            s.accountDetailAccount,
            _card([
              for (final (index, (icon, label, subtitle)) in [
                (
                  const AccountGlyph('lock'),
                  s.accountDetailSecurity,
                  data['contact'] as String?,
                ),
                (
                  const AssetAppIcon(AppIconId.link),
                  s.accountDetailLinked,
                  data['linkedAccountsLabel'] as String?,
                ),
                (
                  const AssetAppIcon(AppIconId.pauseCircle),
                  s.accountDetailLimits,
                  s.accountDetailLimitsNote,
                ),
                (const AccountGlyph('gavel'), s.accountDetailLegal, null),
                (
                  const AccountGlyph('support_agent'),
                  s.accountDetailSupport,
                  s.accountDetailSupportHours,
                ),
                (
                  const AccountGlyph('school'),
                  s.accountDetailTour,
                  s.accountDetailTourNote,
                ),
              ].indexed) ...[
                if (index > 0) _divider(),
                _settingsRow(
                  label,
                  onPressed: switch (index) {
                    0 => () => _open(AccountDestination.security),
                    1 => () => _open(AccountDestination.linked),
                    2 => () => _open(AccountDestination.responsible),
                    3 => () => pushOnce<void>(
                      context,
                      '/legal/terms',
                      origin: RouteOrigin.account,
                    ),
                    4 => () => _open(AccountDestination.help),
                    _ => null,
                  },
                  icon: _glyphPlate(icon),
                  subtitle: subtitle,
                  trailing: AssetAppIcon(
                    AppIconId.chevronRight,
                    size: _T.detailGlyph,
                    color: _role('On Surface/Variant'),
                  ),
                ),
              ],
            ]),
            key: const ValueKey('account.settings.account-section'),
          ),
          PressAction(
            style: const ButtonStyle(),
            onPressed: () => _open(AccountDestination.signout),
            child: AccountControlIdentity(
              elementId: 'account.settings.signout',
              kind: 'action',
              child: Semantics(
                button: true,
                enabled: true,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _role('Surface Container/High'),
                    borderRadius: BorderRadiusDirectional.circular(
                      _T.methodRadius,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(_T.topInset),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: _T.sectionGap,
                      children: [
                        const AccountGlyph('logout', color: _T.signOutInk),
                        Flexible(
                          child: Text(
                            s.accountDetailLogout,
                            style: _rowText().copyWith(
                              color:
                                  Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? _T.signOutInk
                                  : _T.signOutLightInk,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          _button(
            'delete-account',
            s.accountDetailDelete,
            () => _open(AccountDestination.deleteAccount),
            type: AppButtonType.text,
          ),
          for (final label in [
            if (data['releaseLabel'] case final String value) value,
            s.accountDetailBrand,
          ])
            Text(
              label,
              textAlign: TextAlign.center,
              style: _rowText(muted: true),
            ),
        ], gap: _T.topInset);
      case AccountDestination.help:
        return _block([
          Text(
            s.accountDetailHelpBody,
            style: detailText(
              context,
              _T.bodySize,
              color: _role('On Surface/Base'),
              weight: FontWeight.w600,
            ),
          ),
          _sheetActions(
            _sheetAction(
              'close',
              MaterialLocalizations.of(context).closeButtonLabel,
              _back,
            ),
            _sheetAction(
              'contact',
              s.accountDetailContact,
              () => _open(AccountDestination.supportChat),
              primary: true,
            ),
          ),
        ], gap: _T.sheetContentGap);
      case AccountDestination.switchAccount:
        final canAdd = ref.watch(accountAdditionAvailableProvider);
        final username = profile?.username.trim();
        final identity = username != null && username.isNotEmpty
            ? username
            : data['username'] as String? ?? profile?.displayName ?? unknown;
        final avatar = profile?.avatar;
        return _block([
          _card([
            Padding(
              padding: const EdgeInsetsDirectional.all(_T.detailPanelPadding),
              child: Row(
                spacing: _T.rowGap,
                children: [
                  PlayerAvatar(
                    letter: identity,
                    theme: avatar?.theme ?? 0,
                    character: avatar?.mode == PlayerAvatarMode.character
                        ? avatar?.character
                        : null,
                    size: PlayerAvatarSize.small,
                  ),
                  Expanded(
                    child: _block([
                      Text(identity, style: _rowText()),
                      Text(field('contact'), style: _rowText(muted: true)),
                    ], gap: _T.badgeVertical),
                  ),
                  AccountGlyph(
                    'check_circle',
                    color: _role('On Surface/Emphasis'),
                  ),
                ],
              ),
            ),
            _divider(),
            Semantics(
              button: true,
              enabled: canAdd,
              child: PressAction(
                style: const ButtonStyle(),
                onPressed: canAdd
                    ? () => _open(AccountDestination.addAccount)
                    : null,
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(
                    _T.detailPanelPadding,
                  ),
                  child: Row(
                    spacing: _T.rowGap,
                    children: [
                      _glyphPlate(const AccountGlyph('person_add')),
                      Expanded(
                        child: Text(
                          s.accountDetailAddAccount,
                          style: _rowText(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ], paint: _role('Surface/Base')),
          _sheetAction(
            'close',
            MaterialLocalizations.of(context).closeButtonLabel,
            _back,
          ),
        ], gap: _T.sheetContentGap);
      case AccountDestination.addAccount:
        return _AddAccountForm(
          service: ref.watch(addAccountSessionProvider),
          onComplete: () => context.go(AppLocations.home),
        );
      case AccountDestination.signout:
        final logout = ref.watch(accountMenuLogoutProvider);
        return _block([
          Text(s.accountDetailExitBody),
          _sheetActions(
            _button(
              'stay',
              s.accountDetailStay,
              _back,
              type: AppButtonType.tonal,
            ),
            _button(
              'exit',
              s.accountDetailExit,
              logout == null || _busy ? null : () => _run(logout),
            ),
          ),
        ]);
      case AccountDestination.profile:
        return AccountProfileBody(
          data: data,
          profile: profile,
          balance: ref.watch(balanceProvider).value,
          open: _open,
          onGame: (id) => pushOnce<void>(context, AppLocations.game(id)),
          buildGame: widget.buildGame,
        );
      default:
        return AccountFollowups(
          destination: destination,
          data: data,
          open: _open,
          back: _back,
          submit: ref.watch(accountOperationsProvider) == null ? null : _submit,
          saveSettings: ref.watch(accountMenuGatewayProvider) == null
              ? null
              : _save,
          busy: _busy,
        );
    }
  }

  Color _role(String name) =>
      SkinTheme.of(context).valuesFor(Theme.of(context).brightness).color(name);

  TextStyle _rowText({bool muted = false}) => detailText(
    context,
    muted ? _T.detailSize : _T.bodySize,
    color: _role(muted ? 'On Surface/Variant' : 'On Surface/Emphasis'),
    weight: muted ? FontWeight.w500 : FontWeight.w700,
  );

  Widget _divider() => Divider(
    height: _T.divider,
    thickness: _T.divider,
    color: _role('Outline/Variant'),
  );

  Widget _card(List<Widget> children, {Color? paint}) => DecoratedBox(
    decoration: BoxDecoration(
      color: paint ?? _role('Surface Container/Base'),
      borderRadius: BorderRadiusDirectional.circular(_T.detailPanelRadius),
    ),
    child: _block(children, gap: 0),
  );

  Widget _glyphPlate(Widget icon) => Container(
    width: _T.plusPlate,
    height: _T.plusPlate,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: _role('Surface Container/High'),
      borderRadius: BorderRadiusDirectional.circular(_T.methodRadius),
    ),
    child: icon,
  );

  Widget _sheetAction(
    String id,
    String label,
    VoidCallback onPressed, {
    bool primary = false,
  }) => AppButton(
    elementId: 'account.${destination.slug}.$id',
    label: label,
    type: primary ? AppButtonType.filled : AppButtonType.tonal,
    tone: primary ? AppButtonTone.accent : AppButtonTone.source,
    onPressed: onPressed,
  );

  Widget _sheetActions(Widget secondary, Widget main) {
    if (MediaQuery.textScalerOf(context).scale(_T.bodySize) >
        _T.headingTitleSize) {
      return _block([secondary, main], gap: _T.topInset);
    }
    return Row(
      spacing: _T.topInset,
      children: [
        secondary,
        Expanded(child: main),
      ],
    );
  }

  Widget _languageMark(bool selected) => Container(
    width: _T.detailGlyph,
    height: _T.detailGlyph,
    padding: const EdgeInsetsDirectional.all(_T.toggleInset),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: selected ? _T.languageInk : _role('Outline/Variant'),
        width: _T.divider,
      ),
    ),
    child: selected
        ? const DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _T.languageInk,
            ),
          )
        : null,
  );

  Widget _settingsSection(
    String title,
    Widget child, {
    bool pending = false,
    Key? key,
  }) => KeyedSubtree(
    key: key,
    child: _block([
      Padding(
        padding: const EdgeInsetsDirectional.only(start: _T.detailTitleInset),
        child: Wrap(
          spacing: _T.sectionGap,
          runSpacing: _T.statGap,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(title, style: _rowText(muted: true)),
            if (pending)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: _role('Surface Container/High'),
                  borderRadius: BorderRadiusDirectional.circular(
                    _T.badgeRadius,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: _T.badgeHorizontal,
                    vertical: _T.badgeVertical,
                  ),
                  child: Text(
                    s.accountDetailSoon,
                    style: _rowText(muted: true)
                        .copyWith(fontSize: _T.statLabelSize),
                  ),
                ),
              ),
          ],
        ),
      ),
      if (pending)
        IgnorePointer(
          child: Opacity(opacity: _T.pendingOpacity, child: child),
        )
      else
        child,
    ]),
  );

  Widget _settingsRow(
    String label, {
    String? subtitle,
    Widget? icon,
    Widget? trailing,
    VoidCallback? onPressed,
  }) {
    final row = Padding(
      padding: const EdgeInsetsDirectional.all(_T.detailPanelPadding),
      child: Row(
        spacing: _T.topInset,
        children: [
          ?icon,
          Expanded(
            child: _block([
              Text(label, style: _rowText()),
              if (subtitle != null)
                Text(subtitle, style: _rowText(muted: true)),
            ], gap: _T.badgeVertical),
          ),
          ?trailing,
        ],
      ),
    );
    return onPressed == null
        ? row
        : PressAction(
            style: const ButtonStyle(),
            onPressed: onPressed,
            child: row,
          );
  }

  Widget _button(
    String id,
    String label,
    VoidCallback? action, {
    AppButtonType type = AppButtonType.filled,
  }) => AppButton(
    elementId: 'account.${destination.slug}.$id',
    label: label,
    type: type,
    onPressed: action,
  );
}

Widget _block(List<Widget> children, {double gap = _T.sectionGap}) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: gap,
  children: children,
);

class _AddAccountForm extends StatefulWidget {
  const _AddAccountForm({required this.service, required this.onComplete});

  final AddAccountSession? service;
  final VoidCallback onComplete;

  @override
  State<_AddAccountForm> createState() => _AddAccountFormState();
}

class _AddAccountFormState extends State<_AddAccountForm> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  bool _waitingForCode = false;
  bool _busy = false;
  bool _failed = false;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _advance() async {
    final service = widget.service;
    if (service == null || _busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      if (_waitingForCode) {
        await service.verifyAndSwitch(
          normalizeDigits(_code.text.trim()).toUpperCase(),
        );
        if (mounted) widget.onComplete();
      } else {
        await service.requestCode(normalizeDigits(_phone.text.trim()));
        if (mounted) setState(() => _waitingForCode = true);
      }
    } on Exception {
      if (mounted) setState(() => _failed = true);
    } on AppFailure {
      if (mounted) setState(() => _failed = true);
    } on StateError {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final field = _waitingForCode ? _code : _phone;
    return _block([
      AppTextField(
        key: ValueKey(_waitingForCode),
        elementId: _waitingForCode
            ? 'account.add-account.code'
            : 'account.add-account.phone',
        label: _waitingForCode
            ? s.accountFlowVerificationCode
            : s.accountFlowEmailOrPhone,
        options: FieldInputOptions(
          controller: field,
          enabled: widget.service != null && !_busy,
          textDirection: TextDirection.ltr,
          keyboardType: _waitingForCode
              ? TextInputType.text
              : TextInputType.phone,
        ),
      ),
      if (_failed) Text(s.accountDetailError),
      if (widget.service == null) Text(s.accountFlowUnavailable),
      ListenableBuilder(
        listenable: field,
        builder: (context, _) => AppButton(
          elementId: 'account.add-account.continue',
          label: _waitingForCode ? s.accountFlowSignIn : s.accountFlowGetCode,
          onPressed:
              widget.service != null && !_busy && field.text.trim().isNotEmpty
              ? _advance
              : null,
          loading: _busy,
          loadingSemanticsLabel: s.accountFlowContinue,
        ),
      ),
    ], gap: _T.detailPanelPadding);
  }
}

class AccountToggleRow extends StatelessWidget {
  const AccountToggleRow(this.label, this.value, this.onChanged, {super.key});
  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final shape = BorderRadiusDirectional.circular(
      AccountMenuTokens.toggleRadius,
    );
    return Semantics(
      toggled: value,
      child: PressAction(
        onPressed: onChanged == null ? null : () => onChanged!(!value),
        style: const ButtonStyle(
          minimumSize: WidgetStatePropertyAll(
            Size(0, AccountMenuTokens.settingsRowHeight),
          ),
          padding: WidgetStatePropertyAll(EdgeInsets.zero),
        ),
        child: Container(
          constraints: const BoxConstraints(minHeight: _T.settingsRowHeight),
          alignment: AlignmentDirectional.centerStart,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: _T.detailPanelPadding,
            vertical: _T.sectionGap,
          ),
          child: Row(
            spacing: AccountMenuTokens.sectionGap,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: detailText(
                    context,
                    _T.bodySize,
                    color: roles.color('On Surface/Emphasis'),
                    weight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                width: AccountMenuTokens.toggleWidth,
                height: AccountMenuTokens.toggleHeight,
                padding: const EdgeInsetsDirectional.all(
                  AccountMenuTokens.toggleInset,
                ),
                decoration: BoxDecoration(
                  color: value
                      ? AccountMenuTokens.languageInk
                      : roles.color('Surface Container/Highest'),
                  borderRadius: shape,
                ),
                child: Align(
                  alignment: value
                      ? AlignmentDirectional.centerEnd
                      : AlignmentDirectional.centerStart,
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: _T.walletHeroInk,
                        shape: BoxShape.circle,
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

class _EditProfile extends StatefulWidget {
  const _EditProfile({
    super.key,
    required this.data,
    required this.profile,
    required this.submit,
  });
  final AccountMenuData data;
  final Profile? profile;
  final ValueChanged<AccountMenuData>? submit;

  @override
  State<_EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<_EditProfile> {
  late final _name = TextEditingController(
    text: widget.data['displayName'] as String? ?? widget.profile?.displayName,
  );
  late final _bio = TextEditingController(text: widget.data['bio'] as String?);
  late final _username = TextEditingController(text: _currentUsername);

  String get _currentUsername {
    final username = widget.profile?.username;
    return username != null && username.isNotEmpty
        ? username
        : widget.data['username'] as String? ?? '';
  }

  @override
  void didUpdateWidget(covariant _EditProfile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_username.text != _currentUsername) _username.text = _currentUsername;
  }

  late bool _leaderboard = widget.data['leaderboard'] == true;
  late bool? _discoverable = widget.data['discoverableByUsername'] as bool?;
  bool _discoverabilityChanged = false;
  late int _theme = widget.data['avatarTheme'] as int? ?? 0;
  late final _favourites =
      (widget.data['favourites'] as List?)?.whereType<String>().toSet() ??
      <String>{};

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    _username.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final submit = widget.submit;
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final foreground = roles.color('On Surface/Emphasis');
    final muted = roles.color('On Surface/Variant');
    final artwork = widget.data['favouriteArtwork'];
    return _block([
      Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: _T.sectionGap),
        child: Column(
          spacing: _T.sectionGap,
          children: [
            Semantics(
              label: s.accountDetailAvatarHint,
              child: PressAction(
                style: const ButtonStyle(
                  padding: WidgetStatePropertyAll(EdgeInsets.zero),
                ),
                onPressed: submit == null
                    ? null
                    : () => setState(
                        () => _theme =
                            (_theme + 1) %
                            HtmlJourneyTokens.avatarThemes.length,
                      ),
                child: Stack(
                  alignment: AlignmentDirectional.bottomEnd,
                  children: [
                    PlayerAvatar(
                      letter: _username.text,
                      theme: _theme,
                      character:
                          widget.profile?.avatar.mode ==
                              PlayerAvatarMode.character
                          ? widget.profile?.avatar.character
                          : null,
                      size: PlayerAvatarSize.hero,
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: _T.languageInk,
                        border: Border.all(
                          color: roles.color('Surface/Base'),
                          width: _T.editBadgeRing,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const SizedBox.square(
                        dimension: _T.editBadge,
                        child: Center(
                          child: AssetAppIcon(
                            AppIconId.edit,
                            size: _T.editGlyph,
                            color: _T.walletHeroInk,
                            decorative: true,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ExcludeSemantics(
              child: Text(
                s.accountDetailAvatarHint,
                style: detailText(context, _T.badgeSize, color: muted),
              ),
            ),
          ],
        ),
      ),
      AppTextField(
        elementId: 'account.edit.name',
        label: s.accountDetailDisplay,
        options: FieldInputOptions(
          controller: _name,
          readOnly: submit == null,
          inputFormatters: [LengthLimitingTextInputFormatter(80)],
        ),
      ),
      AppTextField(
        elementId: 'account.edit.username',
        label: s.accountDetailUsername,
        options: FieldInputOptions(
          controller: _username,
          readOnly: true,
          supportingText: s.accountDetailUsernameNote,
          feedback: widget.data['usernameVerified'] == true
              ? const FieldFeedback.success()
              : const FieldFeedback.neutral(),
          textDirection: TextDirection.ltr,
        ),
      ),
      ValueListenableBuilder(
        valueListenable: _bio,
        builder: (context, value, _) {
          final count = formatCount(
            value.text.characters.length,
            languageCode: s.localeName,
          );
          final limit = formatCount(120, languageCode: s.localeName);
          return AccountEditField(
            elementId: 'account.edit.bio',
            label: s.accountDetailBio,
            controller: _bio,
            hint: s.accountDetailBioHint,
            note: '$count/$limit',
            readOnly: submit == null,
            multiline: true,
            limit: 120,
          );
        },
      ),
      _block([
        Text(
          s.accountDetailFavorites,
          style: detailText(
            context,
            _T.detailSize,
            color: roles.color('On Surface/Base'),
            weight: FontWeight.w700,
          ),
        ),
        Wrap(
          spacing: _T.editChipGap,
          runSpacing: _T.editChipGap,
          children: [
            for (final option
                in (widget.data['favouriteOptions'] as List? ?? const [])
                    .whereType<String>())
              Semantics(
                selected: _favourites.contains(option),
                child: PressAction(
                  style: ButtonStyle(
                    minimumSize: const WidgetStatePropertyAll(
                      Size(0, _T.editChipHeight),
                    ),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const WidgetStatePropertyAll(
                      EdgeInsetsDirectional.only(
                        start: _T.statHorizontal,
                        end: _T.topInset,
                        top: _T.sectionGap,
                        bottom: _T.sectionGap,
                      ),
                    ),
                    backgroundColor: WidgetStatePropertyAll(
                      _favourites.contains(option)
                          ? _T.languageInk
                          : roles.surfaceContainerBase,
                    ),
                  ),
                  onPressed: submit == null
                      ? null
                      : () => setState(() {
                          if (!_favourites.remove(option)) {
                            _favourites.add(option);
                          }
                        }),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: _T.statGap,
                    children: [
                      if ((artwork is Map ? artwork[option] : null)
                          case final String path)
                        ClipOval(
                          child: Image.asset(
                            path,
                            width: _T.editChipIcon,
                            height: _T.editChipIcon,
                            fit: BoxFit.cover,
                            excludeFromSemantics: true,
                          ),
                        ),
                      Flexible(
                        child: Text(
                          option,
                          style: detailText(
                            context,
                            _T.detailSize,
                            weight: FontWeight.w700,
                            color: _favourites.contains(option)
                                ? _T.walletHeroInk
                                : foreground,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ]),
      DecoratedBox(
        decoration: BoxDecoration(
          color: roles.surfaceContainerBase,
          borderRadius: BorderRadiusDirectional.circular(_T.detailPanelRadius),
        ),
        child: _block([
          AccountToggleRow(
            s.accountDetailLeaderboard,
            _leaderboard,
            submit == null ? null : (v) => setState(() => _leaderboard = v),
          ),
          Divider(
            height: _T.divider,
            thickness: _T.divider,
            color: roles.color('Outline/Variant'),
          ),
          if (_discoverable case final bool value)
            AccountToggleRow(
              s.accountFlowDiscoverable,
              value,
              submit == null ? null : _setDiscoverable,
            )
          else
            Padding(
              padding: const EdgeInsetsDirectional.all(_T.detailPanelPadding),
              child: _block([
                Text(s.accountFlowDiscoverable),
                Text(s.accountFlowSelectionUnknown),
                Wrap(
                  spacing: _T.sectionGap,
                  children: [
                    for (final option in [true, false])
                      AppButton(
                        elementId: 'account.edit.discoverable.$option',
                        label: option ? s.accountFlowYes : s.accountFlowNo,
                        type: AppButtonType.tonal,
                        onPressed: submit == null
                            ? null
                            : () => _setDiscoverable(option),
                      ),
                  ],
                ),
              ]),
            ),
        ], gap: 0),
      ),
      ValueListenableBuilder(
        valueListenable: _name,
        builder: (context, value, _) => AppButton(
          key: const ValueKey('account.edit.save-anchor'),
          elementId: 'account.edit.save',
          label: s.accountDetailSave,
          backgroundColor: Theme.of(context).brightness == Brightness.dark
              ? _T.languageInk
              : _T.languageLightInk,
          foregroundColor: _T.walletHeroInk,
          onPressed: submit == null || _name.text.trim().isEmpty
              ? null
              : () => submit({
                  'displayName': _name.text.trim(),
                  'bio': _bio.text,
                  'avatarTheme': _theme,
                  'favourites': _favourites.toList(),
                  'leaderboard': _leaderboard,
                  if (_discoverabilityChanged &&
                      _discoverable != widget.data['discoverableByUsername'])
                    'discoverableByUsername': _discoverable,
                }),
        ),
      ),
    ], gap: _T.detailPanelPadding);
  }

  void _setDiscoverable(bool value) => setState(() {
    _discoverable = value;
    _discoverabilityChanged = true;
  });
}
