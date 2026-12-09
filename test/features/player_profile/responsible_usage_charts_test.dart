import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_responsible_usage.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/responsible_usage_charts.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/platform/responsible_usage.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';

List<ResponsibleUsageDay> _week({int today = 102, bool missing = false}) => [
  for (final (index, minutes) in [95, 140, 80, 120, 60, 150, today].indexed)
    (
      date: DateTime.utc(2026, 11, 28 + index),
      foreground: missing && index == 2 ? null : Duration(minutes: minutes),
    ),
];

Widget _host(
  List<ResponsibleUsageDay> days,
  Duration? limit, {
  bool reduced = false,
  bool rtl = false,
  double scale = 1,
}) => MaterialApp(
  theme: AppThemeFactory.build(brightness: Brightness.dark, skin: productSkin),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: MediaQuery(
    data: MediaQueryData(
      disableAnimations: reduced,
      textScaler: TextScaler.linear(scale),
    ),
    child: Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: RepaintBoundary(
        key: const ValueKey('responsible.capture'),
        child: UiIdentityScope(
          routeName: 'account.responsible-play',
          child: Scaffold(
            body: SingleChildScrollView(
              child: Builder(
                builder: (context) => ResponsibleUsageCharts(
                  data: responsibleChartData(
                    context,
                    days,
                    limit,
                    todayDate: DateTime.utc(2026, 12, 4),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

Finder _bar(int index) => find.byKey(ValueKey('responsible.week.bar.$index'));
final _today = find.byKey(const ValueKey('responsible.today.fill'));
const _limit = Duration(hours: 3);

void main() {
  testWidgets('weekly bars and Today share an entrance and retarget in place', (
    tester,
  ) async {
    await tester.pumpWidget(_host(_week(), _limit));
    await tester.pump();
    final bars = List.generate(_week().length, _bar);
    for (final bar in bars) {
      expect(tester.getSize(bar).height, 0);
    }
    expect(tester.getSize(_today).width, 0);

    await tester.pump(AccountMenuTokens.pagePush ~/ 2);
    final midpointHeights = [
      for (final bar in bars) tester.getSize(bar).height,
    ];
    final todayMid = tester.getSize(_today).width;
    expect(todayMid, greaterThan(0));
    await tester.pump(AccountMenuTokens.pagePush ~/ 2);
    final barEnd = tester.getSize(_bar(0)).height;
    final todayEnd = tester.getSize(_today).width;
    expect(todayEnd, greaterThan(todayMid));
    for (final (index, bar) in bars.indexed) {
      final end = tester.getSize(bar).height;
      final mid = midpointHeights[index];
      expect(mid, greaterThan(0));
      expect(end, greaterThan(mid));
      expect(mid / end, closeTo(todayMid / todayEnd, 0.0001));
    }
    expect(
      todayEnd,
      closeTo(
        (tester.getRect(find.byType(ResponsibleUsageCharts)).width -
                AccountMenuTokens.detailPanelPadding * 2) *
            102 /
            180,
        0.0001,
      ),
    );
    expect(find.text('1h 42m of 3h'), findsOneWidget);

    await tester.pumpWidget(_host(_week(), _limit));
    expect(tester.getSize(_bar(0)).height, barEnd);
    expect(tester.getSize(_today).width, todayEnd);
    await tester.pumpWidget(_host(const [], _limit));
    expect(tester.getSize(_today).width, 0);
    await tester.pumpWidget(_host(_week(), _limit));
    expect(tester.getSize(_bar(0)).height, barEnd);
    expect(tester.getSize(_today).width, todayEnd);
    await tester.pumpWidget(_host(_week(today: 90), const Duration(hours: 2)));
    expect(tester.getSize(_bar(0)).height, closeTo(barEnd, 0.0001));
    expect(tester.getSize(_today).width, closeTo(todayEnd, 0.0001));
    await tester.pumpAndSettle();
    expect(tester.getSize(_bar(0)).height, greaterThan(barEnd));
    expect(tester.getSize(_today).width, greaterThan(todayEnd));
    expect(find.text('1h 30m of 2h'), findsOneWidget);
  });

  testWidgets('Reduced Motion, partial values, no limit and compact 2x RTL', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _host(_week(missing: true), _limit, reduced: true, scale: 2, rtl: true),
    );
    expect(tester.getSize(_bar(0)).height, greaterThan(0));
    expect(tester.getSize(_bar(2)).height, 0);
    expect(tester.getSize(_today).width, greaterThan(0));
    expect(
      tester.getTopLeft(_bar(0)).dx,
      greaterThan(tester.getTopLeft(_bar(6)).dx),
    );
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(_host(_week(), Duration.zero, reduced: true));
    expect(tester.getSize(_today).width, 0);
    expect(find.text('No daily limit set'), findsOneWidget);
    await tester.pumpWidget(_host(_week(today: 180), _limit, reduced: true));
    expect(find.text('Daily limit reached'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('captures zero, intermediate and settled motion frames', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(374, 438);
    addTearDown(tester.view.reset);
    const key = ValueKey('responsible.capture');
    await tester.pumpWidget(_host(_week(), _limit));
    await tester.pump();
    for (final (name, step) in [
      ('start', Duration.zero),
      ('midpoint', AccountMenuTokens.pagePush ~/ 2),
      ('settled', AccountMenuTokens.pagePush ~/ 2),
    ]) {
      await tester.pump(step);
      await captureProductEvidence(
        tester,
        find.byKey(key),
        'phase09-responsible-motion-$name',
        configuration: {
          'source': '23168:228720',
          'input': 'diagnostic measured-duration fixture, not production data',
          'frame': name,
          'weeklyFirstHeight': tester.getSize(_bar(0)).height,
          'todayWidth': tester.getSize(_today).width,
        },
      );
    }
  });
}
