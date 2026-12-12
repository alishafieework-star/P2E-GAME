import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/help_cache.dart';
import '../domain/help_models.dart';
import 'help_providers.dart';

/// Thrown when no Help repository is bound (production has none yet).
final class HelpUnavailable implements Exception {
  const HelpUnavailable();
}

/// Home content is cheap and always fresh from the server.
final helpHomeProvider = FutureProvider.autoDispose<HelpHome>((ref) {
  final repo = ref.watch(helpRepositoryProvider);
  if (repo == null) throw const HelpUnavailable();
  return repo.home();
});

/// FAQ overview, cache-first with a one-hour TTL; a stale copy is shown when
/// the refresh fails. The server stays the authority (D-184, D-472).
final helpFaqProvider = FutureProvider.autoDispose
    .family<HelpFaqOverview, String>((ref, locale) async {
      final repo = ref.watch(helpRepositoryProvider);
      if (repo == null) throw const HelpUnavailable();
      final cache = ref.watch(helpCacheProvider);
      final cached = await cache?.readFaq(locale);
      if (cached != null &&
          DateTime.now().difference(cached.savedAt) < HelpCacheLimits.faqTtl) {
        return cached.value;
      }
      try {
        final fresh = await repo.faqOverview();
        await cache?.writeFaq(locale, fresh);
        return fresh;
      } on Object {
        if (cached != null) return cached.value;
        rethrow;
      }
    });

typedef HelpAnswersQuery = ({HelpDepartment? department, String? query});

final helpAnswersProvider = FutureProvider.autoDispose
    .family<HelpAnswerPage, HelpAnswersQuery>((ref, q) {
      final repo = ref.watch(helpRepositoryProvider);
      if (repo == null) throw const HelpUnavailable();
      return repo.answers(department: q.department, query: q.query);
    });

typedef HelpArticleKey = ({String locale, String id});

final helpArticleProvider = FutureProvider.autoDispose
    .family<HelpArticle, HelpArticleKey>((ref, key) async {
      final repo = ref.watch(helpRepositoryProvider);
      if (repo == null) throw const HelpUnavailable();
      final cache = ref.watch(helpCacheProvider);
      final cached = await cache?.readArticle(key.locale, key.id);
      if (cached != null &&
          DateTime.now().difference(cached.savedAt) < HelpCacheLimits.faqTtl) {
        return cached.value;
      }
      try {
        final fresh = await repo.article(key.id);
        await cache?.writeArticle(key.locale, fresh);
        return fresh;
      } on Object {
        if (cached != null) return cached.value;
        rethrow;
      }
    });

final helpSupportContactProvider =
    FutureProvider.autoDispose<HelpSupportContact>((ref) {
      final repo = ref.watch(helpRepositoryProvider);
      if (repo == null) throw const HelpUnavailable();
      return repo.supportContact();
    });

/// Tickets are fetched first and saved; when the fetch fails the saved copy
/// is shown instead (D-472). The server stays the authority.
final helpTicketsProvider = FutureProvider.autoDispose<HelpTicketList>((
  ref,
) async {
  final repo = ref.watch(helpRepositoryProvider);
  if (repo == null) throw const HelpUnavailable();
  final cache = ref.watch(helpCacheProvider);
  try {
    final fresh = await repo.tickets();
    await cache?.writeTickets(fresh);
    return fresh;
  } on Object {
    final cached = await cache?.readTickets();
    if (cached != null) return cached.value;
    rethrow;
  }
});

final helpTopicsProvider = FutureProvider.autoDispose
    .family<List<HelpTopic>, HelpDepartment>((ref, department) {
      final repo = ref.watch(helpRepositoryProvider);
      if (repo == null) throw const HelpUnavailable();
      return repo.topics(department);
    });

final helpSuggestionsProvider = FutureProvider.autoDispose
    .family<List<HelpArticleSummary>, String>((ref, topicId) {
      final repo = ref.watch(helpRepositoryProvider);
      if (repo == null) throw const HelpUnavailable();
      return repo.suggestedAnswers(topicId);
    });

final helpOrdersProvider = FutureProvider.autoDispose<List<HelpOrderRef>>((
  ref,
) {
  final repo = ref.watch(helpRepositoryProvider);
  if (repo == null) throw const HelpUnavailable();
  return repo.orders();
});
