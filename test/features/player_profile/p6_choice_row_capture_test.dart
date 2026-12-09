import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/identity_entry_surfaces.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_delivery_recipient.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W2 row 31: KYC document choices and Shop delivery recipient against
// Master Choice Row 20604:175.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 700);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      String n(String en, String persian) => fa ? persian : en;
      final roles = productSkin.valuesFor(Brightness.dark);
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
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IdentityDocumentChoices(
                        documents: [
                          (
                            kind: IdentityDocumentVisual.nationalCard,
                            label: n('National card', 'کارت ملی'),
                            detail: n(
                              'Front and back · fastest to check',
                              'پشت و رو · سریع‌ترین بررسی',
                            ),
                            recommended: true,
                          ),
                          (
                            kind: IdentityDocumentVisual.birthCertificate,
                            label: n('Birth certificate', 'شناسنامه'),
                            detail: n('Photo page', 'صفحهٔ عکس‌دار'),
                            recommended: false,
                          ),
                        ],
                        countryName: n('Iran', 'ایران'),
                        document: IdentityDocumentVisual.nationalCard,
                        countryLabel: n('Issuing country', 'کشور صادرکننده'),
                        recommended: n('Recommended', 'پیشنهادی'),
                        onCountry: () {},
                        onDocument: (_) {},
                      ),
                      Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 16,
                        ),
                        child: Column(
                          spacing: 12,
                          children: [
                            ShopDeliveryRecipient(
                              self: true,
                              title: n('Me', 'خودم'),
                              detail: 'Ali Rezaei · 0912 345 6789',
                              verifiedLabel: n('Verified', 'تأییدشده'),
                              onPressed: () {},
                            ),
                            ShopDeliveryRecipient(
                              self: false,
                              title: n('Someone else', 'شخص دیگر'),
                              detail: n(
                                'Not available yet',
                                'فعلاً در دسترس نیست',
                              ),
                              verifiedLabel: n('Verified', 'تأییدشده'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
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
        'p6-choice-row-$_state-$locale',
        configuration: {'locale': locale, 'master': '20604:175'},
      );
    });
  }
}
