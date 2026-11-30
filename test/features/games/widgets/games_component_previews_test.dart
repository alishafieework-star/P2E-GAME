import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/games/src/presentation/details/widgets/studio_card.dart';
import 'package:mygame_p2e/features/games/src/presentation/widgets/coming_soon_card.dart';
import 'package:mygame_p2e/features/games/src/presentation/widgets/download_game_row.dart';
import 'package:mygame_p2e/features/games/src/presentation/widgets/download_preference_row.dart';
import 'package:mygame_p2e/features/games/src/presentation/widgets/follower_perk.dart';
import 'package:mygame_p2e/features/games/src/presentation/widgets/game_action_row.dart';
import 'package:mygame_p2e/features/games/src/presentation/widgets/games_item_parts.dart';
import 'package:mygame_p2e/features/games/src/presentation/widgets/games_filter_options.dart';
import 'package:mygame_p2e/features/games/src/presentation/widgets/games_page_intro.dart';
import 'package:mygame_p2e/features/games/src/presentation/widgets/reel_action_rail.dart';
import 'package:mygame_p2e/features/games/src/presentation/widgets/reel_game_overlay.dart';
import 'package:mygame_p2e/features/games/src/presentation/widgets/reel_tile.dart';
import 'package:mygame_p2e/features/games/src/presentation/widgets/search_category_tile.dart';
import 'package:mygame_p2e/features/games/src/presentation/widgets/search_suggestion_row.dart';
import 'package:mygame_p2e/features/games/src/presentation/widgets/sponsored_game_card.dart';
import 'package:mygame_p2e/features/games/src/presentation/widgets/studio_event_card.dart';
import 'package:mygame_p2e/features/games/src/presentation/widgets/studio_hero.dart';
import 'package:mygame_p2e/features/games/src/presentation/widgets/studio_news_row.dart';
import 'package:mygame_p2e/features/games/src/presentation/widgets/studio_search_result_row.dart';
import 'package:p2e_design_system/design_system.dart';

const _artwork = AssetImage('assets/images/auth/entry_illustration.png');
const _icon = AssetAppIcon(AppIconId.star);
const _secondaryAction = ReelRailAction(semanticLabel: 'Action', icon: _icon);

class _FailedArtwork extends ImageProvider<_FailedArtwork> {
  const _FailedArtwork();

  @override
  Future<_FailedArtwork> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    _FailedArtwork key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(
    Future<ImageInfo>.error(StateError('Media connection unavailable')),
  );
}

Widget _host(
  Widget child, {
  required Brightness brightness,
  required TextDirection direction,
  required double scale,
  required double width,
}) => MaterialApp(
  theme: AppThemeFactory.build(brightness: brightness, skin: productSkin),
  home: Directionality(
    textDirection: direction,
    child: UiIdentityScope(
      routeName: 'test.games.widgets',
      child: MediaQuery(
        data: MediaQueryData(
          size: Size(width, 870),
          textScaler: TextScaler.linear(scale),
        ),
        child: Scaffold(
          body: Align(
            alignment: AlignmentDirectional.topCenter,
            child: SizedBox(
              width: width,
              child: ListView(children: [child]),
            ),
          ),
        ),
      ),
    ),
  ),
);

