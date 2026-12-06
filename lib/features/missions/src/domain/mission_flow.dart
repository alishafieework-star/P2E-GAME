import 'models.dart';

/// Temporary Mission read models (D-197). The server chooses order and variant.
final class MissionWallet {
  const MissionWallet({
    required this.points,
    required this.coins,
    this.revision,
  });

  final int points;
  final int coins;
  final int? revision;
}

enum MissionIntent { open, launch, claim, filter, join, history }

final class MissionAction {
  const MissionAction({required this.intent, required this.targetId});

  final MissionIntent intent;
  final String targetId;
}

enum MissionOperationStatus { succeeded, rejected, pending }

final class MissionOperation {
  const MissionOperation({
    required this.requestId,
    required this.status,
    required this.fresh,
    required this.wallet,
    required this.rewardPoints,
    this.code,
  });

  final String requestId;
  final MissionOperationStatus status;
  final bool fresh;
  final MissionWallet wallet;
  final int rewardPoints;
  final String? code;

  bool get succeeded => status == MissionOperationStatus.succeeded;
}

final class MissionSlide {
  const MissionSlide({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.action,
    this.caption = '',
    this.description = '',
  });

  final String id;
  final String title;
  final Uri imageUrl;
  final MissionAction action;
  final String caption, description;
}

final class MissionCategory {
  const MissionCategory({
    required this.id,
    required this.title,
    required this.badge,
    required this.progress,
    this.summary = '',
    this.rewardPoints = 0,
    this.rewardTokens = 0,
    this.wide = false,
    this.completedCount,
    this.totalCount,
  });

  final String id;
  final String title;
  final int badge;
  final double progress;
  final String summary;
  final int rewardPoints, rewardTokens;
  final bool wide;
  final int? completedCount, totalCount;
}

enum MissionTaskState { active, ready, waiting, claimed, locked, ended }

final class MissionTask {
  const MissionTask({
    required this.id,
    required this.title,
    required this.state,
    required this.rewardId,
    required this.rewardPoints,
    required this.progress,
    this.questId,
    this.gameId,
    this.content = const MissionCardContent(),
  });

  final String id;
  final String title;
  final MissionTaskState state;
  final String rewardId;
  final int rewardPoints;
  final double progress;
  final String? questId;
  final String? gameId;
  final MissionCardContent content;
}

/// One label and value already formatted by the server.
final class MissionDetailRow {
  const MissionDetailRow({required this.label, required this.value});

  final String label;
  final String value;
}

/// One confirmation step. [done] is the server's state, not a local guess.
final class MissionStatusStep {
  const MissionStatusStep({required this.title, required this.done});

  final String title;
  final bool done;
}

/// Detail for the selected task id. Copy and rows come from that response.
final class MissionTaskDetail {
  const MissionTaskDetail({
    required this.id,
    required this.title,
    required this.state,
    required this.rewardId,
    required this.rewardPoints,
    required this.rows,
    required this.steps,
  });

  final String id;
  final String title;
  final MissionTaskState state;
  final String rewardId;
  final int rewardPoints;
  final List<MissionDetailRow> rows;
  final List<MissionStatusStep> steps;
}

sealed class MissionModule {
  const MissionModule(this.id, this.variant);

  final String id;
  final String variant;
}

final class MissionSliderModule extends MissionModule {
  const MissionSliderModule(super.id, super.variant, this.slides);

  final List<MissionSlide> slides;
}

final class MissionCategoryModule extends MissionModule {
  const MissionCategoryModule(super.id, super.variant, this.categories);

  final List<MissionCategory> categories;
}

enum MissionRewardKind { tokens, points }

final class MissionReward {
  const MissionReward({required this.kind, required this.amount});

  final MissionRewardKind kind;
  final int amount;
}

final class MissionAdExplanation {
  const MissionAdExplanation({required this.title, required this.reasons});

  final String title;
  final List<String> reasons;
}

/// Server-selected sponsorship. Launch always targets this quest's game (D-222).
final class MissionSponsoredQuestModule extends MissionModule {
  const MissionSponsoredQuestModule(
    super.id,
    super.variant, {
    required this.title,
    required this.gameId,
    required this.content,
    required this.action,
    required this.rewards,
    required this.explanation,
  });

  final String title, gameId;
  final MissionCardContent content;
  final MissionAction action;
  final List<MissionReward> rewards;
  final MissionAdExplanation explanation;
}

final class MissionTaskModule extends MissionModule {
  const MissionTaskModule(
    super.id,
    super.variant,
    this.tasks, {
    this.title = '',
  });

  final List<MissionTask> tasks;
  final String title;
}

final class MissionPage {
  const MissionPage({
    required this.accountId,
    required this.placement,
    required this.wallet,
    required this.modules,
    this.quests = const QuestBoard(quests: [], attentionCount: 0),
    this.title = '',
    this.subtitle = '',
  });

