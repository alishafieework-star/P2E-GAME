import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/navigation/app_locations.dart';
import 'package:mygame_p2e/shared/navigation/push_once.dart';
import 'package:mygame_p2e/shared/tour/tour_target.dart';
import 'package:mygame_p2e/shared/widgets/collection_section.dart';
import 'package:mygame_p2e/shared/widgets/section_error.dart';
import 'package:p2e_design_system/design_system.dart';

import 'home_extras_providers.dart';
import 'widgets/home_story_tile.dart';

import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';

class HomeStoriesSection extends ConsumerWidget {
  const HomeStoriesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(homeExtrasProvider);
    final stories = feed.value?.stories;
    if (stories == null || stories.isEmpty) {
      if (!feed.hasError) return const SizedBox.shrink();
      return _failed(context, ref);
    }
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return TourTarget(
      id: 'stories',
      child: SizedBox(
        key: const ValueKey('home.stories'),
        height: HomeTokens.v2StorySectionHeight * scale,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: HomeTokens.v2PageInset,
            vertical: HomeTokens.v2PageInset,
          ),
          itemCount: stories.length,
          separatorBuilder: (_, _) =>
              const SizedBox(width: HomeTokens.v2StoryGap),
          itemBuilder: (context, index) {
            final story = stories[index];
            return HomeStoryTile(
              elementId: 'home.stories.${story.id}',
              title: story.title,
              artwork: NetworkImage(story.artwork.toString()),
              ringSegments: story.ringSegments,
              liveLabel: story.liveLabel,
              onPressed: () =>
                  pushOnce<void>(context, AppLocations.homeStory(story.id)),
            );
          },
        ),
      ),
    );
  }

  Widget _failed(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    return CollectionSection(
      elementId: 'home.stories',
      header: AppSectionHeader(
        elementId: 'home.stories.header',
        title: strings.homeStoriesTitle,
      ),
      content: SectionError(
        elementId: 'home.stories.error',
        message: strings.homeSectionError,
        retryLabel: strings.homeRetry,
        retrying: ref.watch(homeExtrasProvider).isLoading,
        onRetry: () => ref.invalidate(homeExtrasProvider),
      ),
    );
  }
}
