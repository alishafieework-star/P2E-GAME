import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/tour/tour_target.dart';
import 'package:mygame_p2e/shared/widgets/collection_section.dart';
import 'package:mygame_p2e/shared/widgets/section_error.dart';
import 'package:p2e_design_system/design_system.dart';

import 'home_extras_providers.dart';

import 'package:mygame_p2e/shared/widgets/sponsored_game_card.dart';

import 'widgets/home_why_ad_sheet.dart';

class HomeDiscoverSection extends ConsumerWidget {
  const HomeDiscoverSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final feed = ref.watch(homeExtrasProvider);
    final games = feed.value?.sponsored;
    final header = AppSectionHeader(
      elementId: 'home.discover.header',
      title: strings.homeDiscoverTitle,
      badge: AppBadge(
        elementId: 'home.discover.ad',
        label: strings.homeAdBadge,
        size: BadgeSize.small,
      ),
      actionLabel: strings.homeWhyThisAd,
      actionChevron: false,
      onAction: () => _why(context, ref),
    );
    if (games == null || games.isEmpty) {
      if (!feed.hasError) return const SizedBox.shrink();
      return CollectionSection(
        elementId: 'home.discover',
        header: header,
        content: SectionError(
          elementId: 'home.discover.error',
          message: strings.homeSectionError,
          retryLabel: strings.homeRetry,
          retrying: feed.isLoading,
          onRetry: () => ref.invalidate(homeExtrasProvider),
        ),
      );
    }
    return TourTarget(
      id: 'sponsored',
      child: CollectionSection(
        elementId: 'home.discover',
        header: header,
        content: AppShelf(
          elementId: 'home.discover.shelf',
          layout: AppShelfLayout.scroll,
          children: [
            for (final game in games)
              SponsoredGameCard(
                elementId: 'home.discover.${game.id}',
                title: game.title,
                publisher: game.publisher,
                rating: game.ratingLabel,
                adLabel: strings.homeSponsoredBadge,
                image: NetworkImage(game.artwork.toString()),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _why(BuildContext context, WidgetRef ref) async {
    final copy = whyAdForAccount(ref);
    if (copy == null || !context.mounted) return;
    final strings = AppLocalizations.of(context);
    await AppSheet.show<void>(
      context: context,
      elementId: 'home.why-ad',
      child: HomeWhyAdSheet(
        title: copy.title,
        paragraphs: copy.paragraphs,
        confirmLabel: strings.tourGotIt,
        onConfirm: () => Navigator.of(context).pop(),
      ),
    );
  }
}
