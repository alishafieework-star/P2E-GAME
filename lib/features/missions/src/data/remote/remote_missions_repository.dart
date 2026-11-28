import 'package:mygame_p2e/core/errors/app_failure.dart';

import '../../domain/mission_flow.dart';
import '../../domain/models.dart';
import '../../domain/repositories.dart';

/// Production has no missions endpoint yet (D-197).
final class RemoteMissionsRepository implements MissionsRepository {
  const RemoteMissionsRepository();

  @override
  MissionWallet? get accountBalance => null;

  @override
  QuestBoard? get accountQuests => null;

  @override
  int get accountEpoch => 0;

  @override
  void clearAccount() {}

  @override
  Future<Result<MissionPage>> page({String placement = 'mission'}) =>
      _missing();

  @override
  Future<Result<MissionQuestDetail>> quest(String id) => _missing();

  @override
  Future<Result<MissionTaskDetail>> task(String id) => _missing();

  @override
  Future<Result<PartnerApp>> app(String id) => _missing();

  @override
  Future<Result<PartnerApp>> startDownload(String id) => _missing();

  @override
  Future<Result<PartnerApp>> cancelDownload(String id) => _missing();

  @override
  Future<Result<QaDetail>> qa(String id) => _missing();

  @override
  Future<Result<CampaignDetail>> campaign(String id) => _missing();

  @override
  Future<Result<MissionFilterSchema>> filter(String surface) => _missing();

  @override
  Future<Result<MissionFilterResult>> applyFilter({
    required String surface,
    required Map<String, List<String>> selection,
  }) => _missing();

  @override
  Future<Result<MissionOperation>> claim({
    required String rewardId,
    required String requestId,
  }) => _missing();

  @override
  Future<Result<MissionOperation>> joinCampaign({
    required String campaignId,
    required String requestId,
  }) => _missing();

  @override
  Future<Result<SurveyAttempt>> startSurvey({
    required String surveyId,
    required String requestId,
  }) => _missing();

  @override
  Future<Result<SurveyAttempt>> answerSurvey({
    required String attemptId,
    required String questionId,
    required String optionId,
    required String requestId,
  }) => _missing();

  @override
  Future<Result<InviteDetail>> invite(String id) => _missing();

  @override
  Future<Result<SurveyAttempt>> surveyAttempt(String id) => _missing();

  Future<Result<T>> _missing<T>() async =>
      const Failure(BusinessFailure('not_configured'));
}
