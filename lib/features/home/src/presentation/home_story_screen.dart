import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/core/time/clock.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../domain/home_extras.dart';
import 'home_extras_providers.dart';
import 'server_home_providers.dart';
import 'server_viewer_items.dart';
import 'widgets/home_viewer_chrome.dart';

import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';

/// Full-screen story. Horizontal drag and side taps move through the list.
class HomeStoryScreen extends ConsumerWidget {
  const HomeStoryScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final server = ref.watch(homeFeedRepositoryProvider) != null;
    final stories = server
        ? viewerStories(
            ref.watch(serverStoryGroupsProvider),
            AppLocalizations.of(context),
            Localizations.localeOf(context).languageCode,
            ref.watch(clockProvider).now(),
          )
        : ref.watch(homeExtrasProvider).value?.stories ?? const [];
    final initial = stories.indexWhere((story) => story.id == id);
    if (stories.isEmpty || initial < 0) {
      return _Missing(label: AppLocalizations.of(context).homeItemMissing);
    }
    return _StoryPager(
      stories: stories,
      initial: initial,
      onShown: server
          ? (story) {
              final id = story.serverId;
              if (id != null) {
                ref.read(homeFeedRepositoryProvider)?.storyOpened(id);
              }
            }
          : null,
    );
  }
}

class _StoryPager extends StatefulWidget {
  const _StoryPager({
    required this.stories,
    required this.initial,
    this.onShown,
  });

  final List<HomeStory> stories;
  final int initial;
  final ValueChanged<HomeStory>? onShown;

  @override
  State<_StoryPager> createState() => _StoryPagerState();
}

class _StoryPagerState extends State<_StoryPager> {
  late final PageController _pages = PageController(
    initialPage: widget.initial,
  );

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _move(int delta) {
    final current = (_pages.page ?? widget.initial.toDouble()).round();
    final next = current + delta;
    if (next < 0 || next >= widget.stories.length) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(next);
      return;
    }
    _pages.animateToPage(
      next,
      duration: CollectionMotion.pageDuration,
      curve: CollectionMotion.pageCurve,
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Material(
      type: MaterialType.transparency,
      child: ColoredBox(
        color: HomeRoles.featuredSurface.resolve(context),
        child: PageView.builder(
          controller: _pages,
          itemCount: widget.stories.length,
          itemBuilder: (context, index) {
            final story = widget.stories[index];
            final ink = HomeRoles.cardName.resolve(context);
            final live = story.liveLabel;
            return Stack(
              fit: StackFit.expand,
              children: [
                Image(
                  image: NetworkImage(story.artwork.toString()),
                  fit: BoxFit.cover,
                  semanticLabel: story.title,
                  errorBuilder: (_, _, _) => const SizedBox.expand(),
                ),
                const HomeViewerShade.top(
                  height: HomeTokens.viewerStoryTopShade,
                  opacity: HomeTokens.viewerStoryTopOpacity,
                ),
                const HomeViewerShade.bottom(
                  height: HomeTokens.viewerStoryBottomShade,
                  endOpacity: HomeTokens.viewerStoryBottomOpacity,
                  mid: HomeTokens.viewerStoryBottomMid,
                  midOpacity: HomeTokens.viewerStoryBottomMidOpacity,
                ),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: () => _move(-1),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: () => _move(1),
                      ),
                    ),
                  ],
                ),
                SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HomeStoryProgress(
                        segments: story.ringSegments,
                        current: story.segment,
                      ),
                      const SizedBox(height: HomeTokens.viewerStoryHeaderGap),
                      HomeStoryHeader(
                        name: story.title,
                        meta: '${story.publisher} · ${story.timeLabel}',
                        artwork: NetworkImage(story.artwork.toString()),
                        shareLabel: strings.homeViewerShare,
                        closeLabel: strings.homeViewerClose,
                        onClose: () => Navigator.of(context).pop(),
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: HomeTokens.v2PageInset,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (live != null)
                              _LiveTag(live: live, meta: story.meta),
                            if (live != null)
                              const SizedBox(
                                height: HomeTokens.viewerContentGap,
                              ),
                            Text(
                              story.headline ?? story.title,
                              style: HomeText.headlineMedium.copyWith(
                                color: ink,
                              ),
                            ),
                            const SizedBox(height: HomeTokens.viewerContentGap),
                            Text(
                              story.description,
                              style: HomeText.rewardUnit.copyWith(color: ink),
                            ),
                            const SizedBox(height: HomeTokens.viewerContentGap),
                            const SizedBox(
                              height: HomeTokens.viewerCtaSpacer,
                              width: HomeTokens.viewerContentGap,
                            ),
                            const SizedBox(height: HomeTokens.viewerContentGap),
                            AppButton(
                              elementId: 'home.story.cta',
                              label: story.ctaLabel,
                              family: AppButtonFamily.fill,
                              onPressed: () {},
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _LiveTag extends StatelessWidget {
  const _LiveTag({required this.live, required this.meta});

  final String live;
  final String meta;

  @override
  Widget build(BuildContext context) {
    final ink = HomeRoles.cardName.resolve(context);
    final rose = SkinTheme.of(context)
        .valuesFor(Theme.of(context).brightness)
        .color('Rose/500');
    return DecoratedBox(
      decoration: BoxDecoration(
        color: rose,
        borderRadius: const BorderRadiusDirectional.all(
          Radius.circular(HomeTokens.viewerTagRadius),
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: HomeTokens.viewerTagPadH,
          vertical: HomeTokens.viewerTagPadV,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(live, style: HomeText.countdownLabel.copyWith(color: ink)),
            const SizedBox(width: HomeTokens.viewerTagGap),
            Text(meta, style: HomeText.bodySmall.copyWith(color: ink)),
          ],
        ),
      ),
    );
  }
}

class _Missing extends StatelessWidget {
  const _Missing({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Center(child: Text(label));
}
