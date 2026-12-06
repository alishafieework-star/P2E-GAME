import 'dart:async';
import 'dart:isolate';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:p2e_design_system/design_system.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/time/clock.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/backend/profile_avatar_media.dart';
import '../../../../shared/navigation/app_locations.dart';
import '../../../../shared/navigation/push_once.dart';
import '../../../../shared/balance/balance.dart';
import '../../../../shared/formatting/digits.dart';
import '../../../../shared/formatting/initials.dart';
import '../../../../shared/formatting/numbers.dart';
import '../../../../shared/profile/profile.dart';
import '../../../../shared/widgets/settings_request_feedback.dart';
import '../../../../shared/platform/profile_photo.dart';
import '../../../../shared/platform/daily_play_limit.dart';
import '../../../../shared/platform/play_reminders.dart';
import '../../../../shared/platform/play_warnings.dart';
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
import 'widgets/account_menu_avatar.dart';
import 'widgets/account_source_artwork.dart';
import 'widgets/profile_edit_avatar.dart';
import 'widgets/profile_edit_identity_fields.dart';
import 'widgets/profile_bio_field.dart';
import 'widgets/profile_favourite_games.dart';
import 'widgets/profile_preference_row.dart';
import 'widgets/profile_page_heading.dart';
import 'widgets/profile_back_bar.dart';
import 'account_followups.dart';
import 'account_linked_screen.dart';
import 'account_profile_body.dart';
import 'profile_photo_source_sheet.dart';
import 'account_invite_v2_body.dart';
import 'account_achievements_body.dart';
import 'account_settings_v2_body.dart';
import 'account_language_body.dart';
import 'account_appearance_body.dart';
import 'account_sound_body.dart';
import 'account_two_step_body.dart';
import 'account_privacy_body.dart';
import 'account_storage_screen.dart';
import 'account_take_break_sheet.dart';
import 'account_deletion_flow.dart';
import 'account_addresses_screen.dart';
import 'account_address_map_screen.dart';
import 'account_privacy_sheet.dart';
import 'account_privacy_actions.dart';
import '../domain/account_privacy_data.dart';
import 'account_two_step_password_sheet.dart';
import 'account_password_flow.dart';
import 'widgets/settings_password_toast.dart';
import '../../../../shared/preferences/device_motion_preference.dart';
import '../../../../shared/preferences/home_balance_visibility.dart';
import '../../../../shared/tour/tour_replay.dart';
import 'account_devices_body.dart';
import 'account_inactivity_sheet.dart';
import 'account_inactivity_actions.dart';
import '../domain/account_inactivity_policy.dart';
import 'account_settings_confirmation_sheet.dart';
import '../domain/account_achievements_data.dart';
import '../domain/account_device_session.dart';
import '../domain/account_profile_summary_data.dart';
import '../domain/account_settings_sections.dart';

typedef RecentProfileGame = ({
  String id,
  String title,
  String creator,
  String rating,
  String ratingLabel,
  String reward,
  String rewardUnit,
  Widget? rewardOverlay,
  ImageProvider image,
  VoidCallback open,
});

typedef RecentProfileGameBuilder = Widget Function(RecentProfileGame game);

typedef _T = AccountMenuTokens;

Future<({Uint8List bytes, AccountMenuData payload})> _prepareAvatarDraft(
  Uint8List bytes,
) => Isolate.run(() {
  final media = ProfileAvatarMedia.fromSelection(bytes);
  return (bytes: media.bytes, payload: media.toJson());
});

enum AccountDestination {
  edit,
  plus,
  wallet,
  games,
  invite,
  settings,
  language,
  appearance,
  sound,
  dataStorage,
  storageUsage,
  help,
  switchAccount,
  addAccount,
  signout,
  profile,
  achievements,
  topUp,
  security,
  devices,
  twoStep,
  privacy,
  addresses,
  addressManual,
  addressDetails,
  addressMap,
  changePassword,
  otherDevices,
  linked,
  responsible,
  takeBreak,
  deleteAccount,
  deleteReason,
  deleteConfirm,
  deleteCode,
  supportChat;

