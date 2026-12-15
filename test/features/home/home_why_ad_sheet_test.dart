import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/home/src/presentation/widgets/home_why_ad_sheet.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/persian_auth_home_capture.dart';

/// Figma Why This Ad `20433:182095` / FA `21061:6570`: server paragraphs shown
/// as rows of one card, in the order and language the server sent.
Widget _sheet(String locale, List<String> paragraphs) => MaterialApp(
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
          child: HomeWhyAdSheet(
            title: locale == 'fa'
                ? 'چرا این تبلیغ را می‌بینم؟'
                : 'Why am I seeing this ad?',
            paragraphs: paragraphs,
            confirmLabel: locale == 'fa' ? 'متوجه شدم' : 'Got it',
            onConfirm: () {},
          ),
        ),
      ),
    ),
  ),
);

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('why this ad $locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 874);
      addTearDown(tester.view.reset);
      final rows = locale == 'fa'
          ? [
              'این بازی برای نمایش در این بخش هزینه پرداخت کرده است.',
              'تبلیغ‌ها بر اساس نوع بازی‌هایی که بازی می‌کنی انتخاب می‌شوند.',
              'اطلاعات حساب و پرداختت هیچ‌وقت با تبلیغ‌دهنده‌ها به اشتراک گذاشته نمی‌شود.',
              'بازی‌های اسپانسری هم مثل بقیهٔ بازی‌ها امتیاز دارند.',
            ]
          : [
              'This game paid to be shown in this section.',
              'Ads are picked from the kinds of games you play.',
              'Your account and payment details are never shared with advertisers.',
              'Sponsored games earn points like any other game.',
            ];
      await tester.pumpWidget(_sheet(locale, rows));
      await tester.pump();
      expect(tester.takeException(), isNull);
      for (final row in rows) {
        expect(find.text(row), findsOneWidget);
      }
      // One more paragraph than icons still renders (icons repeat).
      await tester.pumpWidget(_sheet(locale, [...rows, 'x']));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(_sheet(locale, rows));
      await capturePersianAuthHome(tester, 'why-ad-$locale');
    });
  }
}
