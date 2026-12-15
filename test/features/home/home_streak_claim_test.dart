import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/home/src/domain/home_extras.dart';
import 'package:mygame_p2e/features/home/src/presentation/home_extras_providers.dart';
import 'package:mygame_p2e/features/home/src/presentation/home_streak_section.dart';
import 'package:mygame_p2e/shared/widgets/mission_confetti.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Claim Reward plays confetti and then the claimed Today icon', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_host());
    await tester.pump();
    await tester.pump();

    await tester.tap(find.text('Claim Reward'));
    await tester.pump();

    expect(find.byType(MissionConfetti), findsOneWidget);
    expect(
      find.byKey(const ValueKey('home.streak.today.claimed')),
      findsNothing,
    );

    await tester.pump(const Duration(milliseconds: 650));

    expect(
      find.byKey(const ValueKey('home.streak.today.claimed')),
      findsOneWidget,
    );
    expect(find.text('Claim Reward'), findsOneWidget);
    // Owner review: after the claim the button is inactive and gray.
    final claim = tester
        .widgetList<AppButton>(find.byType(AppButton))
        .singleWhere((b) => b.elementId == 'home.streak.claim');
    expect(claim.onPressed, isNull);
    expect(claim.type, AppButtonType.disabled);
  });

  testWidgets('reduced motion claims Today without confetti', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_host(reduceMotion: true));
    await tester.pumpAndSettle();

    final scope = tester.element(find.byType(HomeStreakSection));
    final roles = SkinTheme.of(scope).valuesFor(Brightness.dark);
    BoxDecoration paint(String key) =>
        tester.widget<DecoratedBox>(find.byKey(ValueKey(key))).decoration
            as BoxDecoration;
    expect(
      paint('home.streak.card').color,
      roles.color('Surface Container/Base'),
    );
    expect(
      paint('home.streak.days').color,
      roles.color('Surface Container/High'),
    );

    await tester.tap(find.text('Claim Reward'));
    await tester.pump();

    expect(find.byType(MissionConfetti), findsNothing);
    expect(
      find.byKey(const ValueKey('home.streak.today.claimed')),
      findsOneWidget,
    );
  });
}

Widget _host({bool reduceMotion = false}) {
  return ProviderScope(
    overrides: [homeExtrasProvider.overrideWith((ref) async => _extras)],
    child: MaterialApp(
      theme: AppThemeFactory.build(
        brightness: Brightness.dark,
        skin: productSkin,
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(disableAnimations: reduceMotion),
          child: child!,
        );
      },
      home: const UiIdentityScope(
        routeName: 'home.streak',
        child: Scaffold(body: HomeStreakSection()),
      ),
    ),
  );
}

final _extras = HomeExtras(
  stories: const [],
  events: const [],
  sponsored: const [],
  reels: const [],
  streak: const HomeStreak(
    description: 'Check in today and get 10 Coins.',
    rewardLabel: '+10',
    sheetExplanation: 'Check in every day to collect.',
    claimAvailable: true,
    days: [
      HomeStreakDay(
        label: 'Today',
        dateNumber: '10',
        dateSuffix: 'th',
        rewardLabel: '+10',
        status: HomeStreakDayStatus.today,
      ),
    ],
  ),
  whyAd: const HomeWhyAd(title: 'Why', paragraphs: ['Because']),
);
