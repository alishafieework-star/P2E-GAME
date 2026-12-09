import 'widgets/player_hub_installed_game.dart';
import 'widgets/player_hub_playtime.dart';
import '../../../../shared/navigation/push_once.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/widgets/page_back_app_bar.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/navigation/app_locations.dart';
import '../../../../shared/profile/profile.dart';
import '../../../../shared/session/session.dart';
import '../../../../shared/widgets/player_avatar.dart';
import '../../../../shared/widgets/player_page_frame.dart';
import '../../../../shared/widgets/confirmation_toast.dart';
import '../domain/player_hub_model.dart';
import 'providers.dart';
import 'widgets/player_hub_widgets.dart';
import 'widgets/player_hub_achievement.dart';

import 'package:mygame_p2e/shared/tokens/generated/player_profile.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Effective HTML `screens.profile` (You). Data and order belong to the API.
class PlayerHubScreen extends ConsumerStatefulWidget {
  const PlayerHubScreen({super.key});
  @override
  ConsumerState<PlayerHubScreen> createState() => _PlayerHubScreenState();
}

class _PlayerHubScreenState extends ConsumerState<PlayerHubScreen> {
  Result<PlayerHubPage>? _result;
  bool _busy = false;
  int _stars = 0;
  bool _ratingVisible = true;
  int _generation = 0;

  bool _current(int generation, SessionScope scope, SessionStatus status) =>
      mounted &&
      generation == _generation &&
      ref.read(sessionScopeProvider) == scope &&
      ref.read(sessionControllerProvider) == status;

