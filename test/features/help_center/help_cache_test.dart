import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/core/storage/account_json_store.dart';
import 'package:mygame_p2e/core/storage/json_store.dart';
import 'package:mygame_p2e/features/help_center/help_center.dart';
import 'package:mygame_p2e/features/help_center/help_center_data.dart';

class _MapStore implements JsonStore {
  final data = <String, String>{};
  @override
  Future<String?> read(String key) async => data[key];
  @override
  Future<void> write(String key, String value) async => data[key] = value;
  @override
  Future<void> delete(String key) async => data.remove(key);
  @override
  Future<List<String>> keys() async => data.keys.toList();
}

HelpChatMessage _msg(int i, {HelpMessageState state = HelpMessageState.sent}) =>
    HelpChatMessage(
      id: 'm$i',
      clientId: 'c$i',
      ticketId: 't1',
      sender: HelpMessageSender.user,
      sentAt: DateTime.utc(2026, 12, 12, 10, i % 60),
      text: 'hello $i',
      state: state,
    );

void main() {
  late _MapStore store;
  late JsonHelpCache cache;
  late InMemoryHelpRepository repo;

  setUp(() {
    store = _MapStore();
    cache = JsonHelpCache(store, clock: () => DateTime.utc(2026, 12, 12));
    repo = InMemoryHelpRepository(clock: () => DateTime.utc(2026, 12, 12, 21));
  });

  test('faq and article round-trip with their save time', () async {
    final faq = await repo.faqOverview();
    await cache.writeFaq('en', faq);
    final read = await cache.readFaq('en');
    expect(read!.savedAt, DateTime.utc(2026, 12, 12));
    expect(read.value.totalAnswers, faq.totalAnswers);
    expect(
      read.value.sections.first.items.first.title,
      faq.sections.first.items.first.title,
    );
    expect(await cache.readFaq('fa'), isNull, reason: 'locale is part of key');

    final article = await repo.article('coins-late');
    await cache.writeArticle('en', article);
    final back = (await cache.readArticle('en', 'coins-late'))!.value;
    expect(back.steps.length, article.steps.length);
    expect(back.shortcut!.link, '/shop');
    expect(back.updatedAt, article.updatedAt);
  });

  test('only the most recent articles are kept', () async {
    final article = await repo.article('coins-late');
    for (var i = 0; i < HelpCacheLimits.maxArticles + 3; i++) {
      await cache.writeArticle(
        'en',
        HelpArticle(
          summary: HelpArticleSummary(
            id: 'a$i',
            department: HelpDepartment.store,
            topic: 'x',
            title: 'T$i',
          ),
          intro: 'i',
          steps: article.steps,
          updatedAt: article.updatedAt,
        ),
      );
    }
    expect(await cache.readArticle('en', 'a0'), isNull);
    expect(await cache.readArticle('en', 'a2'), isNull);
    expect(await cache.readArticle('en', 'a3'), isNotNull);
    expect(
      await cache.readArticle('en', 'a${HelpCacheLimits.maxArticles + 2}'),
      isNotNull,
    );
  });

  test('tickets round-trip and are capped', () async {
    await cache.writeTickets(await repo.tickets());
    final read = (await cache.readTickets())!.value;
    expect(read.items.length, 6);
    expect(read.newReplies, 1);
    expect(read.items.first.branches, isNotEmpty);
  });

  test(
    'chat keeps the newest 200 and unsent messages come back failed',
    () async {
      await cache.writeChat('t1', [
        for (var i = 0; i < 230; i++)
          _msg(
            i,
            state: i == 229 ? HelpMessageState.sending : HelpMessageState.read,
          ),
      ]);
      final read = (await cache.readChat('t1'))!.value;
      expect(read.length, HelpCacheLimits.maxChatMessages);
      expect(read.first.id, 'm30');
      expect(read.last.state, HelpMessageState.failed);
      expect(read.last.pending, isTrue);
    },
  );

  test(
    'drafts save, clear when emptied, and clear() removes everything',
    () async {
      await cache.writeDraft('t1', 'half a thought');
      expect(await cache.readDraft('t1'), 'half a thought');
      await cache.writeDraft('t1', '');
      expect(await cache.readDraft('t1'), isNull);

      await cache.writeFaq('en', await repo.faqOverview());
      await cache.writeDraft('new-ticket', 'x');
      store.data['other/key'] = 'keep';
      await cache.clear();
      expect(store.data.keys, ['other/key']);
    },
  );

  test('a damaged or unknown copy reads as missing', () async {
    store.data['help/faq/en'] = '{not json';
    expect(await cache.readFaq('en'), isNull);
    store.data['help/tickets'] =
        '{"v":2,"saved":"2026-01-01T00:00:00Z","data":{}}';
    expect(await cache.readTickets(), isNull);
  });

  test('accounts never see each other\'s copy', () async {
    final a = JsonHelpCache(AccountJsonStore(store, 'a'));
    final b = JsonHelpCache(AccountJsonStore(store, 'b'));
    await a.writeFaq('en', await repo.faqOverview());
    await a.writeDraft('t1', 'secret');
    expect(await b.readFaq('en'), isNull);
    expect(await b.readDraft('t1'), isNull);
    await a.clear();
    expect(await a.readFaq('en'), isNull);
  });
}
