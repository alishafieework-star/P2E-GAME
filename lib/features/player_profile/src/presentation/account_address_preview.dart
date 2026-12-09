import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/session/session.dart';
import '../domain/account_address_data.dart';
import 'address_map_ports.dart';
import 'account_map_rendering_providers.dart';
import 'widgets/address_map_preview.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

/// Layer3 manages a dedicated noninteractive renderer, never source map pixels.
class AccountAddressPreview extends ConsumerWidget {
  const AccountAddressPreview({
    super.key,
    required this.coordinate,
    required this.onEdit,
    required this.scope,
  });
  final AddressCoordinate? coordinate;
  final VoidCallback? onEdit;
  final SessionScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scope = ref.watch(sessionScopeProvider);
    final signedIn =
        ref.watch(sessionControllerProvider) == SessionStatus.signedIn;
    final factory = ref.watch(addressMapRendererProvider);
    return _PreviewRenderer(
      key: ValueKey((
        scope,
        signedIn,
        factory,
        coordinate?.latitude,
        coordinate?.longitude,
      )),
      factory: signedIn && coordinate != null && scope == this.scope
          ? factory
          : null,
      coordinate: coordinate,
      onEdit: onEdit,
      scope: this.scope,
    );
  }
}

class _PreviewRenderer extends ConsumerStatefulWidget {
  const _PreviewRenderer({
    super.key,
    required this.factory,
    required this.coordinate,
    required this.onEdit,
    required this.scope,
  });
  final AddressMapRenderer Function()? factory;
  final AddressCoordinate? coordinate;
  final VoidCallback? onEdit;
  final SessionScope scope;
  @override
  ConsumerState<_PreviewRenderer> createState() => _PreviewRendererState();
}

class _PreviewRendererState extends ConsumerState<_PreviewRenderer> {
  late AddressMapRenderer? renderer = widget.factory?.call();
  bool ready = false, failed = false;
  bool retired = false;
  @override
  void initState() {
    super.initState();
    // Offstage consumers can pause watch subscriptions. Native resources must
    // still retire immediately when the owning account/session changes.
    ref.listenManual(sessionScopeProvider, (_, next) {
      if (next != widget.scope) _retire();
    });
    ref.listenManual(sessionControllerProvider, (_, next) {
      if (next != SessionStatus.signedIn) _retire();
    });
  }

  void _retire() {
    if (retired || !mounted) return;
    renderer?.dispose();
    setState(() {
      renderer = null;
      ready = false;
      retired = true;
    });
  }

  @override
  void dispose() {
    renderer?.dispose();
    super.dispose();
  }

  void _retry() {
    if (retired || ref.read(sessionScopeProvider) != widget.scope) return;
    renderer?.dispose();
    setState(() {
      renderer = widget.factory?.call();
      ready = false;
      failed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context), active = renderer;
    return AddressMapPreview(
      unavailableLabel: s.accountAddressMapUnavailable,
      editLabel: s.accountAddressEditMap,
      ready: ready,
      onEdit: ready ? widget.onEdit : null,
      attribution: ref.watch(accountMapRenderingProvider)?.attribution,
      retryLabel: s.accountDetailRetry,
      onRetry: !retired && failed && widget.factory != null ? _retry : null,
      preview: active == null || widget.coordinate == null
          ? null
          : KeyedSubtree(
              key: ObjectKey(active),
              child: LayoutBuilder(
                builder: (context, constraints) => active.build(
                  context,
                  initialCenter: widget.coordinate!,
                  viewport: AddressMapViewport(
                    anchor: Offset(
                      constraints.maxWidth / 2,
                      SettingsProfileInstanceMetrics.mapPreviewPinTop +
                          SettingsProfileInstanceMetrics.mapPinLayoutHeight -
                          SettingsProfileInstanceMetrics.mapPinGroundExtent / 2,
                    ),
                    visibleArea: Offset.zero & constraints.biggest,
                  ),
                  onCenterChanged: (_) {},
                  onReady: () {
                    if (mounted && renderer == active && !failed) {
                      setState(() => ready = true);
                    }
                  },
                  onUnavailable: () {
                    if (mounted && renderer == active) {
                      setState(() {
                        ready = false;
                        failed = true;
                      });
                    }
                  },
                ),
              ),
            ),
    );
  }
}