  final String accountId;
  final String placement;
  final MissionWallet wallet;
  final List<MissionModule> modules;
  final QuestBoard quests;
  final String title, subtitle;
}

enum MissionQuestState { active, completed, expired }

final class MissionQuestDetail {
  const MissionQuestDetail({
    required this.quest,
    required this.state,
    required this.rewardClaimed,
    this.rewardId,
    this.content = const MissionCardContent(),
    this.checklist = const [],
  });

  final Quest quest;
  final MissionQuestState state;
  final bool rewardClaimed;
  final String? rewardId;
  final MissionCardContent content;
  final List<MissionStatusStep> checklist;
}

enum PartnerAppState {
  installed,
  downloadable,
  downloading,
  cancelled,
  failed,
  updateRequired,
  web,
  notConfirmed,
}

enum PartnerAppAction { automatic, launch, claim }

final class PartnerApp {
  const PartnerApp({
    required this.id,
    required this.title,
    required this.state,
    this.progress,
    this.rewardId,
    this.rewardPoints = 0,
    this.rewardClaimed = false,
    this.content = const MissionCardContent(),
    this.primaryAction = PartnerAppAction.automatic,
  });

  final String id;
  final String title;
  final PartnerAppState state;
  final double? progress;
  final String? rewardId;
  final int rewardPoints;
  final bool rewardClaimed;
  final MissionCardContent content;
  final PartnerAppAction primaryAction;
}

final class MissionAppModule extends MissionModule {
  const MissionAppModule(super.id, super.variant, this.title, this.apps);

  final String title;
  final List<PartnerApp> apps;
}

enum PlatformIntent { open, launch, invite, claim }

final class PlatformEntry {
  const PlatformEntry({
    required this.id,
    required this.title,
    required this.intent,
    required this.targetId,
    this.content = const MissionCardContent(),
    this.quest,
  });

  final String id;
  final String title;
  final PlatformIntent intent;
  final String targetId;
  final MissionCardContent content;
  final Quest? quest;
}

final class MissionPlatformModule extends MissionModule {
  const MissionPlatformModule(
    super.id,
    super.variant,
    this.title,
    this.entries,
  );

  final String title;
  final List<PlatformEntry> entries;
}

final class InviteDetail {
  const InviteDetail({
    required this.code,
    required this.description,
    required this.progressLabel,
    required this.timing,
  });

  final String code;
  final String description;
  final String progressLabel;
  final String timing;
}

enum SurveyListing { inProgress, review, fresh, full }

enum MissionActionAppearance { accent, tonal }

final class SurveyItem {
  const SurveyItem({
    required this.id,
    required this.title,
    required this.listing,
    this.actionAppearance = MissionActionAppearance.accent,
    this.content = const MissionCardContent(),
  });

  final String id;
  final String title;
  final SurveyListing listing;
  final MissionActionAppearance actionAppearance;
  final MissionCardContent content;
}

final class MissionSurveyModule extends MissionModule {
  const MissionSurveyModule(super.id, super.variant, this.title, this.items);

  final String title;
  final List<SurveyItem> items;
}

final class QaItem {
  const QaItem({
    required this.id,
    required this.title,
    required this.availability,
    this.actionAppearance = MissionActionAppearance.accent,
    this.content = const MissionCardContent(),
  });

  final String id;
  final String title;
  final QaAvailability availability;
  final MissionActionAppearance actionAppearance;
  final MissionCardContent content;
}

final class MissionQaModule extends MissionModule {
  const MissionQaModule(super.id, super.variant, this.items, {this.title = ''});

  final List<QaItem> items;
  final String title;
}

enum QaAvailability { open, full, ended }

final class QaDetail {
  const QaDetail({
    required this.id,
    required this.title,
    required this.availability,
    this.content = const MissionCardContent(),
  });

  final String id;
  final String title;
  final QaAvailability availability;
  final MissionCardContent content;
}

enum SurveyQuestionKind { single, ratingText }

final class SurveyOption {
  const SurveyOption({required this.id, required this.title});

  final String id;
  final String title;
}

final class SurveyQuestion {
  const SurveyQuestion({
    required this.id,
    required this.kind,
    required this.options,
    this.title = '',
    this.subtitle = '',
  });

  final String id;
  final SurveyQuestionKind kind;
  final List<SurveyOption> options;
  final String title, subtitle;
}

enum SurveyOutcome { completed, screenedOut, review }

final class SurveyAnswer {
  const SurveyAnswer({required this.question, required this.optionId});
  final SurveyQuestion question;
  final String optionId;
}

