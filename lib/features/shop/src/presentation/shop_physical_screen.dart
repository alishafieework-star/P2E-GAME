import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/formatting/numbers.dart';
import 'package:mygame_p2e/shared/formatting/digits.dart';
import 'package:mygame_p2e/shared/platform/external_links.dart';
import 'package:mygame_p2e/shared/navigation/app_locations.dart';
import 'package:mygame_p2e/shared/navigation/push_once.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

import '../domain/shop_physical.dart';
import 'shop_browse_page.dart';
import 'shop_providers.dart';
import 'shop_delivery_page.dart';
import 'shop_verify_first_page.dart';
import 'widgets/shop_identity.dart';
import 'widgets/shop_physical_content.dart';
import 'widgets/shop_source_artwork.dart';
import 'widgets/shop_owned_item_card.dart';

import 'package:mygame_p2e/shared/widgets/price_tag_icon.dart';

import 'widgets/shop_sheet.dart';
import 'widgets/shop_identity_attachment.dart';
import 'widgets/shop_inventory_tabs.dart';
import 'widgets/shop_owned_code.dart';
import 'widgets/shop_prize_detail_content.dart';
import '../domain/shop_catalog.dart' show ShopPrizeMediaKind;

import 'package:mygame_p2e/shared/platform/image_selection.dart';

import 'shop_prizes_screen.dart' show prizeArtwork;

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

String physicalLocation(ShopPhysicalSnapshot data) =>
    '/shop/physical/${data.step.name}?reference=${Uri.encodeComponent(data.reference)}';

/// Route-level orchestration. The widgets below receive only display data.
class ShopPhysicalScreen extends ConsumerStatefulWidget {
  const ShopPhysicalScreen({
    super.key,
    this.initial,
    this.reference,
    this.sku,
    this.openInventory = false,
    this.cash = false,
    this.view,
  });
  final ShopPhysicalSnapshot? initial;
  final String? reference, sku;
  final bool openInventory;
  final bool cash;
  final String? view;
  @override
  ConsumerState<ShopPhysicalScreen> createState() => _ShopPhysicalScreenState();
}

