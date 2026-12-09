import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:p2e_design_system_viewer/main.dart';

void main() {
  for (final language in ['en', 'fa']) {
    testWidgets('$language collections catalog shows the primitives', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(2400, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        DevelopmentViewer(initialLocale: Locale(language)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('section-8')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('components-collections')));
      await tester.pumpAndSettle();
      expect(find.byType(AppSectionHeader), findsNWidgets(4));
      expect(
        tester
            .widgetList<AppSectionHeader>(find.byType(AppSectionHeader))
            .where(
              (header) =>
                  header.presentation == AppSectionHeaderPresentation.shop,
            ),
        hasLength(1),
      );
      expect(find.byType(AppShelf), findsNWidgets(3));
      expect(
        tester
            .widgetList<AppShelf>(find.byType(AppShelf))
            .map((s) => s.spacing),
        containsAll(AppShelfSpacing.values),
      );
      // Pager dots plus the Master Step Wizard style (D-438).
      expect(
        tester
            .widgetList<AppPageIndicator>(find.byType(AppPageIndicator))
            .map((i) => i.style),
        [AppPageIndicatorStyle.legacy, AppPageIndicatorStyle.stepWizard],
      );
      expect(tester.takeException(), isNull);
    });
  }
}
