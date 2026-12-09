import '../../../../shared/navigation/push_once.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/navigation/app_locations.dart';
import '../../../../shared/widgets/confirmation_toast.dart';
import '../domain/mission_flow.dart';
import 'mission_actions.dart';
import 'mission_commands.dart';
import 'mission_content.dart';
import 'mission_filter.dart';
import 'widgets/mission_filter_button.dart';
import 'widgets/mission_heading.dart';
import 'providers.dart';
import 'mission_page.dart';
import 'widgets/mission_surface_card.dart';
import 'widgets/mission_reward_button.dart';
import 'widgets/mission_card_badge.dart';

/// Partner apps in the server's group order.
class AppsScreen extends ConsumerStatefulWidget {
  const AppsScreen({super.key});

  @override
  ConsumerState<AppsScreen> createState() => _AppsScreenState();
}

class _AppsScreenState extends ConsumerState<AppsScreen> {
  Result<MissionPage>? _result;
  var _busy = false;
  Map<String, List<String>> _selection = const {};
  Set<String>? _visibleIds;
  Future<void> _filter() async {
    final result = await openMissionFilter(
      context,
      ref,
      surface: 'apps',
      selection: _selection,
    );
    if (!mounted || result == null) return;
    setState(() {
      _selection = result.selection;
      _visibleIds = result.itemIds.toSet();
    });
  }

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_load);
  }

  Future<void> _load() async {
    final result = await loadMissionPage(ref, 'apps');
    if (mounted) setState(() => _result = result);
  }

  Future<void> _mutate(PartnerApp app, _AppCommand command) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final repository = ref.read(missionsRepositoryProvider);
      switch (command) {
        case _AppCommand.launch:
          await launchMissionTarget(
            context,
            ref,
            targetId: app.id,
            kind: app.state == PartnerAppState.web ? 'web' : 'app',
          );
        case _AppCommand.download:
          final result = await repository.startDownload(app.id);
          if (mounted && result is Failure<PartnerApp>) _failed();
        case _AppCommand.cancel:
          final result = await repository.cancelDownload(app.id);
          if (mounted && result is Failure<PartnerApp>) _failed();
        case _AppCommand.claim:
          if (app.rewardId != null) {
            await claimMissionReward(context, ref, rewardId: app.rewardId!);
          }
      }
      if (mounted) await _load();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _failed() => ConfirmationToast.show(
    context,
    message: AppLocalizations.of(context).missionCouldNotLoad,
    onDismiss: () {},
  );

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final result = _result;
    return MissionPageFrame(
      elementId: 'missions.apps',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: switch (result) {
              null => const Center(child: CircularProgressIndicator()),
              Failure() => MissionLoadFailure(onRetry: _load),
              Success(:final value) => ListView(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: MissionMetrics.pageInset,
                ),
                children: [
                  MissionHeading(
                    title: value.title.isEmpty
                        ? strings.missionAppsTitle
                        : value.title,
                    subtitle: value.subtitle,
                    action: MissionFilterButton(
                      elementId: 'missions.apps.filter-open',
                      label: strings.shopFilter,
                      onPressed: _filter,
                    ),
                  ),
                  for (final module in value.modules)
                    if (module is MissionSliderModule)
                      missionSlider(context, module)
                    else if (module is MissionAppModule) ...[
                      Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          vertical: MissionMetrics.gap,
                        ),
                        child: Text(
                          module.title,
                          style: MissionText.sectionHeading,
                        ),
                      ),
                      for (final app in module.apps)
                        if (_visibleIds == null ||
                            _visibleIds!.contains(app.id))
                          _AppRow(
                            app: app,
                            elementPrefix: 'missions.apps',
                            busy: _busy,
                            onOpen: () => pushOnce(
                              context,
                              AppLocations.missionApp(app.id),
                            ),
                            onCommand: (command) => _mutate(app, command),
                          ),
                    ],
                ],
              ),
            },
          ),
        ],
      ),
    );
  }
}

/// One partner app. The route id is the app that is read.
class AppDetailScreen extends ConsumerStatefulWidget {
  const AppDetailScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<AppDetailScreen> createState() => _AppDetailScreenState();
}

