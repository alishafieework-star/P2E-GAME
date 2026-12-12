import 'help_models.dart';

/// A cached value and when it was saved. The server stays the authority
/// (D-184); callers decide whether a copy is fresh enough to skip a refresh.
final class CachedHelp<T> {
  const CachedHelp(this.value, this.savedAt);
  final T value;
  final DateTime savedAt;
}

/// Limits that keep the on-device copy bounded.
abstract final class HelpCacheLimits {
  static const maxChatMessages = 200;
  static const maxTickets = 50;
  static const maxArticles = 40;
  static const faqTtl = Duration(hours: 1);
}

/// Account-scoped on-device copy of the Help Center. Everything here is
/// removed on logout and account switch.
abstract interface class HelpCache {
  Future<CachedHelp<HelpFaqOverview>?> readFaq(String locale);
  Future<void> writeFaq(String locale, HelpFaqOverview overview);

  Future<CachedHelp<HelpArticle>?> readArticle(String locale, String id);
  Future<void> writeArticle(String locale, HelpArticle article);

  Future<CachedHelp<HelpTicketList>?> readTickets();
  Future<void> writeTickets(HelpTicketList list);

  /// Messages of one ticket, oldest first. A message still `sending` when
  /// the app was closed reads back as `failed`, so the user can retry it.
  Future<CachedHelp<List<HelpChatMessage>>?> readChat(String ticketId);
  Future<void> writeChat(String ticketId, List<HelpChatMessage> messages);

  /// Unsent text. [key] is a ticket id or `new-ticket`.
  Future<String?> readDraft(String key);
  Future<void> writeDraft(String key, String text);

  Future<void> clear();
}
