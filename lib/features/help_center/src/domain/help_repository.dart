import 'help_models.dart';

/// The Help Center server contract (docs/api/help-center/README.md). Content,
/// order and outcomes belong to the backend (D-184); this port never decides.
abstract interface class HelpRepository {
  Future<HelpHome> home();
  Future<HelpSupportContact> supportContact();
  Future<HelpFaqOverview> faqOverview();

  /// Answers of one department, or a search over all when [query] is set.
  Future<HelpAnswerPage> answers({
    HelpDepartment? department,
    String? query,
    String? cursor,
  });
  Future<HelpArticle> article(String id);
  Future<void> sendFeedback(String articleId, {required bool helpful});

  Future<HelpTicketList> tickets();
  Future<List<HelpTopic>> topics(HelpDepartment department);
  Future<List<HelpArticleSummary>> suggestedAnswers(String topicId);
  Future<List<HelpOrderRef>> orders();
  Future<HelpTicket> createTicket(NewTicketRequest request);

  Future<HelpChatPage> chat(String ticketId, {String? olderThan});

  /// Idempotent on [clientId]: sending the same id twice stores one message.
  Future<HelpChatMessage> sendMessage(
    String ticketId, {
    required String clientId,
    required String text,
    List<HelpAttachment> attachments = const [],
  });
  Future<HelpTicket> addBranch(String ticketId, HelpDepartment department);
}
