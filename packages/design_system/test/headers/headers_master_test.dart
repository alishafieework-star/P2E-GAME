import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

// P4/FAM-16: Master Page Header 21056:26 and Section Header 21031:373.
Future<void> _mount(
  WidgetTester tester,
  Widget child, {
  bool fa = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppThemeFactory.build(
        brightness: Brightness.dark,
        skin: productSkin,
      ),
      home: UiIdentityScope(
        routeName: 'test.headers',
        child: Localizations(
          locale: Locale(fa ? 'fa' : 'en'),
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: Directionality(
            textDirection: fa ? TextDirection.rtl : TextDirection.ltr,
            child: Scaffold(
              body: Align(
                alignment: AlignmentDirectional.topStart,
                child: SizedBox(width: 402, child: child),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  expect(tester.takeException(), isNull);
}

void main() {
  for (final fa in [false, true]) {
    testWidgets('page header ${fa ? "FA" : "EN"}', (tester) async {
      await _mount(
        tester,
        const AppPageHeader(
          elementId: 'test.page-header',
          title: 'Title',
          titleNote: 'Note',
          subtitle: 'Subtitle',
          subtitleNote: 'Sub note',
          subtitleStatus: 'Status',
        ),
        fa: fa,
      );
      final title = tester.widget<Text>(
        find.byKey(const ValueKey('page-header-title')),
      );
      expect(title.style!.fontSize, 24);
      expect(title.style!.letterSpacing, fa ? 0 : -0.96);
      final subtitle = tester.widget<Text>(
        find.byKey(const ValueKey('page-header-subtitle')),
      );
      expect(subtitle.style!.height! * 16, fa ? 24 : 20);
      // Master padding: 24 horizontal, 16 vertical.
      final rect = tester.getRect(
        find.byKey(const ValueKey('page-header-title')),
      );
      final host = tester.getRect(find.byType(AppPageHeader));
      expect(fa ? host.right - rect.right : rect.left - host.left, 24);
      final id = tester.widget<ElementIdentity>(find.byType(ElementIdentity));
      expect(id.fileKey, DesignSource.masterFileKey);
      expect(id.componentSetId, '21056:26');
      expect(id.variantId, fa ? '21056:2' : '19866:51565');
    });

    testWidgets('section header master ${fa ? "FA" : "EN"}', (tester) async {
      await _mount(
        tester,
        AppSectionHeader(
          elementId: 'test.section',
          presentation: AppSectionHeaderPresentation.master,
          title: 'Recently played',
          titleNote: 'Note',
          context: 'Clash',
          actionLabel: 'View More',
          onAction: () {},
          actionChevron: false,
        ),
        fa: fa,
      );
      expect(tester.getSize(find.byType(AppSectionHeader)).height, 34);
      final id = tester.widget<ElementIdentity>(find.byType(ElementIdentity));
      expect(id.componentSetId, '21031:373');
      expect(id.variantId, fa ? '21031:358' : '19854:34985');
      expect(find.text('View More'), findsOneWidget);
    });
  }
}
