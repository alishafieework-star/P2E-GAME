import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/formatting/numbers.dart';
import 'package:mygame_p2e/shared/tour/tour_target.dart';
import 'package:mygame_p2e/shared/widgets/collection_section.dart';
import 'package:mygame_p2e/shared/widgets/section_error.dart';
import 'package:p2e_design_system/design_system.dart';

import 'home_extras_providers.dart';
import 'widgets/home_event_banner.dart';

class HomeEventBannerSection extends ConsumerWidget {
  const HomeEventBannerSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final feed = ref.watch(homeExtrasProvider);
    final events = feed.value?.events;
    if (events == null || events.isEmpty) {
      if (!feed.hasError) return const SizedBox.shrink();
      return CollectionSection(
        elementId: 'home.events',
        header: AppSectionHeader(
          elementId: 'home.events.header',
          title: strings.homeEventsTitle,
        ),
        content: SectionError(
          elementId: 'home.events.error',
          message: strings.homeSectionError,
          retryLabel: strings.homeRetry,
          retrying: feed.isLoading,
          onRetry: () => ref.invalidate(homeExtrasProvider),
        ),
      );
    }
    return TourTarget(
      id: 'events',
      child: HomeEventBanner(
        elementId: 'home.events',
        pageLabel: (index, count) => strings.homePageLabel(
          formatCount(index, languageCode: language),
          formatCount(count, languageCode: language),
        ),
        slides: [
          for (final slide in events)
            HomeEventSlideView(
              id: slide.id,
              label: slide.id,
              displayFor: slide.displayFor,
              image: NetworkImage(slide.image.toString()),
              // A destination key is not a route. Unmapped keys stay closed.
              onOpen: slide.destination == null ? null : () {},
            ),
        ],
      ),
    );
  }
}
