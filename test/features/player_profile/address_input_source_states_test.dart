import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
    'address source states paint centered strokes without moving input',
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
        expect(border.top.strokeAlign, BorderSide.strokeAlignCenter);
        expect(tester.getRect(decoration), sourceRect);
        expect(tester.getTopLeft(editable), originalInputOffset);
        expect(
          tester.widget<EditableText>(editable).style.fontWeight,
          controller.text.isEmpty ? FontWeight.w400 : FontWeight.w600,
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

      await check('default', roles.outlineVariant, 1.5, '23168:227402');
      // Inspect actual pixels beyond the logical input edge. An inside stroke
      // would leave x15 entirely at the page background and fail this check.
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const ValueKey('address.source.capture')),
      );
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 1);
        try {
          final bytes = (await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          ))!;
          final y = sourceRect.center.dy.floor();
          final outside = sourceRect.left.floor() - 1;
          final farOutside = outside - 2;
          int red(int x) => bytes.getUint8((y * image.width + x) * 4);
          expect(red(outside), greaterThan(red(farOutside)));
        } finally {
          image.dispose();
        }
      });

      await tester.showKeyboard(editable);
      await tester.pumpAndSettle();
      await check('focused-empty', roles.outlineBase, 2, '23168:227461');
      await tester.enterText(editable, 'Written address');
      await tester.pumpAndSettle();
      await check(
        'focused-written',
        SettingsAccountInstanceColors.primary,
        1.5,
        '23168:227434',
      );
      FocusManager.instance.primaryFocus!.unfocus();
      await tester.pumpAndSettle();
      await check('written', roles.outlineBase, 1.5, '23168:227377');
      controller.clear();
      await tester.pumpAndSettle();
      await check('cleared', roles.outlineVariant, 1.5, '23168:227402');
      expect(tester.takeException(), isNull);
    },
  );
}
