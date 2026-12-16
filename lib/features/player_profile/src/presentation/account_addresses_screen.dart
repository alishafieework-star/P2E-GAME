import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/widgets/page_back_app_bar.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/formatting/digits.dart';
import '../../../../shared/formatting/address.dart';
import '../../../../shared/navigation/app_locations.dart';
import '../../../../shared/navigation/push_once.dart';
import '../../../../shared/session/session.dart';
import '../domain/account_address_data.dart';
import '../domain/address_map_selection.dart';
import '../domain/address_map_edit_result.dart';
import 'account_address_actions.dart';
import 'account_address_preview.dart';
import 'address_map_ports.dart';
import 'account_menu_providers.dart';
import 'widgets/address_input_field.dart';
import 'widgets/address_kind_choices.dart';
import 'widgets/address_page_layout.dart';

import 'package:mygame_p2e/shared/widgets/settings_address_card.dart';

import 'widgets/address_steps.dart';
import 'widgets/settings_group.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;

String _kindLabel(AppLocalizations s, AddressKind kind) => switch (kind) {
  AddressKind.home => s.accountAddressHome,
  AddressKind.work => s.accountAddressWork,
  AddressKind.other => s.accountAddressOther,
};
void _back(BuildContext context, {String fallback = AppLocations.accountMenu}) {
  if (GoRouter.of(context).canPop()) {
    context.pop();
  } else {
    context.go(fallback);
  }
}

class AccountAddressesScreen extends ConsumerStatefulWidget {
  const AccountAddressesScreen({
    super.key,
    this.manual = false,
    this.details = false,
  });
  final bool manual, details;
  @override
  ConsumerState<AccountAddressesScreen> createState() =>
      _AccountAddressesScreenState();
}

