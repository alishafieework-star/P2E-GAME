import '../domain/help_models.dart';
import '../domain/help_repository.dart';

/// Development/test repository holding one account's Help Center in memory.
/// It mirrors docs/api/help-center/README.md and is never an authority for
/// business outcomes (D-184). Copy below is development fixture text taken
/// from the Master wireframes; production content comes from the server.
final class InMemoryHelpRepository implements HelpRepository {
  InMemoryHelpRepository({
    DateTime Function()? clock,
    List<HelpArticle>? articles,
    List<HelpTicket>? tickets,
    Map<String, List<HelpChatMessage>>? chats,
    this.latency = Duration.zero,
  }) : _clock = clock ?? DateTime.now,
       _articles = [...(articles ?? _seedArticles())],
       _tickets = [...(tickets ?? _seedTickets())],
       _chats = {
         for (final e in (chats ?? _seedChats()).entries) e.key: [...e.value],
       };

  final DateTime Function() _clock;
  final Duration latency;
  final List<HelpArticle> _articles;
  final List<HelpTicket> _tickets;
  final Map<String, List<HelpChatMessage>> _chats;
  int _counter = 0;

  /// Development: while true every call fails, like a dropped connection.
  bool offline = false;

  /// Ids of messages the server has accepted, to stay idempotent.
  final Map<String, HelpChatMessage> _byClientId = {};

