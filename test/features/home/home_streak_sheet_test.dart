import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/home/src/presentation/widgets/home_streak_card.dart';
import 'package:mygame_p2e/features/home/src/presentation/widgets/home_streak_sheet.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/persian_auth_home_capture.dart';

/// Figma Streak Details `20433:182199` / FA `21061:6674`: seven day tiles in
/// rows of four and three, a blue frame on today and a gold one on the last.
Widget _sheet(String locale) {
  final s = lookupAppLocalizations(Locale(locale));
  String n(int v) => locale == 'fa' ? '۰۱۲۳۴۵۶۷۸۹'[v] : '$v';
  const rewards = [10, 10, 20, 20, 30, 30, 100];
  return MaterialApp(
    locale: Locale(locale),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: AppThemeFactory.build(brightness: Brightness.dark),
    home: Scaffold(
      body: UiIdentityScope(
        routeName: 'home',
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: HomeStreakSheet(
              title: s.homeStreakTitle,
              explanation: locale == 'fa'
                  ? 'هر روز سر بزن و جایزه بگیر. اگر یک روز جا بیندازی، از اول شروع می‌شود.'
                  : 'Check in every day to collect. Miss a day and the streak starts over.',
              confirmLabel: s.tourGotIt,
              onConfirm: () {},
              days: [
                for (var i = 0; i < 7; i++)
                  HomeStreakDayView(
                    label: '',
                    dateNumber: '',
                    dateSuffix: '',
                    dayLabel: s.homeStreakDayNumber(n(i + 1)),
                    rewardLabel: locale == 'fa'
                        ? '+${rewards[i]}'
                        : '+${rewards[i]}',
                    last: i == 6,
                    kind: i < 2
                        ? HomeStreakDayKind.done
                        : i == 2
                        ? HomeStreakDayKind.today
                        : HomeStreakDayKind.upcoming,
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('streak details sheet $locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 874);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_sheet(locale));
      await tester.pump();
      expect(tester.takeException(), isNull);
      final s = lookupAppLocalizations(Locale(locale));
      expect(
        find.text(s.homeStreakDayNumber(locale == 'fa' ? '۱' : '1')),
        findsOneWidget,
      );
      expect(
        find.text(s.homeStreakDayNumber(locale == 'fa' ? '۷' : '7')),
        findsOneWidget,
      );
      // Rows of four and three: the first and fifth tiles start a row.
      final first = tester
          .getTopLeft(
            find.text(s.homeStreakDayNumber(locale == 'fa' ? '۱' : '1')),
          )
          .dy;
      final fifth = tester
          .getTopLeft(
            find.text(s.homeStreakDayNumber(locale == 'fa' ? '۵' : '5')),
          )
          .dy;
      final fourth = tester
          .getTopLeft(
            find.text(s.homeStreakDayNumber(locale == 'fa' ? '۴' : '4')),
          )
          .dy;
      expect(fourth, first);
      expect(fifth, greaterThan(first));
      await capturePersianAuthHome(tester, 'streak-sheet-$locale');
    });
  }
}
