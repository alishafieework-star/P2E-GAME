import '../domain/help_models.dart';

/// JSON shape of the on-device copy. Unknown or damaged data decodes to null
/// so the caller falls back to the server.
abstract final class HelpCodec {
  static T _enum<T extends Enum>(List<T> values, Object? name) =>
      values.firstWhere((e) => e.name == name);

  static Map<String, Object?> summary(HelpArticleSummary s) => {
    'id': s.id,
    'dep': s.department.name,
    'topic': s.topic,
    'title': s.title,
    'excerpt': s.excerpt,
  };

  static HelpArticleSummary decodeSummary(Map<String, Object?> j) =>
      HelpArticleSummary(
        id: j['id']! as String,
        department: _enum(HelpDepartment.values, j['dep']),
        topic: j['topic']! as String,
        title: j['title']! as String,
        excerpt: j['excerpt'] as String?,
      );

  static List<HelpArticleSummary> _summaries(Object? raw) => [
    for (final e in raw! as List)
      decodeSummary((e as Map).cast<String, Object?>()),
  ];

  static Map<String, Object?> faq(HelpFaqOverview o) => {
    'total': o.totalAnswers,
    'most': [for (final s in o.mostAsked) summary(s)],
    'sections': [
      for (final s in o.sections)
        {
          'dep': s.department.name,
          'total': s.total,
          'items': [for (final i in s.items) summary(i)],
        },
    ],
  };

  static HelpFaqOverview decodeFaq(Map<String, Object?> j) => HelpFaqOverview(
    totalAnswers: j['total']! as int,
    mostAsked: _summaries(j['most']),
    sections: [
      for (final e in j['sections']! as List)
        HelpFaqSection(
          department: _enum(HelpDepartment.values, (e as Map)['dep']),
          total: e['total'] as int,
          items: _summaries(e['items']),
        ),
    ],
  );

  static Map<String, Object?> article(HelpArticle a) => {
    'summary': summary(a.summary),
    'intro': a.intro,
    'steps': [
      for (final s in a.steps) {'title': s.title, 'body': s.body},
    ],
    'updated': a.updatedAt.toUtc().toIso8601String(),
    'minutes': a.minutesToRead,
    'helpful': a.helpfulCount,
    'note': a.note,
    'shortcut': a.shortcut == null
        ? null
        : {'label': a.shortcut!.label, 'link': a.shortcut!.link},
    'related': [for (final r in a.related) summary(r)],
  };

  static HelpArticle decodeArticle(Map<String, Object?> j) {
    final shortcut = j['shortcut'] as Map?;
    return HelpArticle(
      summary: decodeSummary((j['summary']! as Map).cast<String, Object?>()),
      intro: j['intro']! as String,
      steps: [
        for (final s in j['steps']! as List)
          HelpArticleStep(
            title: (s as Map)['title'] as String,
            body: s['body'] as String,
          ),
      ],
      updatedAt: DateTime.parse(j['updated']! as String),
      minutesToRead: j['minutes']! as int,
      helpfulCount: j['helpful']! as int,
      note: j['note'] as String?,
      shortcut: shortcut == null
          ? null
          : HelpArticleShortcut(
              label: shortcut['label'] as String,
              link: shortcut['link'] as String,
            ),
      related: _summaries(j['related']),
    );
  }

  static Map<String, Object?> ticket(HelpTicket t) => {
    'id': t.id,
    'code': t.code,
    'title': t.title,
    'dep': t.department.name,
    'status': t.status.name,
    'at': t.lastAt.toUtc().toIso8601String(),
    'preview': t.preview,
    'unread': t.unread,
    'order': t.orderRef,
    'branches': [for (final b in t.branches) b.name],
  };

  static HelpTicket decodeTicket(Map<String, Object?> j) => HelpTicket(
    id: j['id']! as String,
    code: j['code']! as String,
    title: j['title']! as String,
    department: _enum(HelpDepartment.values, j['dep']),
    status: _enum(HelpTicketStatus.values, j['status']),
    lastAt: DateTime.parse(j['at']! as String),
    preview: j['preview'] as String?,
    unread: j['unread']! as bool,
    orderRef: j['order'] as String?,
    branches: [
      for (final b in j['branches']! as List) _enum(HelpDepartment.values, b),
    ],
  );

  static Map<String, Object?> attachment(HelpAttachment a) => {
    'id': a.id,
    'name': a.name,
    'kind': a.kind.name,
    'size': a.sizeBytes,
    'url': a.url,
  };

  static HelpAttachment decodeAttachment(Map<String, Object?> j) =>
      HelpAttachment(
        id: j['id']! as String,
        name: j['name']! as String,
        kind: _enum(HelpAttachmentKind.values, j['kind']),
        sizeBytes: j['size']! as int,
        url: j['url'] as String?,
      );

  static Map<String, Object?> message(HelpChatMessage m) => {
    'id': m.id,
    'client': m.clientId,
    'ticket': m.ticketId,
    'from': m.sender.name,
    'at': m.sentAt.toUtc().toIso8601String(),
    'text': m.text,
    'state': m.state.name,
    'files': [for (final a in m.attachments) attachment(a)],
    'quick': m.quickReplies,
  };

  static HelpChatMessage decodeMessage(Map<String, Object?> j) {
    final state = _enum(HelpMessageState.values, j['state']);
    return HelpChatMessage(
      id: j['id']! as String,
      clientId: j['client']! as String,
      ticketId: j['ticket']! as String,
      sender: _enum(HelpMessageSender.values, j['from']),
      sentAt: DateTime.parse(j['at']! as String),
      text: j['text']! as String,
      // The app closed before the server answered: let the user retry.
      state: state == HelpMessageState.sending
          ? HelpMessageState.failed
          : state,
      attachments: [
        for (final a in j['files']! as List)
          decodeAttachment((a as Map).cast<String, Object?>()),
      ],
      quickReplies: [for (final q in j['quick']! as List) q as String],
    );
  }
}