  Future<T> _call<T>(T Function() body) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (offline) throw StateError('help_offline');
    return body();
  }

  List<HelpArticleSummary> get _summaries => [
    for (final a in _articles) a.summary,
  ];

  @override
  Future<HelpSupportContact> supportContact() => _call(
    () => const HelpSupportContact(
      phone: '9990',
      hours: '9:00–21:00',
      openNow: true,
      waitMinutes: 3,
      replyMinutes: 120,
      receiptReference: 'MG-482130',
      replyPhoneMask: '0912 ••• 4567',
    ),
  );

  @override
  Future<HelpHome> home() => _call(() {
    final replies = _tickets.where((t) => t.unread).length;
    return HelpHome(
      supportOnline: true,
      replyMinutes: 120,
      answerCount: _articles.length,
      topicCount: HelpDepartment.values.where((d) => d.hasAnswers).length,
      trending: const [
        HelpTrendingTopic(
          id: 'coins',
          label: 'Coins not added',
          query: 'coins not added',
        ),
        HelpTrendingTopic(
          id: 'package',
          label: 'Activate a package',
          query: 'package',
        ),
        HelpTrendingTopic(id: 'prize', label: 'Prize delivery', query: 'prize'),
        HelpTrendingTopic(id: 'refund', label: 'Refunds', query: 'refund'),
        HelpTrendingTopic(
          id: 'phone',
          label: 'Change phone number',
          query: 'phone number',
        ),
      ],
      recentTickets: _sortedTickets().take(2).toList(),
      newReplies: replies,
    );
  });

  @override
  Future<HelpFaqOverview> faqOverview() => _call(() {
    final sections = <HelpFaqSection>[];
    for (final d in HelpDepartment.values.where((d) => d.hasAnswers)) {
      final items = _summaries.where((s) => s.department == d).toList();
      if (items.isEmpty) continue;
      sections.add(
        HelpFaqSection(
          department: d,
          total: items.length,
          items: items.take(2).toList(),
        ),
      );
    }
    return HelpFaqOverview(
      totalAnswers: _articles.length,
      mostAsked: _summaries.take(3).toList(),
      sections: sections,
    );
  });

  static const _pageSize = 20;

  @override
  Future<HelpAnswerPage> answers({
    HelpDepartment? department,
    String? query,
    String? cursor,
  }) => _call(() {
    final needle = query?.trim().toLowerCase() ?? '';
    final all = [
      for (final s in _summaries)
        if ((department == null || s.department == department) &&
            (needle.isEmpty ||
                s.title.toLowerCase().contains(needle) ||
                s.topic.toLowerCase().contains(needle) ||
                (s.excerpt ?? '').toLowerCase().contains(needle)))
          s,
    ];
    final start = int.tryParse(cursor ?? '') ?? 0;
    final end = (start + _pageSize).clamp(0, all.length);
    return HelpAnswerPage(
      items: all.sublist(start.clamp(0, all.length), end),
      total: all.length,
      nextCursor: end < all.length ? '$end' : null,
    );
  });

  @override
  Future<HelpArticle> article(String id) => _call(() {
    final found = _articles.where((a) => a.summary.id == id);
    if (found.isEmpty) throw StateError('help_article_not_found');
    return found.first;
  });

  @override
  Future<void> sendFeedback(String articleId, {required bool helpful}) =>
      _call(() {
        final index = _articles.indexWhere((a) => a.summary.id == articleId);
        if (index < 0) throw StateError('help_article_not_found');
        if (helpful) {
          final a = _articles[index];
          _articles[index] = HelpArticle(
            summary: a.summary,
            intro: a.intro,
            steps: a.steps,
            updatedAt: a.updatedAt,
            minutesToRead: a.minutesToRead,
            helpfulCount: a.helpfulCount + 1,
            note: a.note,
            shortcut: a.shortcut,
            related: a.related,
          );
        }
      });

  List<HelpTicket> _sortedTickets() =>
      [..._tickets]..sort((a, b) => b.lastAt.compareTo(a.lastAt));

  @override
  Future<HelpTicketList> tickets() => _call(
    () => HelpTicketList(
      items: _sortedTickets(),
      newReplies: _tickets.where((t) => t.unread).length,
    ),
  );

  @override
  Future<List<HelpTopic>> topics(HelpDepartment department) => _call(
    () => [
      for (final t in _topics)
        if (t.department == department) t,
      HelpTopic(
        id: 'else-${department.name}',
        department: department,
        title: 'Something else',
        subtitle: 'Tell us in your own words',
      ),
    ],
  );

  @override
  Future<List<HelpArticleSummary>> suggestedAnswers(String topicId) => _call(
    () => [
      for (final s in _summaries)
        if (s.id.startsWith(topicId.split('-').first)) s,
    ].take(3).toList(),
  );

  @override
  Future<List<HelpOrderRef>> orders() => _call(
    () => const [
      HelpOrderRef(
        id: 'R-55120348',
        code: 'R-5512 0348',
        detail: '3 GB Internet',
      ),
      HelpOrderRef(
        id: 'R-56010042',
        code: 'R-5601 0042',
        detail: 'iPhone 18 Pro · 256 GB',
      ),
    ],
  );

  @override
  Future<HelpTicket> createTicket(NewTicketRequest request) => _call(() {
    if (!HelpAttachmentLimits.accepts(request.attachments)) {
      throw StateError('help_attachment_rejected');
    }
    final number = 20418 + ++_counter;
    final topic = _topics.where((t) => t.id == request.topicId);
    final ticket = HelpTicket(
      id: 't-$number',
      code: 'T-$number',
      title: topic.isEmpty ? 'Support request' : topic.first.title,
      department: request.department,
      status: HelpTicketStatus.waiting,
      lastAt: _clock(),
      preview: 'You: ${request.message}',
      orderRef: request.orderId,
      branches: [request.department],
    );
    _tickets.add(ticket);
    _chats[ticket.id] = [
      HelpChatMessage(
        id: 'm-$number-1',
        clientId: 'c-$number-1',
        ticketId: ticket.id,
        sender: HelpMessageSender.user,
        sentAt: _clock(),
        text: request.message,
        state: HelpMessageState.delivered,
        attachments: request.attachments,
      ),
    ];
    return ticket;
  });

  @override
  Future<HelpChatPage> chat(String ticketId, {String? olderThan}) => _call(() {
    final messages = _chats[ticketId];
    if (messages == null) throw StateError('help_ticket_not_found');
    final index = _tickets.indexWhere((t) => t.id == ticketId);
    if (index >= 0 && _tickets[index].unread) {
      _tickets[index] = _tickets[index].copyWith(unread: false);
    }
    return HelpChatPage(messages: [...messages]);
  });

  @override
  Future<HelpChatMessage> sendMessage(
    String ticketId, {
    required String clientId,
    required String text,
    List<HelpAttachment> attachments = const [],
  }) => _call(() {
    final done = _byClientId[clientId];
    if (done != null) return done;
    final messages = _chats[ticketId];
    if (messages == null) throw StateError('help_ticket_not_found');
    if (!HelpAttachmentLimits.accepts(attachments)) {
      throw StateError('help_attachment_rejected');
    }
    final saved = HelpChatMessage(
      id: 'm-${_counter++}-$clientId',
      clientId: clientId,
      ticketId: ticketId,
      sender: HelpMessageSender.user,
      sentAt: _clock(),
      text: text,
      state: HelpMessageState.delivered,
      attachments: attachments,
    );
    messages.add(saved);
    _byClientId[clientId] = saved;
    final index = _tickets.indexWhere((t) => t.id == ticketId);
    if (index >= 0) {
      _tickets[index] = _tickets[index].copyWith(
        status: HelpTicketStatus.waiting,
        lastAt: saved.sentAt,
        preview: 'You: $text',
      );
    }
    return saved;
  });

  @override
  Future<HelpTicket> addBranch(String ticketId, HelpDepartment department) =>
      _call(() {
        final index = _tickets.indexWhere((t) => t.id == ticketId);
        if (index < 0) throw StateError('help_ticket_not_found');
        final t = _tickets[index];
        if (t.branches.contains(department)) return t;
        return _tickets[index] = t.copyWith(
          branches: [...t.branches, department],
        );
      });

  /// Development: support answers a ticket (the server pushes it for real).
  void supportReplies(
    String ticketId,
    String text, {
    List<String> quick = const [],
  }) {
    final messages = _chats[ticketId];
    if (messages == null) return;
    final now = _clock();
    messages.add(
      HelpChatMessage(
        id: 'm-${_counter++}-support',
        clientId: 'support-$_counter',
        ticketId: ticketId,
        sender: HelpMessageSender.support,
        sentAt: now,
        text: text,
        state: HelpMessageState.read,
        quickReplies: quick,
      ),
    );
    final index = _tickets.indexWhere((t) => t.id == ticketId);
    if (index >= 0) {
      _tickets[index] = _tickets[index].copyWith(
        status: HelpTicketStatus.newReply,
        lastAt: now,
        preview: 'Support: $text',
        unread: true,
      );
    }
  }

  static const _topics = [
    HelpTopic(
      id: 'coins-missing',
      department: HelpDepartment.store,
      title: 'Coins not added after payment',
      subtitle: 'Paid but the coins are missing',
    ),
    HelpTopic(
      id: 'voucher-code',
      department: HelpDepartment.store,
      title: 'Voucher or discount code',
      subtitle: 'Code not accepted or expired',
    ),
    HelpTopic(
      id: 'package-inactive',
      department: HelpDepartment.store,
      title: 'MCI package not activated',
      subtitle: 'Data or minutes did not arrive',
    ),
    HelpTopic(
      id: 'prize-delivery',
      department: HelpDepartment.store,
      title: 'Physical prize delivery',
      subtitle: 'Shipping, address or tracking',
    ),
    HelpTopic(
      id: 'charged-twice',
      department: HelpDepartment.payments,
      title: 'I was charged twice',
      subtitle: 'Duplicate or failed payment',
    ),
    HelpTopic(
      id: 'progress-lost',
      department: HelpDepartment.missions,
      title: 'Progress did not count',
      subtitle: 'Rewards and QA tests',
    ),
    HelpTopic(
      id: 'game-crash',
      department: HelpDepartment.games,
      title: 'Game will not load',
      subtitle: 'Loading, crashes, in-game',
    ),
    HelpTopic(
      id: 'sign-in',
      department: HelpDepartment.account,
      title: 'Sign-in code missing',
      subtitle: 'Sign in, phone, profile',
    ),
  ];

  static HelpArticleSummary _s(
    String id,
    HelpDepartment d,
    String topic,
    String title, [
    String? excerpt,
  ]) => HelpArticleSummary(
    id: id,
    department: d,
    topic: topic,
    title: title,
    excerpt: excerpt,
  );

  static List<HelpArticle> _seedArticles() {
    final list = [
      _s(
        'coins-late',
        HelpDepartment.store,
        'Coins',
        "My coins didn't arrive after paying",
        'Coins usually land within 5 minutes. If not, check the payment in Store History first.',
      ),
      _s(
        'package-inactive',
        HelpDepartment.store,
        'MCI packages',
        "My package isn't active on my line",
        'Packages switch on within 10 minutes. An MCI outage can delay it; we credit you back.',
      ),
      _s(
        'charged-twice',
        HelpDepartment.payments,
        'Refunds',
        'I was charged twice',
        'A failed payment returns to your card within 72 hours.',
      ),
      _s(
        'prize-arrive',
        HelpDepartment.store,
        'Prizes',
        'When will my prize arrive?',
        'Prizes ship within 3 working days after your ID check.',
      ),
      _s(
        'voucher',
        HelpDepartment.store,
        'Vouchers',
        "My voucher code doesn't work",
        'Each code works once and only before it expires.',
      ),
      _s(
        'bill-fail',
        HelpDepartment.payments,
        'Mobile bill',
        'Why did my mobile bill payment fail?',
        'Mobile bill needs enough credit on your MCI line.',
      ),
      _s(
        'withdraw',
        HelpDepartment.payments,
        'Wallet',
        'Can I withdraw my wallet?',
        'Only money you add by bank card can go back to your bank.',
      ),
      _s(
        'progress',
        HelpDepartment.missions,
        'Rewards',
        "My mission progress didn't count",
        'Progress syncs after the game confirms the round.',
      ),
      _s(
        'bug-reward',
        HelpDepartment.missions,
        'QA tests',
        'How are bug reports rewarded?',
        'Confirmed bugs pay when the studio approves them.',
      ),
      _s(
        'sign-in-code',
        HelpDepartment.account,
        'Sign-in',
        "I don't get the sign-in code",
        'Codes arrive by SMS within a minute.',
      ),
      _s(
        'change-phone',
        HelpDepartment.account,
        'Phone',
        'How do I change my phone number?',
        'Go to Settings, Password and security.',
      ),
      _s(
        'game-load',
        HelpDepartment.games,
        'Loading',
        'The game freezes while loading',
        'Check your connection and free storage, then reopen the game.',
      ),
    ];
    return [
      for (final s in list)
        HelpArticle(
          summary: s,
          intro: s.excerpt ?? s.title,
          steps: const [
            HelpArticleStep(
              title: 'Check the payment',
              body: 'Open Store, then History. If it shows Failed, the bank returns the money within 72 hours.',
            ),
            HelpArticleStep(
              title: 'Refresh your wallet',
              body: 'On Wallet, pull down to refresh.',
            ),
            HelpArticleStep(
              title: 'Give it 10 minutes',
              body: 'Bank confirmations can lag at busy times.',
            ),
            HelpArticleStep(
              title: 'Still missing?',
              body:
                  'Tap No below. Your receipt reference goes with the ticket.',
            ),
          ],
          updatedAt: DateTime.utc(2026, 12, 10),
          minutesToRead: 2,
          helpfulCount: 1240,
          note: s.id == 'coins-late'
              ? "Don't pay twice for the same pack. A second payment isn't merged with the first."
              : null,
          shortcut: s.id == 'coins-late'
              ? const HelpArticleShortcut(
                  label: 'Open purchase history',
                  link: '/shop',
                )
              : null,
          related: [
            for (final r in list)
              if (r.id != s.id && r.department == s.department) r,
          ].take(3).toList(),
        ),
    ];
  }

  static List<HelpTicket> _seedTickets() => [
    HelpTicket(
      id: 't-20418',
      code: 'T-20418',
      title: 'Package not activated',
      department: HelpDepartment.store,
      status: HelpTicketStatus.newReply,
      lastAt: DateTime.utc(2026, 12, 12, 20, 2),
      preview: 'Support: MCI had a short outage on your line',
      unread: true,
      orderRef: 'R-5512 0348',
      branches: const [HelpDepartment.store, HelpDepartment.payments],
    ),
    HelpTicket(
      id: 't-20301',
      code: 'T-20301',
      title: 'Coins not added after payment',
      department: HelpDepartment.store,
      status: HelpTicketStatus.waiting,
      lastAt: DateTime.utc(2026, 12, 12, 12, 20),
      preview: 'You: I paid with my card but the coins…',
      branches: const [HelpDepartment.store],
    ),
    HelpTicket(
      id: 't-20250',
      code: 'T-20250',
      title: 'Game will not load',
      department: HelpDepartment.games,
      status: HelpTicketStatus.waiting,
      lastAt: DateTime.utc(2026, 12, 8),
      preview: 'You: It freezes at 90% while loading.',
      branches: const [HelpDepartment.games],
    ),
    HelpTicket(
      id: 't-20111',
      code: 'T-20111',
      title: 'Voucher code not working',
      department: HelpDepartment.store,
      status: HelpTicketStatus.solved,
      lastAt: DateTime.utc(2026, 12, 11),
      preview: 'Support: Here is a fresh code: COIN20-9KX2',
      branches: const [HelpDepartment.store],
    ),
    HelpTicket(
      id: 't-20044',
      code: 'T-20044',
      title: 'Mission progress not counted',
      department: HelpDepartment.missions,
      status: HelpTicketStatus.solved,
      lastAt: DateTime.utc(2026, 11, 16),
      preview: 'Support: Fixed, your 150 pts are in.',
      branches: const [HelpDepartment.missions],
    ),
    HelpTicket(
      id: 't-19980',
      code: 'T-19980',
      title: 'Charged twice',
      department: HelpDepartment.payments,
      status: HelpTicketStatus.solved,
      lastAt: DateTime.utc(2026, 11, 2),
      preview: 'Support: The extra charge was refunded.',
      branches: const [HelpDepartment.payments],
    ),
  ];

  static Map<String, List<HelpChatMessage>> _seedChats() => {
    't-20418': [
      HelpChatMessage(
        id: 'm-1',
        clientId: 'c-1',
        ticketId: 't-20418',
        sender: HelpMessageSender.user,
        sentAt: DateTime.utc(2026, 12, 12, 19, 10),
        text:
            'I did not get an SMS from MCI and my data balance did not change.',
        state: HelpMessageState.read,
      ),
      HelpChatMessage(
        id: 'm-2',
        clientId: 'c-2',
        ticketId: 't-20418',
        sender: HelpMessageSender.support,
        sentAt: DateTime.utc(2026, 12, 12, 20, 2),
        text: 'Hi! MCI had a short outage on your line, so the package could not be activated. Your 5,000 pts are back and you can redeem it again now.',
        state: HelpMessageState.read,
        quickReplies: const [
          'Redeem it again',
          'My problem is solved',
          'Still not working',
        ],
      ),
    ],
  };
}
