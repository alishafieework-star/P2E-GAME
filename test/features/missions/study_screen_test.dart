import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/features/missions/src/presentation/widgets/mission_surface_card.dart';

void main() {
  testWidgets('each QA card opens its own detail', (tester) async {
    final router = GoRouter(
      initialLocation: '/missions/qa',
      routes: [
        GoRoute(
          path: '/missions/qa',
          builder: (_, _) => const UiIdentityScope(
            routeName: 'missions.qa',
            child: QaScreen(),
          ),
          routes: [
            GoRoute(
              path: ':id',
              builder: (_, state) => UiIdentityScope(
                routeName: 'missions.qa.detail',
                child: QaDetailScreen(id: state.pathParameters['id']!),
              ),
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(_host(router, _StudyRepo()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Pool Night'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pool Night'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/missions/qa/qa-full');
    expect(find.text('Pool Night'), findsWidgets);
    expect(find.text('Letter Burp'), findsNothing);
    expect(find.widgetWithText(AppButton, 'Join'), findsNothing);
    expect(
      tester
          .widget<AppButton>(
            find.byWidgetPredicate(
              (widget) =>
                  widget is AppButton &&
                  widget.elementId == 'missions.qa.detail.waitlist',
            ),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('a survey keeps its answer and does not leave on Back', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(402, 2200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final router = GoRouter(
      initialLocation: '/missions/surveys',
      routes: [
        GoRoute(
          path: '/missions/surveys',
          builder: (_, _) => const UiIdentityScope(
            routeName: 'missions.surveys',
            child: SurveysScreen(),
          ),
          routes: [
            GoRoute(
              path: 'intro/:surveyId',
              builder: (_, state) => UiIdentityScope(
                routeName: 'missions.survey.intro',
                child: SurveyIntroScreen(
                  surveyId: state.pathParameters['surveyId']!,
                ),
              ),
            ),
            GoRoute(
              path: 'attempt/:attemptId',
              builder: (_, state) => UiIdentityScope(
                routeName: 'missions.survey.attempt',
                child: SurveyAttemptScreen(
                  attemptId: state.pathParameters['attemptId']!,
                ),
              ),
            ),
          ],
        ),
      ],
    );
    final repository = _StudyRepo();
    await tester.pumpWidget(_host(router, repository));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('In progress')).dy,
      lessThan(tester.getTopLeft(find.text('Full')).dy),
    );
    final fullCard = tester.widget<MissionSurfaceCard>(
      find.ancestor(
        of: find.text('Full study'),
        matching: find.byType(MissionSurfaceCard),
      ),
    );
    expect(fullCard.onHeader, isNull);
    expect(
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, 'Filter'))
          .onPressed,
      isNull,
    );
    await tester.tap(find.text('Short study'));
    await tester.pumpAndSettle();
    expect(find.text('Short study'), findsOneWidget);
    expect(find.text('Gaming habits'), findsNothing);
    await tester.tap(find.text('Start Survey'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 2'), findsOneWidget);
    await tester.tap(find.text('Often'));
    await tester.pump();
    expect(find.text('Question 1 of 2'), findsOneWidget);
    expect(repository.answers, 0);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Question 2 of 2'), findsOneWidget);
    await tester.tap(find.text('Back'));
    await tester.pump();
    expect(find.text('Question 1 of 2'), findsOneWidget);
    expect(repository.answers, 1);
    expect(
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, 'Next'))
          .onPressed,
      isNotNull,
    );
    await tester.tap(find.bySemanticsLabel('Back').first);
    await tester.pumpAndSettle();
    final leaveButtons = tester.widgetList<AppButton>(
      find.widgetWithText(AppButton, 'Leave'),
    );
    expect(leaveButtons.any((button) => button.onPressed == null), isTrue);
    await tester.tap(find.text('Keep answering'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 2'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rarely'));
    await tester.pump();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Thanks for your answers'), findsOneWidget);
    expect(find.text('Claim Reward'), findsNothing);
    expect(
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, 'Done'))
          .onPressed,
      isNotNull,
    );
    expect(
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, 'More surveys'))
          .onPressed,
      isNotNull,
    );
    await tester.ensureVisible(find.text('More surveys'));
    await tester.tap(find.text('More surveys'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/missions/surveys');
  });
}

Widget _host(GoRouter router, MissionsRepository repository) {
  final container = ProviderContainer(
    overrides: [missionsRepositoryProvider.overrideWithValue(repository)],
  );
  addTearDown(container.dispose);
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      theme: AppThemeFactory.build(
        brightness: Brightness.dark,
        skin: productSkin,
      ),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
}

SurveyQuestion _question(String id) => SurveyQuestion(
  id: id,
  kind: SurveyQuestionKind.single,
  options: const [
    SurveyOption(id: 'a', title: 'Often'),
    SurveyOption(id: 'b', title: 'Rarely'),
  ],
);

final class _StudyRepo implements MissionsRepository {
  var answers = 0;

  @override
  MissionWallet? get accountBalance => null;

  @override
  QuestBoard? get accountQuests => null;

  @override
  int get accountEpoch => 0;

  @override
  void clearAccount() {}

  @override
  Future<Result<MissionPage>> page({String placement = 'mission'}) async {
    if (placement == 'qa') {
      return Success(
        MissionPage(
          accountId: 'acc',
          placement: 'qa',
          wallet: const MissionWallet(points: 1, coins: 2),
          modules: [
            MissionSliderModule('slider', 'hero', [
              MissionSlide(
                id: 'qa-slide',
                title: 'Letter Burp',
                imageUrl: Uri.parse('https://media.example/qa.jpg'),
                action: const MissionAction(
                  intent: MissionIntent.open,
                  targetId: 'qa-open',
                ),
              ),
            ]),
            const MissionQaModule('qa', 'hero', [
              QaItem(
                id: 'qa-open',
                title: 'Letter Burp',
                availability: QaAvailability.open,
              ),
              QaItem(
                id: 'qa-full',
                title: 'Pool Night',
                availability: QaAvailability.full,
              ),
            ]),
          ],
        ),
      );
    }
    return const Success(
      MissionPage(
        accountId: 'acc',
        placement: 'surveys',
        wallet: MissionWallet(points: 1, coins: 2),
        modules: [
          MissionSurveyModule('in-progress', 'hero', 'In progress', [
            SurveyItem(
              id: 'survey-long',
              title: 'Long study',
              listing: SurveyListing.inProgress,
            ),
          ]),
          MissionSurveyModule('full', 'hero', 'Full', [
            SurveyItem(
              id: 'survey-full',
              title: 'Full study',
              listing: SurveyListing.full,
            ),
          ]),
          MissionSurveyModule('fresh', 'hero', 'New', [
            SurveyItem(
              id: 'survey-short',
              title: 'Short study',
              listing: SurveyListing.fresh,
            ),
          ]),
        ],
      ),
    );
  }

  @override
  Future<Result<QaDetail>> qa(String id) async => Success(
    QaDetail(
      id: id,
      title: id == 'qa-full' ? 'Pool Night' : 'Letter Burp',
      availability: id == 'qa-full' ? QaAvailability.full : QaAvailability.open,
    ),
  );

  @override
  Future<Result<SurveyAttempt>> startSurvey({
    required String surveyId,
    required String requestId,
  }) async => Success(
    SurveyAttempt(
      id: 'attempt-1',
      surveyId: surveyId,
      questionCount: 2,
      index: 0,
      fresh: true,
      question: _question('q1'),
    ),
  );

  @override
  Future<Result<SurveyAttempt>> surveyAttempt(String id) async => Success(
    SurveyAttempt(
      id: id,
      surveyId: 'survey-short',
      questionCount: 2,
      index: 0,
      fresh: false,
      question: _question('q1'),
    ),
  );

  @override
  Future<Result<SurveyAttempt>> answerSurvey({
    required String attemptId,
    required String questionId,
    required String optionId,
    required String requestId,
  }) async {
    answers++;
    if (answers == 1) {
      return Success(
        SurveyAttempt(
          id: attemptId,
          surveyId: 'survey-short',
          questionCount: 2,
          index: 1,
          fresh: true,
          question: _question('q2'),
        ),
      );
    }
    return Success(
      SurveyAttempt(
        id: attemptId,
        surveyId: 'survey-short',
        questionCount: 2,
        index: 2,
        fresh: true,
        outcome: SurveyOutcome.completed,
      ),
    );
  }

  @override
  Future<Result<MissionQuestDetail>> quest(String id) => _unused();

  @override
  Future<Result<MissionTaskDetail>> task(String id) => _unused();

  @override
  Future<Result<PartnerApp>> app(String id) => _unused();

  @override
  Future<Result<PartnerApp>> startDownload(String id) => _unused();

  @override
  Future<Result<PartnerApp>> cancelDownload(String id) => _unused();

  @override
  Future<Result<CampaignDetail>> campaign(String id) => _unused();

  @override
  Future<Result<MissionFilterSchema>> filter(String surface) => _unused();

  @override
  Future<Result<MissionFilterResult>> applyFilter({
    required String surface,
    required Map<String, List<String>> selection,
  }) => _unused();

  @override
  Future<Result<MissionOperation>> claim({
    required String rewardId,
    required String requestId,
  }) => _unused();

  @override
  Future<Result<MissionOperation>> joinCampaign({
    required String campaignId,
    required String requestId,
  }) => _unused();

  @override
  Future<Result<InviteDetail>> invite(String id) => _unused();

  Future<Result<T>> _unused<T>() async =>
      const Failure(BusinessFailure('unused'));
}
