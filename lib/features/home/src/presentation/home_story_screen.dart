import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../domain/home_extras.dart';
import 'home_extras_providers.dart';

/// Full-screen story. Horizontal drag and side taps move through the list.
class HomeStoryScreen extends ConsumerWidget {
  const HomeStoryScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stories = ref.watch(homeExtrasProvider).value?.stories ?? const [];
    final initial = stories.indexWhere((story) => story.id == id);
    if (stories.isEmpty || initial < 0) {
      return _Missing(label: AppLocalizations.of(context).homeItemMissing);
    }
    return _StoryPager(stories: stories, initial: initial);
  }
}

class _StoryPager extends StatefulWidget {
  const _StoryPager({required this.stories, required this.initial});

  final List<HomeStory> stories;
  final int initial;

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
    final ink = HomeRoles.cardName.resolve(context);
    return ColoredBox(
      color: HomeRoles.featuredSurface.resolve(context),
      child: Stack(
        children: [
          PageView.builder(
            controller: _pages,
            itemCount: widget.stories.length,
            itemBuilder: (context, index) {
              final story = widget.stories[index];
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image(
                    image: NetworkImage(story.artwork.toString()),
                    fit: BoxFit.cover,
                    semanticLabel: story.title,
                    errorBuilder: (_, _, _) => const SizedBox.expand(),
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
                  Align(
                    alignment: AlignmentDirectional.bottomStart,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(
                        HomeTokens.v2PageInset,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            story.title,
                            style: HomeText.cardName.copyWith(color: ink),
                          ),
                          Text(
                            story.description,
                            style: HomeText.creator.copyWith(color: ink),
                          ),
                          AppButton(
                            elementId: 'home.story.cta',
                            label: story.ctaLabel,
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          Align(
            alignment: AlignmentDirectional.topStart,
            child: SafeArea(
              child: PressAction(
                onPressed: () => Navigator.of(context).pop(),
                style: const ButtonStyle(
                  padding: WidgetStatePropertyAll(EdgeInsets.zero),
                  minimumSize: WidgetStatePropertyAll(Size.zero),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Semantics(
                  button: true,
                  label: strings.shellBack,
                  child: AssetAppIcon(
                    AppIconId.arrowLeft,
                    style: AppIconStyle.fill,
                    color: ink,
                  ),
                ),
              ),
            ),
          ),
        ],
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
