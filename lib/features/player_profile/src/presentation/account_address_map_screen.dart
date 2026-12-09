import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show precisionErrorTolerance;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/session/session.dart';
import '../domain/account_address_data.dart';
import '../domain/address_map_gateway.dart';
import '../domain/address_map_selection.dart';
import '../domain/address_map_edit_result.dart';
import 'account_menu_providers.dart';
import 'account_map_rendering_providers.dart';
import 'address_map_ports.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'widgets/address_map_chrome.dart';
import 'widgets/address_map_attribution.dart';
import 'widgets/settings_group.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

/// Source map page; production activation still requires a real renderer.
class AccountAddressMapScreen extends ConsumerWidget {
  const AccountAddressMapScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scope = ref.watch(sessionScopeProvider);
    final status = ref.watch(sessionControllerProvider);
    final factory = ref.watch(addressMapRendererProvider);
    final gateway = ref.watch(addressMapGatewayProvider);
    final location = ref.watch(addressCurrentLocationProvider);
    final editSelection = GoRouter.maybeOf(context) == null
        ? null
        : GoRouterState.of(context).uri.queryParameters['editSelection'];
    final pickOnly =
        GoRouter.maybeOf(context) != null &&
        GoRouterState.of(context).uri.queryParameters['pickOnly'] == 'true';
    return _MapPage(
      key: ValueKey((scope, status, editSelection, pickOnly)),
      scope: scope,
      factory: factory,
      gateway: gateway,
      location: location,
      editSelection: editSelection,
      pickOnly: pickOnly,
    );
  }
}

class _MapPage extends ConsumerStatefulWidget {
  const _MapPage({
    super.key,
    required this.scope,
    required this.factory,
    required this.gateway,
    required this.location,
    this.editSelection,
    this.pickOnly = false,
  });
  final SessionScope scope;
  final AddressMapRenderer Function()? factory;
  final AddressMapGateway? gateway;
  final AddressCurrentLocation? location;
  final String? editSelection;
  final bool pickOnly;
  @override
  ConsumerState<_MapPage> createState() => _MapPageState();
}

