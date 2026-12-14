import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/navigation/app_locations.dart';
import 'package:mygame_p2e/shared/navigation/push_once.dart';
import 'package:mygame_p2e/shared/tour/tour_target.dart';
import 'package:mygame_p2e/shared/widgets/collection_section.dart';
import 'package:mygame_p2e/shared/widgets/reel_card.dart';
import 'package:mygame_p2e/shared/widgets/section_error.dart';
import 'package:p2e_design_system/design_system.dart';

import 'home_extras_providers.dart';

class HomeReelsSection extends ConsumerWidget {
  const HomeReelsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final feed = ref.watch(homeExtrasProvider);
    final reels = feed.value?.reels;
    final header = AppSectionHeader(
      elementId: 'home.reels.header',
      title: strings.homeReelsTitle,
      actionLabel: strings.homeViewAll,
      actionChevron: false,
      onAction: () {},
    );
    if (reels == null || reels.isEmpty) {
      if (!feed.hasError) return const SizedBox.shrink();
      return CollectionSection(
        elementId: 'home.reels',
        header: header,
        content: SectionError(
          elementId: 'home.reels.error',
          message: strings.homeSectionError,
          retryLabel: strings.homeRetry,
          retrying: feed.isLoading,
          onRetry: () => ref.invalidate(homeExtrasProvider),
        ),
      );
    }
    return TourTarget(
      id: 'reels',
      child: CollectionSection(
        elementId: 'home.reels',
        header: header,
        content: AppShelf(
          elementId: 'home.reels.shelf',
          layout: AppShelfLayout.scroll,
          children: [
            for (final reel in reels)
              ReelCard(
                key: ValueKey(reel.id),
                elementId: 'home.reels.${reel.id}',
                caption: reel.caption,
                viewCount: reel.viewLabel,
                gameName: reel.gameName,
                poster: NetworkImage(reel.poster.toString()),
                gameIcon: switch (reel.gameArtwork) {
                  final icon? => NetworkImage(icon.toString()),
                  null => null,
                },
                onPressed: () =>
                    pushOnce<void>(context, AppLocations.homeReel(reel.id)),
              ),
          ],
        ),
      ),
    );
  }
}
