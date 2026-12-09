import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W1 player_profile Page Header capture (D-410). Before: ProfilePageHeading
// with title and subtitle, the Settings uniform gray tone, and a title-only
// row. After: the same rows through Master Page Header 21056:26
// (AppPageHeader); the Settings row loses its gray tone and FA subtitles take
// the Master 24px line height.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 420);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      final roles = productSkin.valuesFor(Brightness.dark);
      final title = fa ? 'رمز عبور و امنیت' : 'Password & security';
      final subtitle = fa
          ? 'از حساب خود محافظت کنید و نشست‌ها را مدیریت کنید.'
          : 'Keep your account safe and manage where you are signed in.';
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          supportedLocales: const [Locale('en'), Locale('fa')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          home: Scaffold(
            body: UiIdentityScope(
              routeName: 'capture',
              child: RepaintBoundary(
                key: const ValueKey('capture'),
                child: ColoredBox(
                  color: roles.color('Surface/Base'),
                  child: Column(
                    children: [
                      AppPageHeader(
                        elementId: 'capture.source.heading',
                        title: title,
                        subtitle: subtitle,
                      ),
                      AppPageHeader(
                        elementId: 'capture.gray.heading',
                        title: title,
                        subtitle: subtitle,
                      ),
                      AppPageHeader(
                        elementId: 'capture.title.heading',
                        title: title,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-page-header-$_state-$locale',
        configuration: {'locale': locale, 'theme': 'dark', 'state': _state},
      );
    });
  }
}
