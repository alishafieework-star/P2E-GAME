import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  for (final brightness in Brightness.values) {
    for (final rtl in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          'Mission source payloads at320 $brightness rtl=$rtl scale=$scale',
          (tester) async {
            await http.runWithClient(
              () async {
                await tester.binding.setSurfaceSize(const Size(320, 874));
                addTearDown(() => tester.binding.setSurfaceSize(null));
                DevMissionsApi.debugReset();
                final repository = HttpMissionsRepository(
                  transport: _FixtureTransport(),
                  base: Uri.parse('https://mock.test/'),
                );
                Future<SurveyAttempt> start(
                  MissionsRepository repo,
                  String id,
                  String request,
                ) async => (await repo.startSurvey(
                  surveyId: id,
                  requestId: request,
                ) as Success<SurveyAttempt>).value;
                final active = await start(repository, 'survey-long', 'active');
                final completed = await start(
                  repository,
                  'survey-short',
                  'completed',
                );
                await repository.answerSurvey(
                  attemptId: completed.id,
                  questionId: 'q-1',
                  optionId: 'a',
                  requestId: 'completed-answer',
                );
                final screenedRepository = HttpMissionsRepository(
                  transport: _FixtureTransport(),
                  base: Uri.parse('https://mock.test/'),
                  surveyOutcome: 'screenedOut',
                );
                final screened = await start(
                  screenedRepository,
                  'survey-long',
                  'screened',
                );
                await screenedRepository.answerSurvey(
                  attemptId: screened.id,
                  questionId: 'q-1',
                  optionId: 'a',
                  requestId: 'screened-answer',
                );
                final pages = <Widget>[
                  const MissionScreen(),
                  const MissionScreen(placement: 'ready'),
                  const MissionScreen(placement: 'waiting'),
                  const GamesScreen(),
                  const AppsScreen(),
                  const AppDetailScreen(id: 'app-installed'),
                  const AppDetailScreen(id: 'app-quick-taxi'),
                  const AppDetailScreen(id: 'app-downloadable'),
                  const QaScreen(),
                  const QaDetailScreen(id: 'qa-open'),
                  const QaDetailScreen(id: 'qa-full'),
                  const SurveysScreen(),
                  SurveyAttemptScreen(attemptId: active.id),
                  SurveyAttemptScreen(attemptId: completed.id),
                  SurveyAttemptScreen(attemptId: screened.id),
                  const SurveyIntroScreen(surveyId: 'survey-short'),
                  const PlatformScreen(),
                  const QuestScreen(id: 'railway_canyon'),
                  const QuestScreen(id: 'railway_canyon-completed'),
                  // Back/Help Light has no source and remains explicitly deferred.
                  if (brightness == Brightness.dark)
                    const CampaignScreen(id: 'campaign-1'),
                ];
                for (final page in pages) {
                  await tester.pumpWidget(
                    ProviderScope(
                      key: ValueKey(page),
                      overrides: [
                        missionsRepositoryProvider.overrideWithValue(
                          repository,
                        ),
                      ],
                      child: MaterialApp(
                        theme: AppThemeFactory.build(
                          brightness: brightness,
                          skin: productSkin,
                        ),
                        locale: Locale(rtl ? 'fa' : 'en'),
                        localizationsDelegates:
                            AppLocalizations.localizationsDelegates,
                        supportedLocales: AppLocalizations.supportedLocales,
                        builder: (context, child) => MediaQuery(
                          data: MediaQuery.of(context).copyWith(
                            textScaler: TextScaler.linear(scale),
                            disableAnimations: true,
                          ),
                          child: child!,
                        ),
                        home: UiIdentityScope(
                          routeName: 'mission.matrix',
                          child: page,
                        ),
                      ),
                    ),
                  );
                  await tester.pumpAndSettle();
                  expect(
                    tester.takeException(),
                    isNull,
                    reason: '${page.runtimeType} initial',
                  );
                  for (var i = 0; i < 7; i++) {
                    final scrollable = find.byWidgetPredicate(
                      (w) =>
                          w is Scrollable &&
                          w.axisDirection == AxisDirection.down,
                    );
                    if (scrollable.evaluate().isEmpty) break;
                    await tester.drag(scrollable.first, const Offset(0, -450));
                    await tester.pumpAndSettle();
                    expect(
                      tester.takeException(),
                      isNull,
                      reason: '${page.runtimeType} scroll$i',
                    );
                  }
                  await tester.pumpWidget(const SizedBox.shrink());
                  await tester.pump();
                }
              },
              () => MockClient(
                (request) async => http.Response(
                  File(
                    'assets/images/missions/${request.url.pathSegments.last}',
                  ).readAsStringSync(),
                  200,
                  headers: {'content-type': 'image/svg+xml'},
                ),
              ),
            );
          },
        );
      }
    }
  }
}

final class _FixtureTransport implements JsonHttpTransport {
  @override
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function() abort)? attachAbort,
  }) async {
    final response = await DevMissionsApi.handle(
      MissionsApiRequest(
        method: method == JsonMethod.get ? 'GET' : 'POST',
        path: uri.path,
        accountKey: 'matrix',
        headers: headers,
        body: body == null ? '' : jsonEncode(body),
        mediaBase: 'https://media.test',
      ),
    );
    return JsonHttpResponse(status: response.status, body: response.body);
  }
}
