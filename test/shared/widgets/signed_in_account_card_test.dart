import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/widgets/signed_in_account_card.dart';
import 'package:p2e_design_system/design_system.dart';

// P5/FAM-32: Master Signed-in Account 21056:1607 (Dark).
void main() {
  for (final fa in [false, true]) {
    testWidgets('signed-in card ${fa ? 'FA' : 'EN'}', (tester) async {
      var changed = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          home: UiIdentityScope(
            routeName: 'test.signed',
            child: Localizations(
              locale: Locale(fa ? 'fa' : 'en'),
              delegates: const [DefaultWidgetsLocalizations.delegate],
              child: Directionality(
                textDirection: fa ? TextDirection.rtl : TextDirection.ltr,
                child: Scaffold(
                  body: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: SizedBox(
                      width: 362,
                      child: SignedInAccountCard(
                        elementId: 'test.signed',
                        initial: 'A',
                        label: 'Logging in as',
                        identifier: '+98 912 827 9503',
                        changeLabel: 'Change',
                        onChange: () => changed++,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      final size = tester.getSize(find.byType(SignedInAccountCard));
      expect(size.width, 362);
      expect(size.height, greaterThanOrEqualTo(68));
      final id = tester.widget<ElementIdentity>(
        find.byType(ElementIdentity).first,
      );
      expect(id.fileKey, DesignSource.masterFileKey);
      expect(id.componentSetId, '21056:1607');
      expect(id.variantId, fa ? '21056:1577' : '19866:52143');
      final host = tester.getRect(find.byType(SignedInAccountCard));
      final label = tester.getRect(
        find.byKey(const ValueKey('signed-in-label')),
      );
      // 10 padding + 48 avatar cell + 10 gap on the start side.
      expect(fa ? host.right - label.right : label.left - host.left, 68);
      await tester.tap(find.text('Change'));
      expect(changed, 1);
    });
  }
}
