import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/player_hub_widgets.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  setUp(DevMissionsApi.debugReset);
  test(
    'profile requires an authenticated account and reviews are isolated',
    () async {
      final anonymous = _repository(null);
      expect(
        await anonymous.read(),
        isA<Failure<PlayerHubPage>>().having(
          (v) => v.error,
          'error',
          isA<UnauthorizedFailure>(),
        ),
      );
      final a = _repository('a');
      final b = _repository('b');
      final page = (await a.read() as Success<PlayerHubPage>).value;
      expect(page.sections.map((s) => s.kind), contains(PlayerHubKind.rating));
      final result = (await a.review(
        gameId: 'nine_kings',
        requestId: 'review-4',
        stars: 4,
      ) as Success<PlayerHubPage>).value;
      expect(
        result.sections.map((s) => s.kind),
        contains(PlayerHubKind.reviewAccepted),
      );
      final replay = (await a.review(
        gameId: 'nine_kings',
        requestId: 'review-4',
        stars: 4,
      ) as Success<PlayerHubPage>).value;
      expect(replay.sections.last.id, result.sections.last.id);
      final other = (await b.read() as Success<PlayerHubPage>).value;
      expect(other.accountId, isNot(page.accountId));
      expect(other.sections.map((s) => s.kind), contains(PlayerHubKind.rating));
      expect(
        await a.review(gameId: 'nine_kings', requestId: 'bad', stars: 6),
        isA<Failure<PlayerHubPage>>(),
      );
    },
  );
  for (final brightness in Brightness.values) {
    for (final rtl in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          'HTML Profile is scrollable at320 $brightness rtl=$rtl scale=$scale',
          (tester) async {
            await tester.binding.setSurfaceSize(const Size(320, 874));
            addTearDown(() => tester.binding.setSurfaceSize(null));
            final errors = <FlutterErrorDetails>[];
            final originalError = FlutterError.onError!;
            FlutterError.onError = (details) {
              errors.add(details);
              originalError(details);
            };
            addTearDown(() => FlutterError.onError = originalError);
            await tester.pumpWidget(
              _host(_repository('widget'), brightness, rtl, scale),
            );
            await tester.pumpAndSettle();
            expect(find.text('@Alex'), findsOneWidget);
            for (var i = 0; i < 14; i++) {
              await tester.drag(
                find.byType(ListView).first,
                const Offset(0, -350),
              );
              await tester.pumpAndSettle();
              expect(
                tester.takeException(),
                isNull,
                reason: errors.map((e) => e.toString()).join('\n'),
              );
            }
            expect(find.text('Recently installed'), findsOneWidget);
          },
        );
      }
    }
  }
  for (final rtl in [false, true]) {
    testWidgets('Profile Playtime opens and closes at 320px and 2x, RTL=$rtl', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        _host(_repository('playtime'), Brightness.dark, rtl, 2),
      );
      await tester.pumpAndSettle();
      final playtime = find.byType(PlayerHubPlaytime).hitTestable();
      await tester.dragUntilVisible(
        playtime,
        find.byType(ListView).first,
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(playtime);
      await tester.pumpAndSettle();
      expect(find.byType(AppSheet), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppSheet),
          matching: find.text('8 Ball Pool'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(AppSheet), findsNothing);
    });
  }
}

PlayerHubRepository _repository(String? account) => HttpPlayerHubRepository(
  transport: _FixtureTransport(account),
  base: Uri.parse('https://mock.test/'),
);

class _FixtureTransport implements JsonHttpTransport {
  _FixtureTransport(this.account);
  final String? account;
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
        accountKey: account,
        body: body == null ? '' : jsonEncode(body),
        mediaBase: 'https://media.test',
      ),
    );
    return JsonHttpResponse(status: response.status, body: response.body);
  }
}

Widget _host(
  PlayerHubRepository repository,
  Brightness brightness,
  bool rtl,
  double scale,
) => ProviderScope(
  overrides: [playerHubRepositoryProvider.overrideWithValue(repository)],
  child: MaterialApp(
    theme: AppThemeFactory.build(brightness: brightness, skin: productSkin),
    locale: Locale(rtl ? 'fa' : 'en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true),
      child: child!,
    ),
    home: const UiIdentityScope(
      routeName: 'profile.test',
      child: PlayerHubScreen(),
    ),
  ),
);