class _MapPageState extends ConsumerState<_MapPage>
    with WidgetsBindingObserver {
  final _canvasKey = GlobalKey(), _areaKey = GlobalKey(), _pinKey = GlobalKey();
  AddressMapViewport? viewport;
  AddressCoordinate? mePoint;
  bool measuring = false;
  bool locating = false;
  int locationEpoch = 0;
  final query = TextEditingController();
  late AddressMapRenderer? renderer = widget.factory?.call();
  AddressCoordinate? lastPoint;
  String? lastSearch;
  AddressMapSelection? selection;
  List<AddressMapSelection>? results;
  bool ready = false,
      busy = false,
      failed = false,
      searching = false,
      confirming = false;
  AddressLocationFailure? locationFailure;
  bool retired = false;
  int generation = 0;
  bool continuing = false, sourceChangedDuringContinuation = false;
  bool get current =>
      mounted &&
      !retired &&
      ref.read(sessionScopeProvider) == widget.scope &&
      ref.read(sessionControllerProvider) == SessionStatus.signedIn;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.listenManual(sessionScopeProvider, (_, next) {
      if (next != widget.scope) _retire();
    });
    ref.listenManual(sessionControllerProvider, (_, next) {
      if (next != SessionStatus.signedIn) _retire();
    });
  }

  @override
  void didUpdateWidget(covariant _MapPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.factory == widget.factory &&
        oldWidget.gateway == widget.gateway &&
        oldWidget.location == widget.location) {
      return;
    }
    generation++;
    locationEpoch++;
    unawaited(oldWidget.location?.cancel());
    renderer?.dispose();
    renderer = widget.factory?.call();
    ready = false;
    busy = false;
    searching = false;
    failed = false;
    selection = null;
    results = null;
    locating = false;
    if (!continuing) confirming = false;
    if (continuing) sourceChangedDuringContinuation = true;
    // A source change never discards an outstanding Details/Manual route result.
    // Its scoped continuation remains mounted and forwards only confirmed Save.
  }

  void _retire() {
    if (retired || !mounted) return;
    generation++;
    unawaited(widget.location?.cancel());
    renderer?.dispose();
    setState(() {
      retired = true;
      renderer = null;
      ready = false;
      busy = false;
      searching = false;
      confirming = false;
      selection = null;
      results = null;
      lastPoint = null;
      lastSearch = null;
      query.clear();
      mePoint = null;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    generation++;
    query.dispose();
    unawaited(widget.location?.cancel());
    renderer?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && mounted) {
      locationEpoch++;
      unawaited(widget.location?.cancel());
      if (mePoint != null || locating) {
        setState(() {
          mePoint = null;
          if (locating) busy = false;
          locating = false;
        });
      }
    }
  }

  void _measureViewport() {
    if (measuring) return;
    measuring = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      measuring = false;
      if (!current) return;
      final canvas = _canvasKey.currentContext?.findRenderObject();
      final area = _areaKey.currentContext?.findRenderObject();
      final pin = _pinKey.currentContext?.findRenderObject();
      if (canvas is! RenderBox ||
          area is! RenderBox ||
          pin is! RenderBox ||
          !canvas.hasSize ||
          !area.hasSize ||
          !pin.hasSize) {
        return;
      }
      // The source geographic anchor is the centre of Ground, not Disc centre
      // or the raster's transparent shadow overhang.
      final anchor = canvas.globalToLocal(
        pin.localToGlobal(
          Offset(
            pin.size.width / 2,
            pin.size.height -
                SettingsProfileInstanceMetrics.mapPinGroundExtent / 2,
          ),
        ),
      );
      final bottom =
          (canvas
                      .globalToLocal(
                        area.localToGlobal(Offset(0, area.size.height)),
                      )
                      .dy +
                  SettingsProfileInstanceMetrics.mapFooterRadius)
              .clamp(0.0, canvas.size.height);
      final visible = Rect.fromLTWH(0, 0, canvas.size.width, bottom);
      final old = viewport;
      if (old == null ||
          (old.anchor - anchor).distance > precisionErrorTolerance ||
          old.visibleArea != visible) {
        setState(
          () => viewport = AddressMapViewport(
            anchor: anchor,
            visibleArea: visible,
          ),
        );
      }
    });
  }

  Widget _surface(AddressCoordinate initial, AddressMapRenderer active) =>
      IgnorePointer(
        ignoring: confirming,
        child: SizedBox.expand(
          key: _canvasKey,
          child: KeyedSubtree(
            key: ObjectKey(active),
            child: active.build(
              context,
              initialCenter: initial,
              viewport: viewport,
              onViewportPointChanged: (point) {
                if (current && renderer == active) lastPoint = point;
              },
              userLocation: mePoint == null
                  ? null
                  : AddressMapPointOverlay(
                      point: mePoint!,
                      child: const AccountSourceArtwork(
                        SettingsAccountArtwork.mapMe,
                        key: ValueKey('account.address-map.me'),
                      ),
                    ),
              onMovementStarted: () {
                if (!current || renderer != active || confirming) return;
                generation++;
                setState(() {
                  selection = null;
                  results = null;
                  busy = true;
                  failed = false;
                });
              },
              onCenterChanged: (point) {
                if (renderer == active) unawaited(_resolve(point));
              },
              onReady: () {
                if (renderer == active) _ready(initial);
              },
              onUnavailable: () {
                if (renderer == active) _unavailable();
              },
            ),
          ),
        ),
      );

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/account/addresses');
    }
  }

  void _unavailable() {
    if (!current) return;
    generation++;
    setState(() {
      ready = false;
      busy = false;
      searching = false;
      confirming = false;
      failed = true;
      selection = null;
      results = null;
    });
  }

  void _ready(AddressCoordinate point) {
    if (!current || ready) return;
    setState(() => ready = true);
    lastPoint = point;
    unawaited(_resolve(point));
  }

  Future<void> _resolve(AddressCoordinate point) async {
    if (!current || !ready || confirming || widget.gateway == null) return;
    final attempt = ++generation;
    lastPoint = point;
    lastSearch = null;
    setState(() {
      selection = null;
      results = null;
      busy = true;
      searching = false;
      failed = false;
      locationFailure = null;
    });
    try {
      final value = await widget.gateway!.resolve(point);
      if (!current || generation != attempt) return;
      if (value != null &&
          (value.coordinate.latitude != point.latitude ||
              value.coordinate.longitude != point.longitude)) {
        throw const FormatException('Map result point mismatch');
      }
      setState(() {
        selection = value;
        busy = false;
      });
    } catch (_) {
      if (current && generation == attempt) {
        setState(() {
          busy = false;
          failed = true;
        });
      }
    }
  }

  Future<void> _search(String text) async {
    if (!current || !ready || confirming || widget.gateway == null) return;
    final normalized = text.trim();
    if (normalized.isEmpty || normalized.length > 200) return;
    final attempt = ++generation;
    lastSearch = normalized;
    FocusScope.of(context).unfocus();
    setState(() {
      selection = null;
      results = null;
      busy = false;
      searching = true;
      failed = false;
      locationFailure = null;
    });
    try {
      final found = await widget.gateway!.search(normalized);
      if (!current || generation != attempt) return;
      if (found.map((item) => item.id).toSet().length != found.length) {
        throw const FormatException('Duplicate map search results');
      }
      setState(() {
        searching = false;
        results = found;
      });
    } catch (_) {
      if (current && generation == attempt) {
        setState(() {
          searching = false;
          failed = true;
        });
      }
    }
  }

  Future<void> _move(AddressCoordinate point) async {
    if (!current || !ready || confirming) return;
    // Clear the old result before the renderer or backend can yield.
    final attempt = ++generation;
    lastPoint = point;
    setState(() {
      selection = null;
      results = null;
      busy = true;
      failed = false;
    });
    try {
      await renderer!.move(point);
      if (current && generation == attempt) await _resolve(point);
    } catch (_) {
      if (current && generation == attempt) {
        setState(() {
          busy = false;
          failed = true;
        });
      }
    }
  }

  Future<void> _zoom(int delta) async {
    if (!current || !ready || confirming) return;
    try {
      await renderer!.zoom(delta);
    } catch (_) {
      _unavailable();
    }
  }

  void _retry() {
    if (!current || busy || searching || confirming) return;
    if (locationFailure != null) {
      unawaited(_locate());
      return;
    }
    if (ready && lastSearch != null) {
      unawaited(_search(lastSearch!));
      return;
    }
    if (ready && lastPoint != null) {
      unawaited(_resolve(lastPoint!));
      return;
    }
    generation++;
    if (widget.factory == null || widget.gateway == null) {
      ref.invalidate(accountMenuDataProvider);
    }
    renderer?.dispose();
    setState(() {
      renderer = widget.factory?.call();
      ready = false;
      failed = false;
      selection = null;
      results = null;
    });
  }

  Future<void> _locate() async {
    if (!current || !ready || confirming || widget.location == null) return;
    final attempt = ++generation;
    final epoch = ++locationEpoch;
    setState(() {
      locating = true;
      mePoint = null;
      selection = null;
      results = null;
      busy = true;
      failed = false;
      locationFailure = null;
    });
    try {
      final point = await widget.location!.locate();
      if (!current || generation != attempt || locationEpoch != epoch) return;
      setState(() => mePoint = point);
      await _move(point);
    } catch (error) {
      if (current && generation == attempt && locationEpoch == epoch) {
        setState(() {
          busy = false;
          locationFailure = error is AddressLocationFailure
              ? error
              : AddressLocationFailure.unavailable;
        });
      }
    } finally {
      if (current && locationEpoch == epoch && locating) {
        setState(() => locating = false);
      }
    }
  }

  Future<void> _continue(String route) async {
    if (!current || confirming) return;
    generation++;
    unawaited(widget.location?.cancel());
    setState(() {
      confirming = true;
      continuing = true;
      sourceChangedDuringContinuation = false;
      busy = false;
      searching = false;
    });
    try {
      final saved = await context.push<AccountAddress>(route);
      if (!mounted || !current) return;
      if (saved != null) {
        if (context.canPop()) {
          if (widget.editSelection != null) {
            context.pop(AddressMapManualSave(saved));
          } else {
            context.pop(saved);
          }
        } else {
          context.go('/account/addresses');
        }
        return;
      }
      final resolveAfterReturn = sourceChangedDuringContinuation;
      setState(() {
        confirming = false;
        continuing = false;
        sourceChangedDuringContinuation = false;
      });
      if (resolveAfterReturn && ready && lastPoint != null) {
        unawaited(_resolve(lastPoint!));
      }
    } catch (_) {
      if (current) {
        setState(() {
          confirming = false;
          continuing = false;
          sourceChangedDuringContinuation = false;
          failed = true;
        });
      }
    }
  }

  Future<void> _confirm() async {
    final value = selection;
    if (value == null || !current || confirming || !ready) return;
    final attempt = ++generation;
    setState(() => confirming = true);
    try {
      // Backend must register the selection before it can become a Details draft.
      ref.invalidate(accountMenuDataProvider);
      final data = await ref.read(accountMenuDataProvider.future);
      if (!mounted || !current || attempt != generation) return;
      final matching = AddressMapSelection.readList(data?['addressSelections'])
          .where((row) => row.id == value.id)
          .toList();
      if (matching.length != 1 ||
          matching.single.address != value.address ||
          matching.single.coordinate.latitude != value.coordinate.latitude ||
          matching.single.coordinate.longitude != value.coordinate.longitude) {
        throw const FormatException('Unconfirmed map selection');
      }
      setState(() => confirming = false);
      if (widget.editSelection != null || widget.pickOnly) {
        context.pop(AddressMapEditedSelection(matching.single));
        return;
      }
      await _continue(
        Uri(
          path: '/account/address-details',
          queryParameters: {'selection': value.id},
        ).toString(),
      );
    } catch (_) {
      if (current && attempt == generation) {
        setState(() {
          confirming = false;
          failed = true;
          selection = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final state = ref.watch(accountMenuDataProvider);
    final attribution = ref.watch(accountMapRenderingProvider)?.attribution;
    AddressCoordinate? initial;
    try {
      final selections = state.isLoading || state.hasError
          ? <AddressMapSelection>[]
          : AddressMapSelection.readList(state.value?['addressSelections']);
      if (widget.editSelection != null) {
        initial = selections
            .where((row) => row.id == widget.editSelection)
            .firstOrNull
            ?.coordinate;
      } else if (selections.isNotEmpty) {
        initial = selections.first.coordinate;
      }
    } on FormatException {
      /* No fabricated fallback point. */
    }
    // Retain this scope's mounted surface through confirmation readback.
    // The last renderer point never substitutes for server Save authority.
    initial = lastPoint ?? initial;
    final signedIn =
        ref.watch(sessionControllerProvider) == SessionStatus.signedIn;
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final activeRenderer = renderer;
    final pending = busy || searching || confirming;
    final controls = ready && !pending && signedIn;
    final message = locationFailure == AddressLocationFailure.denied
        ? s.accountAddressLocationDenied
        : locationFailure == AddressLocationFailure.servicesDisabled
        ? s.accountAddressLocationDisabled
        : locationFailure != null
        ? s.accountAddressLocationUnavailable
        : failed
        ? s.accountDetailError
        : !ready
        ? s.accountAddressMapUnavailable
        : results?.isEmpty == true
        ? s.accountAddressSearchEmpty
        : s.accountAddressNoMatch;
    _measureViewport();
    return PageScaffold(
      elementId: 'account.address-map.page',
      layout: PageScaffoldLayout.viewport,
      child: accountInstanceIdentity(
        context,
        elementId: 'account.address-map.source',
        componentId: 'account.address-map',
        sourceNode: '23168:227330',
        rawName: 'Profile - Addresses · Pick on map',
        child: ColoredBox(
          color: SettingsProfileInstanceColors.mapControl,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (activeRenderer != null && initial != null && signedIn)
                Positioned.fill(child: _surface(initial, activeRenderer)),
              SafeArea(
                bottom: false,
                child: LayoutBuilder(
                  builder: (context, constraints) => Column(
                    children: [
                      AddressMapSearch(
                        controller: query,
                        label: s.accountAddressSearch,
                        backLabel: s.shellBack,
                        onBack: _back,
                        onSubmitted: controls && widget.gateway != null
                            ? _search
                            : null,
                      ),
                      Expanded(
                        child: LayoutBuilder(
                          key: _areaKey,
                          builder: (context, mapConstraints) => Stack(
                            children: [
                              if (activeRenderer != null &&
                                  initial != null &&
                                  signedIn)
                                Center(
                                  child: Transform.translate(
                                    offset: Offset(
                                      0,
                                      SettingsAccountArtwork.mapPin.height / 2 -
                                          SettingsProfileInstanceMetrics
                                                  .mapPinLayoutWidth /
                                              2 -
                                          SettingsProfileInstanceMetrics
                                              .mapPinOverhangTop -
                                          SettingsProfileInstanceMetrics
                                              .mapPinDiscCenterOffset,
                                    ),
                                    child: Opacity(
                                      opacity: ready ? 1 : 0,
                                      child: AddressMapPin(
                                        key: _pinKey,
                                        showCallout:
                                            selection != null &&
                                            mapConstraints.maxHeight >
                                                SettingsAccountArtwork
                                                        .mapPin
                                                        .height +
                                                    MediaQuery.textScalerOf(
                                                      context,
                                                    ).scale(
                                                      SettingsProfileInstanceMetrics
                                                          .mapBarExtent,
                                                    ) +
                                                    SettingsProfileInstanceMetrics
                                                        .mapCalloutGap +
                                                    SettingsProfileInstanceMetrics
                                                            .mapInline *
                                                        2,
                                        title:
                                            selection?.placeName.isNotEmpty ==
                                                true
                                            ? selection!.placeName
                                            : selection?.address ?? '',
                                        detail: s.accountAddressMapAdjust,
                                      ),
                                    ),
                                  ),
                                ),
                              if (!ready ||
                                  failed ||
                                  locationFailure != null ||
                                  results?.isEmpty == true)
                                Center(
                                  child: SingleChildScrollView(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SettingsGroupNote(message),
                                        if ((failed ||
                                                locationFailure != null) &&
                                            !pending)
                                          AppButton(
                                            elementId:
                                                'account.address-map.retry',
                                            label: s.accountDetailRetry,
                                            onPressed: widget.factory != null
                                                ? _retry
                                                : null,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              if (pending)
                                const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              if (results != null && results!.isNotEmpty)
                                Positioned.fill(
                                  child: ColoredBox(
                                    color: roles.surfaceContainerBase,
                                    child: ListView(
                                      children: [
                                        for (final item in results!)
                                          SettingsRow(
                                            elementId:
                                                'account.address-map.result-${item.id}',
                                            label: item.address,
                                            sourceNode: '23168:227336',
                                            onPressed: () =>
                                                _move(item.coordinate),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              PositionedDirectional(
                                end: SettingsProfileInstanceMetrics.mapInline,
                                bottom: SettingsProfileInstanceMetrics
                                    .mapControlsBottom,
                                child: AddressMapControls(
                                  zoomInLabel: s.accountAddressZoomIn,
                                  zoomOutLabel: s.accountAddressZoomOut,
                                  locationLabel: s.accountAddressMyLocation,
                                  onZoomIn: controls ? () => _zoom(1) : null,
                                  onZoomOut: controls ? () => _zoom(-1) : null,
                                  onLocation:
                                      controls && widget.location != null
                                      ? _locate
                                      : null,
                                ),
                              ),
                              if (ready && attribution != null)
                                PositionedDirectional(
                                  start:
                                      SettingsProfileInstanceMetrics.mapInline,
                                  end:
                                      SettingsProfileInstanceMetrics.mapInline +
                                      SettingsProfileInstanceMetrics
                                          .mapControlFrame +
                                      SettingsProfileInstanceMetrics.mapGap,
                                  bottom: SettingsProfileInstanceMetrics
                                      .bioLabelPadding,
                                  child: AddressMapAttribution(
                                    text: attribution,
                                    elementId:
                                        'account.address-map.attribution',
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight:
                              (constraints.maxHeight -
                                      SettingsProfileInstanceMetrics
                                          .mapBarExtent -
                                      SettingsProfileInstanceMetrics
                                          .mapControlsStackExtent -
                                      SettingsProfileInstanceMetrics
                                          .mapControlsBottom -
                                      SettingsProfileInstanceMetrics.mapInline)
                                  .clamp(0, double.infinity),
                        ),
                        child: SingleChildScrollView(
                          child: AddressMapFooter(
                            title: s.accountAddressRightPlace,
                            address: selection?.address ?? message,
                            confirmLabel: s.accountAddressConfirmLocation,
                            manualLabel: s.accountAddressEnterManually,
                            onConfirm: controls && selection != null
                                ? _confirm
                                : null,
                            onManual: controls && selection != null
                                ? _confirm
                                : null,
                          ),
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
    );
  }
}