final class SurveyAttempt {
  const SurveyAttempt({
    required this.id,
    required this.surveyId,
    required this.questionCount,
    required this.index,
    required this.fresh,
    this.question,
    this.outcome,
    this.content = const MissionCardContent(),
    this.answers = const [],
  });

  final String id;
  final String surveyId;
  final int questionCount;
  final int index;
  final bool fresh;
  final SurveyQuestion? question;
  final SurveyOutcome? outcome;
  final MissionCardContent content;
  final List<SurveyAnswer> answers;
}

final class CampaignDetail {
  const CampaignDetail({
    required this.id,
    required this.title,
    required this.joined,
    required this.launchTargetId,
    this.content = const MissionCardContent(),
  });

  final String id;
  final String title;
  final bool joined;
  final String launchTargetId;
  final MissionCardContent content;
}

enum MissionSelectionMode { single, multiple }

final class MissionFilterOption {
  const MissionFilterOption({
    required this.id,
    required this.title,
    this.resetsGroup = false,
    this.iconId,
  });

  final String id;
  final String title;

  /// Selecting this option clears the group. An empty group matches every item.
  final bool resetsGroup;

  /// Optional registry icon id supplied by the server. Unknown ids are ignored.
  final String? iconId;
}

final class MissionFilterGroup {
  const MissionFilterGroup({
    required this.id,
    required this.title,
    required this.mode,
    required this.defaultOptionIds,
    required this.options,
  });

  final String id;
  final String title;
  final MissionSelectionMode mode;
  final List<String> defaultOptionIds;
  final List<MissionFilterOption> options;
}

final class MissionFilterSchema {
  const MissionFilterSchema({required this.surface, required this.groups});

  final String surface;
  final List<MissionFilterGroup> groups;
}

final class MissionFilterResult {
  const MissionFilterResult({
    required this.surface,
    required this.selection,
    required this.itemIds,
  });

  final String surface;
  final Map<String, List<String>> selection;
  final List<String> itemIds;
}

/// Launch and install stay outside the widget. The app wires the adapter.
abstract interface class MissionLaunchPort {
  Future<void> launch({required String targetId, required String kind});
}

abstract interface class MissionInstallPort {
  Future<void> cancel(String appId);
}

/// Optional server-owned copy/artwork for an existing supported card layout.
final class MissionCardContent {
  const MissionCardContent({
    this.badgeLabel = '',
    this.badgeKind = MissionBadgeKind.timer,
    this.pageSubtitle = '',
    this.subtitle = '',
    this.subtitleMark = '',
    this.description = '',
    this.note = '',
    this.iconUrl,
    this.rewardTokens = 0,
    this.rows = const [],
    this.panels = const [],
    this.sections = const [],
    this.heading = '',
    this.rewardPoints = 0,
    this.progress,
    this.stepRewardFormats = const [],
  });
  final String subtitle, subtitleMark, description, note;
  final String badgeLabel;
  final MissionBadgeKind badgeKind;
  final String pageSubtitle;
  final Uri? iconUrl;
  final int rewardTokens;
  final List<MissionDetailRow> rows;
  final String heading;
  final int rewardPoints;
  final double? progress;
  final List<MissionPanelContent> panels;
  final List<MissionSectionContent> sections;
  final List<MissionRewardAmountFormat> stepRewardFormats;
}

/// Supported display formatting; it never changes the quest reward amount.
enum MissionRewardAmountFormat { automatic, gain, count }

/// A supported step panel; its state and copy are supplied by the API.
final class MissionPanelContent {
  const MissionPanelContent({
    required this.title,
    this.description = '',
    this.note = '',
    this.progress,
    this.rewardPoints = 0,
    this.rewardTokens = 0,
    this.action,
  });
  final String title, description, note;
  final double? progress;
  final int rewardPoints, rewardTokens;
  final MissionAction? action;
}

final class MissionSectionContent {
  const MissionSectionContent({
    required this.title,
    this.rows = const [],
    this.paragraphs = const [],
    this.presentation = MissionSectionPresentation.plain,
    this.instructions = const [],
    this.rewardLabel = '',
    this.reward = '',
    this.rewardCashIrr,
  });
  final String title;
  final List<MissionDetailRow> rows;
  final List<String> paragraphs;
  final MissionSectionPresentation presentation;
  final List<MissionInstruction> instructions;
  final String rewardLabel, reward;
  final int? rewardCashIrr;
}

enum MissionSectionPresentation {
  plain,
  surveyInstructions,
  instructions,
  receipt,
}

enum MissionBadgeKind { timer, full, warning, download, apps }

enum MissionInstructionKind {
  time,
  warning,
  privacy,
  verified,
  download,
  check,
}

final class MissionInstruction {
  const MissionInstruction({required this.kind, required this.text});
  final MissionInstructionKind kind;
  final String text;
}