class _ShopPhysicalScreenState extends ConsumerState<ShopPhysicalScreen>
    with WidgetsBindingObserver {
  ShopPhysicalSnapshot? data;
  bool busy = false, used = false, copied = false;
  AppFailure? failure;
  Timer? reviewTimer;
  final fields = <String, TextEditingController>{};
  ShopPhysicalAction? retryAction;
  Map<String, String> retryFields = const {};
  String? photoReference;
  bool photoFailure = false;
  bool? wasCurrent;
  VoidCallback? localRecovery;
  bool _deliveryActive = false;
  bool _identityActive = false;
  String? _deliveryAddressId;
  bool get _deliveryRetryPending =>
      failure != null && retryFields.containsKey('addressId');

  Future<bool> _copy(String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
      if (mounted) {
        setState(() {
          copied = true;
          failure = null;
          localRecovery = null;
        });
      }
      return true;
    } on Object {
      if (mounted) {
        setState(() {
          failure = const UnknownFailure();
          localRecovery = () => unawaited(_copy(text));
        });
      }
      return false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        mounted &&
        data != null &&
        !busy &&
        !_identityActive &&
        !_deliveryActive &&
        !_deliveryRetryPending &&
        (ModalRoute.of(context)?.isCurrent ?? true)) {
      _request(ShopPhysicalAction.read, navigate: false);
    }
  }

  Future<void> _chooseIdentityPhoto() async {
    if (busy || data == null) return;
    final strings = AppLocalizations.of(context);
    final repository = ref.read(shopRepositoryProvider);
    if (repository is! ShopPhysicalRepository) return;
    final limit = int.tryParse(data!.value('photoMaxBytes'));
    if (limit == null || limit <= 0) {
      setState(() => failure = const VersionUnsupportedFailure());
      return;
    }
    setState(() {
      busy = true;
      failure = null;
      photoFailure = true;
      localRecovery = null;
    });
    final selected = await ref
        .read(imageSelectionPortProvider)
        .choose(maxBytes: limit, typeLabel: strings.shopPhysicalImageTypes);
    if (!mounted) return;
    switch (selected) {
      case Failure<SelectedImage?>(:final error):
        setState(() {
          busy = false;
          failure = error;
        });
      case Success<SelectedImage?>(value: null):
        setState(() {
          busy = false;
          photoFailure = false;
        });
      case Success<SelectedImage?>(:final value):
        final uploaded = await (repository as ShopPhysicalRepository)
            .uploadIdentityPhoto(
              reference: data!.reference,
              fileName: value!.name,
              bytes: value.bytes,
            );
        if (!mounted) return;
        setState(() {
          busy = false;
          switch (uploaded) {
            case Success<ShopPhysicalPhoto>(:final value):
              photoFailure = false;
              photoReference = value.reference;
              _controller('idPhoto').text = value.name;
            case Failure<ShopPhysicalPhoto>(:final error):
              failure = error;
          }
        });
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    data = widget.initial;
    if (data == null) {
      Future.microtask(
        () => _request(
          widget.openInventory
              ? ShopPhysicalAction.inventory
              : widget.sku != null
              ? ShopPhysicalAction.start
              : ShopPhysicalAction.read,
          navigate: false,
        ),
      );
    } else {
      _scheduleReview();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final current = ModalRoute.of(context)?.isCurrent ?? true;
    if (current &&
        wasCurrent == false &&
        data != null &&
        !busy &&
        !_identityActive &&
        !_deliveryActive &&
        !_deliveryRetryPending) {
      Future.microtask(() {
        if (mounted &&
            !_identityActive &&
            !_deliveryActive &&
            !_deliveryRetryPending) {
          _request(ShopPhysicalAction.read, navigate: false);
        }
      });
    }
    wasCurrent = current;
    if (data?.step == ShopPhysicalStep.reviewing) {
      if (ModalRoute.of(context)?.isCurrent ?? true) {
        if (!(reviewTimer?.isActive ?? false)) _scheduleReview();
      } else {
        reviewTimer?.cancel();
      }
    }
  }

  @override
  void didUpdateWidget(covariant ShopPhysicalScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initial != null && widget.initial != oldWidget.initial) {
      data = widget.initial;
      failure = null;
      busy = false;
      _scheduleReview();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    reviewTimer?.cancel();
    for (final c in fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _scheduleReview() {
    reviewTimer?.cancel();
    if (data?.step == ShopPhysicalStep.reviewing) {
      reviewTimer = Timer(
        ShopMotion.duration(ShopMetrics.physicalReviewPollMs),
        () {
          if (mounted && (ModalRoute.of(context)?.isCurrent ?? true)) {
            _request(ShopPhysicalAction.refreshIdentity, replace: true);
          }
        },
      );
    }
  }

  Future<void> _request(
    ShopPhysicalAction action, {
    Map<String, String> values = const {},
    bool navigate = true,
    bool replace = false,
    String? verificationReference,
  }) async {
    if (!mounted || busy) return;
    final requestScope = ref.read(sessionScopeProvider);
    final repository = ref.read(shopRepositoryProvider);
    setState(() {
      busy = true;
      failure = null;
      retryAction = action;
      retryFields = values;
      photoFailure = false;
      localRecovery = null;
    });
    final result = repository is ShopPhysicalRepository
        ? await (repository as ShopPhysicalRepository).physical(
            action: action,
            reference: (data?.reference ?? widget.reference) == 'inventory'
                ? null
                : data?.reference ?? widget.reference,
            sku: widget.sku,
            fields: action == ShopPhysicalAction.start
                ? {...values, 'tender': widget.cash ? 'cash' : 'points'}
                : action == ShopPhysicalAction.read
                ? {
                    ...values,
                    'view': data?.step.name ?? widget.view ?? 'identity',
                  }
                : action == ShopPhysicalAction.support
                ? {
                    ...values,
                    'context': data?.value('ownedItemId') ?? 'physical',
                  }
                : action == ShopPhysicalAction.sendTicket
                ? {
                    ...values,
                    'context': data?.value('supportContext') ?? 'physical',
                  }
                : values,
          )
        : const Failure<ShopPhysicalSnapshot>(VersionUnsupportedFailure());
    if (!mounted || ref.read(sessionScopeProvider) != requestScope) return;
    if ((values.containsKey('addressId') || verificationReference != null) &&
        ref.read(sessionControllerProvider) != SessionStatus.signedIn) {
      _discardPhysicalContext();
      return;
    }
    if (verificationReference != null &&
        (result is Failure<ShopPhysicalSnapshot> ||
            (result is Success<ShopPhysicalSnapshot> &&
                result.value.reference != verificationReference))) {
      setState(() {
        busy = false;
        failure = result is Failure<ShopPhysicalSnapshot>
            ? result.error
            : const UnknownFailure();
        localRecovery = () =>
            unawaited(_readVerification(verificationReference));
      });
      return;
    }
    if (values.containsKey('addressId') &&
        result is Success<ShopPhysicalSnapshot>) {
      final saved = result.value;
      if (saved.reference != (data?.reference ?? widget.reference) ||
          saved.step != ShopPhysicalStep.review ||
          saved.value('addressId') != values['addressId']) {
        setState(() {
          busy = false;
          failure = const UnknownFailure();
        });
        return;
      }
    }
    switch (result) {
      case Failure<ShopPhysicalSnapshot>(:final error):
        setState(() {
          busy = false;
          failure = error;
        });
      case Success<ShopPhysicalSnapshot>(:final value):
        setState(() {
          busy = false;
        });
        if (navigate && value.step != data?.step) {
          if (replace) {
            context.pushReplacement(physicalLocation(value), extra: value);
          } else {
            await context.push(physicalLocation(value), extra: value);
          }
        } else {
          setState(() {
            data = value;
          });
          _scheduleReview();
        }
    }
  }

  Future<void> _readVerification(String reference) {
    if (data?.reference != reference) return Future<void>.value();
    return _request(
      ShopPhysicalAction.read,
      navigate: false,
      verificationReference: reference,
    );
  }

  Future<void> _verifyFromShop(String reference) async {
    if (busy || _identityActive || data?.reference != reference) return;
    final scope = ref.read(sessionScopeProvider);
    setState(() => _identityActive = true);
    try {
      await pushOnce<void>(
        context,
        AppLocations.identityVerification,
        origin: RouteOrigin.shop,
      );
      if (mounted &&
          scope == ref.read(sessionScopeProvider) &&
          ref.read(sessionControllerProvider) == SessionStatus.signedIn) {
        // This return has its own scoped readback. The route's inherited
        // current notification can arrive after the push future resolves.
        wasCurrent = true;
        await _readVerification(reference);
      }
    } finally {
      if (mounted) setState(() => _identityActive = false);
    }
  }

  Future<void> _chooseDeliveryAddress() async {
    final picker = ref.read(shopDeliveryAddressPickerProvider);
    if (busy || _deliveryActive || picker == null || data == null) return;
    final scope = ref.read(sessionScopeProvider), reference = data!.reference;
    setState(() {
      busy = true;
      failure = null;
      localRecovery = null;
      _deliveryActive = true;
    });
    try {
      final selected = await picker(context);
      if (!mounted) return;
      if (ref.read(sessionScopeProvider) != scope ||
          ref.read(sessionControllerProvider) != SessionStatus.signedIn ||
          data?.reference != reference) {
        _discardPhysicalContext();
        return;
      }
      if (selected != null) {
        final book = await ref.refresh(shopDeliveryAddressBookProvider.future);
        if (!mounted || ref.read(sessionScopeProvider) != scope) return;
        if (book == null ||
            !book.addresses.any((row) => row.id == selected.id)) {
          throw const FormatException('Saved Delivery address absent');
        }
        setState(() => _deliveryAddressId = selected.id);
      }
    } catch (_) {
      if (mounted && ref.read(sessionScopeProvider) == scope) {
        setState(() {
          busy = false;
          failure = const UnknownFailure();
          localRecovery = () => unawaited(_chooseDeliveryAddress());
        });
      }
    } finally {
      _deliveryActive = false;
      if (mounted && ref.read(sessionScopeProvider) == scope && busy) {
        setState(() => busy = false);
      }
    }
  }

  void _discardPhysicalContext() {
    for (final controller in fields.values) {
      controller.clear();
    }
    reviewTimer?.cancel();
    setState(() {
      data = null;
      _deliveryAddressId = null;
      busy = false;
      photoReference = null;
      photoFailure = false;
      failure = const UnauthorizedFailure();
      retryAction = null;
      retryFields = const {};
      localRecovery = null;
    });
  }

  Map<String, String> _input(List<String> keys) => {
    for (final key in keys)
      key: key == 'idPhoto'
          ? photoReference ?? data?.value('photoReference') ?? ''
          : normalizeDigits((fields[key]?.text ?? '').trim()),
  };

  TextEditingController _controller(String key, {String initial = ''}) =>
      fields.putIfAbsent(key, () => TextEditingController(text: initial));

  Widget _field(
    String key,
    String label, {
    String initial = '',
    bool readOnly = false,
    TextInputType? keyboard,
  }) => AppTextField(
    key: ValueKey('shop.physical.field.$key'),
    elementId: 'shop.physical.field.${key.toLowerCase()}',
    label: label,
    options: FieldInputOptions(
      controller: _controller(key, initial: initial),
      readOnly: readOnly,
      enabled: !busy,
      keyboardType: keyboard,
      showSupporting: false,
      wrapHint: true,
      onChanged: (_) => setState(() {}),
    ),
  );

  Widget _button(
    String id,
    String label,
    VoidCallback? action, {
    bool quiet = false,
  }) => id == 'confirm'
      ? ShopFrame(
          key: const ValueKey('shop.physical.confirm'),
          elementId: 'shop.physical.confirm',
          componentId: 'shop.physical.confirm',
          rawSetName: 'Small Fill Button - Dark Mode',
          rawVariantName: 'rest',
          variantId: '19177:23634',
          fileKey: shopRevisionFileKey,
          variants: const {},
          child: AppButton(
            elementId: 'shop.physical.confirm.button',
            label: label,
            family: AppButtonFamily.fill,
            size: AppButtonSize.small,
            tone: AppButtonTone.gradient,
            onPressed: busy ? null : action,
          ),
        )
      : AppButton(
          elementId: 'shop.physical.$id',
          label: label,
          family: quiet && id != 'back-shop'
              ? AppButtonFamily.hug
              : AppButtonFamily.fill,
          tone: quiet ? AppButtonTone.source : AppButtonTone.accent,
          backgroundColor: quiet
              ? (id == 'back-shop' || id == 'report'
                        ? ShopRoles.surface
                        : ShopRoles.surfaceHigh)
                    .resolve(context)
              : null,
          foregroundColor: quiet ? ShopRoles.emphasis.resolve(context) : null,
          onPressed: busy ? null : action,
        );

  bool _filled(List<String> keys) =>
      keys.every((key) => (_controller(key).text).trim().isNotEmpty);

  @override
  Widget build(BuildContext context) {
    ref.listen(sessionScopeProvider, (_, _) {
      _discardPhysicalContext();
    });
    final snapshot = data;
    if (snapshot?.step == ShopPhysicalStep.identity &&
        Theme.of(context).brightness == Brightness.dark &&
        ref.watch(shopIdentityVerificationAvailableProvider)) {
      final book = ref.watch(shopDeliveryAddressBookProvider);
      final s = AppLocalizations.of(context);
      return ShopVerifyFirstPage(
        hasUnread: !book.isLoading && (book.asData?.value?.hasUnread ?? false),
        busy: busy || _identityActive,
        onBack: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(AppLocations.shop);
          }
        },
        onStart: () => unawaited(_verifyFromShop(snapshot!.reference)),
        error: failure == null
            ? null
            : failure is OfflineFailure
            ? s.shopOffline
            : s.shopError,
        onRetry:
            localRecovery ??
            () => unawaited(_readVerification(snapshot!.reference)),
      );
    }
    if (data?.step == ShopPhysicalStep.address &&
        Theme.of(context).brightness == Brightness.dark &&
        ref.watch(shopDeliveryV2AvailableProvider)) {
      final state = ref.watch(shopDeliveryAddressBookProvider),
          book = state.isLoading ? null : state.value;
      final defaultId = book?.addresses
          .where((row) => row.isDefault)
          .firstOrNull
          ?.id;
      final selected = _deliveryAddressId ?? defaultId;
      final valid =
          book != null && book.addresses.any((row) => row.id == selected);
      final s = AppLocalizations.of(context);
      return ShopDeliveryPage(
        book: book,
        recipient: data!.value('name'),
        phone: data!.value('phone'),
        selectedId: valid ? selected : null,
        busy: busy,
        onSelect: (id) => setState(() => _deliveryAddressId = id),
        onContinue: valid
            ? () => _request(
                ShopPhysicalAction.saveAddress,
                values: {'addressId': selected!},
              )
            : null,
        onAdd: ref.watch(shopDeliveryAddressPickerProvider) == null
            ? null
            : _chooseDeliveryAddress,
        error: failure != null || state.hasError ? s.shopError : null,
        onRetry:
            localRecovery ??
            (failure != null && retryAction != null
                ? () => _request(retryAction!, values: retryFields)
                : () => ref.invalidate(shopDeliveryAddressBookProvider)),
      );
    }
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : ShopMotion.duration(ShopMetrics.transitionMs),
      child: KeyedSubtree(
        key: ValueKey(data == null),
        child: _buildCurrent(context),
      ),
    );
  }

  Widget _buildCurrent(BuildContext context) {
    final s = AppLocalizations.of(context);
    final d = data;
    if (d == null) {
      return ShopBrowsePage(
        elementId: 'shop.physical.loading',
        rawSetName: 'Physical prize journey',
        variantId: '19177:20811',
        fileKey: shopRevisionFileKey,
        child: Center(
          child: failure == null
              ? Text(s.shopLoading, style: shopText(context, ShopText.body))
              : _button(
                  'retry',
                  s.shopRetry,
                  retryAction == null
                      ? null
                      : () => _request(retryAction!, navigate: false),
                ),
        ),
      );
    }
    final body = _content(s, d);
    final outcome = {
      ShopPhysicalStep.reviewing,
      ShopPhysicalStep.verified,
      ShopPhysicalStep.rejected,
      ShopPhysicalStep.received,
      ShopPhysicalStep.ticketSent,
    }.contains(d.step);
    final wallet = {
      ShopPhysicalStep.inventory,
      ShopPhysicalStep.delivery,
      ShopPhysicalStep.voucher,
      ShopPhysicalStep.discount,
    }.contains(d.step);
    final id = 'shop.physical.${d.step.name.toLowerCase()}';
    if (wallet) {
      return ShopBrowsePage(
        elementId: id,
        rawSetName: 'Inventory ${d.step.name}',
        variantId: physicalNode(d.step, used: used),
        fileKey: shopRevisionFileKey,
        child: body,
      );
    }
    return Material(
      color: (outcome ? ShopRoles.surface : ShopRoles.canvas).resolve(context),
      child: ShopFrame(
        elementId: id,
        componentId: id,
        rawSetName: 'Physical prize journey',
        rawVariantName: d.step.name,
        variants: {'step': d.step.name},
        fileKey: shopRevisionFileKey,
        variantId: physicalNode(d.step),
        child: SafeArea(
          child: Column(
            children: [
              if (!outcome)
                AppBarContent(
                  elementId: '$id.app-bar',
                  configuration: BackAppBar(
                    back: AppBarAction(
                      label: s.shellBack,
                      onPressed: () => context.pop(),
                    ),
                    help: AppBarAction(
                      label: s.shopPhysicalNeedHelp,
                      onPressed: () => _request(ShopPhysicalAction.support),
                    ),
                  ),
                ),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content(AppLocalizations s, ShopPhysicalSnapshot d) {
    final lang = Localizations.localeOf(context).languageCode;
    String v(String key) => localizedDigits(d.value(key), languageCode: lang);
    String count(String key) =>
        formatCount(int.tryParse(d.value(key)) ?? 0, languageCode: lang);
    Widget media() =>
        d.media.length == 1 &&
            d.media.every(
              (m) =>
                  m.kind == ShopPrizeMediaKind.video &&
                  m.url.isEmpty &&
                  m.posterUrl == null,
            )
        ? const ShopPhysicalMedia()
        : ShopPrizeMediaSlider(
            items: [
              for (final m in d.media)
                ShopPrizeMediaView(
                  video: m.kind == ShopPrizeMediaKind.video,
                  image: prizeArtwork(
                    m.kind == ShopPrizeMediaKind.image ? m.url : m.posterUrl,
                  ),
                ),
            ],
            retryLabel: s.shopRetry,
          );
    Widget label(String text) => Padding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: ShopMetrics.padMd),
      child: Text(text, style: shopText(context, ShopText.bodyStrong)),
    );
    Widget details(
      List<(String, String)> rows, {
      Map<int, String> units = const {},
    }) => ShopPhysicalDetails(
      rows: rows,
      units: units,
      high: {
        ShopPhysicalStep.reviewing,
        ShopPhysicalStep.verified,
        ShopPhysicalStep.received,
        ShopPhysicalStep.ticketSent,
      }.contains(d.step),
    );
    ShopPhysicalNotice notice(
      String text, {
      ShopPhysicalArtwork icon = ShopPhysicalArtwork.lock,
      VoidCallback? onPressed,
      ShopPhysicalArtwork? trailing,
      bool divider = false,
      ShopPhysicalPlate? plate,
    }) => ShopPhysicalNotice(
      text: text,
      icon: ShopPhysicalIcon(icon),
      onPressed: onPressed,
      divider: divider,
      trailing: trailing == null ? null : ShopPhysicalIcon(trailing),
      plate:
          plate ??
          switch (icon) {
            ShopPhysicalArtwork.email ||
            ShopPhysicalArtwork.phone ||
            ShopPhysicalArtwork.chain ||
            ShopPhysicalArtwork.link ||
            ShopPhysicalArtwork.bag => ShopPhysicalPlate.purple,
            ShopPhysicalArtwork.warning ||
            ShopPhysicalArtwork.giftInstruction ||
            ShopPhysicalArtwork.gift => ShopPhysicalPlate.pink,
            ShopPhysicalArtwork.mintCheck => ShopPhysicalPlate.mint,
            ShopPhysicalArtwork.timer ||
            ShopPhysicalArtwork.expiring => ShopPhysicalPlate.black,
            _ => ShopPhysicalPlate.neutral,
          },
    );
    List<Widget> help() => [
      label(s.shopPhysicalNeedHelp),
      ShopPhysicalNoticeGroup(
        lastDivider: true,
        rows: [
          notice(
            '${s.shopPhysicalSupportEmail} · ${v('email')}',
            icon: ShopPhysicalArtwork.email,
            onPressed: () => _request(ShopPhysicalAction.support),
            trailing: ShopPhysicalArtwork.link,
          ),
          notice(
            '${s.shopPhysicalSupportPhone} · ${v('supportPhone')}',
            icon: ShopPhysicalArtwork.phone,
            onPressed: () => _request(ShopPhysicalAction.support),
            trailing: ShopPhysicalArtwork.link,
          ),
        ],
      ),
    ];
    Widget backShop() => _button(
      'back-shop',
      s.shopPhysicalBackShop,
      () => context.go(AppLocations.shop),
      quiet: d.step != ShopPhysicalStep.received,
    );
    final error = failure == null
        ? null
        : failure is NetworkFailure || failure is OfflineFailure
        ? s.shopOffline
        : s.shopError;
    Widget page(
      String title,
      String subtitle,
      List<Widget> children,
      List<Widget> actions, {
      ShopPhysicalArtwork? outcome,
      bool inline = false,
    }) => ShopPhysicalContent(
      title: title,
      subtitle: subtitle,
      actions: actions,
      outcome: outcome,
      inlineActions: inline,
      footerLayout: d.step == ShopPhysicalStep.review
          ? ShopPhysicalFooterLayout.review
          : ShopPhysicalFooterLayout.standard,
      sectionStarts: switch (d.step) {
        ShopPhysicalStep.review => const {2, 4, 6},
        ShopPhysicalStep.rejected || ShopPhysicalStep.reviewing => const {1},
        ShopPhysicalStep.ticket => {1, d.messages.length + 2},
        ShopPhysicalStep.voucher => const {3, 5},
        ShopPhysicalStep.discount => const {4, 6},
        ShopPhysicalStep.howTo => const {2, 4},
        ShopPhysicalStep.delivery => const {2, 4},
        _ => const {},
      },
      busy: busy,
      error: error,
      retryLabel: s.shopRetry,
      headerLayout: d.step == ShopPhysicalStep.inventory
          ? ShopPhysicalHeaderLayout.inventory
          : ShopPhysicalHeaderLayout.standard,
      onRetry:
          localRecovery ??
          (photoFailure
              ? _chooseIdentityPhoto
              : retryAction == null
              ? null
              : () => _request(retryAction!, values: retryFields)),
      children: children,
    );
    switch (d.step) {
      case ShopPhysicalStep.identity:
        const keys = ['name', 'nationalId', 'birthDate', 'idPhoto', 'phone'];
        return page(
          s.shopPhysicalTitleIdentity,
          s.shopPhysicalBodyIdentity,
          [
            _field('name', s.shopPhysicalNameField),
            _field(
              'nationalId',
              s.shopPhysicalNationalIdField,
              keyboard: TextInputType.number,
            ),
            _field(
              'birthDate',
              s.shopPhysicalBirthField,
              keyboard: TextInputType.datetime,
            ),
            ShopIdentityAttachment(
              label: s.shopPhysicalPhotoField,
              controller: _controller('idPhoto', initial: d.value('photoName')),
              onChoose: busy ? null : _chooseIdentityPhoto,
            ),
            _field(
              'phone',
              s.shopPhysicalPhoneField,
              keyboard: TextInputType.phone,
            ),
            notice(s.shopPhysicalIdentityPrivacy, divider: true),
          ],
          [
            _button(
              'submit-identity',
              s.shopPhysicalSubmitIdentity,
              () => _request(
                ShopPhysicalAction.submitIdentity,
                values: _input(keys),
              ),
            ),
          ],
          inline: true,
        );
      case ShopPhysicalStep.reviewing:
        return page(
          s.shopPhysicalTitleReviewing,
          s.shopPhysicalBodyReviewing,
          [
            details([
              (s.shopPhysicalSent, v('sent')),
              (s.shopPhysicalStatus, s.shopPhysicalInReview),
              (s.shopPhysicalPointsTaken, s.shopPhysicalNone),
            ]),
            ...help(),
          ],
          [backShop()],
          outcome: ShopPhysicalArtwork.reviewing,
        );
      case ShopPhysicalStep.verified:
        return page(
          s.shopPhysicalTitleVerified,
          s.shopPhysicalBodyVerified,
          [
            details([
              (s.shopPhysicalName, v('name')),
              (s.shopPhysicalNationalId, v('nationalId')),
              (s.shopPhysicalStatus, s.shopPhysicalVerified),
            ]),
          ],
          [
            _button(
              'not-now',
              s.shopPhysicalNotNow,
              () => context.go(AppLocations.shop),
              quiet: true,
            ),
            _button(
              'continue-redeem',
              s.shopPhysicalContinueRedeem,
              () => _request(ShopPhysicalAction.address),
            ),
          ],
          outcome: ShopPhysicalArtwork.verified,
        );
      case ShopPhysicalStep.rejected:
        return page(
          s.shopPhysicalTitleRejected,
          s.shopPhysicalBodyRejected,
          [
            notice(
              s.shopPhysicalPhotoRejected,
              icon: ShopPhysicalArtwork.warning,
              divider: true,
            ),
            ...help(),
          ],
          [
            _button(
              'contact',
              s.shopPhysicalContactSupport,
              () => _request(ShopPhysicalAction.support),
              quiet: true,
            ),
            _button(
              'try-again',
              s.shopPhysicalTryAgain,
              () => _request(ShopPhysicalAction.retryIdentity),
            ),
          ],
          outcome: ShopPhysicalArtwork.rejected,
        );
      case ShopPhysicalStep.address:
        const keys = ['province', 'city', 'address', 'postalCode', 'phone'];
        return page(
          s.shopPhysicalTitleAddress,
          s.shopPhysicalBodyAddress,
          [
            _field('province', s.shopPhysicalProvince),
            _field('city', s.shopPhysicalCity),
            _field('address', s.shopPhysicalAddress),
            _field(
              'postalCode',
              s.shopPhysicalPostal,
              keyboard: TextInputType.number,
            ),
            _field(
              'phone',
              s.shopPhysicalReceiver,
              keyboard: TextInputType.phone,
            ),
          ],
          [
            _button(
              'continue',
              s.shopPhysicalContinue,
              _filled(keys)
                  ? () => _request(
                      ShopPhysicalAction.saveAddress,
                      values: _input(keys),
                    )
                  : null,
            ),
          ],
        );
      case ShopPhysicalStep.review:
        return page(
          s.shopPhysicalTitleReview,
          s.shopPhysicalBodyReview,
          [
            label(s.shopPhysicalPrize),
            details(
              [
                (s.shopPhysicalItem, v('model')),
                (
                  s.shopPhysicalCost,
                  count(d.value('tender') == 'cash' ? 'cash' : 'points'),
                ),
                (s.shopPhysicalBalanceAfter, count('balanceAfter')),
              ],
              units: {
                1: d.value('tender') == 'cash'
                    ? s.shopCashUnit
                    : s.homePointsUnit,
                2: s.homePointsUnit,
              },
            ),
            label(s.shopPhysicalIdentity),
            details([
              (s.shopPhysicalStatus, s.shopPhysicalVerified),
              (s.shopPhysicalName, v('name')),
              (s.shopPhysicalNationalId, v('nationalId')),
            ]),
            label(s.shopPhysicalAddressLabel),
            details([
              if (d.value('province').isNotEmpty || d.value('city').isNotEmpty)
                (
                  s.shopPhysicalCity,
                  [
                    v('province'),
                    v('city'),
                  ].where((part) => part.isNotEmpty).join(', '),
                ),
              (s.shopPhysicalAddressLabel, v('address')),
              (s.shopPhysicalPostal, v('postalCode')),
              (s.shopPhysicalPhone, v('phone')),
            ]),
            notice(
              d.value('tender') == 'cash'
                  ? s.shopPhysicalCashConfirm
                  : s.shopPhysicalConfirmWarning,
              icon: ShopPhysicalArtwork.warning,
            ),
          ],
          [
            _button(
              'confirm',
              s.shopPhysicalConfirm,
              () => _request(ShopPhysicalAction.confirm),
            ),
          ],
        );
      case ShopPhysicalStep.received:
        return page(
          s.shopPhysicalTitleReceived,
          s.shopPhysicalBodyReceived(v('title')),
          [
            ShopPhysicalReceipt(
              rows: [
                (s.shopPhysicalPrize, v('model')),
                (
                  s.shopPhysicalReference,
                  v('reference').isEmpty ? d.reference : v('reference'),
                ),
                (s.shopPhysicalSendTo, v('city')),
              ],
              costLabel: s.shopPhysicalCost,
              cost: count(d.value('tender') == 'cash' ? 'cash' : 'points'),
              costUnit: d.value('tender') == 'cash'
                  ? s.shopCashUnit
                  : s.homePointsUnit,
              icon: PriceTagIcon(
                d.value('tender') == 'cash'
                    ? PriceTagIconType.rial
                    : PriceTagIconType.points,
              ),
            ),
          ],
          [
            _button(
              'inventory',
              s.shopPhysicalViewInventory,
              () => _request(ShopPhysicalAction.inventory),
              quiet: true,
            ),
            backShop(),
          ],
          outcome: ShopPhysicalArtwork.verified,
        );
      case ShopPhysicalStep.inventory:
        final items = d.items.where((item) => item.used == used).toList();
        return page(
          s.shopPhysicalInventory,
          s.shopPhysicalInventorySummary(
            count('activeCount'),
            count('expiringCount'),
          ),
          [
            ShopInventoryTabs(
              activeLabel: s.shopPhysicalActive,
              usedLabel: s.shopPhysicalUsed,
              used: used,
              onActive: () => setState(() => used = false),
              onUsed: () => setState(() => used = true),
            ),
            ShopInventoryItems(
              used: used,
              children: [
                for (final item in items)
                  ShopOwnedItemCard(
                    title: localizedDigits(item.title, languageCode: lang),
                    subtitle: localizedDigits(
                      item.subtitle,
                      languageCode: lang,
                    ),
                    status: localizedDigits(item.status, languageCode: lang),
                    tone: item.status.startsWith('Expired')
                        ? ShopOwnedItemTone.expired
                        : item.used
                        ? ShopOwnedItemTone.used
                        : item.kind == 'physical'
                        ? ShopOwnedItemTone.onway
                        : item.kind == 'discount'
                        ? ShopOwnedItemTone.expiring
                        : ShopOwnedItemTone.active,
                    kind: switch (item.kind) {
                      'physical' => ShopOwnedItemKind.prize,
                      'voucher' => ShopOwnedItemKind.voucher,
                      'discount' => ShopOwnedItemKind.discount,
                      _ => ShopOwnedItemKind.package,
                    },
                    image: item.kind == 'physical'
                        ? prizeArtwork(item.imageUrl)
                        : null,
                    icon: item.kind == 'physical'
                        ? const SourceShopIcon(ShopSourceArtwork.prizeInventory)
                        : item.kind == 'internet'
                        ? const SourceShopIcon(ShopSourceArtwork.wifi)
                        : item.kind == 'voucher'
                        ? const ShopPhysicalIcon(ShopPhysicalArtwork.gift)
                        : const ShopPhysicalIcon(ShopPhysicalArtwork.discount),
                    onPressed: item.used
                        ? null
                        : () => _request(
                            ShopPhysicalAction.item,
                            values: {'id': item.id},
                          ),
                  ),
                if (items.isEmpty)
                  Text(s.shopEmpty, style: shopText(context, ShopText.body)),
              ],
            ),
            if (!used)
              Text(
                s.shopPhysicalInventoryNote,
                style: ShopText.physicalInventoryNote.copyWith(
                  color: ShopRoles.onSurfaceMuted.resolve(context),
                ),
              ),
          ],
          [],
        );
      case ShopPhysicalStep.delivery:
        return page(
          v('title'),
          s.shopPhysicalTracking(v('tracking')),
          [
            label(s.shopPhysicalDeliveryStatus),
            ShopPhysicalNoticeGroup(
              lastDivider: true,
              rows: [
                notice(
                  '${s.shopPhysicalReceivedDate} · ${v('receivedDate')}',
                  icon: ShopPhysicalArtwork.mintCheck,
                  trailing: ShopPhysicalArtwork.complete,
                ),
                notice(
                  '${s.shopPhysicalPreparedDate} · ${v('preparedDate')}',
                  icon: ShopPhysicalArtwork.mintCheck,
                  trailing: ShopPhysicalArtwork.complete,
                ),
                notice(
                  '${s.shopPhysicalPostedDate} · ${v('postedDate')}',
                  icon: ShopPhysicalArtwork.bag,
                ),
                notice(s.shopPhysicalNotDelivered),
              ],
            ),
            label(s.shopPhysicalDeliveryAddress),
            details([
              (s.shopPhysicalName, v('name')),
              (s.shopPhysicalAddressLabel, v('address')),
              (s.shopPhysicalPhone, v('phone')),
            ]),
            if (d.media.isNotEmpty) media(),
          ],
          [
            _button(
              'report',
              s.shopPhysicalReport,
              () => _request(ShopPhysicalAction.support),
              quiet: true,
            ),
          ],
        );
      case ShopPhysicalStep.voucher:
      case ShopPhysicalStep.discount:
        final voucher = d.step == ShopPhysicalStep.voucher;
        return page(
          v('ownedTitle'),
          voucher
              ? s.shopPhysicalVoucherStatus(v('validUntil'))
              : d.value('daysLeft') == '1'
              ? s.shopPhysicalDiscountStatusOne
              : s.shopPhysicalDiscountStatus(count('daysLeft')),
          [
            if (!voucher)
              notice(
                s.shopPhysicalExpiryNotice(
                  v('discountUntil'),
                  v('discountTime'),
                ),
                icon: ShopPhysicalArtwork.timer,
                divider: true,
              ),
            label(s.shopPhysicalYourCode),
            ShopOwnedCode(
              code: v('code'),
              copyLabel: copied ? s.shopPhysicalCopied : s.shopPhysicalCopy,
              onCopy: () async {
                await _copy(d.value('code'));
              },
            ),
            details(
              voucher
                  ? [
                      (s.shopPhysicalValue, v('voucherValue')),
                      (s.shopPhysicalUseAt, v('partner')),
                      (s.shopPhysicalRedeemed, v('receivedDate')),
                      (s.shopPhysicalReference, v('ownedReference')),
                    ]
                  : [
                      (s.shopPhysicalDiscount, v('discount')),
                      (s.shopPhysicalWorksOn, s.shopPhysicalAnyCoin),
                      (s.shopPhysicalValidUntil, v('discountUntil')),
                    ],
            ),
            label(s.shopPhysicalHowTo),
            ShopPhysicalNoticeGroup(
              lastDivider: true,
              rows: [
                notice(
                  voucher ? s.shopPhysicalPartnerStep : s.shopPhysicalCopyCode,
                  icon: voucher
                      ? ShopPhysicalArtwork.bag
                      : ShopPhysicalArtwork.chain,
                ),
                notice(
                  voucher ? s.shopPhysicalCheckoutStep : s.shopPhysicalCoinStep,
                  icon: voucher
                      ? ShopPhysicalArtwork.giftInstruction
                      : ShopPhysicalArtwork.bag,
                ),
                notice(
                  voucher
                      ? s.shopPhysicalVoucherTaken
                      : s.shopPhysicalPasteStep,
                  icon: voucher
                      ? ShopPhysicalArtwork.mintCheck
                      : ShopPhysicalArtwork.giftInstruction,
                ),
              ],
            ),
            if (d.media.isNotEmpty) media(),
            if (voucher)
              notice(
                s.shopPhysicalVoucherProblem,
                icon: ShopPhysicalArtwork.email,
                trailing: ShopPhysicalArtwork.link,
                divider: true,
                onPressed: () => _request(ShopPhysicalAction.support),
              ),
          ],
          voucher
              ? [
                  _button(
                    'how-to',
                    s.shopPhysicalHowAction,
                    () => _request(ShopPhysicalAction.howTo),
                    quiet: true,
                  ),
                  _button(
                    'partner',
                    s.shopPhysicalPartnerStore,
                    () => _openPartner(d),
                  ),
                ]
              : [
                  _button('go-coins', s.shopPhysicalGoCoins, () async {
                    final success = await _copy(d.value('code'));
                    if (mounted && success) {
                      context.push(AppLocations.shopCoins);
                    }
                  }),
                ],
        );
      case ShopPhysicalStep.support:
        const keys = ['topic', 'description', 'phone'];
        return page(
          s.shopPhysicalTitleSupport,
          s.shopPhysicalBodySupport,
          [
            _field(
              'section',
              s.shopPhysicalSection,
              initial: d.value('section'),
              readOnly: true,
            ),
            _field(
              'related',
              s.shopPhysicalRelated,
              initial: d.value('related'),
              readOnly: true,
            ),
            _field('topic', s.shopPhysicalTopic),
            _field('description', s.shopPhysicalDescription),
            _field(
              'phone',
              s.shopPhysicalContactNumber,
              keyboard: TextInputType.phone,
            ),
            notice(
              s.shopPhysicalSupportContext,
              plate: ShopPhysicalPlate.black,
              divider: true,
            ),
          ],
          [
            _button(
              'send-ticket',
              s.shopPhysicalSendTicket,
              () =>
                  _request(ShopPhysicalAction.sendTicket, values: _input(keys)),
            ),
          ],
        );
      case ShopPhysicalStep.ticketSent:
        return page(
          s.shopPhysicalTitleTicketSent,
          s.shopPhysicalBodyTicketSent,
          [
            details([
              (s.shopPhysicalTicket, v('ticketId')),
              (s.shopPhysicalSection, v('section')),
              (s.shopPhysicalTopic, v('ticketTopic')),
              (s.shopPhysicalRelatedLabel, v('related')),
              (s.shopPhysicalStatus, v('ticketStatus')),
            ]),
          ],
          [
            _button('back', s.shellBack, () => context.pop(), quiet: true),
            _button(
              'view-ticket',
              s.shopPhysicalViewTicket,
              () => _request(ShopPhysicalAction.ticket),
            ),
          ],
          outcome: ShopPhysicalArtwork.verified,
        );
      case ShopPhysicalStep.ticket:
        return page(
          v('ticketTopic'),
          '${v('ticketId')} · ${v('section')} · ${v('ticketStatus')}',
          [
            details([
              (s.shopPhysicalRelated, v('related')),
              (s.shopPhysicalStatus, v('ticketStatus')),
              (s.shopPhysicalOpened, v('ticketOpened')),
            ]),
            label(s.shopPhysicalToday),
            for (final message in d.messages)
              ShopPhysicalMessageBubble(
                author: message.author,
                initials: message.initials,
                time: localizedDigits(message.time, languageCode: lang),
                text: localizedDigits(message.text, languageCode: lang),
                menuLabel: s.shopPhysicalCopy,
                onMenu: () => ShopSheet.show(
                  context,
                  elementId: 'shop.physical.message.actions',
                  child: Padding(
                    padding: EdgeInsetsDirectional.all(ShopMetrics.padSheet),
                    child: AppButton(
                      elementId: 'shop.physical.message.copy',
                      label: s.shopPhysicalCopy,
                      onPressed: () async {
                        Navigator.of(context, rootNavigator: true).pop();
                        await _copy(message.text);
                      },
                    ),
                  ),
                ),
              ),
            _field('reply', s.shopPhysicalReply),
          ],
          [
            _button(
              'solved',
              s.shopPhysicalSolved,
              d.value('ticketStatus') == 'Closed'
                  ? null
                  : () => _request(ShopPhysicalAction.resolve),
              quiet: true,
            ),
            _button(
              'send-reply',
              s.shopPhysicalSendReply,
              d.value('ticketStatus') != 'Closed'
                  ? () async {
                      await _request(
                        ShopPhysicalAction.reply,
                        values: _input(['reply']),
                      );
                      if (mounted && failure == null) {
                        _controller('reply').clear();
                      }
                    }
                  : null,
            ),
          ],
        );
      case ShopPhysicalStep.howTo:
        return page(
          s.shopPhysicalHowTo,
          v('ownedTitle'),
          [
            label(s.shopPhysicalStepByStep),
            ShopPhysicalNoticeGroup(
              lastDivider: true,
              rows: [
                notice(
                  s.shopPhysicalPartnerStep,
                  icon: ShopPhysicalArtwork.bag,
                ),
                notice(
                  s.shopPhysicalVoucherChoice,
                  icon: ShopPhysicalArtwork.giftInstruction,
                ),
                notice(
                  s.shopPhysicalVoucherCode,
                  icon: ShopPhysicalArtwork.chain,
                ),
                notice(
                  s.shopPhysicalVoucherTaken,
                  icon: ShopPhysicalArtwork.mintCheck,
                ),
              ],
            ),
            label(s.shopPhysicalGoodToKnow),
            ShopPhysicalNoticeGroup(
              lastDivider: true,
              rows: [
                notice(s.shopPhysicalOneUse, icon: ShopPhysicalArtwork.timer),
                notice(
                  s.shopPhysicalNoExchange,
                  icon: ShopPhysicalArtwork.warning,
                ),
              ],
            ),
            if (d.media.isNotEmpty) media(),
          ],
          [
            _button(
              'contact',
              s.shopPhysicalContactSupport,
              () => _request(ShopPhysicalAction.support),
              quiet: true,
            ),
            _button(
              'partner',
              s.shopPhysicalPartnerStore,
              () => _openPartner(d),
            ),
          ],
        );
    }
  }

  Future<void> _openPartner(ShopPhysicalSnapshot d) async {
    if (busy) return;
    final uri = Uri.tryParse(d.value('partnerUrl'));
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      setState(() => failure = const VersionUnsupportedFailure());
      return;
    }
    setState(() {
      busy = true;
      failure = null;
      localRecovery = null;
    });
    final result = await ref.read(externalLinkPortProvider).openUri(uri);
    if (!mounted) return;
    setState(() {
      busy = false;
      if (result case Failure<void>(:final error)) {
        failure = error;
        localRecovery = () => unawaited(_openPartner(d));
      }
    });
  }
}

String physicalNode(ShopPhysicalStep step, {bool used = false}) =>
    switch (step) {
      ShopPhysicalStep.identity => '19177:20811',
      ShopPhysicalStep.reviewing => '19177:21179',
      ShopPhysicalStep.verified => '19177:21692',
      ShopPhysicalStep.rejected => '19177:22035',
      ShopPhysicalStep.address => '19177:22531',
      ShopPhysicalStep.review => '19177:22845',
      ShopPhysicalStep.received => '19177:23644',
      ShopPhysicalStep.inventory => used ? '19180:20400' : '19180:19921',
      ShopPhysicalStep.delivery => '19177:23988',
      ShopPhysicalStep.voucher => '19180:22160',
      ShopPhysicalStep.discount => '19180:23359',
      ShopPhysicalStep.support => '19180:20866',
      ShopPhysicalStep.ticketSent => '19180:21236',
      ShopPhysicalStep.ticket => '19180:21597',
      ShopPhysicalStep.howTo => '19180:22778',
    };
