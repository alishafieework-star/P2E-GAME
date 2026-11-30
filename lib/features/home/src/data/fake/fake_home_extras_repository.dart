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
    _story('royale', 'Royale Cup', live: 'LIVE', ringSegments: 3),
    _story('points', '2× Points'),
    _story('new-game', 'New game', ringSegments: 2),
    _story('chess', 'Chess Week'),
    _story('winners', 'Winners', ringSegments: 4),
    _story('kings', '9 Kings'),
  ];

  HomeStory _story(
    String id,
    String title, {
    String? live,
    int ringSegments = 1,
  }) => HomeStory(
    id: id,
    title: title,
    artwork: _art('hero_background.jpg'),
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
      artwork: _art('hero_background.jpg'),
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
    _reel(
      'royale',
      'Royale Cup finals: the last 10 seconds of the final round.',
    ),
    _reel('monopoly', 'MONOPOLY night recap.'),
    _reel('chess', 'Chess Week: best move so far.'),
    _reel('sifu', 'Double points run in Sifu.'),
  ];

  HomeReelItem _reel(String id, String caption) => HomeReelItem(
    id: id,
    caption: caption,
    poster: _art('hero_background.jpg'),
    gameArtwork: _art('hero_background.jpg'),
    gameName: 'Clash Royale',
    studio: 'Supercell',
    viewLabel: '12.4k',
    ctaLabel: 'Install · +520 pts',
  );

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