class _AccountAddressesScreenState
    extends ConsumerState<AccountAddressesScreen> {
  SessionScope? _draftScope;
  AddressMapSelection? _detailsSelection;
  String? _detailsId;
  bool _detailsUnread = false;
  bool get manual => widget.manual;
  bool get details => widget.details;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final scope = ref.watch(sessionScopeProvider);
    final signedIn =
        ref.watch(sessionControllerProvider) == SessionStatus.signedIn;
    final canSave = ref.watch(accountAddressActionsProvider) != null;
    final state = ref.watch(accountMenuDataProvider);
    final route = GoRouter.maybeOf(context) == null
        ? null
        : GoRouterState.of(context);
    final selectedId = route?.uri.queryParameters['selection'];
    if (_draftScope != scope || !signedIn || _detailsId != selectedId) {
      _draftScope = scope;
      _detailsId = selectedId;
      _detailsSelection = null;
      _detailsUnread = false;
    }
    // D-282: keep this scope's validated Details draft during background reads.
    // Retained AsyncValue data alone is never used to initialize a new scope.
    if (details && signedIn && _detailsSelection != null) {
      return _ManualAddressForm(
        key: ValueKey((scope, selectedId)),
        scope: scope,
        initial: null,
        selection: _detailsSelection,
        hasUnread: _detailsUnread,
      );
    }
    List<AccountAddress>? addresses;
    Object? failure = state.error;
    try {
      addresses = state.isLoading || !signedIn
          ? null
          : AccountAddress.readList(state.value?['addresses']);
    } on FormatException catch (error) {
      failure = error;
      addresses = null;
    }
    final hasUnread =
        signedIn &&
        !state.isLoading &&
        state.value?['hasUnreadNotifications'] == true;
    final id = manual ? route?.uri.queryParameters['id'] : null;
    final matching = addresses?.where((row) => row.id == id).toList();
    if (details &&
        signedIn &&
        addresses != null &&
        !state.isLoading &&
        !state.hasError) {
      try {
        final selectionId = selectedId;
        final matchingSelections = AddressMapSelection.readList(
          state.value?['addressSelections'],
        ).where((row) => row.id == selectionId).toList();
        if (matchingSelections.length != 1) {
          throw const FormatException('Address selection missing');
        }
        _detailsSelection = matchingSelections.single;
        _detailsUnread = hasUnread;
        return _ManualAddressForm(
          key: ValueKey((scope, selectionId)),
          scope: scope,
          initial: null,
          selection: matchingSelections.single,
          hasUnread: hasUnread,
        );
      } on FormatException catch (error) {
        failure = error;
      }
    }
    if (manual &&
        signedIn &&
        addresses != null &&
        (id == null || matching!.length == 1)) {
      return _ManualAddressForm(
        key: ValueKey((scope, id)),
        scope: scope,
        initial: id == null ? null : matching!.single,
        hasUnread: hasUnread,
      );
    }
    final heading = AppPageHeader(
      elementId: 'account.addresses.heading',
      title: details ? s.accountAddressDetails : s.accountAddressTitle,
      subtitle: details
          ? s.accountAddressDetailsNote
          : s.accountAddressSubtitle,
    );
    final body = !signedIn
        ? const SizedBox.shrink()
        : state.isLoading
        ? const Center(child: CircularProgressIndicator())
        : addresses == null || manual || details
        ? Column(
            children: [
              heading,
              SettingsGroupNote(
                failure is OfflineFailure
                    ? s.shopOffline
                    : s.accountDetailError,
              ),
              AppButton(
                elementId: 'account.addresses.retry',
                label: s.accountDetailRetry,
                onPressed: () => ref.invalidate(accountMenuDataProvider),
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              heading,
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  _M.sectionPadding,
                  _M.bioLabelPadding,
                  _M.sectionPadding,
                  _M.sectionPadding,
                ),
                child: Column(
                  spacing: _M.bioGap,
                  children: [
                    if (addresses.isEmpty)
                      SettingsGroupNote(s.accountAddressEmpty),
                    for (final (index, address) in addresses.indexed)
                      AddressSavedCard(
                        elementId: 'account.addresses.item-$index',
                        title: _kindLabel(s, address.kind),
                        address: address.address,
                        detail: s.accountAddressDetailsLine(
                          localizedDigits(
                            address.plaque,
                            languageCode: Localizations.localeOf(context)
                                .languageCode,
                          ),
                          localizedDigits(
                            address.unit,
                            languageCode: Localizations.localeOf(context)
                                .languageCode,
                          ),
                          // Keeps the two digit groups in order inside RTL text.
                          isolateLtr(
                            formatIranianPostalCode(
                              address.postalCode,
                              languageCode: Localizations.localeOf(context)
                                  .languageCode,
                            ),
                            Directionality.of(context),
                          ),
                        ),
                        recipient: address.recipient == null
                            ? null
                            : [
                                address.recipient!,
                                if (address.phone case final phone?)
                                  formatIranianAddressPhone(
                                    phone,
                                    languageCode: Localizations.localeOf(
                                      context,
                                    ).languageCode,
                                  ),
                              ].join(' · '),
                        defaultLabel: address.isDefault
                            ? s.accountAddressDefault
                            : null,
                        editLabel: s.accountAddressEdit,
                        icon: switch (address.kind) {
                          AddressKind.home =>
                            SettingsAccountArtwork.addressHome,
                          AddressKind.work =>
                            SettingsAccountArtwork.addressWork,
                          AddressKind.other =>
                            SettingsAccountArtwork.addressLocation,
                        },
                        onEdit: () => pushOnce<AccountAddress>(
                          context,
                          Uri(
                            path: '/account/address-manual',
                            queryParameters: {'id': address.id},
                          ).toString(),
                          origin: RouteOrigin.account,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
    return AddressPageLayout(
      elementId: 'account.addresses.page',
      appBar: PageBackAppBar.notifications(
        elementId: details
            ? 'account.address-details.app-bar'
            : 'account.addresses.app-bar',
        backLabel: s.shellBack,
        notificationsLabel: s.accountDetailNotifications,
        onBack: () => _back(context),
        hasUnread: hasUnread,
      ),
      body: body,
      // D-373: choose the point before completing a new address.
      footer: AppButton(
        elementId: 'account.addresses.add',
        label: s.accountAddressAdd,
        family: AppButtonFamily.fill,
        backgroundColor: SettingsAccountInstanceColors.primary,
        foregroundColor: SettingsAccountInstanceColors.onPrimary,
        onPressed:
            signedIn && addresses != null && !manual && !details && canSave
            ? () => pushOnce<AccountAddress>(
                context,
                '/account/address-map',
                origin: RouteOrigin.account,
              )
            : null,
      ),
    );
  }
}

class _ManualAddressForm extends ConsumerStatefulWidget {
  const _ManualAddressForm({
    super.key,
    required this.scope,
    required this.initial,
    required this.hasUnread,
    this.selection,
  });
  final SessionScope scope;
  final AccountAddress? initial;
  final AddressMapSelection? selection;
  final bool hasUnread;
  @override
  ConsumerState<_ManualAddressForm> createState() => _ManualAddressFormState();
}

class _ManualAddressFormState extends ConsumerState<_ManualAddressForm> {
  // D-286: PageBodyMotion reparents its body at transition boundaries. Keep
  // the preview owner alive while its account/point-specific child stays keyed.
  final _previewKey = GlobalKey();
  late AddressMapSelection? _selection = widget.selection;
  late final _address = TextEditingController(
    text: widget.selection?.address ?? widget.initial?.address,
  );
  late final _plaque = TextEditingController(
    text: localizedDigits(
      widget.selection?.plaque ?? widget.initial?.plaque ?? '',
      languageCode: Localizations.localeOf(context).languageCode,
    ),
  );
  late final _unit = TextEditingController(
    text: localizedDigits(
      widget.selection?.unit ?? widget.initial?.unit ?? '',
      languageCode: Localizations.localeOf(context).languageCode,
    ),
  );
  late final _postal = TextEditingController(
    text: formatIranianPostalCode(
      widget.selection?.postalCode ?? widget.initial?.postalCode ?? '',
      languageCode: Localizations.localeOf(context).languageCode,
    ),
  );
  late AddressKind _kind = widget.initial?.kind ?? AddressKind.home;
  late bool _default =
      widget.selection?.isDefault ?? widget.initial?.isDefault ?? true;
  bool _busy = false, _invalid = false, _editingMap = false;
  Object? _failure;
  String? _requestId, _signature;
  bool get _current =>
      mounted &&
      ref.read(sessionScopeProvider) == widget.scope &&
      ref.read(sessionControllerProvider) == SessionStatus.signedIn;
  @override
  void dispose() {
    _address.dispose();
    _plaque.dispose();
    _unit.dispose();
    _postal.dispose();
    super.dispose();
  }

  Future<void> _editMap() async {
    final selectionId = _selection?.id ?? widget.initial?.selectionId;
    if (_busy || _editingMap || !_current) return;
    FocusScope.of(context).unfocus();
    setState(() => _editingMap = true);
    try {
      final result = await context.push<AddressMapEditResult>(
        Uri(
          path: '/account/address-map',
          queryParameters: {'pickOnly': 'true', 'editSelection': ?selectionId},
        ).toString(),
      );
      if (!mounted || !_current) return;
      switch (result) {
        case AddressMapEditedSelection(:final selection):
          final language = Localizations.localeOf(context).languageCode;
          setState(() {
            _selection = selection;
            _address.text = selection.address;
            _plaque.text = localizedDigits(
              selection.plaque,
              languageCode: language,
            );
            _unit.text = localizedDigits(
              selection.unit,
              languageCode: language,
            );
            _postal.text = formatIranianPostalCode(
              selection.postalCode,
              languageCode: language,
            );
            _default = selection.isDefault;
            _requestId = null;
            _signature = null;
            _invalid = false;
            _failure = null;
          });
        case AddressMapManualSave(:final address):
          if (context.canPop()) {
            context.pop(address);
          } else {
            context.go('/account/addresses');
          }
        case null:
          break;
      }
    } on Object catch (error) {
      if (_current) setState(() => _failure = error);
    } finally {
      if (_current) setState(() => _editingMap = false);
    }
  }

  Future<void> _save() async {
    final actions = ref.read(accountAddressActionsProvider);
    if (_busy || !_current || actions == null) return;
    final postal = normalizeDigits(_postal.text)
        .replaceAll(RegExp(r'[\s-]'), '');
    if (_address.text.trim().isEmpty ||
        _plaque.text.trim().isEmpty ||
        _unit.text.trim().isEmpty ||
        !RegExp(r'^\d{10}$').hasMatch(postal)) {
      setState(() => _invalid = true);
      return;
    }
    final coordinate = _selection?.coordinate ?? widget.initial?.coordinate;
    final payload = <String, Object?>{
      if (widget.initial != null) 'id': widget.initial!.id,
      'kind': _kind.name,
      'address': _address.text.trim(),
      'plaque': normalizeDigits(_plaque.text.trim()),
      'unit': normalizeDigits(_unit.text.trim()),
      'postalCode': postal,
      'isDefault': _default,
      'selectionId': coordinate == null
          ? null
          : _selection?.id ?? widget.initial?.selectionId,
      'coordinate': coordinate == null
          ? null
          : {
              'latitude': coordinate.latitude,
              'longitude': coordinate.longitude,
            },
    };
    final signature = jsonEncode(payload);
    if (_signature != signature) {
      _signature = signature;
      final random = Random.secure();
      _requestId = List.generate(
        24,
        (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
    }
    setState(() {
      _busy = true;
      _failure = null;
      _invalid = false;
    });
    try {
      final saved = await actions.save(_requestId!, payload);
      if (!mounted || !_current || saved == null) return;
      ref.invalidate(accountMenuDataProvider);
      if (GoRouter.of(context).canPop()) {
        context.pop(saved);
      } else {
        context.go('/account/addresses');
      }
    } on Object catch (error) {
      if (_current) setState(() => _failure = error);
    } finally {
      if (_current) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final operations = ref.watch(accountAddressActionsProvider);
    // Figma227413 removes the Details preview/category block while the IME is
    // open. Manual227447 retains its categories. Keep keyed fields alive across
    // this composition change so focusing a field does not dismiss the IME.
    final detailsKeyboard =
        widget.selection != null && MediaQuery.viewInsetsOf(context).bottom > 0;
    final fieldControllers = {
      AddressInputKind.address: _address,
      AddressInputKind.plaque: _plaque,
      AddressInputKind.unit: _unit,
      AddressInputKind.postalCode: _postal,
    };
    Widget field(AddressInputKind kind) => AddressInputField(
      key: ValueKey(kind),
      kind: kind,
      controller: fieldControllers[kind]!,
      requiredLabel: s.accountAddressRequired,
      readOnly: _busy,
      details: widget.selection != null,
      label: switch (kind) {
        AddressInputKind.address => s.accountAddressField,
        AddressInputKind.plaque => s.accountAddressPlaque,
        AddressInputKind.unit => s.accountAddressUnit,
        AddressInputKind.postalCode => s.accountAddressPostal,
      },
      hint: switch (kind) {
        AddressInputKind.address => s.accountAddressHint,
        AddressInputKind.plaque => s.accountAddressPlaqueHint,
        AddressInputKind.unit => s.accountAddressUnit,
        AddressInputKind.postalCode => s.accountAddressPostalHint,
      },
    );
    return PopScope(
      canPop: !_busy,
      child: AddressPageLayout(
        elementId: widget.selection == null
            ? 'account.address-manual.page'
            : 'account.address-details.page',
        appBar: PageBackAppBar.notifications(
          elementId: widget.selection == null
              ? 'account.address-manual.app-bar'
              : 'account.address-details.app-bar',
          backLabel: s.shellBack,
          notificationsLabel: s.accountDetailNotifications,
          onBack: _busy
              ? null
              : () => _back(context, fallback: '/account/addresses'),
          hasUnread: widget.hasUnread,
        ),
        steps: AddressSteps(details: widget.selection != null),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppPageHeader(
              elementId: widget.selection == null
                  ? 'account.address-manual.heading'
                  : 'account.address-details.heading',
              title: widget.selection == null
                  ? s.accountAddressNew
                  : s.accountAddressDetails,
              subtitle: widget.selection == null
                  ? s.accountAddressManualNote
                  : s.accountAddressDetailsNote,
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                _M.sectionPadding,
                _M.bioLabelPadding,
                _M.sectionPadding,
                _M.sectionPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _M.sectionPadding,
                children: [
                  if (!detailsKeyboard)
                    AccountAddressPreview(
                      key: _previewKey,
                      scope: widget.scope,
                      coordinate:
                          _selection?.coordinate ?? widget.initial?.coordinate,
                      onEdit:
                          _busy ||
                              _editingMap ||
                              ref.watch(addressMapGatewayProvider) == null
                          ? null
                          : _editMap,
                    ),
                  if (!detailsKeyboard &&
                      _selection == null &&
                      widget.initial?.coordinate == null)
                    AppButton(
                      elementId: 'account.address.choose-location',
                      label: s.accountAddressConfirmLocation,
                      onPressed: _busy || _editingMap ? null : _editMap,
                    ),
                  if (!detailsKeyboard)
                    AddressKindChoices<AddressKind>(
                      choices: [
                        (
                          value: AddressKind.home,
                          label: s.accountAddressHome,
                          artwork: SettingsAccountArtwork.addressHomeChoice,
                        ),
                        (
                          value: AddressKind.work,
                          label: s.accountAddressWork,
                          artwork: SettingsAccountArtwork.addressWorkChoice,
                        ),
                        (
                          value: AddressKind.other,
                          label: s.accountAddressOther,
                          artwork: SettingsAccountArtwork.addressOtherChoice,
                        ),
                      ],
                      selected: _kind,
                      onChanged: _busy
                          ? null
                          : (value) => setState(() => _kind = value),
                    ),
                  field(AddressInputKind.address),
                  Row(
                    key: const ValueKey('account.address.plaque-unit'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: _M.bioGap,
                    children: [
                      Expanded(child: field(AddressInputKind.plaque)),
                      Expanded(child: field(AddressInputKind.unit)),
                    ],
                  ),
                  field(AddressInputKind.postalCode),
                  if (widget.selection == null)
                    SettingsRow(
                      elementId: 'account.address.default',
                      sourceNode: '23168:227407',
                      label: s.accountAddressSetDefault,
                      detail: s.accountAddressDefaultHint,
                      icon: const AccountSourceArtwork(
                        SettingsAccountArtwork.addressDefault,
                      ),
                      hasSwitch: true,
                      switchState: _default
                          ? AppSwitchState.on
                          : AppSwitchState.off,
                      onChanged: _busy
                          ? null
                          : (value) => setState(
                              () => _default = value == AppSwitchState.on,
                            ),
                    ),
                  if (_invalid) SettingsGroupNote(s.accountAddressInvalid),
                  if (_failure != null)
                    Semantics(
                      liveRegion: true,
                      child: SettingsGroupNote(
                        _failure is OfflineFailure
                            ? s.shopOffline
                            : s.accountDetailError,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        footer: AppButton(
          elementId: 'account.address.save',
          label: _failure == null ? s.accountAddressSave : s.accountDetailRetry,
          family: AppButtonFamily.fill,
          backgroundColor: SettingsAccountInstanceColors.primary,
          foregroundColor: SettingsAccountInstanceColors.onPrimary,
          loading: _busy,
          loadingSemanticsLabel: s.accountMenuLoading,
          onPressed: _busy || operations == null ? null : _save,
        ),
      ),
    );
  }
}
