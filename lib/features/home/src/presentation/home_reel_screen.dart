import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../domain/home_extras.dart';
import '../domain/home_layout.dart';
import 'home_extras_providers.dart';
import 'server_home_providers.dart';
import 'server_viewer_items.dart';
import 'widgets/home_viewer_chrome.dart';

import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';

/// Full-screen reel. A vertical drag moves one server-ordered item (D-216).
class HomeReelScreen extends ConsumerWidget {
  const HomeReelScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = Localizations.localeOf(context).languageCode;
    final reels = ref.watch(homeFeedRepositoryProvider) == null
        ? ref.watch(homeExtrasProvider).value?.reels ?? const <HomeReelItem>[]
        : [
            for (final reel in ref.watch(serverReelsProvider))
              viewerReel(reel, AppLocalizations.of(context), language),
          ];
    final initial = reels.indexWhere((reel) => reel.id == id);
    if (reels.isEmpty || initial < 0) {
      return Center(child: Text(AppLocalizations.of(context).homeItemMissing));
    }
    // The layout section's `reelViewer.seconds` moves the viewer on (D-495).
    Duration? dwell;
    if (ref.watch(homeFeedRepositoryProvider) != null) {
      for (final section
          in ref.watch(homeLayoutProvider).value?.sections ?? const []) {
        final viewAll = section.viewAll;
        if (viewAll is HomeReelViewer) {
          dwell = Duration(seconds: viewAll.seconds);
        }
      }
    }
    return _ReelPager(reels: reels, initial: initial, dwell: dwell);
  }
}

class _ReelPager extends StatefulWidget {
  const _ReelPager({required this.reels, required this.initial, this.dwell});

  final Duration? dwell;

  final List<HomeReelItem> reels;
  final int initial;

  @override
  State<_ReelPager> createState() => _ReelPagerState();
}

class _ReelPagerState extends State<_ReelPager> {
  late final PageController _pages = PageController(
    initialPage: widget.initial,
  );
  Timer? _advance;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _schedule(widget.initial);
  }

  void _schedule(int index) {
    _advance?.cancel();
    final dwell = widget.dwell;
    if (dwell == null ||
        MediaQuery.disableAnimationsOf(context) ||
        index + 1 >= widget.reels.length) {
      return;
    }
    _advance = Timer(dwell, () {
      if (mounted && _pages.hasClients) {
        _pages.animateToPage(
          index + 1,
          duration: CollectionMotion.pageDuration,
          curve: CollectionMotion.pageCurve,
        );
      }
    });
  }

  @override
  void dispose() {
    _advance?.cancel();
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final ink = HomeRoles.cardName.resolve(context);
    final muted = SkinTheme.of(context)
        .valuesFor(Theme.of(context).brightness)
        .color('On Surface/Base');
    return Material(
      type: MaterialType.transparency,
      child: ColoredBox(
        color: HomeRoles.featuredSurface.resolve(context),
        child: PageView.builder(
          scrollDirection: Axis.vertical,
          controller: _pages,
          onPageChanged: _schedule,
          itemCount: widget.reels.length,
          itemBuilder: (context, index) {
            final reel = widget.reels[index];
            return Stack(
              fit: StackFit.expand,
              children: [
                Image(
                  image: NetworkImage(reel.poster.toString()),
                  fit: BoxFit.cover,
                  semanticLabel: reel.caption,
                  errorBuilder: (_, _, _) => const SizedBox.expand(),
                ),
                const HomeViewerShade.top(
                  height: HomeTokens.viewerReelTopShade,
                  opacity: HomeTokens.viewerReelTopOpacity,
                ),
                const HomeViewerShade.bottom(
                  height: HomeTokens.viewerReelBottomShade,
                  endOpacity: HomeTokens.viewerReelBottomOpacity,
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      bottom: HomeTokens.v2PageInset,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        HomeReelHeader(
                          title: strings.homeReelsTitle,
                          backLabel: strings.shellBack,
                          moreLabel: strings.homeViewerMore,
                          onBack: () => Navigator.of(context).pop(),
                        ),
                        const Spacer(),
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(
                              end: HomeTokens.v2PageInset,
                              bottom: HomeTokens.viewerRailInfoGap,
                            ),
                            child: HomeReelRail(
                              likeLabel: strings.homeViewerLike,
                              likeCaption: reel.likeLabel,
                              commentLabel: strings.homeViewerComment,
                              commentCaption: reel.commentLabel,
                              saveLabel: strings.homeViewerSave,
                              shareLabel: strings.homeViewerShare,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: HomeTokens.v2PageInset,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  ClipRRect(
                                    borderRadius:
                                        const BorderRadiusDirectional.all(
                                          Radius.circular(
                                            HomeTokens.viewerGameRadius,
                                          ),
                                        ),
                                    child: Image(
                                      image: NetworkImage(
                                        reel.gameArtwork.toString(),
                                      ),
                                      width: HomeTokens.viewerGameIcon,
                                      height: HomeTokens.viewerGameIcon,
                                      fit: BoxFit.cover,
                                      semanticLabel: reel.gameName,
                                      errorBuilder: (_, _, _) =>
                                          const SizedBox.square(
                                            dimension:
                                                HomeTokens.viewerGameIcon,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(
                                    width: HomeTokens.viewerGameGap,
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          reel.gameName,
                                          style: HomeText.creator.copyWith(
                                            color: ink,
                                          ),
                                        ),
                                        Text(
                                          reel.studio,
                                          style: HomeText.mutedBodySmall
                                              .copyWith(color: muted),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: HomeTokens.viewerContentGap,
                              ),
                              Text(
                                reel.caption,
                                style: HomeText.rewardUnit.copyWith(color: ink),
                              ),
                              const SizedBox(
                                height: HomeTokens.viewerContentGap,
                              ),
                              AppButton(
                                elementId: 'home.reel.cta',
                                label: reel.ctaLabel,
                                family: AppButtonFamily.fill,
                                onPressed: () {},
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: HomeTokens.viewerContentGap),
                        Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: HomeTokens.v2PageInset,
                          ),
                          child: HomeViewerProgress(
                            key: const ValueKey('home.reel.progress'),
                            segments: 1,
                            played: reel.played,
                          ),
                        ),
                      ],
                    ),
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
