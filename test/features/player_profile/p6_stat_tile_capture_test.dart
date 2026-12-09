import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W1 player_profile Stat Tile capture (D-412): the Account Menu top
// (header and the Points, Coins and Level stats). Dark renders the v2 menu.
// Before: Local AccountMenuStat (Master geometry and paint, FA text lines
// 20/14). After: L2 StatTile with Pink, Emerald and Purple tones; FA text
// takes the Master FA 24/18 lines. Before: HTML-prototype
// stat cards (15/700 value, 11.5 label, 16 glyph, 6 gap, amber Level). After:
// Master Stat Tile 21058:74563 instances (16/600, 12, 14 glyph, gap 10,
// Pink, Emerald and Purple plates).
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 874);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            accountMenuDataProvider.overrideWith(
              (_) async => const {'username': 'example_player', 'level': 11},
            ),
            profileProvider.overrideWith(
              (_) async => const Profile(
                displayName: 'Player',
                username: 'example_player',
              ),
            ),
            balanceProvider.overrideWith(
              (_) async => const Balance(points: 12450, coins: 1450),
            ),
          ],
          child: MaterialApp(
            locale: Locale(locale),
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const UiIdentityScope(
              routeName: 'account.menu',
              child: RepaintBoundary(
                key: ValueKey('capture'),
                child: AccountMenuScreen(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-stat-tile-$_state-$locale',
        configuration: {'locale': locale, 'theme': 'dark', 'state': _state},
      );
    });
  }
}
