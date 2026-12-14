/// Departments double as FAQ categories and ticket departments (Master
/// `20453:178811` chips, `20433:226033` grid). `other` only exists for tickets.
enum HelpDepartment {
  store,
  payments,
  missions,
  games,
  account,
  other;

  /// FAQ chips list everything except "Other".
  bool get hasAnswers => this != other;
}

/// One row in a FAQ list (Master "FAQ · …" instance).
final class HelpArticleSummary {
  const HelpArticleSummary({
    required this.id,
    required this.department,
    required this.topic,
    required this.title,
    this.excerpt,
  });

  final String id;
  final HelpDepartment department;

  /// Sub-topic shown in the breadcrumb and the eyebrow ("Coins", "Refunds").
  final String topic;
  final String title;
  final String? excerpt;
}

final class HelpArticleStep {
  const HelpArticleStep({required this.title, required this.body});
  final String title;
  final String body;
}

/// A link the article offers (Master "Open purchase history").
final class HelpArticleShortcut {
  const HelpArticleShortcut({required this.label, required this.link});
  final String label;

  /// In-app path, opened through `openAppLink`; never an outside URL.
  final String link;
}

final class HelpArticle {
  const HelpArticle({
    required this.summary,
    required this.intro,
    required this.steps,
    required this.updatedAt,
    this.minutesToRead = 1,
    this.helpfulCount = 0,
    this.note,
    this.shortcut,
    this.related = const [],
  });

  final HelpArticleSummary summary;
  final String intro;
  final List<HelpArticleStep> steps;
  final DateTime updatedAt;
  final int minutesToRead;
  final int helpfulCount;
  final String? note;
  final HelpArticleShortcut? shortcut;
  final List<HelpArticleSummary> related;
}

/// A page of answers, for a department filter or a search.
final class HelpAnswerPage {
  const HelpAnswerPage({
    required this.items,
    required this.total,
    this.nextCursor,
  });
  final List<HelpArticleSummary> items;
  final int total;
  final String? nextCursor;
}

/// The FAQ landing page: "Most asked" plus a short section per department.
final class HelpFaqOverview {
  const HelpFaqOverview({
    required this.totalAnswers,
    required this.mostAsked,
    required this.sections,
  });
  final int totalAnswers;
  final List<HelpArticleSummary> mostAsked;
  final List<HelpFaqSection> sections;
}

final class HelpFaqSection {
  const HelpFaqSection({
    required this.department,
    required this.total,
    required this.items,
  });
  final HelpDepartment department;
  final int total;
  final List<HelpArticleSummary> items;
}

final class HelpTrendingTopic {
  const HelpTrendingTopic({
    required this.id,
    required this.label,
    required this.query,
  });
  final String id;
  final String label;
  final String query;
}

enum HelpTicketStatus { newReply, waiting, solved }

final class HelpTopic {
  const HelpTopic({
    required this.id,
    required this.department,
    required this.title,
    required this.subtitle,
  });
  final String id;
  final HelpDepartment department;
  final String title;
  final String subtitle;
}

final class HelpTicket {
  const HelpTicket({
    required this.id,
    required this.code,
    required this.title,
    required this.department,
    required this.status,
    required this.lastAt,
    this.preview,
    this.unread = false,
    this.orderRef,
    this.branches = const [],
  });

  final String id;

  /// Human reference, "T-20418".
  final String code;
  final String title;
  final HelpDepartment department;
  final HelpTicketStatus status;
  final DateTime lastAt;

  /// Last message, "Support: …" or "You: …".
  final String? preview;
  final bool unread;
  final String? orderRef;

  /// Linked chats in the same group ("Packages", "Payments").
  final List<HelpDepartment> branches;

  HelpTicket copyWith({
    HelpTicketStatus? status,
    DateTime? lastAt,
    String? preview,
    bool? unread,
    List<HelpDepartment>? branches,
  }) => HelpTicket(
    id: id,
    code: code,
    title: title,
    department: department,
    status: status ?? this.status,
    lastAt: lastAt ?? this.lastAt,
    preview: preview ?? this.preview,
    unread: unread ?? this.unread,
    orderRef: orderRef,
    branches: branches ?? this.branches,
  );
}

final class HelpTicketList {
  const HelpTicketList({required this.items, required this.newReplies});
  final List<HelpTicket> items;
  final int newReplies;
}

final class HelpHome {
  const HelpHome({
    required this.supportOnline,
    required this.replyMinutes,
    required this.answerCount,
    required this.topicCount,
    required this.trending,
    required this.recentTickets,
    required this.newReplies,
  });
  final bool supportOnline;
  final int replyMinutes;
  final int answerCount;
  final int topicCount;
  final List<HelpTrendingTopic> trending;
  final List<HelpTicket> recentTickets;
  final int newReplies;
}

