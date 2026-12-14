import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:p2e_design_system/design_system.dart';

import 'home_app_bar.dart';
import 'server_home_body.dart';
import 'server_home_providers.dart';
import 'server_home_refresh.dart';
import 'home_discover_section.dart';
import 'home_event_banner_section.dart';
import 'home_reels_section.dart';
import 'home_stories_section.dart';
import 'home_streak_section.dart';

/// Home orders the v2 body (D-240). It owns no game or quest state.
/// The App Bar is the first scrolling child. The shell Navigator stays fixed.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final surface = SkinTheme.of(context)
        .valuesFor(Theme.of(context).brightness)
        .color('Surface/Base');
    // D-495: with a real backend the server decides every module below the
    // App Bar. The fake backend keeps the D-240 sample composition.
    final server = ref.watch(homeFeedRepositoryProvider) != null;
    Widget scroll = CustomScrollView(
      key: const ValueKey('home.page'),
      controller: _scroll,
      physics: server ? const AlwaysScrollableScrollPhysics() : null,
      slivers: [
        SliverToBoxAdapter(child: SizedBox(height: top)),
        const SliverToBoxAdapter(child: HomeAppBarContent()),
        if (server)
          ...serverHomeSlivers(context, ref)
        else ...[
          const SliverToBoxAdapter(child: HomeStoriesSection()),
          const SliverToBoxAdapter(child: HomeEventBannerSection()),
          const SliverToBoxAdapter(child: HomeDiscoverSection()),
          const SliverToBoxAdapter(
            child: GameShelfSection(kind: GameShelfKind.recommended),
          ),
          const SliverToBoxAdapter(child: HomeReelsSection()),
          const SliverToBoxAdapter(
            child: GameShelfSection(kind: GameShelfKind.multiplayer),
          ),
          const SliverToBoxAdapter(
            child: GameShelfSection(kind: GameShelfKind.competition),
          ),
          const SliverToBoxAdapter(child: HomeStreakSection()),
          SliverToBoxAdapter(child: QuestHomeSection()),
        ],
      ],
    );
    if (server) {
      scroll = ServerHomeRefresh(
        child: RefreshIndicator(
          onRefresh: () async {
            refreshHome(ref);
            ref.invalidate(balanceProvider);
            try {
              await ref.read(homeLayoutProvider.future);
            } catch (_) {
              // The page shows its own offline state.
            }
          },
          child: scroll,
        ),
      );
    }
    final page = Stack(
      children: [
        scroll,
        if (top > 0)
          PositionedDirectional(
            top: 0,
            start: 0,
            end: 0,
            child: _StatusBarScrim(
              controller: _scroll,
              height: top,
              color: surface,
            ),
          ),
      ],
    );
    if (SizeClass.of(context) == SizeClass.compact) return page;
    return ColoredBox(
      color: surface,
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(width: AdaptiveTokens.contentMaxWidth, child: page),
      ),
    );
  }
}

/// Status-bar scrim once content scrolls under the clock (D-104, D-240).
class _StatusBarScrim extends StatefulWidget {
  const _StatusBarScrim({
    required this.controller,
    required this.height,
    required this.color,
  });

  final ScrollController controller;
  final double height;
  final Color color;

  @override
  State<_StatusBarScrim> createState() => _StatusBarScrimState();
}

class _StatusBarScrimState extends State<_StatusBarScrim> {
  var _shown = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_sync);
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void didUpdateWidget(_StatusBarScrim oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller.removeListener(_sync);
    widget.controller.addListener(_sync);
    _sync();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_sync);
    super.dispose();
  }

  void _sync() {
    if (!mounted) return;
    final shown = widget.controller.hasClients && widget.controller.offset > 0;
    if (shown == _shown) return;
    setState(() => _shown = shown);
  }

  @override
  Widget build(BuildContext context) {
    if (!_shown) return const SizedBox.shrink();
    return ColoredBox(
      key: const ValueKey('home.status-scrim'),
      color: widget.color,
      child: SizedBox(height: widget.height, width: double.infinity),
    );
  }
}
