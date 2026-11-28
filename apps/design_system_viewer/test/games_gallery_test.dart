import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system_viewer/main.dart';

void main() {
  testWidgets('Games gallery mounts the new families', (tester) async {
    tester.view.physicalSize = const Size(2400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const DevelopmentViewer());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('section-9')));
    await tester.pumpAndSettle();
    expect(find.text('Games components'), findsOneWidget);
    expect(find.text('Sponsored game'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
