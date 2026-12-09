import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/games/src/presentation/widgets/game_action_row.dart';
import 'package:mygame_p2e/features/games/src/presentation/widgets/games_item_parts.dart';
import 'package:mygame_p2e/features/games/src/presentation/widgets/studio_hero.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W1 games After capture: Page Header (FIG-038) and the Master Studio Game
// Row / Top Chart Row meta (FIG-080 / FIG-081). Before PNGs were taken from the
// pre-migration widgets and are kept in evidence/p6-games-before-after.
const _art = AssetImage('assets/images/auth/entry_illustration.png');

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('after-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 900);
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppPageHeader(
                        elementId: 'c.intro',
                        title: fa ? 'برترین‌ها' : 'Top Charts',
                        subtitle: fa
                            ? 'هر روز به‌روز می‌شود'
                            : 'Updated every day',
                      ),
                      GameActionRow(
                        elementId: 'c.chart',
                        presentation: GameActionRowPresentation.chart,
                        image: _art,
                        title: fa ? 'تخته نرد' : 'Backgammon',
                        detail: '',
                        metadata: GamesRatingMetadata(
                          category: fa ? 'فکری' : 'Board',
                          rating: fa ? '۵٫۰' : '5.0',
                          accessLabel: fa ? 'فوری' : 'Instant',
                        ),
                        rank: fa ? '۱' : '1',
                        actionLabel: fa ? 'بازی' : 'Play',
                        onAction: () {},
                      ),
                      GameActionRow(
                        elementId: 'c.studio',
                        presentation: GameActionRowPresentation.studioCatalog,
                        image: _art,
                        title: 'Clash of Clans',
                        detail: '',
                        metadata: GamesRatingMetadata(
                          category: fa ? 'استراتژی' : 'Strategy',
                          rating: fa ? '۴٫۵' : '4.5',
                          accessLabel: fa ? '۵۷۳ MB' : '573 MB',
                          size: GamesRatingMetadataSize.small,
                        ),
                        rank: fa ? '۱' : '1',
                        actionLabel: fa ? 'باز کن' : 'Open',
                        actionCaption: fa ? 'نصب‌شده' : 'Installed',
                        onAction: () {},
                      ),
                      StudioHero(
                        elementId: 'c.hero',
                        logo: _art,
                        name: 'Supercell',
                        tagline: fa ? 'سازنده بازی' : 'Game developer',
                        stats: [
                          StudioStat(label: fa ? 'بازی' : 'Games', value: '5'),
                          StudioStat(
                            label: fa ? 'دنبال‌کننده' : 'Followers',
                            value: '2.4M',
                          ),
                        ],
                        isFollowing: false,
                        followLabel: fa ? 'دنبال کن' : 'Follow',
                        notifyLabel: fa ? 'اعلان' : 'Notify',
                      ),
                    ],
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
        tester.getSize(find.byKey(const ValueKey('page-header-title'))).height,
        greaterThan(0),
      );
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-w1-games-after-$locale',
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
