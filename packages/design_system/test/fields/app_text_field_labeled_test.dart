import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:p2e_design_system/src/tokens/label_field_tokens.dart';

// D-417: Master Base Label Text Field 18994:23694. Single-line Input Container
// 52 (14 padding around the 24 leading slot), multiline 104, strokes inside,
// Default/Written/Focused strokes, Validation Indicator at the input height,
// and identity on the Master State × Language node.
Future<TextEditingController> _pump(
  WidgetTester tester, {
  bool rtl = false,
  bool multiline = false,
  String text = '',
  FieldValidationIndicator? indicator,
  FieldFeedback feedback = const FieldFeedback.neutral(),
}) async {
  final c = TextEditingController(text: text);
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
                routeName: 'test.labeled',
                child: AppTextField(
                  elementId: 'test.labeled',
                  label: 'Text Field Label',
                  options: FieldInputOptions(
                    controller: c,
                    presentation: FieldInputPresentation.labeled,
                    leading: const AssetAppIcon(
                      AppIconId.person,
                      decorative: true,
                    ),
                    hint: 'Place Holder',
                    supportingText: 'Supporting text.',
                    multiline: multiline,
                    validationIndicator: indicator,
                    feedback: feedback,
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
  return c;
}

const _visual = ValueKey('test.labeled.visual');

Border _stroke(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find
        .ancestor(of: find.byKey(_visual), matching: find.byType(DecoratedBox))
        .first,
  );
  return (box.decoration as BoxDecoration).border! as Border;
}

String? _variant(WidgetTester tester) => tester
    .widgetList<ElementIdentity>(find.byType(ElementIdentity))
    .firstWhere(
      (i) =>
          i.elementId == 'test.labeled' && i.runtimeLocator?.slotPath == null,
    )
    .variantId;

void main() {
  for (final rtl in [false, true]) {
    testWidgets('single line and multiline geometry rtl=$rtl', (tester) async {
      await _pump(tester, rtl: rtl);
      expect(tester.getSize(find.byKey(_visual)), const Size(370, 52));
      await _pump(tester, rtl: rtl, multiline: true);
      expect(tester.getSize(find.byKey(_visual)), const Size(370, 104));
      // Text Field starts at the leading icon's top (Master 18994:23767).
      final editor = find.byKey(const ValueKey('test.labeled.editor'));
      expect(
        tester.getTopLeft(editor).dy -
            tester.getTopLeft(find.byKey(_visual)).dy,
        14,
      );
    });
  }

  testWidgets('Default, Written and Focused strokes sit on the edge (D-447)', (
    tester,
  ) async {
    final roles = productSkin.dark;
    await _pump(tester);
    var stroke = _stroke(tester);
    expect(stroke.top.color, roles.outlineVariant);
    expect(stroke.top.width, 1.5);
    expect(stroke.top.strokeAlign, BorderSide.strokeAlignCenter);
    expect(_variant(tester), '18994:23695');

    await _pump(tester, text: 'Written');
    stroke = _stroke(tester);
    expect(stroke.top.color, roles.outlineBase);
    expect(stroke.top.width, 1.5);
    expect(_variant(tester), '18994:23753');

    await tester.tap(find.byKey(_visual));
    await tester.pumpAndSettle();
    stroke = _stroke(tester);
    expect(stroke.top.color, roles.outlineBase);
    expect(stroke.top.width, 2);
    expect(stroke.top.strokeAlign, BorderSide.strokeAlignCenter);
    expect(_variant(tester), '18994:23724');
  });

  testWidgets('Success indicator matches the input height', (tester) async {
    await _pump(
      tester,
      text: 'ardeshir_r',
      indicator: const FieldValidationIndicator(
        label: 'Available',
        tone: FieldIndicatorTone.success,
      ),
    );
    final indicator = find.byKey(const ValueKey('field-validation-indicator'));
    expect(tester.getSize(indicator).height, 52);
    expect(
      tester.getSize(indicator).width,
      greaterThanOrEqualTo(LabelFieldTokens.indicatorMinWidth),
    );
    expect(
      tester.getSize(find.byKey(_visual)).width +
          LabelFieldTokens.indicatorGap +
          tester.getSize(indicator).width,
      370,
    );
    // Success keeps the Outline/Variant stroke (Master 18994:23792).
    expect(_stroke(tester).top.color, productSkin.dark.outlineVariant);
    expect(_variant(tester), '18994:23782');
  });

  testWidgets('Error keeps the stroke and shows Rose supporting text', (
    tester,
  ) async {
    await _pump(
      tester,
      rtl: true,
      text: '12345',
      feedback: FieldFeedback.error('Enter 10 digits'),
    );
    expect(_stroke(tester).top.color, productSkin.dark.outlineVariant);
    final message = tester.widget<Text>(find.text('Enter 10 digits'));
    expect(message.style!.color, isNot(productSkin.dark.onSurfaceVariant));
    expect(_variant(tester), '21056:1521');
  });
}
