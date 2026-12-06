import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/formatting/numbers.dart';
import 'package:mygame_p2e/shared/widgets/section_error.dart';
import 'package:p2e_design_system/design_system.dart';

import '../game_labels.dart';
import '../games_catalog_providers.dart';
import '../games_navigation.dart';
import '../widgets/games_component_identity.dart';
import '../widgets/games_item_parts.dart';
import 'widgets/game_surface.dart';

class GamePlayProgressSection extends ConsumerWidget {
  const GamePlayProgressSection({
    super.key,
    required this.gameId,
    required this.name,
    required this.icon,
    this.playLevelOnly = false,
  });

  final String gameId, name;
  final Uri icon;
  final bool playLevelOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final query = (gameId: gameId, language: language);
    final provider = gamePlayProgressProvider(query);
    final progress = ref.watch(provider);
    String count(int value) => formatCount(value, languageCode: language);
    return Padding(
      padding: const EdgeInsetsDirectional.all(GameDetailsTokens.pagePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!playLevelOnly)
            AppSectionHeader(
              elementId: 'game.progress.heading',
              title: strings.gameProgressHeading,
            ),
          if (!playLevelOnly) const SizedBox(height: GameDetailsTokens.cardGap),
          progress.when(
            skipLoadingOnRefresh: false,
            skipLoadingOnReload: false,
            loading: () => Text(strings.gameProgressLoading),
            error: (error, _) => SectionError(
              elementId: 'game.progress.error',
              message: error is OfflineFailure || error is NetworkFailure
                  ? strings.gameProgressOffline
                  : strings.homeSectionError,
              retryLabel: strings.homeRetry,
              onRetry: () => ref.invalidate(provider),
            ),
            data: (data) {
              if (data == null) return Text(strings.missionEmpty);
              final next = data.nextLevel;
              final achievements = data.achievements;
              return _ProgressReveal(
                builder: (context, shown) => IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _ProgressCard(
                          elementId: playLevelOnly
                              ? 'game.missions.play-level'
                              : 'game.progress.play-level',
                          node: '23115:72757',
                          title: strings.gamePlayLevel,
                          value: data.level.title,
                          detail: next == null
                              ? strings.gameProgressMinutes(
                                  count(data.minutesPlayed),
                                )
                              : strings.gameProgressCardNext(
                                  count(data.minutesPlayed),
                                  next.title,
                                ),
                          fraction: data.levelFraction * shown,
                          glyph: AppIconId.star,
                          onPressed: () => AppSheet.show<void>(
                            context: context,
                            elementId: 'game.play-level',
                            scrim: AppSheetScrim.strong,
                            child: _PlayLevelSheet(
                              query: query,
                              name: name,
                              icon: icon,
                            ),
                          ),
                        ),
                      ),
                      if (!playLevelOnly && achievements != null) ...[
                        const SizedBox(width: GameDetailsTokens.cardGap),
                        Expanded(
                          child: _ProgressCard(
                            elementId: 'game.progress.achievements',
                            node: '23115:72767',
                            title: strings.gameProgressAchievements,
                            value:
                                '${count(achievements.earned)}/${count(achievements.total)}',
                            detail: strings.gameProgressEarned(
                              count(
                                (achievements.earned * 100 / achievements.total)
                                    .round(),
                              ),
                            ),
                            fraction:
                                achievements.earned /
                                achievements.total *
                                shown,
                            glyph: AppIconId.trophy,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.elementId,
    required this.node,
    required this.title,
    required this.value,
    required this.detail,
    required this.fraction,
    required this.glyph,
    this.onPressed,
  });

  final String elementId, node, title, value, detail;
  final double fraction;
  final AppIconId glyph;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => gamesComponentIdentity(
    context,
    elementId: elementId,
    componentId: 'games.progress-card',
    sourceNode: node,
    sourceName: 'Game progress card',
    child: GamesItemAction(
      onPressed: onPressed,
      child: GameSurface(
        radius: GamesComponentMetrics.eventRadius,
        padding: const EdgeInsetsDirectional.all(
          GameDetailsTokens.eventBodyPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ProgressRing(fraction: fraction, glyph: glyph),
            const SizedBox(height: GamesComponentMetrics.eventContentGap),
            Text(
              title,
              style: GameDetailsText.histogram.copyWith(
                fontWeight: FontWeight.w400,
                color: GameDetailsRoles.variant.resolve(context),
              ),
            ),
            Text(
              value,
              style: GameDetailsText.labelMedium.copyWith(
                color: GameDetailsRoles.emphasis.resolve(context),
              ),
            ),
            const SizedBox(height: GamesComponentMetrics.eventContentGap),
            _ProgressTrack(fraction: fraction),
            const SizedBox(height: GamesComponentMetrics.eventContentGap),
            Text(
              detail,
              style: GameDetailsText.histogram.copyWith(
                fontWeight: FontWeight.w400,
                color: GameDetailsRoles.variant.resolve(context),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _PlayLevelSheet extends ConsumerWidget {
  const _PlayLevelSheet({
    required this.query,
    required this.name,
    required this.icon,
  });

  final GamePlayProgressQuery query;
  final String name;
  final Uri icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final data = ref.watch(gamePlayProgressProvider(query)).asData?.value;
    if (data == null) return Text(strings.missionEmpty);
    String count(int value) => formatCount(value, languageCode: query.language);
    final next = data.nextLevel;
    final accent = GamesComponentPaints.bookmarkBadge.resolve(context);
    final emphasis = GameDetailsRoles.emphasis.resolve(context);
    final muted = GameDetailsRoles.variant.resolve(context);
    final body = GameDetailsRoles.body.resolve(context);
    final surface = SkinTheme.of(context)
        .valuesFor(Theme.of(context).brightness)
        .surfaceContainerHigh;
    return gamesComponentIdentity(
      context,
      elementId: 'game.play-level.content',
      componentId: 'games.play-level-content',
      sourceNode: '23115:73656',
      sourceName: 'Play Level sheet content',
      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                vertical: GameDetailsTokens.pagePadding,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  strings.gamePlayLevel,
                  style: GamesComponentText.studioTitle.copyWith(
                    color: emphasis,
                  ),
                ),
              ),
            ),
          ),
          Column(
            spacing: GameDetailsTokens.eventBodyGap,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GamesItemImage(
                    image: artwork(icon),
                    extent: PlayerProfileMetrics.sheetGameIcon,
                    radius: GameDetailsTokens.mediaPadVertical,
                  ),
                  const SizedBox(width: GameDetailsTokens.mediaPadVertical),
                  Flexible(
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      style: GameDetailsText.labelSmall.copyWith(
                        color: emphasis,
                      ),
                    ),
                  ),
                ],
              ),
              AssetAppIcon(
                AppIconId.workspacePremium_1,
                size: GameDetailsTokens.studioLogo,
                style: AppIconStyle.outline,
                color: accent,
              ),
              Text(
                count(data.minutesPlayed),
                style: PlayerProfileText.playtimeTitle.copyWith(color: accent),
              ),
              Text(
                strings.gameProgressMinutesPlayed,
                style: GamesComponentText.studioMeta.copyWith(color: muted),
              ),
              Text(
                data.level.title,
                textAlign: TextAlign.center,
                style: GamesComponentText.studioTitle.copyWith(color: emphasis),
              ),
              if (next != null)
                Text(
                  strings.gameProgressNextLevel(
                    count(next.minutes - data.minutesPlayed),
                    next.title,
                  ),
                  textAlign: TextAlign.center,
                  style: GameDetailsText.mutedLabel.copyWith(color: muted),
                ),
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  top: GameDetailsTokens.statsGap,
                ),
                child: LinearProgressIndicator(
                  key: const ValueKey('game.play-level.progress'),
                  value: data.levelFraction,
                  color: accent,
                  backgroundColor: surface,
                  minHeight: GameDetailsTokens.histogramBarHeight,
                  borderRadius: const BorderRadiusDirectional.all(
                    Radius.circular(GameDetailsTokens.eventBodyGap),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: GameDetailsTokens.pagePadding),
          DecoratedBox(
            decoration: BoxDecoration(
              color: surface,
              borderRadius: const BorderRadiusDirectional.all(
                Radius.circular(GameDetailsTokens.cardRadius),
              ),
            ),
            child: Column(
              children: [
                for (final (index, item) in data.milestones.indexed) ...[
                  if (index > 0)
                    SizedBox(
                      height: GameDetailsTokens.creatorGap,
                      child: ColoredBox(
                        color: GameDetailsRoles.card.resolve(context),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      vertical: GameDetailsTokens.statsGap,
                      horizontal: GameDetailsTokens.pagePadding,
                    ),
                    child: Row(
                      key: ValueKey(
                        gamesSlot('game.play-level', 'milestone', item.id),
                      ),
                      children: [
                        AssetAppIcon(
                          AppIconId.workspacePremium_1,
                          size: GameDetailsTokens.primaryGap,
                          style: AppIconStyle.outline,
                          color: item.id == data.level.id ? accent : body,
                        ),
                        const SizedBox(width: GameDetailsTokens.cardGap),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: GameDetailsTokens.creatorGap,
                            children: [
                              Text(
                                item.title,
                                style: GameDetailsText.labelSmall.copyWith(
                                  color: item.id == data.level.id
                                      ? emphasis
                                      : body,
                                ),
                              ),
                              Text(
                                item.id == data.level.id
                                    ? strings.gameProgressCurrent(
                                        count(data.minutesPlayed),
                                      )
                                    : item.minutes >= 60 &&
                                          item.minutes % 60 == 0
                                    ? strings.gameProgressHours(
                                        item.minutes ~/ 60,
                                      )
                                    : strings.gameProgressMinutes(
                                        count(item.minutes),
                                      ),
                                style: GamesComponentText.studioMeta.copyWith(
                                  color: item.id == data.level.id
                                      ? accent
                                      : muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: GameDetailsTokens.primaryGap),
          AppButton(
            elementId: 'game.play-level.close',
            label: strings.missionClose,
            family: AppButtonFamily.fill,
            size: AppButtonSize.medium,
            type: AppButtonType.tonal,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

class _ProgressReveal extends StatefulWidget {
  const _ProgressReveal({required this.builder});

  final Widget Function(BuildContext context, double shown) builder;

  @override
  State<_ProgressReveal> createState() => _ProgressRevealState();
}

class _ProgressRevealState extends State<_ProgressReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: Duration(
      milliseconds: GamesComponentMetrics.progressReveal.round(),
    ),
  );
  ScrollPosition? _position;
  var _played = false;
  var _frameQueued = false;

  @override
  void initState() {
    super.initState();
    _queueCheck();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = Scrollable.maybeOf(context)?.position;
    if (!identical(next, _position)) {
      _position?.removeListener(_onScroll);
      _position = next;
      _position?.addListener(_onScroll);
    }
    _queueCheck();
  }

  @override
  void dispose() {
    _position?.removeListener(_onScroll);
    _clock.dispose();
    super.dispose();
  }

  void _onScroll() => _queueCheck();

  void _queueCheck() {
    if (_played || _frameQueued || !mounted) return;
    _frameQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _frameQueued = false;
      _startIfVisible();
    });
  }

  void _startIfVisible() {
    if (_played || !mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return;
    if (Scrollable.maybeOf(context) != null) {
      final top = box.localToGlobal(Offset.zero).dy;
      final bottom = top + box.size.height;
      final height = MediaQuery.sizeOf(context).height;
      if (bottom <= 0 || top >= height) return;
    }
    _played = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _clock.value = 1;
    } else {
      _clock.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _clock,
      builder: (context, _) =>
          widget.builder(context, Curves.easeOutCubic.transform(_clock.value)),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.fraction, required this.glyph});

  final double fraction;
  final AppIconId glyph;

  @override
  Widget build(BuildContext context) {
    final colors = [
      GamesComponentPaints.progressStart.resolve(context),
      GamesComponentPaints.progressMid.resolve(context),
      GamesComponentPaints.progressEnd.resolve(context),
    ];
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: GamesComponentMetrics.progressRing,
        child: CustomPaint(
          painter: _ProgressRingPainter(
            fraction: fraction,
            colors: colors,
            track: GameDetailsRoles.histogramFill.resolve(context),
            stroke: GamesComponentMetrics.progressRingStroke,
          ),
          child: Center(
            child: AssetAppIcon(
              glyph,
              style: AppIconStyle.fill,
              size: GamesComponentMetrics.progressGlyph,
              color: colors[1],
              decorative: true,
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  const _ProgressRingPainter({
    required this.fraction,
    required this.colors,
    required this.track,
    required this.stroke,
  });

  final double fraction;
  final List<Color> colors;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - stroke) / 2;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = track,
    );
    final sweep = fraction.clamp(0, 1) * math.pi * 2;
    if (sweep == 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: -math.pi / 2,
          endAngle: math.pi * 1.5,
          colors: colors,
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_ProgressRingPainter oldDelegate) =>
      oldDelegate.fraction != fraction ||
      oldDelegate.track != track ||
      oldDelegate.stroke != stroke ||
      oldDelegate.colors != colors;
}

class _ProgressTrack extends StatelessWidget {
  const _ProgressTrack({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    final colors = [
      GamesComponentPaints.progressStart.resolve(context),
      GamesComponentPaints.progressMid.resolve(context),
      GamesComponentPaints.progressEnd.resolve(context),
    ];
    return ClipRRect(
      borderRadius: BorderRadius.circular(GamesComponentMetrics.progressTrack),
      child: SizedBox(
        height: GamesComponentMetrics.progressTrack,
        width: double.infinity,
        child: ColoredBox(
          color: GameDetailsRoles.histogramFill.resolve(context),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              widthFactor: fraction.clamp(0, 1).toDouble(),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: colors),
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
