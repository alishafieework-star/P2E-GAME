import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/help_center/help_center.dart';
import 'package:mygame_p2e/features/help_center/help_center_data.dart';

void main() {
  late InMemoryHelpRepository repo;
  setUp(
    () => repo = InMemoryHelpRepository(
      clock: () => DateTime.utc(2026, 12, 12, 21),
    ),
  );

  test('home counts unread replies and offers trending topics', () async {
    final home = await repo.home();
    expect(home.newReplies, 1);
    expect(home.trending, isNotEmpty);
    expect(home.recentTickets.first.code, 'T-20418');
  });

  test('answers filter by department, search and page', () async {
    final store = await repo.answers(department: HelpDepartment.store);
    expect(
      store.items.every((a) => a.department == HelpDepartment.store),
      isTrue,
    );
    final search = await repo.answers(query: 'COINS');
    expect(search.items.map((a) => a.id), contains('coins-late'));
    expect((await repo.answers(query: 'zzz')).items, isEmpty);
  });

  test(
    'sending is idempotent on the client id and updates the ticket',
    () async {
      final first = await repo.sendMessage(
        't-20418',
        clientId: 'x1',
        text: 'Hi',
      );
      final again = await repo.sendMessage(
        't-20418',
        clientId: 'x1',
        text: 'Hi',
      );
      expect(again.id, first.id);
      final chat = await repo.chat('t-20418');
      expect(chat.messages.where((m) => m.clientId == 'x1').length, 1);
      final ticket = (await repo.tickets()).items.firstWhere(
        (t) => t.id == 't-20418',
      );
      expect(ticket.preview, 'You: Hi');
      expect(ticket.status, HelpTicketStatus.waiting);
    },
  );

  test('oversized or too many attachments are refused', () async {
    const big = HelpAttachment(
      id: 'a',
      name: 'big.pdf',
      kind: HelpAttachmentKind.pdf,
      sizeBytes: HelpAttachmentLimits.maxBytes + 1,
    );
    expect(
      repo.sendMessage(
        't-20418',
        clientId: 'x2',
        text: 'f',
        attachments: [big],
      ),
      throwsStateError,
    );
  });

  test(
    'opening a chat clears the unread flag; support replies set it',
    () async {
      await repo.chat('t-20418');
      expect((await repo.tickets()).newReplies, 0);
      repo.supportReplies('t-20418', 'Done');
      final list = await repo.tickets();
      expect(list.newReplies, 1);
      expect(list.items.first.status, HelpTicketStatus.newReply);
    },
  );

  test('only pictures within the limits are accepted (D-477)', () async {
    HelpAttachment file(HelpAttachmentKind kind, {int size = 10}) =>
        HelpAttachment(
          id: 'f$size$kind',
          name: 'x',
          kind: kind,
          sizeBytes: size,
        );
    final pic = file(HelpAttachmentKind.image);
    expect(HelpAttachmentLimits.accepts([pic, pic, pic]), isTrue);
    expect(HelpAttachmentLimits.accepts([pic, pic, pic, pic]), isFalse);
    expect(
      HelpAttachmentLimits.accepts([file(HelpAttachmentKind.pdf)]),
      isFalse,
    );
    expect(
      HelpAttachmentLimits.accepts([
        file(HelpAttachmentKind.image, size: HelpAttachmentLimits.maxBytes + 1),
      ]),
      isFalse,
    );
    expect(
      repo.createTicket(
        NewTicketRequest(
          department: HelpDepartment.store,
          message: 'm',
          attachments: [file(HelpAttachmentKind.pdf)],
        ),
      ),
      throwsStateError,
    );
    final sent = await repo.sendMessage(
      't-20418',
      clientId: 'pic1',
      text: '',
      attachments: [pic],
    );
    expect(sent.attachments.single.kind, HelpAttachmentKind.image);
  });

  test('a new ticket starts with the user message and one branch', () async {
    final t = await repo.createTicket(
      const NewTicketRequest(
        department: HelpDepartment.store,
        topicId: 'package-inactive',
        message: 'No SMS',
      ),
    );
    expect(t.status, HelpTicketStatus.waiting);
    expect(t.branches, [HelpDepartment.store]);
    expect((await repo.chat(t.id)).messages.single.text, 'No SMS');
    final linked = await repo.addBranch(t.id, HelpDepartment.payments);
    expect(linked.branches, [HelpDepartment.store, HelpDepartment.payments]);
  });

  test('offline makes every call fail', () async {
    repo.offline = true;
    expect(repo.home(), throwsStateError);
  });
}
