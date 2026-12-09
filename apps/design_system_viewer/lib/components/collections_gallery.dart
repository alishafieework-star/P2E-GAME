import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/widgets/player_header_artwork.dart';

import '../l10n/generated/viewer_localizations.dart';

/// Provisional collection primitives. Not a product screen.
class CollectionsGallery extends StatefulWidget {
  const CollectionsGallery({super.key});

  @override
  State<CollectionsGallery> createState() => _CollectionsGalleryState();
}

class _CollectionsGalleryState extends State<CollectionsGallery> {
  int page = 0;
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = ViewerLocalizations.of(context);
    final tile = SkinTheme.of(context)
        .valuesFor(Theme.of(context).brightness)
        .color('Surface Container/High');
    return ListView(
      padding: const EdgeInsetsDirectional.all(12),
      children: [
        UiIdentityScope(
          routeName: 'gallery.collections',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(strings.appBarMission),
              Text(strings.missionHeaderNotice),
              AppBarContent(
                elementId: 'gallery.collections.mission-bar',
                configuration: MissionAppBar(
                  avatar: const AppBarAvatar(text: 'A'),
                  wallet: AppBarWallet(
                    points: '5,325',
                    unit: strings.appBarUnitSample,
                    coins: '150',
                    pointsSemanticLabel: strings.appBarPointsMeaning(
                      '5,325',
                      strings.appBarUnitSample,
                    ),
                    coinsSemanticLabel: strings.appBarCoinsMeaning('150'),
                  ),
                  profile: AppBarAction(
                    label: strings.appBarProfile,
                    onPressed: null,
                  ),
                  addCoins: AppBarAction(
                    label: strings.appBarAddCoins,
                    onPressed: () {},
                  ),
                  history: AppBarAction(
                    label: strings.missionHistoryLabel,
                    onPressed: () {},
                  ),
                  notifications: AppBarAction(
                    label: strings.missionNotificationLabel,
                    onPressed: () {},
                  ),
                  historyArtwork: const PlayerHistoryArtwork(),
                  notificationArtwork: const AssetAppIcon(
                    AppIconId.notifications,
                    style: AppIconStyle.outline,
                  ),
                ),
              ),
              AppBarContent(
                elementId: 'gallery.collections.games-bar',
                configuration: GamesAppBar(
                  avatar: const AppBarAvatar(text: 'A'),
                  wallet: AppBarWallet(
                    points: '150',
                    unit: strings.appBarUnitSample,
                    coins: '50',
                    pointsSemanticLabel: strings.appBarPointsMeaning(
                      '150',
                      strings.appBarUnitSample,
                    ),
                    coinsSemanticLabel: strings.appBarCoinsMeaning('50'),
                  ),
                  profile: AppBarAction(
                    label: strings.appBarProfile,
                    onPressed: null,
                  ),
                  addCoins: AppBarAction(
                    label: strings.appBarAddCoins,
                    onPressed: null,
                  ),
                  bookmark: AppBarAction(
                    label: strings.appBarBookmark,
                    onPressed: () {},
                  ),
                  search: AppBarAction(label: strings.search, onPressed: null),
                  searchArtwork: null,
                  bookmarkCount: '4',
                ),
              ),
              AppSearchField(
                elementId: 'gallery.collections.search',
                controller: searchController,
                hint: strings.search,
                clearLabel: strings.clearSearch,
              ),
              const SizedBox(height: 16),
              AppSectionHeader(
                elementId: 'gallery.collections.header',
                title: strings.collectionsSampleTitle,
                actionLabel: strings.collectionsSampleAction,
                onAction: () {},
              ),
              const SizedBox(height: 12),
              AppSectionHeader(
                elementId: 'gallery.collections.badged-header',
                title: strings.collectionsSampleTitle,
                badge: AppBadge(
                  elementId: 'gallery.collections.badged-header.badge',
                  size: BadgeSize.small,
                  label: strings.collectionsSampleLead,
                ),
                actionLabel: strings.collectionsSampleAction,
                actionChevron: false,
                onAction: () {},
              ),
              const SizedBox(height: 12),
              AppSectionHeader(
                elementId: 'gallery.collections.split',
                lead: strings.collectionsSampleLead,
                subject: strings.collectionsSampleSubject,
                showMark: true,
                actionLabel: strings.collectionsSampleAction,
                actionChevron: false,
                onAction: () {},
              ),
              const SizedBox(height: 16),
              AppSectionHeader(
                elementId: 'gallery.collections.shop-header',
                presentation: AppSectionHeaderPresentation.shop,
                title: strings.collectionsSampleTitle,
                actionLabel: strings.collectionsSampleAction,
                actionChevron: false,
                onAction: () {},
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 80,
                child: AppShelf(
                  elementId: 'gallery.collections.scroll-tight',
                  spacing: AppShelfSpacing.tight,
                  children: [
                    for (var index = 0; index < 4; index++)
                      SizedBox(width: 116, child: ColoredBox(color: tile)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 80,
                child: AppShelf(
                  elementId: 'gallery.collections.scroll',
                  children: [
                    for (var index = 0; index < 4; index++)
                      SizedBox(width: 120, child: ColoredBox(color: tile)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 80,
                child: AppShelf(
                  elementId: 'gallery.collections.paged',
                  layout: AppShelfLayout.paged,
                  spacing: AppShelfSpacing.relaxed,
                  pageIndex: page,
                  onPageChanged: (value) => setState(() => page = value),
                  children: [
                    for (var index = 0; index < 3; index++)
                      ColoredBox(color: tile),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: AppPageIndicator(
                  elementId: 'gallery.collections.pages',
                  count: 3,
                  index: page,
                  semanticLabel: strings.collectionsPageLabel(page + 1, 3),
                ),
              ),
              const SizedBox(height: 12),
              // Master Step Wizard 20632:203392 (D-438): stretched bars.
              AppPageIndicator(
                elementId: 'gallery.collections.step-wizard',
                count: 3,
                index: page,
                style: AppPageIndicatorStyle.stepWizard,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
