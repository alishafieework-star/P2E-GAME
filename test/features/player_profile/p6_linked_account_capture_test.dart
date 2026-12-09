import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/settings_linked_card.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';

// P6 W2 row 30: SettingsLinkedCard against Master Linked Account Row
// 20213:135, and the provider picker LinkedServiceChoice.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 420);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      String n(String en, String persian) => fa ? persian : en;
      final roles = productSkin.valuesFor(Brightness.dark);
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
                      mainAxisSize: MainAxisSize.min,
                      spacing: 12,
                      children: [
                        SettingsLinkedCard(
                          id: 'google',
                          name: 'Google',
                          accountLabel: 'a••••@gmail.com',
                          connectedLabel: n('Connected', 'متصل'),
                          disconnectLabel: n('Disconnect', 'قطع اتصال'),
                          icon: const AccountSourceArtwork(
                            SettingsAccountArtwork.linkedGoogle,
                          ),
                          onDisconnect: () {},
                        ),
                        SettingsLinkedCard(
                          id: 'xbox',
                          name: 'Xbox',
                          accountLabel: 'Player_42',
                          connectedLabel: n('Connected', 'متصل'),
                          disconnectLabel: n('Disconnect', 'قطع اتصال'),
                          icon: const AccountSourceArtwork(
                            SettingsAccountArtwork.linkedXbox,
                          ),
                          onDisconnect: () {},
                        ),
                        ColoredBox(
                          color: roles.surfaceContainerBase,
                          child: Column(
                            children: [
                              LinkedServiceChoice(
                                id: 'steam',
                                name: 'Steam',
                                detail: n('Sync progress', 'همگام‌سازی پیشرفت'),
                                selected: true,
                                onPressed: () {},
                              ),
                              LinkedServiceChoice(
                                id: 'epic',
                                name: 'Epic Games',
                                detail: n('Sync friends', 'همگام‌سازی دوستان'),
                                selected: false,
                                onPressed: () {},
                              ),
                            ],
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
      expect(tester.takeException(), isNull);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-linked-account-$_state-$locale',
        configuration: {'locale': locale, 'master': '20213:135'},
      );
    });
  }
}
