import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W2 row 35: Shop delivery, Shop verify-first and Legal headings against
// Master Page Header 21056:26. Before = ProfilePageHeading, After =
// AppPageHeader, with the same ARB copy. ProfilePageHeading was deleted
// (D-440); its Before PNGs stay in evidence.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 700);
      addTearDown(tester.view.reset);
      final roles = productSkin.valuesFor(Brightness.dark);
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          home: Scaffold(
            body: UiIdentityScope(
              routeName: 'capture',
              child: Builder(
                builder: (context) {
                  final s = AppLocalizations.of(context);
                  final items = [
                    ('legal.heading', s.legalTitle, null),
                    (
                      'shop.delivery.heading',
                      s.shopDeliveryTitle,
                      s.shopDeliverySubtitle,
                    ),
                    (
                      'shop.verify-first.heading',
                      s.shopVerifyFirstTitle,
                      s.shopVerifyFirstSubtitle,
                    ),
                  ];
                  return RepaintBoundary(
                    key: const ValueKey('capture'),
                    child: ColoredBox(
                      color: roles.color('Surface/Base'),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final (id, title, subtitle) in items)
                            AppPageHeader(
                              elementId: id,
                              title: title,
                              subtitle: subtitle,
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-page-header-shop-legal-$_state-$locale',
        configuration: {'locale': locale, 'master': '21056:26'},
      );
    });
  }
}
