import 'package:mygame_p2e/core/time/server_time.dart';
import 'package:mygame_p2e/shared/backend/api_client.dart';
import 'package:mygame_p2e/shared/backend/json_values.dart';

import '../../domain/home_layout.dart';

/// Server JSON → Home models. A bad item drops that item, a bad or unknown
/// section drops that section; order of the rest is kept (audit 3, D9).
final class HomeCodec {
  const HomeCodec(this.client);

  final ApiClient client;

  /// Paths the server is allowed to name. Anything else is never called.
  static const _paths = {
    HomeSource.stories: '/api/apps/player/studio-story/Row',
    HomeSource.banners: '/api/apps/player/home-banner/List',
    HomeSource.eventReels: '/api/apps/player/discover/Reels',
    HomeSource.dailyStreak: '/api/campaigns/player/streak/State',
    HomeSource.missionQuest: '/api/missions/player/mission/Quests',
    HomeSource.tagBlock: '/api/apps/player/home-section/Items',
  };

  static T? _named<T extends Enum>(List<T> values, Object? name) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }

  HomeLayout? layout(Object? data) {
    final map = jsonMap(data);
    final sections = map?['sections'];
    if (map == null || sections is! List) return null;
    return HomeLayout(
      version: jsonInt(map['version']) ?? 0,
      sections: [for (final item in jsonList(sections)) ?_section(item)],
    );
  }

  HomeSection? _section(Json json) {
    final key = jsonText(json['key']);
    final source = _named(HomeSource.values, json['source']);
    final request = jsonText(json['request']);
    if (key == null || source == null || request == null) return null;
    if (request.split('?').first != _paths[source]) return null;
    final layout = _named(TagLayout.values, json['layout']);
    final card = _named(TagCard.values, json['card']);
    if (source == HomeSource.tagBlock && (layout == null || card == null)) {
      return null;
    }
    final viewAll = jsonMap(json['viewAll']);
    final action = jsonText(viewAll?['action']);
    final parsed = viewAll == null ? null : _viewAll(viewAll);
    // An unknown action would be a link to nowhere: the section goes.
    if (action != null && parsed == null) return null;
    final skeleton = jsonMap(json['skeleton']);
    return HomeSection(
      key: key,
      source: source,
      request: request,
      title: jsonText(json['title']),
      layout: layout,
      card: card,
      viewAll: parsed,
      skeleton: HomeSkeletonSpec(
        _named(SkeletonShape.values, skeleton?['shape']) ?? SkeletonShape.row,
        card: _named(TagCard.values, skeleton?['card']),
        count: (jsonInt(skeleton?['count']) ?? 1).clamp(1, 12),
      ),
    );
  }

  HomeViewAll? _viewAll(Json json) {
    switch (jsonText(json['action'])) {
      case 'gamesTab':
        return const HomeGamesTab();
      case 'missionsTab':
        return const HomeMissionsTab();
      case 'reelViewer':
        return HomeReelViewer((jsonInt(json['seconds']) ?? 8).clamp(3, 60));
      case 'infoSheet':
        final title = jsonText(json['title']);
        final items = [
          for (final item in jsonList(json['items']).take(8))
            if (jsonText(item['text']) case final text?)
              HomeInfoItem(
                text: text,
                icon: jsonText(item['icon']) ?? '',
                color: _color(item['color']),
              ),
        ];
        if (title == null || items.isEmpty) return null;
        return HomeInfoSheet(title: title, items: items);
      default:
        return null;
    }
  }

  static int? _color(Object? value) {
    if (value is! String || !RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(value)) {
      return null;
    }
    return 0xFF000000 | int.parse(value.substring(1), radix: 16);
  }

  /// [now] anchors the server's relative durations.
  HomeSectionData? section(HomeSource source, Object? data, DateTime now) {
    return switch (source) {
      HomeSource.stories => _stories(data),
      HomeSource.banners => _banners(data),
      HomeSource.eventReels => _reels(data),
      HomeSource.dailyStreak => _streak(data),
      HomeSource.missionQuest => _quest(data, now),
      HomeSource.tagBlock => _tag(data),
    };
  }

  HomeStoriesData? _stories(Object? data) {
    final map = jsonMap(data);
    if (map == null) return null;
    final groups = <HomeStoryGroup>[];
    var index = 0;
    for (final part in ['advertising', 'following']) {
      for (final circle in jsonList(map[part])) {
        final stories = [
          for (final story in jsonList(circle['stories'])) ?_story(story),
        ];
        final name = jsonText(circle['name']);
        if (stories.isEmpty || name == null) continue;
        groups.add(
          HomeStoryGroup(
            id: '${part.substring(0, 1)}${index++}',
            name: name,
            advertising: part == 'advertising',
            logo: client.fileUrl(circle['logoFileId']),
            stories: stories,
          ),
        );
      }
    }
    return HomeStoriesData(groups);
  }

  HomeStoryItem? _story(Json json) {
    final id = jsonInt(json['id']);
    final image = client.fileUrl(json['imageFileId'], preview: true);
    if (id == null || image == null) return null;
    final target = switch (jsonInt(json['buttonTarget'])) {
      2 => HomeStoryTarget.game,
      3 => HomeStoryTarget.campaign,
      4 => HomeStoryTarget.studio,
      _ => HomeStoryTarget.none,
    };
    return HomeStoryItem(
      id: id,
      title: jsonText(json['title']) ?? '',
      text: jsonText(json['text']) ?? '',
      image: image,
      target: target,
      targetId: jsonInt(json['buttonTargetId']),
      opened: jsonBool(json['opened']),
      active: jsonBool(json['active']),
      publishedAt: parseServerTime(json['publishedAt']),
      campaignEndsAt: parseServerTime(json['campaignEndsAt']),
    );
  }

  HomeBannersData? _banners(Object? data) {
    if (data is! List) return null;
    return HomeBannersData([for (final card in jsonList(data)) ?_banner(card)]);
  }

  HomeBanner? _banner(Json json) {
    final id = jsonInt(json['id']);
    final image = client.fileUrl(json['image'], preview: true);
    if (id == null || image == null) return null;
    var kind = switch (jsonInt(json['linkKind'])) {
      1 => HomeLinkKind.external,
      2 => HomeLinkKind.game,
      3 => HomeLinkKind.campaign,
      4 => HomeLinkKind.mission,
      _ => HomeLinkKind.none,
    };
    final url = _https(json['linkUrl']);
    final target = jsonInt(json['linkTargetId']);
    if (kind == HomeLinkKind.external ? url == null : target == null) {
      kind = HomeLinkKind.none;
    }
    return HomeBanner(
      id: '$id',
      image: image,
      linkKind: kind,
      label: jsonText(json['title']),
      url: url,
      targetId: target,
    );
  }

  static Uri? _https(Object? value) {
    if (value is! String || value.length > 500) return null;
    final uri = Uri.tryParse(value);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      return null;
    }
    return uri;
  }

  HomeReelsData? _reels(Object? data) {
    final map = jsonMap(data);
    if (map == null) return null;
    return HomeReelsData([
      for (final row in jsonList(map['items'])) ?_reel(row),
    ]);
  }

  HomeReelEntry? _reel(Json json) {
    final id = jsonInt(json['id']);
    final poster = client.fileUrl(json['coverFileId'], preview: true);
    if (id == null || poster == null) return null;
    return HomeReelEntry(
      id: id,
      caption: jsonText(json['caption']) ?? '',
      gameName: jsonText(json['title']) ?? '',
      studio: jsonText(json['studioName']) ?? '',
      poster: poster,
      views: jsonInt(json['views']) ?? 0,
      likes: jsonInt(json['likes']) ?? 0,
      shares: jsonInt(json['shares']) ?? 0,
      liked: jsonBool(json['isLiked']),
      saved: jsonBool(json['isSaved']),
      button: _label(json['button']),
      link: jsonText(json['link']),
    );
  }

  HomeStreakData? _streak(Object? data) {
    final map = jsonMap(data);
    final today = parseServerTime(map?['today']);
    if (map == null || today == null) return null;
    return HomeStreakData(
      enabled: jsonBool(map['enabled']),
      today: tehranDay(today),
      dayNumber: jsonInt(map['dayNumber']) ?? 1,
      claimedToday: jsonBool(map['claimedToday']),
      claimPending: jsonBool(map['claimPending']),
      todayCoins: jsonInt(map['todayPoints']) ?? 0,
      showPopup: jsonBool(map['showPopup']),
      title: _label(map['title']),
      line: jsonText(map['line']) ?? '',
      restartedText: jsonText(map['restartedText']),
      secondsToNextDay: jsonInt(map['secondsToNextDay']) ?? 0,
      days: [
        for (final day in jsonList(map['days']))
          if (jsonInt(day['day']) case final number?)
            HomeStreakEntry(
              day: number,
              coins: jsonInt(day['points']) ?? 0,
              line: jsonText(day['line']) ?? '',
              state: switch (jsonInt(day['state'])) {
                1 => HomeStreakState.claimed,
                2 => HomeStreakState.today,
                _ => HomeStreakState.coming,
              },
            ),
      ],
    );
  }

  HomeQuestData? _quest(Object? data, DateTime now) {
    final map = jsonMap(data);
    if (map == null) return null;
    final items = jsonList(map['items']);
    if (items.isEmpty) return const HomeQuestData.none();
    final quest = items.first;
    final id = jsonInt(quest['idQuest']);
    if (id == null) return null;
    final rows = jsonList(quest['steps'])
      ..sort(
        (a, b) => (jsonInt(a['stepOrder']) ?? 0).compareTo(
          jsonInt(b['stepOrder']) ?? 0,
        ),
      );
    var completed = 0;
    final steps = <HomeQuestStep>[];
    for (final row in rows) {
      // Ready (2) and Claimed (3) are done; completed steps lead.
      final state = jsonInt(row['state']);
      final done = (state == 2 || state == 3) && completed == steps.length;
      if (done) completed++;
      steps.add(
        HomeQuestStep(
          rewardPoints: jsonInt(row['rewardPoints']) ?? 0,
          completed: done,
          locked: jsonBool(row['locked']),
        ),
      );
    }
    final left = jsonInt(quest['secondsLeft']);
    return HomeQuestData(
      id: id,
      title: jsonText(quest['title']) ?? '',
      gameName: jsonText(quest['gameTitle']),
      gameId: jsonInt(quest['idGame']),
      state: switch (jsonInt(quest['state'])) {
        1 => HomeQuestState.inProgress,
        2 => HomeQuestState.completed,
        _ => HomeQuestState.notStarted,
      },
      steps: steps,
      completedSteps: completed,
      totalPoints:
          jsonInt(quest['finalRewardPoints']) ??
          steps.fold(0, (sum, step) => sum + step.rewardPoints),
      endsAt: left == null ? null : now.add(Duration(seconds: left)),
    );
  }

  HomeTagData? _tag(Object? data) {
    final map = jsonMap(data);
    if (map == null) return null;
    var position = 0;
    return HomeTagData([
      for (final row in jsonList(map['items'])) ?_tagGame(row, ++position),
    ]);
  }

  HomeTagGame? _tagGame(Json json, int position) {
    final id = jsonInt(json['idGame']);
    final title = jsonText(json['title']);
    if (id == null || title == null) return null;
    final rating = jsonDouble(json['ratingAverage']);
    return HomeTagGame(
      id: id,
      title: title,
      rank: jsonInt(json['sortOrder']) ?? position,
      studio: jsonText(json['studioName']),
      category: jsonText(json['categoryTitle']),
      icon: client.fileUrl(json['iconFileId']),
      cover: client.fileUrl(json['coverFileId'], preview: true),
      rating: rating == null || rating <= 0 ? null : rating,
      hasInAppPurchases: jsonBool(json['hasInAppPurchases']),
    );
  }
}

/// D-498 kind B: an omitted or blank label stays absent, so the presentation
/// can show its ARB default in the user's language.
String? _label(Object? value) {
  final text = jsonText(value)?.trim();
  return text == null || text.isEmpty ? null : text;
}
