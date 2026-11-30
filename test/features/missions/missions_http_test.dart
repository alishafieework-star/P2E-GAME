import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/dev_fake_stack.dart';
import 'package:mygame_p2e/app/platform/dev_otp_transport.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';

final class _RealHttp extends HttpOverrides {}

void main() {
  test(
    'missions mock auth, claim, idempotency, state and two accounts',
    () async {
      DevMissionsApi.debugReset();
      final api = await bindDevApiServer(
        loadAsset: (_) async => null,
        mediaBase: 'http://127.0.0.1:8788',
        port: 0,
      );
      final base = Uri.parse('http://127.0.0.1:${api.port}/');
      final alphaTransport = _transport();
      final betaTransport = _transport();
      final gammaTransport = _transport();
      addTearDown(() async {
        alphaTransport.close();
        betaTransport.close();
        gammaTransport.close();
        await api.close(force: true);
      });

      final anonymous = HttpMissionsRepository(
        transport: alphaTransport,
        base: base,
      );
      expect(
        await anonymous.page(),
        isA<Failure<MissionPage>>().having(
          (result) => result.error,
          'error',
          isA<UnauthorizedFailure>(),
        ),
      );

      await _signIn(alphaTransport, base);
      await _signIn(betaTransport, base);
      await _signIn(gammaTransport, base);
      final alpha = HttpMissionsRepository(
        transport: alphaTransport,
        base: base,
        fixture: 'expand',
      );
      final beta = HttpMissionsRepository(
        transport: betaTransport,
        base: base,
        fixture: 'beta',
      );
      final gamma = HttpMissionsRepository(
        transport: gammaTransport,
        base: base,
        fixture: 'expand',
      );

      final alphaPage = _value(await alpha.page());
      expect(alphaPage.modules.map((module) => module.id), [
        'slider',
        'sponsored',
        'categories',
        'ready',
        'waiting',
      ]);
      final slides = alphaPage.modules.first as MissionSliderModule;
      expect(slides.slides, hasLength(3));
      expect(
        slides.slides.every((slide) => slide.imageUrl.toString().isEmpty),
        isTrue,
      );
      final categories = alphaPage.modules
          .whereType<MissionCategoryModule>()
          .single;
      final sponsored = alphaPage.modules
          .whereType<MissionSponsoredQuestModule>()
          .single;
      expect(sponsored.action.targetId, sponsored.gameId);
      expect(sponsored.rewards.map((reward) => reward.kind), [
        MissionRewardKind.tokens,
        MissionRewardKind.tokens,
      ]);
      expect(categories.categories, hasLength(5));
      expect(alpha.accountBalance?.points, 5325);
      expect(alpha.accountQuests?.quests, hasLength(2));
      final readyDetail = _value(await alpha.task('task-ready'));
      expect(
        alphaPage.modules
            .whereType<MissionTaskModule>()
            .firstWhere((module) => module.id == 'ready')
            .tasks
            .first
            .content
            .note,
        'Completed 2 of 3',
      );
      expect(readyDetail.state, MissionTaskState.ready);
      expect(readyDetail.rows.map((row) => row.label), contains('Progress'));
      final waitingDetail = _value(await alpha.task('task-wait'));
      expect(
        waitingDetail.steps.map((step) => step.title),
        contains('Waiting for Partner App to confirm'),
      );
      expect(
        await alpha.task('missing-task'),
        isA<Failure<MissionTaskDetail>>(),
      );
      final quest = _value(await alpha.quest('clash_royal'));
      expect(quest.state, MissionQuestState.completed);
      expect(quest.rewardId, 'reward-clash');
      expect(quest.rewardClaimed, isFalse);
      final forYouPage = _value(await alpha.page(placement: 'games'));
      final allGamesPage = _value(await alpha.page(placement: 'games-all'));
      expect(
        forYouPage.modules.whereType<MissionTaskModule>().single.tasks,
        hasLength(3),
      );
      expect(
        allGamesPage.modules.whereType<MissionTaskModule>().single.tasks,
        hasLength(8),
      );
      final qaPage = _value(await alpha.page(placement: 'qa'));
      expect(qaPage.modules, hasLength(3));
      final surveyPage = _value(await alpha.page(placement: 'surveys'));
      expect(surveyPage.modules.map((module) => module.id), [
        'slider',
        'in-progress',
        'review',
        'fresh',
        'full',
      ]);
      final platformPage = _value(await alpha.page(placement: 'platform'));
      expect(
        platformPage.modules.whereType<MissionPlatformModule>().expand(
          (m) => m.entries,
        ),
        isNotEmpty,
      );
      expect(_value(await alpha.invite('invite-1')).code, 'MILLER');
      expect(
        _value(await alpha.filter('platform')).groups.single.options
            .map((option) => option.id),
        ['play', 'invite'],
      );

      final betaPage = _value(await beta.page());
      expect(betaPage.modules.map((module) => module.id), [
        'waiting',
        'ready',
        'categories',
        'sponsored',
        'slider',
      ]);
      expect(
        (betaPage.modules.last as MissionSliderModule).slides,
        hasLength(5),
      );
      expect(beta.accountBalance?.points, 800);
      expect(beta.accountIdDiffers(alpha), isTrue);

      final beforeTimeout = DevMissionsApi.appliedClaims;
      final lookedUp = _value(
        await HttpMissionsRepository(
          transport: alphaTransport,
          base: base,
          claimScenario: 'timeout-after',
        ).claim(rewardId: 'reward-clash', requestId: 'claim-timeout-after'),
      );
      expect(lookedUp.fresh, isTrue);
      expect(lookedUp.succeeded, isTrue);
      expect(lookedUp.wallet.points, 7075);
      expect(DevMissionsApi.appliedClaims, beforeTimeout + 1);
      expect(_value(await alpha.page()).wallet.points, 7075);
      final replay = _value(
        await alpha.claim(
          rewardId: 'reward-clash',
          requestId: 'claim-timeout-after',
        ),
      );
      expect(replay.fresh, isFalse);
      expect(replay.wallet.points, 7075);
      expect(DevMissionsApi.appliedClaims, beforeTimeout + 1);
      expect(
        await alpha.claim(rewardId: 'reward-clash', requestId: 'claim-again'),
        isA<Failure<MissionOperation>>().having(
          (result) => (result.error as BusinessFailure).code,
          'code',
          'already_claimed',
        ),
      );
      expect(alpha.accountBalance?.points, 7075);
      expect(alpha.accountQuests?.quests.first.completedSteps, 3);
      final detail = _value(await alpha.quest('clash_royal'));
      expect(detail.state, MissionQuestState.completed);
      expect(detail.rewardClaimed, isTrue);

      final pending = await alpha.claim(
        rewardId: 'reward-wait',
        requestId: 'claim-pending',
      );
      expect(
        (pending as Failure<MissionOperation>).error,
        isA<BusinessFailure>().having((error) => error.code, 'code', 'pending'),
      );
      expect(alpha.accountBalance?.points, 7075);

      final betaClaims = DevMissionsApi.appliedClaims;
      final betaRepo = HttpMissionsRepository(
        transport: betaTransport,
        base: base,
        fixture: 'beta',
      );
      final doubled = await Future.wait([
        betaRepo.claim(rewardId: 'reward-beta', requestId: 'claim-double'),
        betaRepo.claim(rewardId: 'reward-beta', requestId: 'claim-double'),
      ]);
      expect(
        doubled.every((result) => result is Success<MissionOperation>),
        isTrue,
      );
      expect(
        doubled.cast<Success<MissionOperation>>().map(
          (result) => result.value.wallet.points,
        ),
        everyElement(850),
      );
      expect(DevMissionsApi.appliedClaims, betaClaims + 1);
      expect(_value(await beta.page()).wallet.points, 850);
      expect(_value(await alpha.page()).wallet.points, 7075);

      final gammaClaims = DevMissionsApi.appliedClaims;
      expect(
        await HttpMissionsRepository(
          transport: gammaTransport,
          base: base,
          claimScenario: 'timeout-before',
        ).claim(rewardId: 'reward-clash', requestId: 'claim-timeout-before'),
        isA<Failure<MissionOperation>>().having(
          (result) => result.error,
          'error',
          isA<TimeoutFailure>(),
        ),
      );
      expect(DevMissionsApi.appliedClaims, gammaClaims);
      final recovered = _value(
        await gamma.claim(
          rewardId: 'reward-clash',
          requestId: 'claim-timeout-before',
        ),
      );
      expect(recovered.fresh, isTrue);
      expect(recovered.wallet.points, 7075);
      expect(DevMissionsApi.appliedClaims, gammaClaims + 1);
      expect(_value(await beta.page()).wallet.points, 850);
      expect(_value(await alpha.page()).wallet.points, 7075);

      final games = _value(await alpha.filter('games'));
      final platform = _value(await alpha.filter('platform'));
      expect(games.groups.map((group) => group.id), [
        'type',
        'status',
        'reward',
      ]);
      expect(platform.groups.single.options.map((option) => option.id), [
        'play',
        'invite',
      ]);
      final filtered = _value(
        await alpha.applyFilter(
          surface: 'games',
          selection: const {
            'type': ['quest'],
          },
        ),
      );
      expect(
        filtered.itemIds,
        containsAll(['task-ready', 'task-railway', 'railway_canyon']),
      );
      expect(filtered.itemIds, isNot(contains('task-offer')));

      final survey = _value(
        await alpha.startSurvey(
          surveyId: 'survey-short',
          requestId: 'survey-short',
        ),
      );
      expect(survey.questionCount, 1);
      final completed = _value(
        await alpha.answerSurvey(
          attemptId: survey.id,
          questionId: 'q-1',
          optionId: 'b',
          requestId: 'survey-short-answer',
        ),
      );
      expect(completed.outcome, SurveyOutcome.completed);
      final longer = _value(
        await alpha.startSurvey(
          surveyId: 'survey-long',
          requestId: 'survey-long',
        ),
      );
      expect(longer.questionCount, 5);
      final next = _value(
        await alpha.answerSurvey(
          attemptId: longer.id,
          questionId: 'q-1',
          optionId: 'a',
          requestId: 'survey-long-1',
        ),
      );
      expect(next.outcome, isNull);
      expect(next.index, 1);
      final resumed = _value(await alpha.surveyAttempt(longer.id));
      expect(resumed.answers.single.question.id, 'q-1');
      expect(resumed.answers.single.optionId, 'a');
      expect(resumed.question?.id, 'q-2');
      final revised = _value(
        await alpha.answerSurvey(
          attemptId: longer.id,
          questionId: 'q-1',
          optionId: 'b',
          requestId: 'survey-long-1-revised',
        ),
      );
      expect(revised.answers.single.optionId, 'b');
      expect(revised.index, 1);
      final forced = HttpMissionsRepository(
        transport: alphaTransport,
        base: base,
        surveyOutcome: 'screenedOut',
      );
      final first = _value(
        await alpha.startSurvey(
          surveyId: 'survey-long',
          requestId: 'survey-force-a',
        ),
      );
      final second = _value(
        await alpha.startSurvey(
          surveyId: 'survey-long',
          requestId: 'survey-force-b',
        ),
      );
      expect(
        _value(
          await forced.answerSurvey(
            attemptId: first.id,
            questionId: 'q-1',
            optionId: 'a',
            requestId: 'survey-force-a-answer',
          ),
        ).outcome,
        SurveyOutcome.screenedOut,
      );
      expect(
        _value(
          await forced.answerSurvey(
            attemptId: second.id,
            questionId: 'q-1',
            optionId: 'b',
            requestId: 'survey-force-b-answer',
          ),
        ).outcome,
        SurveyOutcome.screenedOut,
      );

      final joined = _value(
        await alpha.joinCampaign(campaignId: 'campaign-1', requestId: 'join-1'),
      );
      expect(joined.fresh, isTrue);
      expect(joined.wallet.points, 7075);
      expect(_value(await alpha.campaign('campaign-1')).joined, isTrue);
      expect(
        _value(
          await alpha.joinCampaign(
            campaignId: 'campaign-1',
            requestId: 'join-1',
          ),
        ).fresh,
        isFalse,
      );

      final app = _value(await alpha.app('app-downloading'));
      expect(
        app.state,
        anyOf(PartnerAppState.downloading, PartnerAppState.installed),
      );
      expect(app.progress, inInclusiveRange(0.42, 1));
      final started = _value(await alpha.startDownload('app-downloadable'));
      expect(started.state, PartnerAppState.downloading);
      // Progress comes from elapsed server time, including the HTTP round trip.
      expect(started.progress, inInclusiveRange(0, 0.1));
      final cancelled = _value(await alpha.cancelDownload('app-downloadable'));
      expect(cancelled.state, PartnerAppState.cancelled);
      expect(cancelled.progress, isNull);
      expect(_value(await alpha.app('app-web')).state, PartnerAppState.web);
      final appsPage = _value(await alpha.page(placement: 'apps'));
      final appIds = appsPage.modules
          .whereType<MissionAppModule>()
          .expand((module) => module.apps)
          .map((app) => app.id);
      expect(
        appIds,
        containsAll([
          'app-installed',
          'app-pending',
          'app-quick-taxi',
          'app-downloadable',
          'app-fitsteps',
          'app-web',
        ]),
      );
      expect(
        _value(await alpha.app('app-quick-taxi')).state,
        PartnerAppState.notConfirmed,
      );
      final partner = _value(await alpha.app('app-installed'));
      expect(partner.content.panels, hasLength(4));
      expect(partner.content.panels.first.rewardTokens, 0);
      expect(
        partner.content.sections.last.instructions.map((item) => item.kind),
        [
          MissionInstructionKind.download,
          MissionInstructionKind.verified,
          MissionInstructionKind.time,
        ],
      );
      final resolver = HttpMissionLaunchResolver(
        transport: alphaTransport,
        base: base,
      );
      for (final id in ['app-web', 'app-fitsteps', 'app-quick-taxi']) {
        final target = _value(await resolver.resolve(id));
        expect(target.kind, MissionLaunchKind.web);
        expect(target.url?.path, '/partner-apps/$id.html');
      }
      expect(
        _value(await resolver.resolve('clash_native')).packageName,
        'com.supercell.clashofclans',
      );
      expect(
        _value(await resolver.resolve('railway_canyon')).kind,
        MissionLaunchKind.html5,
      );
      expect(
        await resolver.resolve('missing'),
        isA<Failure<MissionLaunchTarget>>(),
      );
      final earn = _value(await alpha.qa('qa-open')).content.sections.first;
      expect(earn.presentation, MissionSectionPresentation.receipt);
      expect(earn.reward, '290 pts');
      expect(
        _value(await alpha.campaign('campaign-1')).launchTargetId,
        'clash_native',
      );
      expect(
        _value(await alpha.qa('qa-full')).availability,
        QaAvailability.full,
      );

      final empty = _value(
        await HttpMissionsRepository(
          transport: alphaTransport,
          base: base,
          readScenario: 'empty',
        ).page(),
      );
      expect(empty.modules, isEmpty);
      expect(
        await HttpMissionsRepository(
          transport: alphaTransport,
          base: base,
          readScenario: 'offline',
        ).page(),
        isA<Failure<MissionPage>>().having(
          (result) => result.error,
          'error',
          isA<OfflineFailure>(),
        ),
      );

      final epoch = alpha.accountEpoch;
      alpha.clearAccount();
      expect(alpha.accountEpoch, epoch + 1);
      expect(alpha.accountBalance, isNull);
      expect(alpha.accountQuests, isNull);
      final restored = _value(await alpha.page());
      expect(restored.wallet.points, 7075);

      await _signIn(alphaTransport, base);
      final switched = _value(await alpha.page());
      expect(switched.wallet.points, 5325);
      expect(switched.accountId, isNot(alphaPage.accountId));
      expect(_value(await beta.page()).wallet.points, 850);

      DevMissionsApi.pageReads = 0;
      DevMissionsApi.claimPosts = 0;
      final flaky = HttpMissionsRepository(
        transport: betaTransport,
        base: base,
        fixture: 'beta',
        readScenario: 'serverError',
        claimScenario: 'server-error',
      );
      final container = ProviderContainer(
        overrides: [missionsRepositoryProvider.overrideWithValue(flaky)],
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        missionPageProvider('mission'),
        (_, _) {},
      );
      addTearDown(subscription.close);
      await Future<void>.delayed(const Duration(milliseconds: 3600));
      expect(DevMissionsApi.pageReads, 5);
      expect(
        container.read(missionPageProvider('mission')).error,
        isA<ServerFailure>(),
      );
      expect(
        await flaky.claim(rewardId: 'reward-beta', requestId: 'claim-server'),
        isA<Failure<MissionOperation>>().having(
          (result) => result.error,
          'error',
          isA<ServerFailure>(),
        ),
      );
      expect(DevMissionsApi.claimPosts, 1);
    },
  );
}

IoJsonTransport _transport() => IoJsonTransport(
  client: HttpOverrides.runWithHttpOverrides(HttpClient.new, _RealHttp()),
);

Future<void> _signIn(IoJsonTransport transport, Uri base) async {
  final signedIn = await IoDevOtpTransport.shared(transport).post(
    base.resolve('auth/otp/verify'),
    jsonEncode({
      'challengeId': 'dev-challenge-1',
      'code': DevOtpApi.acceptedCode,
    }),
    null,
  );
  expect(signedIn.status, 200);
}

T _value<T>(Result<T> result) {
  expect(result, isA<Success<T>>());
  return (result as Success<T>).value;
}

extension on HttpMissionsRepository {
  bool accountIdDiffers(HttpMissionsRepository other) =>
      accountBalance != null &&
      other.accountBalance != null &&
      accountQuests?.quests.single.id != other.accountQuests?.quests.first.id;
}
