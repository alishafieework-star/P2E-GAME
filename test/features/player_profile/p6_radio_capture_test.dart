import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/widgets/list_row.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W1 player_profile Radio capture (D-408): the shared ListRow radio
// (the former SettingsChoiceMark) on its row surface, at 1× and 3×.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 420);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      final roles = productSkin.valuesFor(Brightness.dark);
      Widget row(int i, bool selected) => ListRow(
        elementId: 'capture.radio.${const ['first', 'second', 'zoom'][i]}',
        label: fa ? 'گزینه ${i + 1}' : 'Option ${i + 1}',
        trailing: ListRowTrailing.radio,
        selected: selected,
        onPressed: () {},
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          supportedLocales: const [Locale('en'), Locale('fa')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          home: Scaffold(
            body: UiIdentityScope(
              routeName: 'capture',
              child: RepaintBoundary(
                key: const ValueKey('capture'),
                child: ColoredBox(
                  color: roles.color('Surface/Base'),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ColoredBox(
                          color: roles.color('Surface Container/Base'),
                          child: Column(
                            children: [row(0, true), row(1, false)],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // The trailing mark magnified 3× from the end side.
                        for (final selected in [true, false])
                          SizedBox(
                            height: 120,
                            child: ClipRect(
                              child: Transform.scale(
                                scale: 3,
                                alignment: AlignmentDirectional.centerEnd
                                    .resolve(
                                      fa
                                          ? TextDirection.rtl
                                          : TextDirection.ltr,
                                    ),
                                child: ColoredBox(
                                  color: roles.color('Surface Container/Base'),
                                  child: row(2, selected),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-radio-$_state-$locale',
        configuration: {'locale': locale, 'theme': 'dark', 'state': _state},
      );
    });
  }
}
