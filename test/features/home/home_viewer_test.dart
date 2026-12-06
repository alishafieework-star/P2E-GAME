import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/home/src/domain/home_extras.dart';
import 'package:mygame_p2e/features/home/src/presentation/home_extras_providers.dart';
import 'package:mygame_p2e/features/home/src/presentation/home_reel_screen.dart';
import 'package:mygame_p2e/features/home/src/presentation/home_story_screen.dart';
import 'package:mygame_p2e/features/home/src/presentation/widgets/home_viewer_chrome.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  testWidgets('story viewer follows the Figma frame chrome', (tester) async {
    await tester.pumpWidget(_host(const HomeStoryScreen(id: 'royale')));
    await tester.pump();

    expect(find.text('Royale Cup'), findsOneWidget);
    expect(find.text('Royale Weekend Cup'), findsOneWidget);
    expect(find.text('MyGame Events · 2h'), findsOneWidget);
    expect(find.text('LIVE'), findsOneWidget);
    expect(
      find.text(
        'Play Clash Royale this weekend. The top 100 players share 50,000 pts, and everyone who joins gets +150 pts.',
      ),
      findsOneWidget,
    );
    expect(find.text('Join tournament'), findsOneWidget);
    expect(find.text('Save reel'), findsNothing);
    expect(
      tester
          .widget<HomeViewerProgress>(
            find.byKey(const ValueKey('home.story.progress')),
          )
          .segments,
      3,
    );
    final button = tester.widget<AppButton>(find.byType(AppButton));
    expect(button.type, AppButtonType.filled);
    expect(button.family, AppButtonFamily.fill);
  });

  testWidgets('a story without a viewer title keeps its ring label', (
    tester,
  ) async {
    await tester.pumpWidget(_host(const HomeStoryScreen(id: 'points')));
    await tester.pump();

    expect(find.text('2× Points'), findsNWidgets(2));
    expect(
      tester
          .widget<HomeViewerProgress>(
            find.byKey(const ValueKey('home.story.progress')),
          )
          .segments,
      1,
    );
  });

  testWidgets('reel viewer follows the Figma frame chrome', (tester) async {
    await tester.pumpWidget(_host(const HomeReelScreen(id: 'royale')));
    await tester.pump();

    expect(find.text('Event reels'), findsOneWidget);
    expect(find.text('Clash Royale'), findsWidgets);
    expect(find.text('Supercell'), findsOneWidget);
    expect(
      find.text('Royale Cup finals: the last 10 seconds of the final round.'),
      findsOneWidget,
    );
    expect(find.text('2.4K'), findsOneWidget);
    expect(find.text('186'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Share'), findsOneWidget);
    expect(find.text('Install · +520 pts'), findsOneWidget);
    expect(find.text('Save reel'), findsNothing);
    expect(find.byKey(const ValueKey('home.reel.rail')), findsOneWidget);
    final progress = tester.widget<HomeViewerProgress>(
      find.byKey(const ValueKey('home.reel.progress')),
    );
    expect(progress.segments, 1);
    expect(progress.played, 140 / 370);
    final button = tester.widget<AppButton>(find.byType(AppButton));
    expect(button.type, AppButtonType.filled);
    expect(button.family, AppButtonFamily.fill);
    expect(button.label, 'Install · +520 pts');
  });
}

Widget _host(Widget home) {
  return ProviderScope(
    overrides: [homeExtrasProvider.overrideWith((ref) async => _extras)],
    child: MaterialApp(
      theme: AppThemeFactory.build(
        brightness: Brightness.dark,
        skin: productSkin,
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: UiIdentityScope(
        routeName: 'home.viewer',
        child: Scaffold(body: home),
      ),
    ),
  );
}

final _extras = HomeExtras(
  stories: [
    HomeStory(
      id: 'royale',
      title: 'Royale Cup',
      artwork: Uri.parse('http://media.test/royale.jpg'),
      publisher: 'MyGame Events',
      timeLabel: '2h',
      meta: 'Tournament · ends Sunday 23:59',
      description: 'Play Clash Royale this weekend. The top 100 players share 50,000 pts, and everyone who joins gets +150 pts.',
      ctaLabel: 'Join tournament',
      ringSegments: 3,
      liveLabel: 'LIVE',
      headline: 'Royale Weekend Cup',
    ),
    HomeStory(
      id: 'points',
      title: '2× Points',
      artwork: Uri.parse('http://media.test/points.jpg'),
      publisher: 'MyGame Events',
      timeLabel: '2h',
      meta: 'Tournament · ends Sunday 23:59',
      description:
          'Play this weekend. The top 100 players share the prize pool.',
      ctaLabel: 'Join tournament',
      ringSegments: 1,
    ),
  ],
  events: const [],
  sponsored: const [],
  reels: [
    HomeReelItem(
      id: 'royale',
      caption: 'Royale Cup finals: the last 10 seconds of the final round.',
      poster: Uri.parse('http://media.test/reel.jpg'),
      gameArtwork: Uri.parse('http://media.test/icon.jpg'),
      gameName: 'Clash Royale',
      studio: 'Supercell',
      viewLabel: '24.1K',
      likeLabel: '2.4K',
      commentLabel: '186',
      played: 140 / 370,
      ctaLabel: 'Install · +520 pts',
    ),
  ],
  streak: const HomeStreak(
    description: '',
    rewardLabel: '',
    sheetExplanation: '',
    days: [],
    claimAvailable: false,
  ),
  whyAd: const HomeWhyAd(title: '', paragraphs: []),
);
