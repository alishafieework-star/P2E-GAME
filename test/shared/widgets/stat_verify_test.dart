import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/widgets/stat_tile.dart';
import 'package:mygame_p2e/shared/widgets/verify_status.dart';
import 'package:p2e_design_system/design_system.dart';

// P5/FAM-30: Master Stat Tile 21058:74563 and Verify Status 20604:196 (Dark).
Future<void> _mount(
  WidgetTester tester,
  Widget child, {
  bool fa = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppThemeFactory.build(
        brightness: Brightness.dark,
        skin: productSkin,
      ),
      home: UiIdentityScope(
        routeName: 'test.stat',
        child: Localizations(
          locale: Locale(fa ? 'fa' : 'en'),
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: Directionality(
            textDirection: fa ? TextDirection.rtl : TextDirection.ltr,
            child: Scaffold(
              body: Align(
                alignment: AlignmentDirectional.topStart,
                child: child,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  expect(tester.takeException(), isNull);
}

void main() {
  for (final fa in [false, true]) {
    final lang = fa ? 'FA' : 'EN';
    testWidgets('stat tile size and identity $lang', (tester) async {
      await _mount(
        tester,
        const SizedBox(
          width: 118,
          child: StatTile(elementId: 'test.stat', value: '7', label: 'Invited'),
        ),
        fa: fa,
      );
      // 10 + 28 + 4 + value + 4 + label + 10.
      expect(tester.getSize(find.byType(StatTile)).height, fa ? 98 : 90);
      expect(tester.getSize(find.byType(StatTile)).width, 118);
      final id = tester.widget<ElementIdentity>(
        find.byType(ElementIdentity).first,
      );
      expect(id.fileKey, DesignSource.masterFileKey);
      expect(id.componentSetId, '21058:74563');
      expect(id.variantId, fa ? '21058:74554' : '19866:53972');
    });

    for (final status in VerifyStatusKind.values) {
      testWidgets('verify ${status.name} $lang', (tester) async {
        await _mount(
          tester,
          VerifyStatus(
            elementId: 'test.verify',
            status: status,
            label: 'Label',
          ),
          fa: fa,
        );
        // Padding 4 + text line 14 (EN) / 16 (FA).
        expect(tester.getSize(find.byType(VerifyStatus)).height, fa ? 24 : 22);
        final id = tester.widget<ElementIdentity>(
          find.byType(ElementIdentity).first,
        );
        expect(id.componentSetId, '20604:196');
        const ids = {
          VerifyStatusKind.notVerified: ('20604:176', '21058:74530'),
          VerifyStatusKind.inReview: ('20604:181', '21058:74534'),
          VerifyStatusKind.verified: ('20604:186', '21058:74538'),
          VerifyStatusKind.rejected: ('20604:191', '21058:74542'),
        };
        expect(id.variantId, fa ? ids[status]!.$2 : ids[status]!.$1);
      });
    }
  }
}
