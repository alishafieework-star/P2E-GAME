import 'package:mygame_p2e/core/errors/app_failure.dart';

import '../../domain/home_extras.dart';
import '../../domain/home_extras_repository.dart';

/// Development fixture for the v2 Home modules. Artwork stays on the media
/// origin. Sample sentences are fixture payload, not widget constants.
final class FakeHomeExtrasRepository implements HomeExtrasRepository {
  const FakeHomeExtrasRepository(
    this.media, {
    this.events,
    this.stories,
    this.fail = false,
  });

  final Uri media;
  final List<HomeEventSlide>? events;
  final List<HomeStory>? stories;
  final bool fail;

  Uri _art(String file) => media.resolve('home/$file');

  @override
  Future<Result<HomeExtras>> load() async {
    if (fail) return const Failure(NetworkFailure());
    return Success(
      HomeExtras(
        stories: stories ?? _stories,
        events: events ?? _events,
        sponsored: _sponsored,
        reels: _reels,
        streak: _streak,
        whyAd: _whyAd,
      ),
    );
  }

  List<HomeStory> get _stories => [
    _story(
      'royale',
      'Royale Cup',
      'story_royale.jpeg',
      live: 'LIVE',
      ringSegments: 3,
    ),
    _story('points', '2× Points', 'story_points.png'),
    _story('new-game', 'New game', 'story_new.png', ringSegments: 2),
    _story('chess', 'Chess Week', 'story_chess.png'),
    _story('winners', 'Winners', 'pool.png', ringSegments: 3),
    _story('kings', '9 Kings', 'story_kings.png'),
  ];

  HomeStory _story(
    String id,
    String title,
    String artwork, {
    String? live,
    int ringSegments = 1,
  }) => HomeStory(
    id: id,
    title: title,
    artwork: _art(artwork),
    publisher: 'MyGame Events',
    timeLabel: '2h',
    liveLabel: live,
    ringSegments: ringSegments,
    meta: 'Tournament · ends Sunday 23:59',
    description: 'Play this weekend. The top 100 players share the prize pool.',
    ctaLabel: 'Join tournament',
  );

  List<HomeEventSlide> get _events => [
    HomeEventSlide(id: 'royale-cup', image: _art('hero_background.jpg')),
    HomeEventSlide(id: 'sifu', image: _art('sifu.jpg')),
    HomeEventSlide(id: 'monopoly', image: _art('monopoly_banner.jpg')),
  ];

  List<HomeSponsoredGame> get _sponsored => [
    HomeSponsoredGame(
      id: 'chess',
      title: 'Chess',
      publisher: 'Chess.com',
      artwork: _art('chess.jpg'),
      ratingLabel: '4.9',
    ),
    HomeSponsoredGame(
      id: 'pool',
      title: '8 Ball Pool',
      publisher: 'Miniclip',
      artwork: _art('pool.png'),
      ratingLabel: '4.6',
    ),
    HomeSponsoredGame(
      id: 'kings',
      title: '9 Kings',
      publisher: 'Playdigious',
      artwork: _art('nine_kings.jpg'),
      ratingLabel: '3.6',
    ),
    HomeSponsoredGame(
      id: 'snack',
      title: 'Oh, Snack!',
      publisher: 'Tepes Ovidiu',
      artwork: _art('oh_snack.jpg'),
      ratingLabel: '4.4',
    ),
  ];

  List<HomeReelItem> get _reels => [
    HomeReelItem(
      id: 'royale',
      caption: 'Royale Cup finals: last 10 seconds',
      poster: _art('reel_royale.jpg'),
      gameArtwork: _art('story_royale.jpeg'),
      gameName: 'Clash Royale',
      studio: 'Supercell',
      viewLabel: '24.1K',
      ctaLabel: 'Install · +520 pts',
    ),
    HomeReelItem(
      id: 'monopoly',
      caption: 'MONOPOLY night recap',
      poster: _art('reel_monopoly.jpg'),
      gameArtwork: _art('reel_monopoly_icon.png'),
      gameName: 'MONOPOLY',
      studio: 'Marmalade Game',
      viewLabel: '9.8K',
      ctaLabel: 'Install · +520 pts',
    ),
    HomeReelItem(
      id: 'chess',
      caption: 'Chess Week: best move so far',
      poster: _art('reel_chess.jpg'),
      gameArtwork: _art('story_chess.png'),
      gameName: 'Chess',
      studio: 'Chess.com',
      viewLabel: '12.4K',
      ctaLabel: 'Install · +520 pts',
    ),
    HomeReelItem(
      id: 'sifu',
      caption: 'Double points run in Sifu',
      poster: _art('reel_sifu.jpg'),
      gameArtwork: _art('story_points.png'),
      gameName: 'Sifu',
      studio: 'Kepler Interactive',
      viewLabel: '6.3K',
      ctaLabel: 'Install · +520 pts',
    ),
  ];

  HomeStreak get _streak => const HomeStreak(
    description: 'Check in today and get 10 Coins.',
    rewardLabel: '+10',
    sheetExplanation:
        'Check in every day to collect. Miss a day and the streak starts over.',
    claimAvailable: true,
    days: [
      HomeStreakDay(
        label: 'Su',
        dateNumber: '7',
        dateSuffix: 'th',
        rewardLabel: '+10',
        status: HomeStreakDayStatus.missed,
      ),
      HomeStreakDay(
        label: 'Mo',
        dateNumber: '8',
        dateSuffix: 'th',
        rewardLabel: '+10',
        status: HomeStreakDayStatus.done,
      ),
      HomeStreakDay(
        label: 'Tu',
        dateNumber: '9',
        dateSuffix: 'th',
        rewardLabel: '+20',
        status: HomeStreakDayStatus.done,
      ),
      HomeStreakDay(
        label: 'Today',
        dateNumber: '10',
        dateSuffix: 'th',
        rewardLabel: '+20',
        status: HomeStreakDayStatus.today,
      ),
      HomeStreakDay(
        label: 'Th',
        dateNumber: '11',
        dateSuffix: 'th',
        rewardLabel: '+30',
        status: HomeStreakDayStatus.upcoming,
      ),
      HomeStreakDay(
        label: 'Fr',
        dateNumber: '12',
        dateSuffix: 'th',
        rewardLabel: '+30',
        status: HomeStreakDayStatus.upcoming,
      ),
      HomeStreakDay(
        label: 'Sa',
        dateNumber: '13',
        dateSuffix: 'th',
        rewardLabel: '+100',
        status: HomeStreakDayStatus.upcoming,
      ),
    ],
  );

  HomeWhyAd get _whyAd => const HomeWhyAd(
    title: 'Why am I seeing this ad?',
    paragraphs: ['Studios pay to show these games here.'],
  );
}
