import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/auth/src/presentation/entry/widgets/auth_entry_widgets.dart';
import 'package:p2e_design_system/design_system.dart';

import '../support/auth_harness.dart';
import '../support/product_capture.dart';

void main() {
  final cases = [
    for (final locale in ['en', 'fa'])
      for (final brightness in Brightness.values)
        for (final state in ['idle', 'focused', 'phone', 'email'])
          (locale, brightness, state, 1.0, 402.0),
    ('fa', Brightness.dark, 'email', 2.0, 402.0),
    ('en', Brightness.dark, 'idle', 1.0, 744.0),
  ];
  for (final (locale, brightness, state, scale, width) in cases) {
    final name =
        'auth-$state-$locale-${brightness.name}-$scale-${width.toInt()}';
    testWidgets(name, (tester) async {
      addTearDown(tester.view.reset);
      await pumpAuth(
        tester,
        width: width,
        locale: locale,
        brightness: brightness,
        scale: scale,
        keyboard: state != 'idle',
        focused: state != 'idle',
        raw: switch (state) {
          'phone' => '+98 912 827 9503',
          'email' => 'me.ardeshir.rashidi@gmail.com',
          _ => '',
        },
      );
      expect(tester.takeException(), isNull);
      final context = tester.element(find.byType(AppTextField));
      expect(Theme.of(context).brightness, brightness);
      expect(
        Directionality.of(context),
        locale == 'fa' ? TextDirection.rtl : TextDirection.ltr,
      );
      final field = tester.widget<AppTextField>(find.byType(AppTextField));
      expect(field.options.controller!.text, switch (state) {
        'phone' => '+98 912 827 9503',
        'email' => 'me.ardeshir.rashidi@gmail.com',
        _ => '',
      });
      expect(
        find.byType(HeroBanner),
        state == 'idle' ? findsOneWidget : findsNothing,
      );
      expect(
        find.byType(AppCheckbox),
        state == 'idle' ? findsOneWidget : findsNothing,
      );
      final button = tester.getRect(
        find.byKey(const ValueKey('auth.continue')),
      );
      expect(button.width, lessThanOrEqualTo(width));
      expect(button.height, greaterThanOrEqualTo(46));
      if (state != 'idle') {
        expect(button.bottom, lessThanOrEqualTo(874 - 331));
        expect(button.top, greaterThanOrEqualTo(0));
        expect(field.options.focusNode!.hasFocus, isTrue);
      }
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('auth-boundary')),
        name,
        configuration: {
          'locale': locale,
          'theme': brightness.name,
          'state': state,
          'scale': scale,
          'viewportWidth': width,
        },
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });
  }
}
