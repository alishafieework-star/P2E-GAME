import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/widgets/reel_card.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 Reel Card After: the L2 ReelCard (Master FIG-055) now used by games
// (left) and home (right). Before PNGs (ReelTile / HomeReelTile) are kept in
// evidence/p6-reel-card-before-after.
const _art = AssetImage('assets/images/auth/entry_illustration.png');

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('after-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 300);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      final caption = fa
          ? 'سیفو: ۱۲ ضربه پشت سر هم بدون خراش'
          : 'Sifu: 12-hit combo without a scratch';
      final views = fa ? '۳۱٫۲K' : '31.2K';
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
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 40,
                      children: [
                        for (final id in ['games', 'home'])
                          ReelCard(
                            key: ValueKey(id),
                            elementId: 'c.$id',
                            poster: _art,
                            gameIcon: _art,
                            gameName: 'Sifu',
                            caption: caption,
                            viewCount: views,
                            onPressed: () {},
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
        tester.getSize(find.byKey(const ValueKey('games'))),
        const Size(140, 248),
      );
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-reel-card-after-$locale',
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