class _AppDetailScreenState extends ConsumerState<AppDetailScreen>
    with WidgetsBindingObserver {
  Result<PartnerApp>? _result;
  var _busy = false;
  Timer? _poll;
  int _readTicket = 0;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _poll?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future<void>.microtask(_load);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_load());
    } else {
      _poll?.cancel();
      _readTicket++;
    }
  }

  Future<void> _load() async {
    final ticket = ++_readTicket;
    final result = await ref.read(missionsRepositoryProvider).app(widget.id);
    if (!mounted || ticket != _readTicket) return;
    if (mounted) setState(() => _result = result);
    _poll?.cancel();
    if (result case Success<PartnerApp>(:final value)
        when mounted &&
            value.state == PartnerAppState.downloading &&
            (WidgetsBinding.instance.lifecycleState == null ||
                WidgetsBinding.instance.lifecycleState ==
                    AppLifecycleState.resumed)) {
      // Network cadence, not a visual animation clock. Progress is server-owned.
      _poll = Timer(const Duration(seconds: 1), _load);
    }
  }

  Future<void> _mutate(PartnerApp app, _AppCommand command) async {
    if (_busy) return;
    _poll?.cancel();
    _readTicket++;
    setState(() => _busy = true);
    try {
      final repository = ref.read(missionsRepositoryProvider);
      switch (command) {
        case _AppCommand.launch:
          await launchMissionTarget(
            context,
            ref,
            targetId: app.id,
            kind: app.state == PartnerAppState.web ? 'web' : 'app',
          );
        case _AppCommand.download:
          final result = await repository.startDownload(app.id);
          if (mounted && result is Failure<PartnerApp>) _failed();
        case _AppCommand.cancel:
          final result = await repository.cancelDownload(app.id);
          if (mounted && result is Failure<PartnerApp>) _failed();
        case _AppCommand.claim:
          if (app.rewardId != null) {
            await claimMissionReward(context, ref, rewardId: app.rewardId!);
          }
      }
      if (mounted) await _load();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _failed() => ConfirmationToast.show(
    context,
    message: AppLocalizations.of(context).missionCouldNotLoad,
    onDismiss: () {},
  );

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return MissionPageFrame(
      elementId: 'missions.app',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (result == null)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else
            switch (result) {
              Failure() => MissionLoadFailure(onRetry: _load),
              Success(:final value) => Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: MissionMetrics.pageInset,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      MissionHeading(
                        title: value.title,
                        subtitle: value.content.pageSubtitle,
                      ),
                      _AppRow(
                        app: value,
                        elementPrefix: 'missions.app',
                        busy: _busy,
                        onOpen: null,
                        onCommand: (command) => _mutate(value, command),
                        support: true,
                      ),
                      ...missionSections(context, value.content),
                    ],
                  ),
                ),
              ),
            },
        ],
      ),
    );
  }
}

enum _AppCommand { launch, download, cancel, claim }

class _AppRow extends StatelessWidget {
  const _AppRow({
    required this.app,
    required this.elementPrefix,
    required this.busy,
    required this.onOpen,
    required this.onCommand,
    this.support = false,
  });

  final PartnerApp app;
  final String elementPrefix;
  final bool busy;
  final VoidCallback? onOpen;
  final ValueChanged<_AppCommand> onCommand;
  final bool support;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final command = _command(app);
    return MissionSurfaceCard(
      title: app.title,
      subtitle: app.content.subtitle,
      leading: missionArtwork(app.content.iconUrl),
      trailing: app.content.badgeLabel.isEmpty
          ? null
          : MissionCardBadge(
              label: app.content.badgeLabel,
              artwork: MissionBadgeArtwork.values.byName(
                app.content.badgeKind.name,
              ),
            ),
      onHeader: onOpen,
      bodyPresentation: MissionCardBodyPresentation.precomposed,
      body: missionPanels(
        context,
        support ? app.content.panels : app.content.panels.take(1).toList(),
      ),
      actions: [
        if (app.state == PartnerAppState.downloading &&
            app.content.panels.isEmpty)
          AppProgressBar(
            elementId: '$elementPrefix.${app.id}.progress',
            value: app.progress,
          ),
        if (command != null && app.primaryAction != PartnerAppAction.claim)
          AppButton(
            elementId: '$elementPrefix.${app.id}.action',
            family: AppButtonFamily.fill,
            size: AppButtonSize.small,
            type: app.state == PartnerAppState.downloadable
                ? AppButtonType.filled
                : AppButtonType.tonal,
            tone: app.state == PartnerAppState.downloadable
                ? AppButtonTone.accent
                : AppButtonTone.source,
            label: _label(strings, app),
            onPressed: busy ? null : () => onCommand(command),
          ),
        if (app.rewardId != null &&
            !app.rewardClaimed &&
            app.primaryAction != PartnerAppAction.launch)
          MissionRewardButton(
            elementId: '$elementPrefix.${app.id}.claim',
            label: strings.missionClaimReward,
            onPressed: busy ? null : () => onCommand(_AppCommand.claim),
          ),
        if (support && app.state == PartnerAppState.failed)
          AppButton(
            elementId: 'missions.app.support',
            label: strings.missionSupport,
            onPressed: null,
          ),
      ],
    );
  }
}

_AppCommand? _command(PartnerApp app) => switch (app.state) {
  PartnerAppState.installed ||
  PartnerAppState.web ||
  PartnerAppState.notConfirmed => _AppCommand.launch,
  PartnerAppState.downloading => _AppCommand.cancel,
  PartnerAppState.downloadable ||
  PartnerAppState.cancelled ||
  PartnerAppState.failed ||
  PartnerAppState.updateRequired => _AppCommand.download,
};

String _label(AppLocalizations strings, PartnerApp app) => switch (app.state) {
  PartnerAppState.installed => strings.missionOpenApp,
  PartnerAppState.web =>
    app.primaryAction == PartnerAppAction.launch
        ? strings.missionOpenWebApp
        : strings.missionSignUp,
  PartnerAppState.notConfirmed => strings.shopRetry,
  PartnerAppState.downloading => strings.missionCancelDownload,
  PartnerAppState.failed => strings.shopRetry,
  PartnerAppState.updateRequired => strings.missionUpdate,
  PartnerAppState.downloadable ||
  PartnerAppState.cancelled => strings.missionDownload,
};
