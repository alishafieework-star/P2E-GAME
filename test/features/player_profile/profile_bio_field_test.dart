import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_bio_field.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

Future<TextEditingController> _host(
  WidgetTester tester, {
  double width = 402,
  bool persian = false,
  double scale = 1,
  bool readOnly = false,
}) async {
  tester.view.physicalSize = Size(width, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final controller = TextEditingController();
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppThemeFactory.build(
        brightness: Brightness.dark,
        skin: productSkin,
      ),
      home: Directionality(
        textDirection: persian ? TextDirection.rtl : TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(
            size: Size(width, 874),
            textScaler: TextScaler.linear(scale),
          ),
          child: Scaffold(
            body: UiIdentityScope(
              routeName: 'profile.bio.fixture',
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.all(16),
                child: RepaintBoundary(
                  key: const ValueKey('bio.capture'),
                  child: Builder(
                    builder: (context) => ColoredBox(
                      color: SkinTheme.of(context)
                          .valuesFor(Brightness.dark)
                          .surfaceBase,
                      child: ProfileBioField(
                        elementId: 'account.edit.bio',
                        controller: controller,
                        label: persian ? 'دربارهٔ من' : 'Bio',
                        optionalLabel: persian ? '(اختیاری)' : '(Optional)',
                        hint: persian
                            ? 'چند کلمه دربارهٔ سبک بازی‌ات…'
                            : 'A few words about how you play…',
                        counter: persian ? '۰ / ۱۲۰' : '0 / 120',
                        limit: 120,
                        readOnly: readOnly,
                      ),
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
  return controller;
}

void main() {
  for (final width in [402.0, 320.0]) {
    for (final persian in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        final name =
            'edit-bio-${persian ? 'fa' : 'en'}-${width.toInt()}-${scale.toInt()}x';
        testWidgets('source Bio geometry and text growth $name', (
          tester,
        ) async {
          await _host(tester, width: width, persian: persian, scale: scale);
          expect(tester.takeException(), isNull);
          if (!persian && scale == 1) {
            expect(tester.getSize(find.byType(ProfileBioField)).height, 164);
            final label = tester.widget<Text>(find.text('Bio')).style!;
            expect(label.fontSize, 14);
            expect(label.fontWeight, FontWeight.w600);
            expect(label.height, 18 / 14);
            expect(label.letterSpacing, -.56);
          }
          final input = tester.widget<EditableText>(find.byType(EditableText));
          expect(input.style.fontSize, 16);
          // D-417: Master input text is SemiBold; the empty placeholder is
          // Regular.
          expect(input.style.fontWeight, FontWeight.w600);
          final hint = tester.widget<Text>(
            find.text(
              persian
                  ? 'چند کلمه دربارهٔ سبک بازی‌ات…'
                  : 'A few words about how you play…',
            ),
          );
          expect(hint.style!.fontWeight, FontWeight.w400);
          expect(input.maxLines, isNull);
          final identity = tester.widget<ElementIdentity>(
            find
                .byWidgetPredicate(
                  (w) =>
                      w is ElementIdentity &&
                      w.elementId == 'account.edit.bio' &&
                      w.runtimeLocator?.slotPath == null,
                )
                .first,
          );
          // D-417: Master Base Label Text Field, State=Default.
          expect(identity.variantId, persian ? '21056:1383' : '18994:23695');
          await captureProductEvidence(
            tester,
            find.byKey(const ValueKey('bio.capture')),
            name,
            configuration: {
              'locale': persian ? 'fa' : 'en',
              'textScale': scale,
              'sourceNode': persian ? '21056:1383' : '18994:23695',
              'scope': 'isolated Bio, not complete Edit appearance acceptance',
            },
          );
        });
      }
    }
  }

  testWidgets('multiline draft respects graphemes and remains editable', (
    tester,
  ) async {
    final controller = await _host(tester, width: 320, persian: true, scale: 2);
    await tester.enterText(find.byType(EditableText), '🙂' * 121);
    await tester.pumpAndSettle();
    expect(controller.text.characters.length, 120);
    await tester.enterText(
      find.byType(EditableText),
      'First line\nSecond line',
    );
    await tester.pumpAndSettle();
    expect(controller.text, 'First line\nSecond line');
    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.focusNode.hasFocus, isTrue);
    expect(tester.takeException(), isNull);
    for (final identity in tester.widgetList<ElementIdentity>(
      find.byType(ElementIdentity),
    )) {
      expect(identity.resolved.toString(), isNot(contains('First line')));
    }
  });

  testWidgets('pending Save leaves the Bio control read-only', (tester) async {
    await _host(tester, readOnly: true);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).readOnly,
      isTrue,
    );
  });
}
