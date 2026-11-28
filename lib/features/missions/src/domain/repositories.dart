import 'package:mygame_p2e/core/errors/app_failure.dart';

import 'mission_flow.dart';
import 'models.dart';

abstract interface class QuestsRepository {
  Future<Result<QuestBoard>> board();
}

/// Flow reads and mutations for the temporary `/v1/missions` contract (D-197).
///
/// [accountBalance] and [accountQuests] are the last confirmed server snapshot
/// for this repository's account. They stay null until that snapshot arrives.
abstract interface class MissionsRepository {
  MissionWallet? get accountBalance;
  QuestBoard? get accountQuests;
  int get accountEpoch;

  void clearAccount();

  Future<Result<MissionPage>> page({String placement = 'mission'});

  Future<Result<MissionTaskDetail>> task(String id);

  Future<Result<MissionQuestDetail>> quest(String id);

  Future<Result<PartnerApp>> app(String id);

  Future<Result<PartnerApp>> startDownload(String id);

  Future<Result<PartnerApp>> cancelDownload(String id);

  Future<Result<QaDetail>> qa(String id);

  Future<Result<CampaignDetail>> campaign(String id);

  Future<Result<MissionFilterSchema>> filter(String surface);

  Future<Result<MissionFilterResult>> applyFilter({
    required String surface,
    required Map<String, List<String>> selection,
  });

  Future<Result<MissionOperation>> claim({
    required String rewardId,
    required String requestId,
  });

  Future<Result<MissionOperation>> joinCampaign({
    required String campaignId,
    required String requestId,
  });

  Future<Result<SurveyAttempt>> startSurvey({
    required String surveyId,
    required String requestId,
  });

  Future<Result<InviteDetail>> invite(String id);

  Future<Result<SurveyAttempt>> surveyAttempt(String id);

  Future<Result<SurveyAttempt>> answerSurvey({
    required String attemptId,
    required String questionId,
    required String optionId,
    required String requestId,
  });
}