Iterable<Widget> _samples() sync* {
  yield DownloadPreferenceRow(
    elementId: 'test.downloads.auto-update',
    label: 'Auto-update on Wi-Fi',
    description:
        'Updates download only on Wi-Fi, so they never use your mobile data.',
    value: false,
    onChanged: (_) {},
  );
  yield DownloadGameRow(
    elementId: 'test.downloads.active',
    state: DownloadGameRowState.downloading,
    image: _artwork,
    title: 'Game with a long name',
    detail: 'Downloading',
    transferProgress: (value: .33, label: '33%'),
    transferActions: (
      paused: false,
      toggleLabel: 'Pause download',
      onToggle: () {},
      cancelLabel: 'Cancel download',
      onCancel: () {},
    ),
  );
  yield const SponsoredGameCard(
    elementId: 'test.sponsored',
    image: _artwork,
    title: 'Game name',
    detail: 'Creator and rating',
    detailContent: GamesRatingMetadata(category: 'Chess.com', rating: '4.9'),
    adLabel: 'AD',
  );
  for (final presentation in GameActionRowPresentation.values) {
    final book = presentation == GameActionRowPresentation.bookmark;
    final search = presentation == GameActionRowPresentation.searchResult;
    final playIcon = presentation == GameActionRowPresentation.playIcon;
    yield GameActionRow(
      elementId: 'test.game-row',
      presentation: presentation,
      image: _artwork,
      title: 'Game name',
      detail: 'Game details',
      metadata: presentation == GameActionRowPresentation.chart
          ? const GamesRatingMetadata(
              category: 'Board',
              rating: '4.9',
              accessLabel: 'Instant',
            )
          : null,
      actionLabel: search || playIcon ? null : 'Play',
      bookmarkLabel: book ? 'Bookmark' : null,
      adLabel: search ? 'AD' : null,
    );
  }
  yield const SearchSuggestionRow(
    elementId: 'test.suggestion',
    rank: '1',
    title: 'Query',
    icon: _icon,
  );
  yield const SearchCategoryTile(
    elementId: 'test.category',
    title: 'Category',
    countLabel: '4 games',
    icon: _icon,
  );
  yield const StudioSearchResultRow(
    elementId: 'test.studio-result',
    logo: _artwork,
    name: 'Studio',
    summary: 'Studio summary',
    verificationMark: _icon,
  );
  for (final presentation in GamesPageIntroPresentation.values) {
    yield GamesPageIntro(
      elementId: 'test.intro',
      presentation: presentation,
      title: 'Title',
      description: 'Description',
    );
  }
  for (final following in [false, true]) {
    yield StudioHero(
      elementId: 'test.studio-hero',
      logo: _artwork,
      name: 'Studio',
      tagline: 'Tagline',
      stats: const [StudioStat(label: 'Games', value: '5')],
      isFollowing: following,
      followLabel: following ? 'Following' : 'Follow',
      notifyLabel: 'Notify',
    );
  }
  for (final state in FollowerPerkState.values) {
    yield FollowerPerk(
      elementId: 'test.perk',
      state: state,
      title: 'Perk',
      description: 'Description',
      icon: _icon,
      followLabel: 'Follow',
    );
  }
  yield const StudioEventCard(
    elementId: 'test.event',
    artwork: _artwork,
    title: 'Event',
    countdown: 'Soon',
    gameIcon: _artwork,
    gameName: 'Game',
    rewardAmount: '10',
    rewardUnit: 'pts',
    actionLabel: 'Join',
  );
  yield const StudioNewsRow(
    elementId: 'test.news',
    thumbnail: _artwork,
    title: 'News',
    timeLabel: 'Today',
    tag: 'Update',
  );
  yield const ComingSoonCard(
    elementId: 'test.coming-soon',
    artwork: _artwork,
    title: 'Game',
    dateLabel: 'Soon',
    rewardAmount: '10',
    rewardUnit: 'pts',
    actionLabel: 'Register',
  );
  yield const Align(
    alignment: AlignmentDirectional.centerStart,
    child: ReelTile(
      elementId: 'test.reel-tile',
      poster: _artwork,
      gameIcon: _artwork,
      gameName: 'Game',
      caption: 'Highlight from the game',
      title: 'A highlight with a long game title',
      viewCount: '24',
    ),
  );
  yield const ReelActionRail(
    elementId: 'test.reel-actions',
    like: _secondaryAction,
    comment: _secondaryAction,
    save: ReelRailAction(semanticLabel: 'Save', icon: _icon, caption: 'Save'),
    share: _secondaryAction,
    isSaved: true,
  );
  yield const ReelGameOverlay(
    elementId: 'test.reel-overlay',
    gameIcon: _artwork,
    gameName: 'Game',
    creator: 'Creator',
    caption: 'Highlight from the game',
    actionLabel: 'Play',
  );
  for (final presentation in StudioCardPresentation.values) {
    final sponsored = presentation == StudioCardPresentation.sponsored;
    final iconRow = presentation == StudioCardPresentation.iconRow;
    final labeledRow = presentation == StudioCardPresentation.labeledRow;
    yield StudioCard(
      elementId: 'test.studio-card',
      cover: _artwork,
      logo: _artwork,
      name: 'Studio',
      tagline: 'Tagline',
      games: [
        if (iconRow || labeledRow)
          for (final name in ['Game One', 'Game Two', 'Long game preview name'])
            StudioCard.gamePreview(
              name: name,
              image: _artwork,
              showName: labeledRow,
            )
        else
          const SizedBox(width: 48, height: 48),
      ],
      presentation: presentation,
      actionLabel: sponsored ? null : 'View',
      sponsorLabel: sponsored ? 'AD' : null,
    );
  }
}