/// An order the ticket can point at ("Related order (optional)").
final class HelpOrderRef {
  const HelpOrderRef({
    required this.id,
    required this.code,
    required this.detail,
  });
  final String id;

  /// Human reference, "R-5512 0348".
  final String code;

  /// What was ordered, "3 GB Internet".
  final String detail;

  String get label => '$code · $detail';
}

enum HelpAttachmentKind { image, pdf }

/// Files are limited by the product (Master `20862:203181`): 3 per message,
/// 5 MB each. Master also says PDF; the owner chose images only (D-477).
abstract final class HelpAttachmentLimits {
  static const maxFiles = 3;
  static const maxBytes = 5 * 1024 * 1024;

  /// True when a message may carry [files]: pictures only, within the limits.
  static bool accepts(List<HelpAttachment> files) =>
      files.length <= maxFiles &&
      files.every((a) => a.kind == HelpAttachmentKind.image && a.withinLimit);
}

final class HelpAttachment {
  const HelpAttachment({
    required this.id,
    required this.name,
    required this.kind,
    required this.sizeBytes,
    this.url,
  });
  final String id;
  final String name;
  final HelpAttachmentKind kind;
  final int sizeBytes;

  /// Server address once uploaded; null while only on this device.
  final String? url;

  bool get withinLimit => sizeBytes <= HelpAttachmentLimits.maxBytes;
}

enum HelpMessageSender { user, support }

/// Delivery state of a message the user sent. Support messages are always
/// [read] from the user's side.
enum HelpMessageState { sending, sent, delivered, read, failed }

final class HelpChatMessage {
  const HelpChatMessage({
    required this.id,
    required this.clientId,
    required this.ticketId,
    required this.sender,
    required this.sentAt,
    this.text = '',
    this.state = HelpMessageState.sent,
    this.attachments = const [],
    this.quickReplies = const [],
  });

  /// Server id; equal to [clientId] until the server confirms.
  final String id;

  /// Chosen on the device so a retry never duplicates the message.
  final String clientId;
  final String ticketId;
  final HelpMessageSender sender;
  final DateTime sentAt;
  final String text;
  final HelpMessageState state;
  final List<HelpAttachment> attachments;

  /// Suggested answers under a support message.
  final List<String> quickReplies;

  bool get pending =>
      state == HelpMessageState.sending || state == HelpMessageState.failed;

  HelpChatMessage copyWith({
    String? id,
    HelpMessageState? state,
    List<HelpAttachment>? attachments,
    List<String>? quickReplies,
  }) => HelpChatMessage(
    id: id ?? this.id,
    clientId: clientId,
    ticketId: ticketId,
    sender: sender,
    sentAt: sentAt,
    text: text,
    state: state ?? this.state,
    attachments: attachments ?? this.attachments,
    quickReplies: quickReplies ?? this.quickReplies,
  );
}

final class HelpChatPage {
  const HelpChatPage({required this.messages, this.olderCursor});

  /// Oldest first.
  final List<HelpChatMessage> messages;

  /// Null when nothing older exists.
  final String? olderCursor;
}

final class NewTicketRequest {
  const NewTicketRequest({
    required this.department,
    required this.message,
    this.topicId,
    this.orderId,
    this.attachments = const [],
    this.openedAnswerIds = const [],
  });
  final HelpDepartment department;
  final String? topicId;
  final String? orderId;
  final String message;
  final List<HelpAttachment> attachments;

  /// Answers the user read first; they travel with the ticket.
  final List<String> openedAnswerIds;
}

/// How to reach support by phone (Master Call Support sheet `20457:180297`).
/// Every value is server-owned display content (D-184).
final class HelpSupportContact {
  const HelpSupportContact({
    required this.phone,
    required this.hours,
    required this.openNow,
    this.waitMinutes,
    this.replyMinutes,
    this.receiptReference,
    this.replyPhoneMask,
  });

  /// Short dial code or number, shown exactly as the server sends it.
  final String phone;

  /// Opening hours, "9:00–21:00".
  final String hours;
  final bool openNow;

  /// Typical wait on the phone, in minutes, when the server knows it.
  final int? waitMinutes;

  /// Typical ticket reply time, in minutes.
  final int? replyMinutes;

  /// The agent asks for this reference (the player's latest receipt).
  final String? receiptReference;

  /// The account's phone number with the middle hidden, "0912 ••• 4567".
  /// Replies to tickets also go there by SMS.
  final String? replyPhoneMask;
}
