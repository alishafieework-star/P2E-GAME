import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

// P4/FAM-05: Master Radio Button 16481:4815 (opt-in AppRadioStyle.master).
void main() {
  for (final fa in [false, true]) {
    for (final selected in [false, true]) {
      testWidgets('master radio selected=$selected ${fa ? "FA" : "EN"}', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            home: UiIdentityScope(
              routeName: 'test.radio',
              child: Localizations(
                locale: Locale(fa ? 'fa' : 'en'),
                delegates: const [DefaultWidgetsLocalizations.delegate],
                child: Directionality(
                  textDirection: fa ? TextDirection.rtl : TextDirection.ltr,
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: SizedBox(
                      width: 370,
                      child: AppRadio<int>(
                        elementId: 'test.radio.master',
                        value: 1,
                        groupValue: selected ? 1 : 0,
                        onChanged: (_) {},
                        label: 'Option',
                        style: AppRadioStyle.master,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(
          tester.getSize(find.byKey(const ValueKey('radio-master-mark'))),
          const Size(24, 24),
        );
        expect(
          tester
              .getSize(find.byKey(const ValueKey('test.radio.master.visual')))
              .height,
          40,
        );
        final id = tester.widget<ElementIdentity>(find.byType(ElementIdentity));
        expect(id.fileKey, DesignSource.masterFileKey);
        expect(id.componentSetId, '16481:4815');
        expect(
          id.variantId,
          fa
              ? (selected ? '21056:1171' : '21056:1149')
              : (selected ? '16481:4995' : '16481:4816'),
        );
        expect(
          id.rawVariantName,
          'State=${selected ? 'Selected' : 'Not Selected'}, '
          'Language=${fa ? 'FA' : 'EN'}',
        );
      });
    }
  }

  testWidgets('legacy radio default is unchanged', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        home: UiIdentityScope(
          routeName: 'test.radio',
          child: Center(
            child: AppRadio<int>(
              elementId: 'test.radio.legacy',
              value: 1,
              groupValue: 1,
              onChanged: (_) {},
              label: 'Option',
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('radio-master-mark')), findsNothing);
  });
}