void main() {
  testWidgets('Games wrapped filters keep non-dismissible chips intrinsic', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      for (final direction in TextDirection.values) {
        for (final scale in [1.0, 2.0]) {
          var selected = -1;
          await tester.pumpWidget(
            _host(
              gamesFilterOptions(
                id: 'test.recent',
                labels: const ['Chess', 'Clash Royale'],
                selected: -1,
                onSelect: (index) => selected = index,
                wrap: true,
              ),
              brightness: brightness,
              direction: direction,
              scale: scale,
              width: 402,
            ),
          );
          await tester.pumpAndSettle();
          final chess = find.widgetWithText(AppFilterChip, 'Chess');
          final clash = find.widgetWithText(AppFilterChip, 'Clash Royale');
          if (scale == 1) {
            expect(tester.getRect(chess).top, tester.getRect(clash).top);
            expect(tester.getSize(chess).width, lessThan(200));
          }
          await tester.tap(chess);
          expect(selected, 0);
          expect(tester.takeException(), isNull);
        }
      }
    }
  });

  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      testWidgets(
        'Studio media failure preserves layout and action ($brightness $direction)',
        (tester) async {
          var actions = 0;
          await tester.pumpWidget(
            _host(
              StudioCard(
                elementId: 'test.failed-studio',
                cover: const _FailedArtwork(),
                logo: const _FailedArtwork(),
                games: const [],
                name: 'Supercell',
                tagline: 'Mobile Game Development Company',
                actionLabel: 'See All Supercell Games',
                onAction: () => actions++,
              ),
              brightness: brightness,
              direction: direction,
              scale: 2,
              width: 320,
            ),
          );
          final before = tester.getSize(find.byType(StudioCard));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.byType(ErrorWidget), findsNothing);
          expect(tester.getSize(find.byType(StudioCard)), before);
          await tester.tap(find.text('See All Supercell Games'));
          expect(actions, 1);
        },
      );
    }
  }

  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      testWidgets(
        'Games widget previews at ${brightness.name} ${direction.name}',
        (tester) async {
          for (final (width, scale) in [
            (402.0, 1.0),
            (600.0, 2.0),
            (320.0, 2.0),
          ]) {
            for (final sample in _samples()) {
              await tester.pumpWidget(
                _host(
                  sample,
                  brightness: brightness,
                  direction: direction,
                  scale: scale,
                  width: width,
                ),
              );
              await tester.pumpAndSettle();
              expect(
                tester.takeException(),
                isNull,
                reason: '${sample.runtimeType} at $width / $scale',
              );
              expect(find.byType(ElementIdentity), findsWidgets);
            }
          }
        },
      );
    }
  }

  testWidgets('Bookmark updates and Reel save invoke distinct callbacks', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var bookmarks = 0;
    var saves = 0;
    await tester.pumpWidget(
      _host(
        Column(
          children: [
            GameActionRow(
              elementId: 'test.bookmark',
              presentation: GameActionRowPresentation.bookmark,
              image: _artwork,
              title: 'Game',
              detail: 'Creator',
              actionLabel: 'Play',
              bookmarkLabel: 'Toggle game bookmark',
              onBookmark: () => bookmarks++,
            ),
            ReelActionRail(
              elementId: 'test.save',
              like: _secondaryAction,
              comment: _secondaryAction,
              save: ReelRailAction(
                semanticLabel: 'Save reel',
                icon: _icon,
                caption: 'Save this reel',
                onPressed: () => saves++,
              ),
              share: _secondaryAction,
              isSaved: false,
            ),
          ],
        ),
        brightness: Brightness.dark,
        direction: TextDirection.ltr,
        scale: 1,
        width: 402,
      ),
    );
    await tester.tap(find.bySemanticsLabel('Toggle game bookmark'));
    await tester.tap(find.bySemanticsLabel('Save reel'));
    semantics.dispose();
    expect(bookmarks, 1);
    expect(saves, 1);
  });
}
