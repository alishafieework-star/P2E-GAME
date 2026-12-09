import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/identity_birth_date_sheet.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/identity_form_screens.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/formatting/solar_birth_date.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

Widget host(
  Widget child, {
  double scale = 1,
  bool rtl = false,
  double? keyboard,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: AppThemeFactory.build(brightness: Brightness.dark, skin: productSkin),
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        padding: const EdgeInsets.fromLTRB(0, 54, 0, 12),
        viewInsets: keyboard == null ? null : EdgeInsets.only(bottom: keyboard),
        textScaler: TextScaler.linear(scale),
      ),
      child: Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: UiIdentityScope(
          routeName: 'identity.form.fixture',
          child: RepaintBoundary(
            key: const ValueKey('identity.form.capture'),
            child: child,
          ),
        ),
      ),
    ),
  ),
);
Finder button(String id) =>
    find.byWidgetPredicate((w) => w is AppButton && w.elementId == id);
Finder plate(String id) => find.byKey(ValueKey('account.identity.$id.visual'));
Finder editor(String id) => find.descendant(
  of: find.byKey(ValueKey('account.identity.$id.editor')),
  matching: find.byType(EditableText),
);

void main() {
  for (final scale in [1.0, 2.0]) {
    for (final rtl in [false, true]) {
      testWidgets(
        'source name/details fields, keyboard and callbacks ${scale}x RTL=$rtl',
        (tester) async {
          tester.view.physicalSize = Size(
            scale == 1 ? 402 : 320,
            scale == 1 ? 874 : 640,
          );
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final first = TextEditingController(text: 'Ardeshir'),
              last = TextEditingController(text: 'Rashidi'),
              id = TextEditingController(text: '0012345678'),
              birth = TextEditingController(text: '1374/06/21');
          addTearDown(() {
            first.dispose();
            last.dispose();
            id.dispose();
            birth.dispose();
          });
          var submits = 0, dates = 0;
          Widget name({double keyboard = 0}) => host(
            IdentityNameScreen(
              firstName: first,
              lastName: last,
              nameLimit: 120,
              fromScan: true,
              onBack: () {},
              onContinue: () => submits++,
              onChanged: () {},
              hasUnread: true,
            ),
            scale: scale,
            rtl: rtl,
            keyboard: keyboard,
          );
          await tester.pumpWidget(name());
          await tester.pumpAndSettle();
          expect(find.text('First name'), findsOneWidget);
          expect(find.text('Last name'), findsOneWidget);
          if (scale == 1 && !rtl) {
            expect(tester.getSize(plate('first-name')).height, 52);
            expect(tester.getRect(plate('first-name')).left, 16);
            expect(tester.getSize(plate('last-name')).height, 52);
            expect(
              tester.getRect(button('account.identity.name.primary')).bottom,
              850,
            );
            await captureProductEvidence(
              tester,
              find.byKey(const ValueKey('identity.form.capture')),
              'phase08-identity-name',
              configuration: {
                'source': '23168:227242',
                'scope': 'source composition, not complete native flow',
              },
            );
          }
          await tester.ensureVisible(editor('first-name'));
          await tester.showKeyboard(editor('first-name'));
          await tester.pumpAndSettle();
          // D-417: Master Base Label keeps the leading glyph; focus is the
          // Outline/Base 2 stroke on the Input Container only.
          BoxBorder? stroke(String id) {
            final box = tester.widget<DecoratedBox>(
              find
                  .ancestor(of: plate(id), matching: find.byType(DecoratedBox))
                  .first,
            );
            return (box.decoration as BoxDecoration).border;
          }

          expect((stroke('first-name')! as Border).top.width, 2);
          expect((stroke('last-name')! as Border).top.width, 1.5);
          final glyph = find.descendant(
            of: plate('first-name'),
            matching: find.byType(AccountSourceArtwork),
          );
          expect(tester.getSize(glyph), const Size(24, 24));
          if (scale == 1 && !rtl) {
            await tester.pumpWidget(name(keyboard: 331));
            await tester.pumpAndSettle();
            await captureProductEvidence(
              tester,
              find.byKey(const ValueKey('identity.form.capture')),
              'phase08-identity-name-focused-d333',
              configuration: {
                'source': '23168:227276',
                'scope': 'D-417 focused Base Label with simulated IME inset; native IME evidence is D-332',
              },
            );
          }
          await tester.enterText(editor('first-name'), 'Corrected');
          await tester.testTextInput.receiveAction(TextInputAction.next);
          await tester.pumpAndSettle();
          expect(
            tester.widget<EditableText>(editor('last-name')).focusNode.hasFocus,
            isTrue,
          );
          expect((stroke('first-name')! as Border).top.width, 1.5);
          expect((stroke('last-name')! as Border).top.width, 2);
          await tester.pumpWidget(name(keyboard: 280));
          await tester.pumpAndSettle();
          await tester.ensureVisible(button('account.identity.name.primary'));
          await tester.tap(button('account.identity.name.primary'));
          await tester.pumpAndSettle();
          expect(submits, 1);
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(
            host(
              IdentityDetailsScreen(
                documentNumber: id,
                birthDate: birth,
                idLength: 10,
                onBack: () {},
                onSubmit: () => submits++,
                onBirthDate: () => dates++,
                onChanged: () {},
                hasUnread: true,
              ),
              scale: scale,
              rtl: rtl,
            ),
          );
          await tester.pumpAndSettle();
          if (scale == 1 && !rtl) {
            expect(tester.getSize(plate('document-number')).height, 52);
            expect(tester.getSize(plate('birth-date')).height, 52);
            await captureProductEvidence(
              tester,
              find.byKey(const ValueKey('identity.form.capture')),
              'phase08-identity-details',
              configuration: {
                'source': '23168:227259',
                'scope': 'source composition, not complete native flow',
              },
            );
          }
          await tester.ensureVisible(editor('document-number'));
          await tester.enterText(editor('document-number'), '۰۰۱۲۳۴۵۶۷۸9x');
          expect(id.text, '0012345678');
          tester.view.viewInsets = FakeViewPadding(
            bottom: scale == 1 ? 570 : 380,
          );
          await tester.pumpAndSettle();
          expect(
            tester.getRect(plate('document-number')).bottom,
            lessThanOrEqualTo(
              tester.view.physicalSize.height -
                  tester.view.viewInsets.bottom -
                  8,
            ),
          );
          tester.view.resetViewInsets();
          await tester.pumpAndSettle();
          await tester.ensureVisible(plate('birth-date'));
          await tester.tap(plate('birth-date'));
          await tester.pumpAndSettle();
          expect(dates, 1);
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
        },
      );
    }
  }
  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'flat Solar Hijri sheet retains local draft and full-sized text ${scale}x',
      (tester) async {
        tester.view.physicalSize = Size(
          scale == 1 ? 402 : 320,
          scale == 1 ? 874 : 640,
        );
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        DateTime? accepted;
        var cancelled = 0;
        await tester.pumpWidget(
          host(
            IdentityBirthDateSheet(
              minimum: DateTime.utc(1900),
              maximum: DateTime.utc(2026),
              initial: DateTime.utc(1995, 9, 12),
              onDone: (value) => accepted = value,
              onCancel: () => cancelled++,
            ),
            scale: scale,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final wheel = find.byKey(const ValueKey('identity.birth-date.wheel'));
        if (scale == 1) {
          expect(tester.getSize(wheel), const Size(354, 236));
          expect(tester.getTopLeft(wheel).dy, closeTo(486, .1));
          await captureProductEvidence(
            tester,
            find.byKey(const ValueKey('identity.form.capture')),
            'phase08-identity-birth-date',
            configuration: {
              'source': '23168:229477',
              'scope': 'source sheet composition only; actual app barrier/route remains pending',
            },
          );
        }
        for (final paragraph in tester.renderObjectList<RenderParagraph>(
          find.descendant(of: wheel, matching: find.byType(RichText)),
        )) {
          expect(paragraph.didExceedMaxLines, isFalse);
        }
        final dayPages = find.byKey(
          const ValueKey('identity.birth-date.day.pages'),
        );
        await tester.ensureVisible(dayPages);
        await tester.drag(dayPages, Offset(0, -44 * scale));
        await tester.pumpAndSettle();
        expect(accepted, isNull);
        await tester.ensureVisible(button('account.identity.birth-date.done'));
        await tester.tap(button('account.identity.birth-date.done'));
        await tester.pumpAndSettle();
        expect(formatSolarBirthDate(accepted!), '1374/06/22');
        await tester.ensureVisible(
          button('account.identity.birth-date.cancel'),
        );
        await tester.tap(button('account.identity.birth-date.cancel'));
        expect(cancelled, 1);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
