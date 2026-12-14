import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/formatting/numbers.dart';

import '../domain/home_extras.dart';
import '../domain/home_layout.dart';

/// Server reels and stories in the shape the Home viewers draw.
HomeReelItem viewerReel(
  HomeReelEntry reel,
  AppLocalizations strings,
  String language,
) => HomeReelItem(
  id: '${reel.id}',
  caption: reel.caption,
  gameName: reel.gameName,
  studio: reel.studio,
  poster: reel.poster,
  viewLabel: formatCompactCount(reel.views, languageCode: language),
  likeLabel: formatCompactCount(reel.likes, languageCode: language),
  // The backend has no comments (D-490 keeps the control without a number).
  commentLabel: '',
  played: 0,
  ctaLabel: reel.button ?? strings.homePlayNow,
);

List<HomeStory> viewerStories(
  List<HomeStoryGroup> groups,
  AppLocalizations strings,
  String language,
  DateTime now,
) => [
  for (final group in groups)
    for (final (index, story) in group.stories.indexed)
      HomeStory(
        id: 's${story.id}',
        serverId: story.id,
        segment: index,
        title: group.name,
        artwork: story.image,
        publisher: group.advertising ? strings.homeAdBadge : group.name,
        timeLabel: relativeAge(story.publishedAt, now, strings, language),
        meta: '',
        headline: story.title,
        description: story.text,
        // A target the app cannot open yet gets no button (audit 4, M9).
        ctaLabel: '',
        ringSegments: group.stories.length,
      ),
];

String relativeAge(
  DateTime? at,
  DateTime now,
  AppLocalizations strings,
  String language,
) {
  if (at == null) return '';
  final age = now.toUtc().difference(at);
  String count(int value) => formatCount(value, languageCode: language);
  if (age.inMinutes < 1) return strings.homeAgeNow;
  if (age.inHours < 1) return strings.homeAgeMinutes(count(age.inMinutes));
  if (age.inDays < 1) return strings.homeAgeHours(count(age.inHours));
  return strings.homeAgeDays(count(age.inDays));
}
