import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

// P4/FAM-04: Master Base Text Field 18562:5887 frame heights (EN 102/106,
// FA 102/110) and Persian text without tracking.
void main() {
  for (final rtl in [false, true]) {
    for (final written in [false, true]) {
      testWidgets('Base Text Field height rtl=$rtl written=$written', (
        tester,
      ) async {
        final c = TextEditingController(text: written ? 'Value' : '');
        addTearDown(c.dispose);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            home: Directionality(
              textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
              child: Scaffold(
                body: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: SizedBox(
                    width: 370,
                    child: UiIdentityScope(
                      routeName: 'test.tf',
                      child: AppTextField(
                        elementId: 'test.tf.master',
                        label: 'Text Field Label',
                        options: FieldInputOptions(
                          controller: c,
                          hint: 'Place Holder',
                          supportingText: 'Supporting text.',
                          showRequirement: true,
                          requirementLabels: const FieldRequirementLabels(
                            required: '(Required)',
                            optional: '(Optional)',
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
        await tester.pumpAndSettle();
        final h = tester.getSize(find.byType(AppTextField)).height;
        expect(h, !written ? 102 : (rtl ? 110 : 106));
      });
    }
  }
}