  void _accountChanged() {
    _generation++;
    setState(() {
      _result = null;
      _busy = false;
      _stars = 0;
      _ratingVisible = true;
    });
    if (ref.read(sessionControllerProvider) == SessionStatus.signedIn) {
      _load();
    }
  }

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_load);
  }

  Future<void> _load() async {
    if (!mounted) return;
    final generation = ++_generation;
    final scope = ref.read(sessionScopeProvider);
    final status = ref.read(sessionControllerProvider);
    final repository = ref.read(playerHubRepositoryProvider);
    final result = await repository.read();
    if (_current(generation, scope, status) &&
        identical(repository, ref.read(playerHubRepositoryProvider))) {
      setState(() => _result = result);
    }
  }

  Future<void> _review(PlayerHubItem item, int? stars) async {
    if (_busy) return;
    final generation = _generation;
    final scope = ref.read(sessionScopeProvider);
    final status = ref.read(sessionControllerProvider);
    setState(() {
      _busy = true;
      _stars = stars ?? 0;
    });
    try {
      final result = await ref
          .read(playerHubRepositoryProvider)
          .review(
            gameId: item.id,
            stars: stars,
            requestId: 'profile-review-${item.id}-${stars ?? 'skip'}',
          );
      if (!mounted || !_current(generation, scope, status)) return;
      if (result is Success<PlayerHubPage>) {
        if (!MediaQuery.disableAnimationsOf(context)) {
          if (stars == null) {
            setState(() => _ratingVisible = false);
            await Future<void>.delayed(PlayerProfileMotion.ratingFade);
          } else {
            await Future<void>.delayed(PlayerProfileMotion.ratingHold);
          }
        }
        if (!_current(generation, scope, status)) return;
        setState(() => _result = result);
      } else {
        _failed();
      }
    } finally {
      if (_current(generation, scope, status)) setState(() => _busy = false);
    }
  }

  void _failed() => ConfirmationToast.show(
    context,
    message: AppLocalizations.of(context).profileRequestFailed,
    onDismiss: () {},
  );
  Future<void> _play(String id) async {
    if (_busy) return;
    final generation = _generation;
    final scope = ref.read(sessionScopeProvider);
    final status = ref.read(sessionControllerProvider);
    setState(() => _busy = true);
    try {
      await ref.read(playerHubLaunchProvider)(id);
    } on AppFailure {
      if (_current(generation, scope, status)) _failed();
    } on Exception {
      if (_current(generation, scope, status)) _failed();
    } finally {
      if (_current(generation, scope, status)) setState(() => _busy = false);
    }
  }

  void _open(String id) =>
      pushOnce(context, AppLocations.gameOn(AppLocations.missionGames, id));
  Future<void> _levels(PlayerHubPage page) => AppSheet.show<void>(
    context: context,
    elementId: 'profile.playtime',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (page.playtimeGame != null)
          PlayerHubPlaytimeHeading(item: _tile(page.playtimeGame!)),
        if (page.levels.isNotEmpty)
          PlayerHubPlaytimeHero(item: _tile(page.levels.first)),
        for (final (index, level) in page.levels.indexed)
          PlayerHubLevelRow(
            item: _tile(level),
            current: index == 0,
            last: index == page.levels.length - 1,
          ),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) {
    ref.listen(sessionScopeProvider, (_, _) => _accountChanged());
    ref.listen(sessionControllerProvider, (_, _) => _accountChanged());
    final strings = AppLocalizations.of(context);
    final result = _result;
    final router = GoRouter.maybeOf(context);
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final muted = roles.color('On Surface/Base');
    final profile = ref.watch(profileProvider);
    final avatar =
        (profile.isLoading || profile.hasError
            ? null
            : profile.value?.avatar) ??
        const PlayerAvatarSelection.initial();
    return PlayerPageFrame(
      elementId: 'profile.page',
      child: Align(
        alignment: AlignmentDirectional.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: SizeClass.of(context) == SizeClass.compact
                ? double.infinity
                : AdaptiveTokens.contentMaxWidth,
          ),
          child: Column(
            children: [
              // Master App Bar Page=Back 18618:13169 (D-409); its own 16px
              // inline padding replaces the former page inset.
              PageBarMotion(
                child: PageBackAppBar(
                  elementId: 'profile.app-bar',
                  configuration: BackAppBar(
                    back: AppBarAction(
                      label: strings.shellBack,
                      onPressed: () {
                        if (router?.canPop() ?? false) {
                          router!.pop();
                        } else {
                          router?.go(AppLocations.missions);
                        }
                      },
                    ),
                    help: AppBarAction(
                      label: strings.accountMenuHelp,
                      onPressed: router == null
                          ? null
                          : () => pushOnce<void>(
                              context,
                              AppLocations.accountDestination('help'),
                            ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: PageBodyMotion(
                  child: switch (result) {
                    null => const Center(child: CircularProgressIndicator()),
                    Failure() => Center(
                      child: AppButton(
                        elementId: 'profile.retry',
                        label: strings.shopRetry,
                        onPressed: _load,
                      ),
                    ),
                    Success(:final value) => ListView.builder(
                      key: const PageStorageKey('profile.you'),
                      padding: const EdgeInsetsDirectional.all(
                        PlayerProfileMetrics.inset,
                      ),
                      itemCount: value.sections.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return Padding(
                            padding: const EdgeInsetsDirectional.only(
                              top: PlayerProfileMetrics.smallGap,
                              bottom: PlayerProfileMetrics.gap,
                            ),
                            child: Column(
                              children: [
                                PlayerAvatar(
                                  letter: value.username.characters.isEmpty
                                      ? ''
                                      : value.username.characters.first,
                                  theme: avatar.theme,
                                  character:
                                      avatar.mode == PlayerAvatarMode.character
                                      ? avatar.character
                                      : null,
                                  size: PlayerAvatarSize.profile,
                                ),
                                const SizedBox(
                                  height: PlayerProfileMetrics.smallGap,
                                ),
                                Text(
                                  '@${value.username}',
                                  // PHYSICAL: the handle keeps its @ prefix in RTL.
                                  textDirection: TextDirection.ltr,
                                  style: PlayerProfileText.heading,
                                ),
                                Text(
                                  value.memberSince,
                                  style: PlayerProfileText.caption.copyWith(
                                    color: SkinTheme.of(context)
                                        .valuesFor(Theme.of(context).brightness)
                                        .color('On Surface/Variant'),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                        final section = value.sections[index - 1];
                        return Padding(
                          padding: const EdgeInsetsDirectional.only(
                            bottom: PlayerProfileMetrics.sectionGap,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (section.title.isNotEmpty)
                                Padding(
                                  padding:
                                      const EdgeInsetsDirectional.symmetric(
                                        horizontal: PlayerProfileMetrics.gap,
                                      ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        section.title,
                                        style: PlayerProfileText.heading,
                                      ),
                                      if (section.subtitle.isNotEmpty)
                                        Text(
                                          section.subtitle,
                                          style: ShopText.body.copyWith(
                                            color: muted,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              if (section.title.isNotEmpty)
                                const SizedBox(
                                  height: PlayerProfileMetrics.gap,
                                ),
                              AnimatedSwitcher(
                                duration:
                                    MediaQuery.disableAnimationsOf(context)
                                    ? Duration.zero
                                    : PlayerProfileMotion.ratingFade,
                                child: AnimatedOpacity(
                                  key: ValueKey(section.kind),
                                  opacity:
                                      section.kind == PlayerHubKind.rating &&
                                          !_ratingVisible
                                      ? 0
                                      : 1,
                                  duration:
                                      MediaQuery.disableAnimationsOf(context)
                                      ? Duration.zero
                                      : PlayerProfileMotion.ratingFade,
                                  child: _section(value, section),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section(PlayerHubPage page, PlayerHubSection section) {
    final strings = AppLocalizations.of(context);
    final muted = SkinTheme.of(context)
        .valuesFor(Theme.of(context).brightness)
        .color('On Surface/Base');
    final items = section.items;
    if (items.isEmpty) return const SizedBox.shrink();
    switch (section.kind) {
      case PlayerHubKind.stats:
        return Row(
          children: [
            for (final (index, item) in items.indexed) ...[
              if (index > 0)
                const SizedBox(width: PlayerProfileMetrics.columnGap),
              Expanded(
                child: PlayerHubTapSurface(
                  onPressed: item.id == 'level' ? () => _levels(page) : null,
                  child: PlayerHubBox(
                    appearance: PlayerHubBoxAppearance.stats,
                    child: Row(
                      children: [
                        PlayerHubStatArtwork(
                          kind: item.id == 'level'
                              ? PlayerHubStatKind.level
                              : PlayerHubStatKind.coins,
                        ),
                        const SizedBox(width: PlayerProfileMetrics.gap),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: PlayerProfileText.caption.copyWith(
                                  color: muted,
                                ),
                              ),
                              Text(
                                item.value,
                                style: PlayerProfileText.heading,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      case PlayerHubKind.recent:
        return Column(
          children: [
            PlayerHubGame(
              item: _tile(items.first),
              actionLabel: strings.profileContinue,
              onOpen: () => _open(items.first.id),
              onPlay: _busy ? null : () => _play(items.first.id),
            ),
            const SizedBox(height: PlayerProfileMetrics.gap),
            if (page.levels.isNotEmpty)
              PlayerHubPlaytime(
                item: _tile(page.levels.first),
                onPressed: () => _levels(page),
              ),
          ],
        );
      case PlayerHubKind.achievements:
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (index, item) in items.indexed) ...[
                if (index > 0) const SizedBox(width: PlayerProfileMetrics.gap),
                PlayerHubAchievement(item: _tile(item)),
              ],
            ],
          ),
        );
      case PlayerHubKind.community:
        return PlayerHubBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(items.first.title, style: ShopText.sheet),
              Text(items.first.subtitle, style: ShopText.body),
              const SizedBox(height: PlayerProfileMetrics.smallGap),
              AppButton(
                elementId: 'profile.community.write',
                label: strings.profileWritePost,
                onPressed: null,
              ),
            ],
          ),
        );
      case PlayerHubKind.moreGames:
        return LayoutBuilder(
          builder: (context, constraints) => Wrap(
            spacing: PlayerProfileMetrics.columnGap,
            runSpacing: PlayerProfileMetrics.gap,
            children: [
              for (final item in items)
                SizedBox(
                  width:
                      (constraints.maxWidth - PlayerProfileMetrics.columnGap) /
                      2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PlayerHubTapSurface(
                        onPressed: () => _open(item.id),
                        child: PlayerHubBox(
                          appearance: PlayerHubBoxAppearance.game,
                          child: Column(
                            spacing: PlayerProfileMetrics.achievementGap,
                            children: [
                              if (item.icon != null)
                                PlayerHubArtwork(
                                  image: item.icon!,
                                  size: PlayerProfileMetrics.gameIcon,
                                  radius: PlayerProfileMetrics.inset,
                                ),
                              Text(item.title, style: ShopText.title),
                              Text(
                                item.caption,
                                textAlign: TextAlign.center,
                                style: ShopText.caption.copyWith(color: muted),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: PlayerProfileMetrics.columnGap),
                      PlayerHubPillAction(
                        label: strings.profilePlay,
                        onPressed: _busy ? null : () => _play(item.id),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      case PlayerHubKind.rating:
        final item = items.first;
        return PlayerHubBox(
          key: const ValueKey('profile.review.section'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: PlayerProfileMetrics.reviewGap,
            children: [
              Row(
                children: [
                  if (item.icon != null)
                    PlayerHubArtwork(
                      image: item.icon!,
                      size: PlayerProfileMetrics.ratingIcon,
                      radius: PlayerProfileMetrics.reviewImageRadius,
                    ),
                  const SizedBox(width: PlayerProfileMetrics.statsPadding),
                  Expanded(child: Text(item.title, style: ShopText.sheet)),
                  PlayerHubReviewLink(
                    elementId: 'profile.review.skip',
                    label: strings.profileSkip,
                    onPressed: _busy ? null : () => _review(item, null),
                  ),
                ],
              ),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                children: [
                  for (var stars = 1; stars <= 5; stars++)
                    PlayerHubRatingStar(
                      label: strings.profileStars(stars),
                      selected: stars <= _stars,
                      checked: stars == _stars,
                      onPressed: _busy ? null : () => _review(item, stars),
                    ),
                ],
              ),
              Text.rich(
                TextSpan(
                  text: item.subtitle.isEmpty ? null : '${item.subtitle} ',
                  children: [
                    WidgetSpan(
                      alignment: PlaceholderAlignment.baseline,
                      baseline: TextBaseline.alphabetic,
                      child: PlayerHubReviewLink(
                        elementId: 'profile.review.legal',
                        label: strings.profileLearnMore,
                        inline: true,
                        onPressed: () => pushOnce(context, '/legal/privacy'),
                      ),
                    ),
                  ],
                ),
                style: PlayerProfileText.reviewLink.copyWith(
                  fontWeight: FontWeight.w500,
                  color: muted,
                ),
              ),
            ],
          ),
        );
      case PlayerHubKind.reviewAccepted:
        return PlayerHubBox(
          child: Column(
            children: [
              const PlayerHubReviewMark(),
              Text(items.first.title, style: ShopText.title),
              Text(items.first.subtitle, style: ShopText.body),
            ],
          ),
        );
      case PlayerHubKind.installed:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PlayerHubInstalledGame(
              item: _tile(items.first),
              openLabel: strings.accountReferenceOpen,
              onOpen: _busy ? null : () => _play(items.first.id),
            ),
            const SizedBox(height: PlayerProfileMetrics.gap),
            if (items.first.screenshots.isNotEmpty)
              PlayerHubGallery(images: items.first.screenshots)
            else if (items.first.cover != null)
              Image.network(
                items.first.cover.toString(),
                height: PlayerProfileMetrics.coverHeight,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
          ],
        );
    }
  }
}

PlayerHubTileData _tile(PlayerHubItem item) => PlayerHubTileData(
  id: item.id,
  title: item.title,
  subtitle: item.subtitle,
  caption: item.caption,
  value: item.value,
  progress: item.progress,
  icon: item.icon,
  cover: item.cover,
  nextLabel: item.nextLabel,
  nextValue: item.nextValue,
  progressLabel: item.progressLabel,
  actionCaption: item.actionCaption,
  badge: PlayerHubBadgeArt.values.byName(item.badge.name),
  rarity: PlayerHubBadgeRarity.values.byName(item.rarity.name),
  rank: item.rank,
  screenshots: item.screenshots,
);
