import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/home/home_data.dart';
import 'package:mygame_p2e/features/home/src/domain/home_extras.dart';
import 'package:mygame_p2e/features/home/src/domain/why_ad_cache.dart';
import 'package:mygame_p2e/features/home/src/presentation/home_discover_section.dart';
import 'package:mygame_p2e/features/home/src/presentation/home_reels_section.dart';
import 'package:mygame_p2e/features/home/src/presentation/widgets/home_event_banner.dart';
import 'package:mygame_p2e/features/home/src/presentation/widgets/home_story_tile.dart';
import 'package:mygame_p2e/features/home/src/presentation/widgets/home_streak_card.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';
import 'package:mygame_p2e/shared/widgets/reel_card.dart';
import 'package:mygame_p2e/shared/widgets/sponsored_game_card.dart';
import 'package:p2e_design_system/design_system.dart';

String _unusedPage(int index, int count) => '$index/$count';

void main() {
  test('Why This Ad cache stays on its account', () {
    final cache = WhyAdCache();
    const first = HomeWhyAd(title: 'A', paragraphs: ['one']);
    const second = HomeWhyAd(title: 'B', paragraphs: ['two']);
    cache.write('account-a', first);
    cache.write('account-b', second);
    cache.write('', first);
    expect(cache.read('account-a')?.title, 'A');
    expect(cache.read('account-b')?.title, 'B');
    expect(cache.read(''), isNull);
    cache.drop('account-a');
    expect(cache.read('account-a'), isNull);
    expect(cache.read('account-b')?.paragraphs, ['two']);
  });

  testWidgets('the slider advances on the backend timer (D-453)', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        home: UiIdentityScope(
          routeName: 'home.events',
          child: Scaffold(
            body: HomeEventBanner(
              elementId: 'home.events',
              pageLabel: _unusedPage,
              slides: const [
                HomeEventSlideView(
                  id: 'a',
                  label: 'A',
                  image: NetworkImage('http://media.test/a.jpg'),
                  displayFor: Duration(seconds: 2),
                ),
                HomeEventSlideView(
                  id: 'b',
                  label: 'B',
                  image: NetworkImage('http://media.test/b.jpg'),
                  displayFor: Duration(seconds: 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    AppPageIndicator pager() =>
        tester.widget<AppPageIndicator>(find.byType(AppPageIndicator));
    expect(pager().index, 0);
    await tester.pump(const Duration(seconds: 1));
    expect(pager().progress, closeTo(0.5, 0.05));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 600));
    expect(pager().index, 1);
    expect(find.byType(AppButton), findsNothing);
  });

  testWidgets('a banner drag does not open the slide', (tester) async {
    var opened = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        home: UiIdentityScope(
          routeName: 'home.events',
          child: Scaffold(
            body: HomeEventBanner(
              elementId: 'home.events',
              pageLabel: (index, count) => '$index/$count',
              slides: [
                HomeEventSlideView(
                  id: 'a',
                  label: 'A',
                  image: NetworkImage('http://media.test/a.jpg'),
                  onOpen: () => opened++,
                ),
                const HomeEventSlideView(
                  id: 'b',
                  label: 'B',
                  image: NetworkImage('http://media.test/b.jpg'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.fling(find.byType(PageView), const Offset(-240, 0), 800);
    // The slider autoplays, so it never settles; let the fling finish instead.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    expect(opened, 0);
    expect(
      tester.widget<AppPageIndicator>(find.byType(AppPageIndicator)).index,
      1,
    );
  });

  testWidgets('a banner tap opens only a slide that has a destination', (
    tester,
  ) async {
    var opened = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        home: UiIdentityScope(
          routeName: 'home.events',
          child: Scaffold(
            body: HomeEventBanner(
              elementId: 'home.events',
              pageLabel: (index, count) => '$index/$count',
              slides: [
                HomeEventSlideView(
                  id: 'a',
                  label: 'A',
                  image: NetworkImage('http://media.test/a.jpg'),
                  onOpen: () => opened++,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(Image));
    await tester.pump();
    expect(opened, 1);
  });

  testWidgets('an empty banner draws nothing', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: HomeEventBanner(
          elementId: 'home.events',
          pageLabel: _unusedPage,
          slides: [],
        ),
      ),
    );
    expect(find.byType(PageView), findsNothing);
  });

  testWidgets('claim does not require a local balance change', (tester) async {
    var claims = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        home: UiIdentityScope(
          routeName: 'home.streak',
          child: Scaffold(
            body: HomeStreakCard(
              title: 'Daily Streak',
              description: 'Check in',
              rewardLabel: '+10',
              rewardUnit: 'coins',
              days: const [
                HomeStreakDayView(
                  label: 'Today',
                  dateNumber: '10',
                  dateSuffix: 'th',
                  rewardLabel: '+10',
                  kind: HomeStreakDayKind.today,
                ),
              ],
              detailsLabel: 'Streak details',
              claimLabel: 'Claim Reward',
              onDetails: () {},
              onClaim: () => claims++,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Claim Reward'));
    await tester.pump();
    expect(claims, 1);
    final details = tester.getTopLeft(find.text('Streak details'));
    final claim = tester.getTopLeft(find.text('Claim Reward'));
    expect(details.dy, claim.dy);
  });

  testWidgets('a story tile stays 76 wide and draws its ring', (tester) async {
    await tester.pumpWidget(
      _dark(
        HomeStoryTile(
          elementId: 'home.stories.royale',
          title: 'Royale Cup',
          artwork: const AssetImage('assets/images/home/streak_arrow.svg'),
          ringSegments: 3,
          liveLabel: 'LIVE',
          onPressed: () {},
        ),
      ),
    );
    expect(tester.getSize(find.byType(HomeStoryTile)).width, 76);
    expect(find.byType(CustomPaint), findsWidgets);
    expect(find.text('LIVE'), findsOneWidget);
  });

  testWidgets('story rings cover one segment through ten', (tester) async {
    for (final segments in [1, 4, 5, 10]) {
      await tester.pumpWidget(
        _dark(
          HomeStoryTile(
            elementId: 'home.stories.segments.$segments',
            title: 'Story',
            artwork: const AssetImage('assets/images/home/streak_arrow.svg'),
            ringSegments: segments,
            onPressed: () {},
          ),
        ),
      );
      expect(find.byType(HomeStoryTile), findsOneWidget);
    }
  });

  testWidgets('a sponsored card keeps the meta on one line', (tester) async {
    await tester.pumpWidget(
      _dark(
        const SponsoredGameCard(
          elementId: 'home.discover.chess',
          title: 'Chess',
          publisher: 'Chess.com',
          rating: '4.9',
          adLabel: 'Sponsored',
          image: AssetImage('assets/images/home/streak_arrow.svg'),
        ),
      ),
    );
    expect(find.text('Sponsored'), findsOneWidget);
    expect(find.text('4.9'), findsOneWidget);
    final publisher = tester.getTopLeft(find.text('Chess.com'));
    final rating = tester.getTopLeft(find.text('4.9'));
    expect(publisher.dy, rating.dy);
    expect(
      tester.getSize(find.byType(SponsoredGameCard)).width,
      HomeTokens.v2SponsoredWidth,
    );
  });

  testWidgets('a reel tile shows the view count, caption and game', (
    tester,
  ) async {
    await tester.pumpWidget(
      _dark(
        ReelCard(
          elementId: 'home.reels.test',
          caption: 'Royale Cup finals',
          viewCount: '24.1K',
          gameName: 'Clash Royale',
          poster: const AssetImage('assets/images/home/streak_arrow.svg'),
          gameIcon: const AssetImage('assets/images/home/streak_arrow.svg'),
          onPressed: () {},
        ),
      ),
    );
    expect(find.text('24.1K'), findsOneWidget);
    expect(find.text('Royale Cup finals'), findsOneWidget);
    expect(find.text('Clash Royale'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is AssetAppIcon && widget.id == AppIconId.playArrow,
      ),
      findsOneWidget,
    );
    expect(tester.getSize(find.byType(ReelCard)).width, 140);
  });

  test('fixture artwork is distinct for stories, reels and pool', () async {
    final loaded = await FakeHomeExtrasRepository(
      Uri.parse('http://media.test/'),
    ).load();
    final extras = loaded.fold((value) => value, (error) => throw error);
    expect(
      extras.stories.map((story) => story.artwork.path).toSet(),
      hasLength(extras.stories.length),
    );
    expect(
      extras.stories.singleWhere((story) => story.id == 'winners').ringSegments,
      3,
    );
    expect(
      extras.reels.map((reel) => reel.poster.path).toSet(),
      hasLength(extras.reels.length),
    );
    expect(
      extras.reels.map((reel) => reel.gameName).toSet(),
      hasLength(extras.reels.length),
    );
    expect(
      extras.sponsored.singleWhere((game) => game.id == 'pool').artwork.path,
      endsWith('/pool.png'),
    );
  });

  testWidgets('Discover and Reels actions have no chevron', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeExtrasRepositoryProvider.overrideWithValue(
            FakeHomeExtrasRepository(Uri.parse('http://media.test/')),
          ),
        ],
        child: MaterialApp(
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const UiIdentityScope(
            routeName: 'home',
            child: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [HomeDiscoverSection(), HomeReelsSection()],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final headers = tester.widgetList<AppSectionHeader>(
      find.byType(AppSectionHeader),
    );
    expect(headers, isNotEmpty);
    expect(headers.every((header) => !header.actionChevron), isTrue);
  });
}

Widget _dark(Widget child) {
  return MaterialApp(
    theme: AppThemeFactory.build(
      brightness: Brightness.dark,
      skin: productSkin,
    ),
    home: UiIdentityScope(
      routeName: 'home',
      child: Scaffold(body: child),
    ),
  );
}
