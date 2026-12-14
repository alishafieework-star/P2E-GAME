import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/core/errors/retry_policy.dart';
import 'package:mygame_p2e/shared/session/session_scope.dart';

import '../domain/home_feed_repository.dart';
import '../domain/home_layout.dart';

/// The server-driven Home. Null keeps the D-102 sample Home (fake backend).
final homeFeedRepositoryProvider = Provider<HomeFeedRepository?>((_) => null);

/// The saved layout first, then the server's. A failed refresh keeps the saved
/// one (audit 2, L9).
final homeLayoutProvider = StreamProvider<HomeLayout>((ref) async* {
  ref.watch(sessionScopeProvider);
  final repository = ref.watch(homeFeedRepositoryProvider)!;
  final saved = await repository.cachedLayout();
  if (saved != null) yield saved;
  switch (await repository.layout()) {
    case Success(:final value):
      yield value;
    case Failure(:final error):
      throw error;
  }
}, retry: retryTransient);

/// A section whose id left the published layout; the layout is read once more
/// for it (audit 2, G1).
final _reread = <String>{};

/// One section's payload; it loads, fails and retries alone (audit 4, M2).
final homeSectionProvider = StreamProvider.family<HomeSectionData, HomeSection>(
  (ref, section) async* {
    ref.watch(sessionScopeProvider);
    final repository = ref.watch(homeFeedRepositoryProvider)!;
    final saved = await repository.cachedSection(section);
    if (saved != null) yield saved;
    switch (await repository.section(section)) {
      case Success(:final value):
        yield value;
      case Failure(error: BusinessFailure(code: 'HOME_SECTION_MISSING'))
          when _reread.add('${section.key} ${section.request}'):
        ref.invalidate(homeLayoutProvider);
        yield const HomeTagData([]);
      case Failure(:final error):
        throw error;
    }
  },
  retry: retryTransient,
);

/// Every module reads again; shown data stays while it does.
void refreshHome(WidgetRef ref) {
  _reread.clear();
  ref.invalidate(homeLayoutProvider);
  ref.invalidate(homeSectionProvider);
}

/// The stories of every story section, for the viewer.
final serverStoryGroupsProvider = Provider<List<HomeStoryGroup>>((ref) {
  final layout = ref.watch(homeLayoutProvider).value;
  if (layout == null) return const [];
  return [
    for (final section in layout.sections)
      if (section.source == HomeSource.stories)
        if (ref.watch(homeSectionProvider(section)).value
            case final HomeStoriesData data)
          ...data.groups,
  ];
});

final serverReelsProvider = Provider<List<HomeReelEntry>>((ref) {
  final layout = ref.watch(homeLayoutProvider).value;
  if (layout == null) return const [];
  return [
    for (final section in layout.sections)
      if (section.source == HomeSource.eventReels)
        if (ref.watch(homeSectionProvider(section)).value
            case final HomeReelsData data)
          ...data.reels,
  ];
});
