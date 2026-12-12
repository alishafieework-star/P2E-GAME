import 'dart:convert';

import '../../../../core/storage/json_store.dart';
import '../domain/help_cache.dart';
import '../domain/help_models.dart';
import 'help_codec.dart';

/// Keeps the Help Center copy as small JSON entries in an account-scoped
/// store (D-184). Every entry is `{v, saved, data}`; a damaged or unknown
/// entry reads as missing.
final class JsonHelpCache implements HelpCache {
  JsonHelpCache(this._store, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final JsonStore _store;
  final DateTime Function() _clock;

  static const prefix = 'help/';
  static const _articleIndex = 'help/articles-index';

  Future<CachedHelp<T>?> _read<T>(
    String key,
    T Function(Object data) decode,
  ) async {
    final raw = await _store.read(key);
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map || json['v'] != 1) return null;
      return CachedHelp(
        decode(json['data']! as Object),
        DateTime.parse(json['saved']! as String),
      );
    } on Object {
      return null;
    }
  }

  Future<void> _write(String key, Object data) => _store.write(
    key,
    jsonEncode({
      'v': 1,
      'saved': _clock().toUtc().toIso8601String(),
      'data': data,
    }),
  );

  Map<String, Object?> _asMap(Object o) => (o as Map).cast<String, Object?>();

  @override
  Future<CachedHelp<HelpFaqOverview>?> readFaq(String locale) =>
      _read('${prefix}faq/$locale', (d) => HelpCodec.decodeFaq(_asMap(d)));

  @override
  Future<void> writeFaq(String locale, HelpFaqOverview overview) =>
      _write('${prefix}faq/$locale', HelpCodec.faq(overview));

  String _articleKey(String locale, String id) =>
      '${prefix}article/$locale/$id';

  @override
  Future<CachedHelp<HelpArticle>?> readArticle(String locale, String id) =>
      _read(_articleKey(locale, id), (d) => HelpCodec.decodeArticle(_asMap(d)));

  @override
  Future<void> writeArticle(String locale, HelpArticle article) async {
    final key = _articleKey(locale, article.summary.id);
    await _write(key, HelpCodec.article(article));
    // Keep the most recently read articles only.
    final raw = await _store.read(_articleIndex);
    final order = <String>[
      if (raw != null)
        for (final e in jsonDecode(raw) as List) e as String,
    ]..remove(key);
    order.add(key);
    while (order.length > HelpCacheLimits.maxArticles) {
      await _store.delete(order.removeAt(0));
    }
    await _store.write(_articleIndex, jsonEncode(order));
  }

  @override
  Future<CachedHelp<HelpTicketList>?> readTickets() =>
      _read('${prefix}tickets', (d) {
        final j = _asMap(d);
        return HelpTicketList(
          newReplies: j['new']! as int,
          items: [
            for (final t in j['items']! as List)
              HelpCodec.decodeTicket((t as Map).cast<String, Object?>()),
          ],
        );
      });

  @override
  Future<void> writeTickets(HelpTicketList list) => _write('${prefix}tickets', {
    'new': list.newReplies,
    'items': [
      for (final t in list.items.take(HelpCacheLimits.maxTickets))
        HelpCodec.ticket(t),
    ],
  });

  String _chatKey(String ticketId) => '${prefix}chat/$ticketId';

  @override
  Future<CachedHelp<List<HelpChatMessage>>?> readChat(String ticketId) => _read(
    _chatKey(ticketId),
    (d) => [
      for (final m in d as List)
        HelpCodec.decodeMessage((m as Map).cast<String, Object?>()),
    ],
  );

  @override
  Future<void> writeChat(String ticketId, List<HelpChatMessage> messages) {
    // Newest messages win the cap; older ones load from the server.
    final kept = messages.length > HelpCacheLimits.maxChatMessages
        ? messages.sublist(messages.length - HelpCacheLimits.maxChatMessages)
        : messages;
    return _write(_chatKey(ticketId), [
      for (final m in kept) HelpCodec.message(m),
    ]);
  }

  @override
  Future<String?> readDraft(String key) async =>
      (await _read('${prefix}draft/$key', (d) => d as String))?.value;

  @override
  Future<void> writeDraft(String key, String text) => text.isEmpty
      ? _store.delete('${prefix}draft/$key')
      : _write('${prefix}draft/$key', text);

  @override
  Future<void> clear() async {
    for (final key in await _store.keys()) {
      if (key.startsWith(prefix)) await _store.delete(key);
    }
  }
}
