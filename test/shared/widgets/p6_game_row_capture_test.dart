import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/widgets/game_info_row.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 Game Row After (D-401): GameInfoRow featured = Master Game Row FIG-077,
// card = its Games Expand Card instance. Before PNGs are kept in
// evidence/p6-game-row-before-after.
const _art = AssetImage('assets/images/auth/entry_illustration.png');

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('after-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 260);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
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
                child: _Surface(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      spacing: 24,
                      children: [
                        for (final layout in [
                          GameInfoLayout.featured,
                          GameInfoLayout.card,
                        ])
                          GameInfoRow(
                            key: ValueKey(layout.name),
                            elementId: 'c.${layout.name}',
                            layout: layout,
                            icon: _art,
                            name: fa ? 'کلش آو کلنز' : 'Clash of Clans',
                            creator: fa ? 'سوپرسل' : 'Supercell',
                            actionLabel: fa ? 'بازی کن' : 'Play Now',
                            caption: fa ? 'رایگان' : 'Free to Play',
                            onAction: () {},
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
      final context = tester.element(find.byKey(const ValueKey('capture')));
      await tester.runAsync(() => precacheImage(_art, context));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final icon = find.descendant(
        of: find.byKey(const ValueKey('featured')),
        matching: find.byType(Image),
      );
      expect(tester.getSize(icon), const Size(54, 54)); // D-449
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-game-row-after-$locale',
        configuration: {'locale': locale, 'state': 'after'},
      );
    });
  }
}

class _Surface extends StatelessWidget {
  const _Surface({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: SkinTheme.of(context)
        .valuesFor(Brightness.dark)
        .color('Surface/Base'),
    child: child,
  );
}
