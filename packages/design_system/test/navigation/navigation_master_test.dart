import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

// P4/FAM-15: Master Navigator Bar Container 18422:11475 / Vertical Item.
void main() {
  const en = {
    'home': '18422:11474',
    'mission': '18882:16798',
    'games': '18882:16840',
    'leaderboard': '18882:16882',
    'shop': '18882:16924',
  };
  const fa = {
    'home': '21033:127242',
    'mission': '21033:127248',
    'games': '21033:127254',
    'leaderboard': '21033:127260',
    'shop': '21033:127266',
  };
  for (final persian in [false, true]) {
    for (final selected in en.keys) {
      testWidgets('bar identity $selected ${persian ? "FA" : "EN"}', (
        tester,
      ) async {
        final items = [
          for (final d in NavigationBarSpec.lookup(
            Brightness.dark,
          ).referenceDestinations)
            AppNavigationDestination(id: d.id, label: d.label, icon: d.icon),
        ];
        await tester.pumpWidget(
          MaterialApp(
            theme: AppThemeFactory.build(brightness: Brightness.dark),
            home: Localizations(
              locale: Locale(persian ? 'fa' : 'en'),
              delegates: const [DefaultWidgetsLocalizations.delegate],
              child: Directionality(
                textDirection: persian ? TextDirection.rtl : TextDirection.ltr,
                child: Scaffold(
                  body: Align(
                    alignment: AlignmentDirectional.bottomStart,
                    child: SizedBox(
                      width: 402,
                      child: AppNavigationBar(
                        elementId: 'test.nav',
                        runtimeLocator: const UiRuntimeLocator(
                          routeName: 'nav',
                          routeInstanceId: 'test',
                        ),
                        destinations: items,
                        selectedDestinationId: selected,
                        onDestinationSelected: (_) {},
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
        final id = tester.widget<ElementIdentity>(
          find.byWidgetPredicate(
            (w) => w is ElementIdentity && w.elementId == 'test.nav',
          ),
        );
        expect(id.fileKey, DesignSource.masterFileKey);
        expect(id.componentSetId, '18422:11475');
        expect(id.variantId, (persian ? fa : en)[selected]);
        expect(
          id.rawVariantName,
          contains('Language=${persian ? 'FA' : 'EN'}'),
        );
        // Master EN bar is 68px; FA keeps the frame grown to its 18px line (71)
        // because the repo forbids text overflowing its frame.
        expect(
          tester.getSize(find.byKey(const ValueKey('test.nav.content'))).height,
          persian ? 71 : 68,
        );
      });
    }
  }
}
