import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/widgets/sponsored_game_card.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 Sponsored card After (D-402): the L2 SponsoredGameCard (Master FIG-088)
// in its games (top, pressable) and home (bottom) uses. Before PNGs are kept
// in evidence/p6-sponsored-card-before-after.
const _art = AssetImage('assets/images/auth/entry_illustration.png');

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('after-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 280);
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
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 24,
                      children: [
                        for (final pressable in [true, false])
                          SponsoredGameCard(
                            key: ValueKey(pressable),
                            elementId: 'c.$pressable',
                            image: _art,
                            title: fa ? 'شطرنج' : 'Chess',
                            publisher: 'Chess.com',
                            rating: fa ? '۴٫۹' : '4.9',
                            adLabel: fa ? 'اسپانسر' : 'Sponsored',
                            onPressed: pressable ? () {} : null,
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
      expect(
        tester.getSize(
          find.byKey(const ValueKey('sponsored-card-image')).first,
        ),
        const Size(80, 80),
      );
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-sponsored-card-after-$locale',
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
