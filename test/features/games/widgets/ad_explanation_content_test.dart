import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/games/src/presentation/widgets/ad_explanation_content.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  testWidgets('renders caller copy and delegates confirmation in RTL at 2×', (
    tester,
  ) async {
    var confirmations = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: UiIdentityScope(
            routeName: 'games.ad-explanation',
            child: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: Scaffold(
                body: Center(
                  child: SizedBox(
                    width: 320,
                    child: AdExplanationContent(
                      elementId: 'games.ad-explanation.content',
                      title: 'Sample title',
                      rows: const [
                        AdExplanationRow(
                          icon: AssetAppIcon(AppIconId.star),
                          text: 'Sample explanation supplied by the caller.',
                        ),
                      ],
                      confirmLabel: 'Confirm',
                      onConfirm: () => confirmations++,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sample title'), findsOneWidget);
    expect(
      find.text('Sample explanation supplied by the caller.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Confirm'));
    expect(confirmations, 1);
  });
}