  String get slug => switch (this) {
    switchAccount => 'switch',
    addAccount => 'add-account',
    topUp => 'top-up',
    changePassword => 'change-password',
    otherDevices => 'other-devices',
    twoStep => 'two-step',
    linked => 'linked-accounts',
    addressManual => 'address-manual',
    addressDetails => 'address-details',
    addressMap => 'address-map',
    responsible => 'responsible-play',
    takeBreak => 'take-a-break',
    deleteAccount => 'delete-account',
    deleteReason => 'delete-reason',
    deleteConfirm => 'delete-confirm',
    deleteCode => 'delete-code',
    supportChat => 'support-chat',
    dataStorage => 'data-storage',
    storageUsage => 'storage-usage',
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
    language => s.accountMenuLanguage,
    appearance => s.accountDetailAppearance,
    sound => s.accountSettingsSound,
    dataStorage => s.accountDataStorageTitle,
    storageUsage => s.accountStorageTitle,
    help => s.accountDetailNeedHelp,
    switchAccount => s.accountMenuSwitch,
    addAccount => s.accountFlowAddAccountTitle,
    signout => s.accountDetailExitTitle,
    profile => s.accountMenuProfile,
    achievements => s.accountFlowAchievements,
    topUp => s.accountFlowTopUpTitle,
    security => s.accountDetailSecurity,
    devices => s.accountSettingsDevices,
    twoStep => s.accountFlowTwoStep,
    privacy => s.accountProfilePrivacyV2,
    addresses => s.accountAddressTitle,
    addressManual => s.accountAddressNew,
    addressDetails => s.accountAddressDetails,
    addressMap => s.accountAddressTitle,
    changePassword => s.accountFlowChangePassword,
    otherDevices => s.accountFlowOtherDevices,
    linked => s.accountDetailLinked,
    responsible => s.accountDetailLimits,
    takeBreak => s.accountFlowTakeBreak,
    deleteAccount => s.accountDetailDelete,
    deleteReason => s.accountDeletionReasonTitle,
    deleteConfirm => s.accountDeletionConfirmTitle,
    deleteCode => s.accountDeletionCodeTitle,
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
  SessionScope? _contentScope;
  AccountMenuData? _editData;
  AccountMenuData? _devicesData;
  AccountMenuData? _privacyData;
  AccountMenuData? _displayData;
  int _editGeneration = 0;
  bool _choosingAvatar = false;
  ({MemoryImage preview, AccountMenuData payload})? _avatarDraft;

  AppLocalizations get s => AppLocalizations.of(context);
  AccountDestination get destination => widget.destination;

  Future<void> _run(
    Future<void> Function() run, {
    bool Function()? isCurrent,
  }) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
      _offline = false;
    });
    try {
      await run();
    } on AppFailure catch (failure) {
      if (mounted && (isCurrent?.call() ?? true)) {
        setState(() {
          _failed = true;
          _offline = failure is OfflineFailure;
        });
      }
    } on Exception {
      if (mounted && (isCurrent?.call() ?? true)) {
        setState(() => _failed = true);
      }
    } on StateError {
      if (mounted && (isCurrent?.call() ?? true)) {
        setState(() => _failed = true);
      }
    } finally {
      if (mounted && (isCurrent?.call() ?? true)) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _save(AccountMenuData values, {bool close = false}) {
    final scope = ref.read(sessionScopeProvider);
    final generation = _editGeneration;
    final gateway = ref.read(accountMenuGatewayProvider);
    if (gateway == null ||
        ref.read(sessionControllerProvider) != SessionStatus.signedIn) {
      return Future.value();
    }
    bool isCurrent() =>
        mounted &&
        _editGeneration == generation &&
        ref.read(sessionScopeProvider) == scope &&
        ref.read(sessionControllerProvider) == SessionStatus.signedIn &&
        identical(ref.read(accountMenuGatewayProvider), gateway);
    return _run(() async {
      final photo = close ? _avatarDraft?.payload : null;
      final confirmed = await gateway.save(
        photo == null ? values : {...values, 'avatarPhoto': photo},
      );
      if (!mounted || !isCurrent()) return;
      if (values.containsKey('signInAlerts') &&
          confirmed['signInAlerts'] != values['signInAlerts']) {
        throw const FormatException('Sign-in alerts update was not confirmed');
      }
      if (photo != null) {
        final saved = confirmed['avatarPhoto'];
        if (saved is! Map ||
            saved['mimeType'] != photo['mimeType'] ||
            saved['data'] != photo['data']) {
          throw const FormatException('Profile photo save was not confirmed');
        }
      }
      if ((close ? ref.read(profileProvider).value : null)
          case final profile?) {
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
      if (photo != null) _discardAvatarDraft();
      ref.invalidate(accountMenuDataProvider);
      if (mounted && close && ModalRoute.of(context)?.isCurrent == true) {
        _back(force: true);
      }
    }, isCurrent: isCurrent);
  }

  Future<void> _chooseEditAvatar(ProfilePhotoPort media) async {
    if (_choosingAvatar || _busy) return;
    final generation = _editGeneration;
    final scope = ref.read(sessionScopeProvider);
    bool isCurrent() =>
        mounted &&
        _editGeneration == generation &&
        ref.read(sessionScopeProvider) == scope &&
        ref.read(sessionControllerProvider) == SessionStatus.signedIn;

    if (!isCurrent()) return;
    setState(() {
      _choosingAvatar = true;
      _failed = false;
      _offline = false;
    });
    try {
      final source = await showProfilePhotoSource(context);
      if (source == null || !isCurrent()) return;
      final result = await media.select(source);
      if (!isCurrent()) return;
      final bytes = result.fold((selected) => selected?.bytes, (e) => throw e);
      if (bytes == null) return;
      final draft = await _prepareAvatarDraft(bytes);
      if (!isCurrent()) return;
      _discardAvatarDraft();
      setState(() {
        _avatarDraft = (
          preview: MemoryImage(draft.bytes),
          payload: draft.payload,
        );
      });
    } on Object {
      if (isCurrent()) setState(() => _failed = true);
    } finally {
      if (isCurrent()) setState(() => _choosingAvatar = false);
    }
  }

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
        AccountDestination.devices ||
        AccountDestination.twoStep ||
        AccountDestination.appearance ||
        AccountDestination.sound ||
        AccountDestination.language ||
        AccountDestination.responsible => _path(AccountDestination.settings),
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

  void _resetEditOperation() {
    // Account, session and gateway changes revoke the previous request's UI.
    setState(() {
      _editGeneration++;
      _choosingAvatar = false;
      _discardAvatarDraft();
      _busy = false;
      _failed = false;
      _offline = false;
      _copied = false;
    });
  }

  void _discardAvatarDraft() {
    final draft = _avatarDraft;
    _avatarDraft = null;
    if (draft != null) unawaited(draft.preview.evict());
  }

  @override
  void dispose() {
    _discardAvatarDraft();
    super.dispose();
  }

  void _open(AccountDestination page) =>
      pushOnce<void>(context, _path(page), origin: RouteOrigin.account);

  bool _sourceSheetOpen = false;

  Future<void> _showSourceSheet(
    String routeName,
    Widget Function(SessionScope scope) buildSheet,
  ) async {
    if (_sourceSheetOpen) return;
    _sourceSheetOpen = true;
    try {
      final scope = ref.read(sessionScopeProvider);
      final reduced =
          MediaQuery.disableAnimationsOf(context) ||
          MediaQuery.accessibleNavigationOf(context);
      await Navigator.of(context).push<void>(
        PageRouteBuilder<void>(
          opaque: false,
          barrierDismissible: true,
          barrierLabel: MaterialLocalizations.of(context)
              .modalBarrierDismissLabel,
          // D-262: this password sheet has its own explicit 80% source scrim.
          barrierColor: routeName == 'account.two-step.password'
              ? SettingsProfileInstanceColors.passwordSheetScrim
              : SettingsProfileInstanceColors.inviteSheetScrim,
          transitionDuration: reduced
              ? Duration.zero
              : HtmlJourneyTokens.sheetEnter,
          reverseTransitionDuration: reduced
              ? Duration.zero
              : HtmlJourneyTokens.sheetExit,
          transitionsBuilder: (context, animation, _, child) =>
              AppSheet.routeTransition(context, animation, child),
          pageBuilder: (_, _, _) =>
              UiIdentityScope(routeName: routeName, child: buildSheet(scope)),
        ),
      );
    } finally {
      _sourceSheetOpen = false;
    }
  }

  Future<void> _responsibleWrites = Future.value();
  int _responsiblePending = 0;

  Future<bool> _submit(
    AccountOperation operation,
    AccountMenuData values, {
    bool close = false,
  }) {
    if (operation != AccountOperation.playReminders &&
        operation != AccountOperation.playWarnings) {
      return _submitNow(operation, values, close: close);
    }
    final scope = ref.read(sessionScopeProvider);
    final queued = _responsiblePending > 0;
    _responsiblePending++;
    final result = _responsibleWrites.then<bool>((_) {
      if (!mounted || ref.read(sessionScopeProvider) != scope) return false;
      return _submitNow(operation, {
        ...values,
        '_rebase': queued,
      }, close: close);
    });
    final finished = result.whenComplete(() => _responsiblePending--);
    _responsibleWrites = finished.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return finished;
  }

  Future<bool> _submitNow(
    AccountOperation operation,
    AccountMenuData values, {
    bool close = false,
  }) async {
    final service = ref.read(accountOperationsProvider);
    if (_busy || service == null) return false;
    final scope = ref.read(sessionScopeProvider);
    bool current() =>
        mounted &&
        ref.read(sessionScopeProvider) == scope &&
        ref.read(sessionControllerProvider) == SessionStatus.signedIn &&
        identical(ref.read(accountOperationsProvider), service);
    final logout = ref.read(accountMenuLogoutProvider);
    var confirmed = false;
    await _run(() async {
      final request = {...values};
      final changed = request.remove('_changed');
      final rebase = request.remove('_rebase') == true;
      if (rebase && changed != null) {
        final latest = await ref.read(accountMenuGatewayProvider)?.load();
        if (!current()) return;
        if (operation == AccountOperation.playWarnings) {
          final policy = parsePlayWarningSettings(latest?['playWarnings']);
          if (policy == null) throw StateError('Play warnings unavailable');
          request['revision'] = policy.revision;
          if (changed != 'longSession') {
            request['longSession'] = policy.value.longSession != null;
          }
          if (changed != 'unusual') {
            request['unusual'] = policy.value.unusualPercent != null;
          }
        } else if (operation == AccountOperation.playReminders) {
          final policy = parsePlayReminderSettings(latest?['playReminders']);
          if (policy == null) throw StateError('Play reminders unavailable');
          request['revision'] = policy.revision;
          if (changed != 'minutes') {
            request['minutes'] = policy.value.interval.inMinutes;
          }
          if (changed != 'lateNight') {
            request['lateNight'] = policy.value.lateNight;
          }
        }
      }
      await service.submit(operation, request);
      if (!current()) return;
      if (operation == AccountOperation.dailyPlayLimit) {
        if (!current()) return;
        final loaded = await ref.read(accountMenuGatewayProvider)?.load();
        if (!current()) return;
        final policy = DailyPlayLimitSettings.parse(loaded?['dailyPlayLimit']);
        if (policy == null ||
            policy.value.duration.inMinutes != request['minutes'] ||
            policy.value.action.name != request['action']) {
          throw StateError('Daily limit was not confirmed');
        }
      }
      if (operation == AccountOperation.playReminders) {
        if (!current()) return;
        final loaded = await ref.read(accountMenuGatewayProvider)?.load();
        if (!current()) return;
        final policy = parsePlayReminderSettings(loaded?['playReminders']);
        if (policy == null ||
            policy.value.interval.inMinutes != request['minutes'] ||
            policy.value.lateNight != request['lateNight']) {
          throw StateError('Play reminders were not confirmed');
        }
      }
      if (operation == AccountOperation.playWarnings) {
        if (!current()) return;
        final loaded = await ref.read(accountMenuGatewayProvider)?.load();
        if (!current()) return;
        final policy = parsePlayWarningSettings(loaded?['playWarnings']);
        if (policy == null ||
            (policy.value.longSession != null) != request['longSession'] ||
            (policy.value.unusualPercent != null) != request['unusual']) {
          throw StateError('Play warnings were not confirmed');
        }
      }
      confirmed = true;
      if (operation == AccountOperation.deleteAccount) {
        await logout?.call();
        return;
      }
      ref.invalidate(accountMenuDataProvider);
      if (mounted && close && ModalRoute.of(context)?.isCurrent == true) {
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
    if (Theme.of(context).brightness == Brightness.dark) {
      switch (destination) {
        case AccountDestination.deleteAccount:
          return const AccountDeletionSheet();
        case AccountDestination.deleteReason:
          return const AccountDeletionReasonPage();
        case AccountDestination.deleteConfirm:
          return const AccountDeletionConfirmPage();
        case AccountDestination.deleteCode:
          return const AccountDeletionCodePage();
        case AccountDestination.takeBreak:
          return const AccountTakeBreakSheet();
        default:
          break;
      }
    }
    if ((destination == AccountDestination.dataStorage ||
            destination == AccountDestination.storageUsage) &&
        Theme.of(context).brightness == Brightness.dark) {
      return AccountStorageScreen(
        overview: destination == AccountDestination.dataStorage,
      );
    }
    if (destination == AccountDestination.addressMap &&
        Theme.of(context).brightness == Brightness.dark) {
      return const AccountAddressMapScreen();
    }
    if (destination == AccountDestination.linked &&
        Theme.of(context).brightness == Brightness.dark) {
      return const AccountLinkedScreen();
    }
    if ((destination == AccountDestination.addresses ||
            destination == AccountDestination.addressManual ||
            destination == AccountDestination.addressDetails) &&
        Theme.of(context).brightness == Brightness.dark) {
      return AccountAddressesScreen(
        manual: destination == AccountDestination.addressManual,
        details: destination == AccountDestination.addressDetails,
      );
    }
    if (destination == AccountDestination.edit ||
        destination == AccountDestination.security ||
        destination == AccountDestination.privacy) {
      ref.listen(sessionScopeProvider, (_, _) {
        _resetEditOperation();
      });
      ref.listen(sessionControllerProvider, (_, _) {
        _resetEditOperation();
      });
      ref.listen(accountMenuGatewayProvider, (_, _) {
        _resetEditOperation();
      });
      if (destination == AccountDestination.privacy) {
        ref.listen(accountOperationsProvider, (_, _) => _resetEditOperation());
      }
    }
    if (destination == AccountDestination.switchAccount &&
        Theme.of(context).brightness == Brightness.dark &&
        ref.watch(accountSessionsProvider) != null) {
      return AccountSwitcherSheet(
        onClose: () => _back(force: true),
        onAddAccount: () => _open(AccountDestination.addAccount),
        onSelected: (result) {
          if (result == AccountSelectionResult.switched) {
            GoRouter.of(context).go(AppLocations.home);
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
    if (destination == AccountDestination.changePassword &&
        Theme.of(context).brightness == Brightness.dark) {
      return const AccountPasswordSheet();
    }
    final state = ref.watch(accountMenuDataProvider);
    final theme = Theme.of(context);
    final roles = SkinTheme.of(context).valuesFor(theme.brightness);
    final scope = ref.watch(sessionScopeProvider);
    final signedIn =
        ref.watch(sessionControllerProvider) == SessionStatus.signedIn;
    final sourceHeading = theme.brightness == Brightness.dark
        ? switch (destination) {
            AccountDestination.edit => ProfilePageHeadingKind.edit,
            AccountDestination.games => ProfilePageHeadingKind.games,
            AccountDestination.invite => ProfilePageHeadingKind.invite,
            AccountDestination.settings => ProfilePageHeadingKind.settings,
            AccountDestination.security => ProfilePageHeadingKind.security,
            AccountDestination.language => ProfilePageHeadingKind.language,
            AccountDestination.devices => ProfilePageHeadingKind.devices,
            AccountDestination.appearance => ProfilePageHeadingKind.appearance,
            AccountDestination.sound => ProfilePageHeadingKind.sound,
            AccountDestination.twoStep => ProfilePageHeadingKind.twoStep,
            AccountDestination.privacy => ProfilePageHeadingKind.privacy,
            AccountDestination.responsible =>
              ProfilePageHeadingKind.responsiblePlay,
            _ => null,
          }
        : null;
    final sourceBody =
        sourceHeading != null ||
        (theme.brightness == Brightness.dark &&
            destination == AccountDestination.achievements);
    final sourceSettingsBody =
        sourceHeading == ProfilePageHeadingKind.settings ||
        sourceHeading == ProfilePageHeadingKind.security;
    if (_contentScope != scope || !signedIn) {
      _contentScope = scope;
      _editData = null;
      _devicesData = null;
      _privacyData = null;
      _displayData = null;
    }
    if (signedIn && !state.isLoading && !state.hasError) {
      _displayData = state.value;
    }
    if (destination == AccountDestination.edit &&
        signedIn &&
        !state.isLoading &&
        !state.hasError) {
      _editData = state.value;
    }
    if (destination == AccountDestination.devices &&
        signedIn &&
        !state.isLoading &&
        !state.hasError) {
      _devicesData = state.value;
    }
    if (destination == AccountDestination.privacy &&
        signedIn &&
        !state.isLoading &&
        !state.hasError) {
      _privacyData = state.value;
    }
    // Retain a draft through a same-account refresh, never across accounts.
    final values = switch (destination) {
      AccountDestination.edit => _editData,
      AccountDestination.devices when !state.hasError => _devicesData,
      AccountDestination.privacy when !state.hasError => _privacyData,
      AccountDestination.profile ||
      AccountDestination.games ||
      AccountDestination.invite ||
      AccountDestination.achievements ||
      AccountDestination.responsible => _displayData,
      AccountDestination.settings ||
      AccountDestination.security ||
      AccountDestination.twoStep ||
      AccountDestination.devices
          when sourceBody && (state.isLoading || state.hasError) =>
        null,
      _ => state.value,
    };
    final needsData =
        destination != AccountDestination.help &&
        destination != AccountDestination.signout &&
        destination != AccountDestination.switchAccount &&
        destination != AccountDestination.addAccount &&
        destination != AccountDestination.appearance &&
        destination != AccountDestination.sound &&
        destination != AccountDestination.language;
    final Widget body;
    if ((destination == AccountDestination.edit ||
            destination == AccountDestination.profile ||
            destination == AccountDestination.games ||
            destination == AccountDestination.invite ||
            destination == AccountDestination.achievements ||
            destination == AccountDestination.devices ||
            destination == AccountDestination.privacy ||
            destination == AccountDestination.responsible ||
            destination == AccountDestination.twoStep ||
            sourceSettingsBody) &&
        !signedIn) {
      // The app router takes over authentication; never project retained data.
      body = const SizedBox.shrink();
    } else if (sourceHeading == ProfilePageHeadingKind.invite) {
      body = AccountInviteV2Body(key: ValueKey(scope));
    } else if (needsData && values == null && state.isLoading) {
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
      body = switch (sourceHeading) {
        ProfilePageHeadingKind.settings || ProfilePageHeadingKind.security =>
          _sourceSettingsBody(values ?? const {}),
        ProfilePageHeadingKind.language => const AccountLanguageBody(),
        ProfilePageHeadingKind.appearance => _sourceAppearanceBody(),
        ProfilePageHeadingKind.sound => const AccountSoundBody(),
        ProfilePageHeadingKind.twoStep => _sourceTwoStepBody(
          values ?? const {},
        ),
        ProfilePageHeadingKind.privacy => _sourcePrivacyBody(
          values ?? const {},
        ),
        ProfilePageHeadingKind.devices => _sourceDevicesBody(
          values ?? const {},
        ),
        _ => _content(values ?? const {}),
      };
    }
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: sourceBody
          ? 0
          : destination.sheet
          ? _T.sheetContentGap
          : _T.sectionGap,
      children: [
        if (sourceHeading case final heading?)
          ProfilePageHeading(
            elementId: 'account.${destination.slug}.heading',
            kind: heading,
            title: destination.title(s),
            subtitle: switch (destination) {
              AccountDestination.games => s.accountGamesSubtitleV2,
              AccountDestination.invite => s.accountInviteSubtitleV2,
              AccountDestination.security => s.accountSecuritySubtitleV2,
              AccountDestination.language => s.accountSettingsLanguageSubtitle,
              AccountDestination.devices => s.accountDevicesSubtitle,
              AccountDestination.appearance => s.accountAppearanceSubtitle,
              AccountDestination.sound => s.accountAudioSubtitle,
              AccountDestination.twoStep => s.accountTwoStepSubtitle,
              AccountDestination.privacy => s.accountPrivacySubtitle,
              AccountDestination.responsible => s.accountResponsibleSubtitle,
              _ => null,
            },
          ),
        if (destination != AccountDestination.profile &&
            !sourceBody &&
            sourceHeading == null)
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
    final page = Theme(
      data: theme.copyWith(
        scaffoldBackgroundColor: roles.color('Surface/Base'),
      ),
      child: PageScaffold(
        // Preserve the calling page's scroll across a child route within this
        // session. A replacement account starts at the top.
        key:
            (destination == AccountDestination.profile &&
                    theme.brightness == Brightness.dark) ||
                sourceSettingsBody ||
                sourceHeading == ProfilePageHeadingKind.twoStep ||
                sourceHeading == ProfilePageHeadingKind.devices ||
                sourceHeading == ProfilePageHeadingKind.privacy
            ? PageStorageKey((destination, scope))
            : null,
        elementId: 'account.${destination.slug}.page',
        appBar:
            theme.brightness == Brightness.dark &&
                const {
                  AccountDestination.profile,
                  AccountDestination.edit,
                  AccountDestination.games,
                  AccountDestination.achievements,
                  AccountDestination.invite,
                  AccountDestination.settings,
                  AccountDestination.security,
                  AccountDestination.language,
                  AccountDestination.devices,
                  AccountDestination.appearance,
                  AccountDestination.sound,
                  AccountDestination.twoStep,
                  AccountDestination.privacy,
                  AccountDestination.responsible,
                }.contains(destination)
            ? ProfileBackBar(
                elementId: 'account.${destination.slug}.app-bar',
                backLabel: s.shellBack,
                notificationsLabel: s.accountDetailNotifications,
                onBack: _back,
                sourceNode: switch (destination) {
                  AccountDestination.settings => '23168:227742',
                  AccountDestination.security => '23168:226187',
                  AccountDestination.language => '23168:229456',
                  AccountDestination.devices => '23168:228263',
                  AccountDestination.appearance => '23168:229428',
                  AccountDestination.sound => '23168:227806',
                  AccountDestination.twoStep => '23168:228391',
                  AccountDestination.privacy => '23168:228571',
                  AccountDestination.responsible => '23168:228802',
                  _ => '23168:224890',
                },
                // D-245: temporarily disabled; never open the old Help route.
                onNotifications: null,
                hasUnread: values?['hasUnreadNotifications'] == true,
              )
            : AppBarSpec.lookup(AppBarCategory.back, theme.brightness) != null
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
          padding:
              (destination == AccountDestination.profile || sourceBody) &&
                  theme.brightness == Brightness.dark
              ? EdgeInsetsDirectional.zero
              : EdgeInsetsDirectional.fromSTEB(
                  _T.detailInset,
                  _T.detailHeaderGap,
                  _T.detailInset,
                  destination == AccountDestination.edit
                      ? _T.footer
                      : _T.topInset,
                ),
          child: content,
        ),
      ),
    );
    final feedbackPage = SettingsRequestFeedback(
      layout: SettingsRequestLayout.page,
      busy:
          needsData &&
          state.isLoading &&
          (destination != AccountDestination.responsible ||
              _displayData == null),
      failed: _failed || (needsData && state.hasError && !state.isLoading),
      loadingLabel: s.accountMenuLoading,
      failureMessage: s.accountRequestFailedRetry,
      child: page,
    );
    if (destination == AccountDestination.security &&
        theme.brightness == Brightness.dark) {
      final success = ref.watch(accountPasswordSuccessProvider);
      return Stack(
        children: [
          feedbackPage,
          if (success > 0)
            SettingsPasswordToast(
              key: ValueKey(success),
              message: s.accountPasswordChanged,
              closeLabel: s.authHelpClose,
              onDismiss: () =>
                  ref.read(accountPasswordSuccessProvider.notifier).dismiss(),
            ),
        ],
      );
    }
    return feedbackPage;
  }

  Widget _sourceSettingsBody(AccountMenuData data) {
    final security = destination == AccountDestination.security;
    final tourAccount = security ? null : ref.watch(tourReplayAccountProvider);
    final tourProvider = tourAccount == null
        ? null
        : tourReplayProvider(tourAccount);
    final tours = tourProvider == null ? null : ref.watch(tourProvider);
    final List<AccountSettingsModule> sections;
    try {
      sections = readAccountSettingsSections(data, security: security);
    } on FormatException {
      return Column(
        children: [
          Text(s.accountDetailError),
          _button(
            'retry',
            s.accountDetailRetry,
            () => ref.invalidate(accountMenuDataProvider),
          ),
        ],
      );
    }
    return AccountSettingsV2Body(
      modules: sections,
      data: data,
      security: security,
      actions: security
          ? {
              AccountSettingsRow.changePassword: () =>
                  _open(AccountDestination.changePassword),
              AccountSettingsRow.devices: () =>
                  _open(AccountDestination.devices),
              AccountSettingsRow.twoStep: () =>
                  _open(AccountDestination.twoStep),
            }
          : {
              AccountSettingsRow.security: () =>
                  _open(AccountDestination.security),
              AccountSettingsRow.devices: () =>
                  _open(AccountDestination.devices),
              AccountSettingsRow.language: () =>
                  _open(AccountDestination.language),
              AccountSettingsRow.appearance: () =>
                  _open(AccountDestination.appearance),
              AccountSettingsRow.sound: () => _open(AccountDestination.sound),
              AccountSettingsRow.storage: () =>
                  _open(AccountDestination.dataStorage),
              AccountSettingsRow.twoStep: () =>
                  _open(AccountDestination.twoStep),
              AccountSettingsRow.responsiblePlay: () =>
                  _open(AccountDestination.responsible),
              AccountSettingsRow.privacy: () =>
                  _open(AccountDestination.privacy),
              AccountSettingsRow.linkedAccounts: () =>
                  _open(AccountDestination.linked),
              AccountSettingsRow.legal: () => pushOnce<void>(
                context,
                '/legal/terms',
                origin: RouteOrigin.account,
              ),
            },
      onSignInAlerts:
          security && !_busy && ref.watch(accountMenuGatewayProvider) != null
          ? (value) => _save({'signInAlerts': value})
          : null,
      toursEnabled: tours?.value?.enabled,
      onToursChanged: tourProvider == null || tours?.value == null || _busy
          ? null
          : (enabled) {
              final scope = ref.read(sessionScopeProvider);
              _run(
                () => ref.read(tourProvider.notifier).setEnabled(enabled),
                isCurrent: () =>
                    ref.read(sessionScopeProvider) == scope &&
                    ref.read(tourReplayAccountProvider) == tourAccount,
              );
            },
      onRetryTours: tourProvider != null && tours?.hasError == true
          ? () => ref.invalidate(tourProvider)
          : null,
      onDelete: security ? null : () => _open(AccountDestination.deleteAccount),
      onLogOut: security ? null : () => _open(AccountDestination.signout),
    );
  }

  Widget _sourcePrivacyBody(AccountMenuData data) {
    final AccountPrivacyData privacy;
    try {
      privacy = AccountPrivacyData.fromJson(data['profilePrivacy']);
    } on FormatException {
      return Column(
        children: [
          Text(s.accountDetailError),
          _button(
            'retry',
            s.accountDetailRetry,
            () => ref.invalidate(accountMenuDataProvider),
          ),
        ],
      );
    }
    final actions = ref.watch(privacyActionsProvider);
    final scope = ref.read(sessionScopeProvider);
    final generation = _editGeneration;
    bool current() =>
        mounted &&
        _editGeneration == generation &&
        ref.read(sessionScopeProvider) == scope &&
        ref.read(sessionControllerProvider) == SessionStatus.signedIn;
    final available =
        actions != null && !ref.watch(accountMenuDataProvider).isLoading;
    return AccountPrivacyBody(
      data: privacy,
      busy: _busy,
      choose: !available
          ? null
          : (field) => _showSourceSheet(
              'account.privacy.audience',
              (scope) => AccountPrivacySheet(
                field: field,
                initial: privacy.audiences[field]!,
                scope: scope,
              ),
            ),
      toggle: !available
          ? null
          : (field, value) => _run(() async {
              if (await actions.setToggle(field, value) && current()) {
                ref.invalidate(accountMenuDataProvider);
              }
            }, isCurrent: current),
    );
  }

  Widget _sourceDevicesBody(AccountMenuData data) {
    final List<AccountDeviceSession> devices;
    try {
      devices = AccountDeviceSession.read(data);
    } on FormatException {
      return Column(
        children: [
          Text(s.accountDetailError),
          _button(
            'retry',
            s.accountDetailRetry,
            () => ref.invalidate(accountMenuDataProvider),
          ),
        ],
      );
    }
    final months = data['inactivitySignOutMonths'];
    AccountInactivityPolicy? policy;
    try {
      policy = AccountInactivityPolicy.read(data);
    } on FormatException {
      /* Unsupported capability stays inactive. */
    }
    final supportedPolicy = policy;
    final hasOperations =
        ref.watch(accountOperationsProvider) != null &&
        !ref.watch(accountMenuDataProvider).isLoading;
    return AccountDevicesBody(
      sessions: devices,
      inactivityMonths: months is int && months > 0 ? months : null,
      onInactivity:
          hasOperations &&
              supportedPolicy?.writable == true &&
              ref.watch(inactivityActionsProvider) != null
          ? () => _showSourceSheet(
              'account.devices.inactivity',
              (scope) => AccountInactivitySheet(
                initial: supportedPolicy!,
                scope: scope,
              ),
            )
          : null,
      onCurrent: () => _open(AccountDestination.signout),
      onOther: hasOperations
          ? (session) => _showSourceSheet(
              'account.devices.sign-out-session',
              (scope) => AccountSettingsConfirmationSheet.device(
                session: session,
                scope: scope,
              ),
            )
          : null,
      onOthers: hasOperations
          ? () => _open(AccountDestination.otherDevices)
          : null,
    );
  }

  Widget _sourceAppearanceBody() {
    final motion = ref.watch(deviceReduceMotionProvider);
    final balanceVisibility = ref.watch(homeBalanceVisibleProvider);
    return AccountAppearanceBody(
      reduced: motion.value,
      showHomeBalance: balanceVisibility.value,
      onHomeBalance: balanceVisibility.value == null || _busy
          ? null
          : (value) => _run(
              () => ref
                  .read(homeBalanceVisibleProvider.notifier)
                  .setVisible(value),
            ),
      onRetryHomeBalance: balanceVisibility.hasError
          ? () => ref.invalidate(homeBalanceVisibleProvider)
          : null,
      onReduceMotion: motion.value == null || _busy
          ? null
          : (value) => _run(
              () => ref
                  .read(deviceReduceMotionProvider.notifier)
                  .setReduced(value),
            ),
      onRetryMotion: motion.hasError
          ? () => ref.invalidate(deviceReduceMotionProvider)
          : null,
    );
  }

  Widget _sourceTwoStepBody(AccountMenuData data) {
    final enabled = data['twoStepVerification'];
    final email = data['twoStepRecoveryEmailDisplay'];
    final hasHint = data['twoStepHasHint'];
    return AccountTwoStepBody(
      enabled: enabled is bool ? enabled : null,
      recoveryEmailDisplay: email is String && email.isNotEmpty ? email : null,
      hasHint: hasHint is bool ? hasHint : null,
      onChangePassword: () => _showSourceSheet(
        'account.two-step.password',
        (scope) => AccountTwoStepPasswordSheet(scope: scope),
      ),
      onTurnOff: () => _showSourceSheet(
        'account.two-step.confirm-off',
        (scope) => AccountSettingsConfirmationSheet.twoStep(scope: scope),
      ),
    );
  }

  Widget _content(AccountMenuData data) {
    final profileState = ref.watch(profileProvider);
    final profile =
        (destination == AccountDestination.profile ||
                destination == AccountDestination.edit) &&
            (profileState.isLoading || profileState.hasError)
        ? null
        : profileState.value;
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
        final media = ref.watch(accountAvatarMediaProvider);
        final canEdit = ref.watch(accountMenuGatewayProvider) != null;
        return _EditProfile(
          key: ValueKey((data.isEmpty, ref.watch(sessionScopeProvider))),
          data: data,
          profile: profile,
          avatarImage:
              _avatarDraft?.preview ??
              ref.watch(accountProfileAvatarImageProvider),
          chooseAvatar: media == null || !canEdit || _choosingAvatar || _busy
              ? null
              : () => _chooseEditAvatar(media),
          savingPhoto: _busy && _avatarDraft != null,
          submit: _busy || _choosingAvatar || !canEdit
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
                (game.launchKind == 'native' &&
                    game.packageName != null &&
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
          sections: (data['librarySections'] as List? ?? const [])
              .whereType<String>()
              .toList(),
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
        if (Theme.of(context).brightness == Brightness.dark) {
          return AccountInviteV2Body(
            key: ValueKey(ref.watch(sessionScopeProvider)),
          );
        }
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
      case AccountDestination.privacy:
      case AccountDestination.addresses:
      case AccountDestination.addressManual:
      case AccountDestination.addressDetails:
      case AccountDestination.addressMap:
        // D-231: this new family has no Light design; do not synthesize a twin.
        return Text(s.accountDetailError);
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
        final balanceState = ref.watch(balanceProvider);
        AccountProfileSummaryData? summary;
        if (Theme.of(context).brightness == Brightness.dark) {
          try {
            summary = AccountProfileSummaryData.from(data);
          } on FormatException {
            return Column(
              children: [
                Text(s.accountDetailError),
                _button(
                  'retry',
                  s.accountDetailRetry,
                  () => ref.invalidate(accountMenuDataProvider),
                ),
              ],
            );
          }
        }
        return AccountProfileBody(
          key: ValueKey(ref.watch(sessionScopeProvider)),
          data: data,
          avatarImage: ref.watch(accountProfileAvatarImageProvider),
          summary: summary,
          profile: profile,
          balance: balanceState.isLoading || balanceState.hasError
              ? null
              : balanceState.value,
          open: _open,
          onGame: (id) => pushOnce<void>(context, AppLocations.game(id)),
          buildGame: widget.buildGame,
        );
      case AccountDestination.achievements:
        if (Theme.of(context).brightness == Brightness.dark) {
          try {
            return AccountAchievementsBody(
              data: AccountAchievementsData.from(data),
            );
          } on FormatException {
            return Column(
              children: [
                Text(s.accountDetailError),
                _button(
                  'retry',
                  s.accountDetailRetry,
                  () => ref.invalidate(accountMenuDataProvider),
                ),
              ],
            );
          }
        }
        return AccountFollowups(
          destination: destination,
          data: data,
          open: _open,
          back: _back,
          submit: null,
          saveSettings: null,
          busy: _busy,
        );
      case AccountDestination.language:
      case AccountDestination.devices:
      case AccountDestination.appearance:
      case AccountDestination.sound:
      case AccountDestination.twoStep:
        return Text(s.accountDetailSoon);
      case AccountDestination.dataStorage:
      case AccountDestination.storageUsage:
      case AccountDestination.deleteAccount:
      case AccountDestination.deleteReason:
      case AccountDestination.deleteConfirm:
      case AccountDestination.deleteCode:
        // D-231/D-318: direct Light entry uses the existing neutral unavailable
        // host, without inventing a new Light Settings layout.
        return Text(s.accountFlowUnavailable);
      default:
        return AccountFollowups(
          key: destination == AccountDestination.responsible
              ? ValueKey(ref.watch(sessionScopeProvider))
              : null,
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
    required this.savingPhoto,
    this.chooseAvatar,
    this.avatarImage,
  });
  final AccountMenuData data;
  final Profile? profile;
  final ValueChanged<AccountMenuData>? submit;
  final bool savingPhoto;
  final VoidCallback? chooseAvatar;
  final ImageProvider<Object>? avatarImage;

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
    final sourceDark = Theme.of(context).brightness == Brightness.dark;
    final parts = <Widget>[
      if (sourceDark)
        ProfileEditAvatar(
          caption: s.accountEditAvatarHintV2,
          onChoose: widget.chooseAvatar,
          avatar:
              widget.avatarImage == null &&
                  widget.profile?.avatar.mode == PlayerAvatarMode.character
              ? PlayerAvatar(
                  letter: _currentUsername,
                  theme: _theme,
                  character: widget.profile!.avatar.character,
                  size: PlayerAvatarSize.accountProfile,
                )
              : AccountMenuAvatar(
                  elementId: 'account.edit.avatar',
                  initial: profileInitial(_currentUsername).characters
                      .take(1)
                      .toString(),
                  usage: AccountMenuAvatarUsage.editProfile,
                  image: widget.avatarImage,
                ),
        )
      else
        Padding(
          padding: EdgeInsetsDirectional.symmetric(vertical: _T.sectionGap),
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
      if (sourceDark)
        ProfileDisplayNameField(
          controller: _name,
          label: s.accountDetailDisplay,
          hint: s.accountEditDisplayHintV2,
          help: s.accountEditDisplayNoteV2,
          readOnly: submit == null,
          limit: 80,
        )
      else
        AppTextField(
          elementId: 'account.edit.name',
          label: s.accountDetailDisplay,
          options: FieldInputOptions(
            controller: _name,
            readOnly: submit == null,
            inputFormatters: [LengthLimitingTextInputFormatter(80)],
          ),
        ),
      if (sourceDark)
        ProfileUsernameField(
          label: s.accountDetailUsername,
          value: _currentUsername,
          help: s.accountEditUsernameRulesV2,
          status:
              widget.data['usernameVerified'] == true &&
                  widget.data['username'] == _currentUsername &&
                  _currentUsername.isNotEmpty
              ? s.authUsernameAvailable
              : null,
        )
      else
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
          if (Theme.of(context).brightness == Brightness.dark) {
            return ProfileBioField(
              elementId: 'account.edit.bio',
              controller: _bio,
              label: s.accountDetailBio,
              optionalLabel: s.gameReviewTextOptional,
              hint: s.accountDetailBioHint,
              counter: '$count / $limit',
              limit: 120,
              readOnly: submit == null,
            );
          }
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
      if (sourceDark)
        ProfileFavouriteGames(
          elementId: 'account.edit.favourites',
          heading: s.accountDetailFavorites,
          options: (widget.data['favouriteOptions'] as List? ?? const [])
              .whereType<String>()
              .toList(),
          selected: _favourites,
          onToggle: submit == null
              ? null
              : (option) => setState(() {
                  if (!_favourites.remove(option)) _favourites.add(option);
                }),
        )
      else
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
          borderRadius: BorderRadiusDirectional.circular(
            sourceDark
                ? SettingsProfileInstanceMetrics.preferenceRadius
                : _T.detailPanelRadius,
          ),
        ),
        child: _block([
          if (sourceDark)
            ProfilePreferenceRow(
              elementId: 'account.edit.leaderboard',
              kind: ProfilePreferenceKind.leaderboard,
              label: s.accountDetailLeaderboard,
              value: _leaderboard,
              leadingIcon: const AssetAppIcon(AppIconId.leaderboard),
              onChanged: submit == null
                  ? null
                  : (v) => setState(() => _leaderboard = v),
            )
          else
            AccountToggleRow(
              s.accountDetailLeaderboard,
              _leaderboard,
              submit == null ? null : (v) => setState(() => _leaderboard = v),
            ),
          if (!sourceDark)
            Divider(
              height: _T.divider,
              thickness: _T.divider,
              color: roles.color('Outline/Variant'),
            ),
          if (_discoverable case final bool value)
            if (sourceDark)
              ProfilePreferenceRow(
                elementId: 'account.edit.discoverable',
                kind: ProfilePreferenceKind.discoverability,
                label: s.accountFlowDiscoverable,
                value: value,
                leadingIcon: const AccountSourceArtwork(
                  SettingsAccountArtwork.editDiscoverability,
                ),
                onChanged: submit == null ? null : _setDiscoverable,
              )
            else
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
          label: sourceDark ? s.accountEditSaveV2 : s.accountDetailSave,
          family: AppButtonFamily.fill,
          icon: sourceDark ? const AssetAppIcon(AppIconId.check) : null,
          iconMode: sourceDark ? ButtonIconMode.fill : ButtonIconMode.none,
          backgroundColor: Theme.of(context).brightness == Brightness.dark
              ? _T.languageInk
              : _T.languageLightInk,
          foregroundColor: _T.walletHeroInk,
          loading: sourceDark && widget.savingPhoto,
          loadingSemanticsLabel: s.accountEditSavingPhoto,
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
    ];
    if (!sourceDark) return _block(parts, gap: _T.detailPanelPadding);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        parts.first,
        Padding(
          padding: const EdgeInsetsDirectional.all(
            SettingsProfileInstanceMetrics.sectionPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: SettingsProfileInstanceMetrics.sectionPadding,
            children: parts.sublist(1, 4),
          ),
        ),
        for (final section in parts.skip(4))
          Padding(
            padding: const EdgeInsetsDirectional.all(
              SettingsProfileInstanceMetrics.sectionPadding,
            ),
            child: section,
          ),
      ],
    );
  }

  void _setDiscoverable(bool value) => setState(() {
    _discoverable = value;
    _discoverabilityChanged = true;
  });
}
