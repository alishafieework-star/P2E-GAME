import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/address_input_field.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

void main() {
  testWidgets('address and postal code plates stay above a resized IME', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final address = TextEditingController(), postal = TextEditingController();
    addTearDown(address.dispose);
    addTearDown(postal.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        home: Scaffold(
          body: UiIdentityScope(
            routeName: 'account.address-manual',
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 420),
                  AddressInputField(
                    kind: AddressInputKind.address,
                    label: 'Address',
                    requiredLabel: '(Required)',
                    hint: 'Street',
                    controller: address,
                  ),
                  AddressInputField(
                    kind: AddressInputKind.postalCode,
                    label: 'Postal code',
                    requiredLabel: '(Required)',
                    hint: 'Postal code',
                    controller: postal,
                  ),
                  const SizedBox(height: 110),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    for (final field in find.byType(AddressInputField).evaluate().toList()) {
      final instance = find.byWidget(field.widget);
      final editor = find.descendant(
        of: instance,
        matching: find.byType(EditableText),
      );
      final plate = find.descendant(
        of: instance,
        matching: find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).border != null,
        ),
      );
      await tester.ensureVisible(editor);
      await tester.showKeyboard(editor);
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 330);
      await tester.pumpAndSettle();
      expect(tester.getRect(plate).bottom, lessThanOrEqualTo(362));
      expect(tester.widget<EditableText>(editor).focusNode.hasFocus, isTrue);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
    }
  });

  testWidgets(
    'address Base Label states paint centre strokes without moving input',
    (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      tester.view.physicalSize = const Size(402, 220);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          home: Scaffold(
            body: UiIdentityScope(
              routeName: 'account.address-manual',
              child: RepaintBoundary(
                key: const ValueKey('address.source.capture'),
                child: ColoredBox(
                  color: productSkin.dark.surfaceBase,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: AddressInputField(
                      kind: AddressInputKind.address,
                      label: 'Address',
                      requiredLabel: '(Required)',
                      hint: 'Street, alley and building',
                      controller: controller,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final field = find.byType(AddressInputField);
      final decoration = find.descendant(
        of: field,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).border != null,
        ),
      );
      final editable = find.byType(EditableText);
      final sourceRect = tester.getRect(decoration);
      expect(sourceRect.size, const Size(370, 104));
      final originalInputOffset = tester.getTopLeft(editable);
      final roles = productSkin.dark;

      Future<void> check(
        String state,
        Color color,
        double width,
        String source,
      ) async {
        final paint =
            tester.widget<DecoratedBox>(decoration).decoration as BoxDecoration;
        final border = paint.border! as Border;
        expect(border.top.color, color);
        expect(border.top.width, width);
        // D-447 (supersedes D-417's inside claim): Master strokes are CENTER.
        expect(border.top.strokeAlign, BorderSide.strokeAlignCenter);
        expect(tester.getRect(decoration), sourceRect);
        expect(tester.getTopLeft(editable), originalInputOffset);
        expect(
          tester.widget<EditableText>(editable).style.fontWeight,
          FontWeight.w600,
        );
        await captureProductEvidence(
          tester,
          find.byKey(const ValueKey('address.source.capture')),
          'phase07-address-source-$state',
          configuration: {
            'source': source,
            'sourceState': state,
            'strokeWidth': width,
            'strokeAlignment': 'CENTER',
            'visualAcceptance': 'not inferred from passing measurement checks',
          },
        );
      }

      await check('default', roles.outlineVariant, 1.5, '18994:23694');

      await tester.showKeyboard(editable);
      await tester.pumpAndSettle();
      await check('focused-empty', roles.outlineBase, 2, '18994:23694');
      await tester.enterText(editable, 'Written address');
      await tester.pumpAndSettle();
      await check('focused-written', roles.outlineBase, 2, '18994:23694');
      FocusManager.instance.primaryFocus!.unfocus();
      await tester.pumpAndSettle();
      await check('written', roles.outlineBase, 1.5, '18994:23694');
      controller.clear();
      await tester.pumpAndSettle();
      await check('cleared', roles.outlineVariant, 1.5, '18994:23694');
      expect(tester.takeException(), isNull);
    },
  );
}
