import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/widgets/game_reward_tag.dart';
import 'package:p2e_design_system/design_system.dart';

Future<void> _mount(WidgetTester tester, String language) => tester.pumpWidget(
  MaterialApp(
    theme: AppThemeFactory.build(
      brightness: Brightness.dark,
      skin: productSkin,
    ),
    locale: Locale(language),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: const Scaffold(
      body: Center(
        child: UiIdentityScope(
          routeName: 'test',
          child: GameRewardTag(
            elementId: 'test.reward',
            amount: '+250',
            unit: 'pts',
          ),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('English keeps amount and unit in one Glass tag', (tester) async {
    await _mount(tester, 'en');
    expect(find.byKey(const ValueKey('price-tag-unit')), findsOneWidget);
    expect(find.text('pts'), findsOneWidget);
  });

  testWidgets('Persian omits the unit and isolates the sign left to right', (
    tester,
  ) async {
    await _mount(tester, 'fa');
    expect(find.byKey(const ValueKey('price-tag-unit')), findsNothing);
    final amount = tester.widget<Text>(
      find.byKey(const ValueKey('price-tag-amount')),
    );
    expect(amount.data, '\u2066+250\u2069');
  });
}
