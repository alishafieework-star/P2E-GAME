import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/legal/legal.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';

Future<void> _pump(
  WidgetTester tester, {
  String doc = 'terms',
  Size size = const Size(402, 874),
  double scale = 1,
  bool rtl = false,
  bool reduced = true,
  Brightness brightness = Brightness.dark,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: 54, bottom: 12);
  tester.view.viewPadding = const FakeViewPadding(top: 54, bottom: 12);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      theme: AppThemeFactory.build(brightness: brightness, skin: productSkin),
      builder: (context, child) => RepaintBoundary(
        key: const ValueKey('legal.capture'),
        child: Directionality(
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
              disableAnimations: reduced,
            ),
            child: child!,
          ),
        ),
      ),
      home: UiIdentityScope(
        routeName: 'legal.reader',
        child: LegalReaderScreen(doc: doc, hasUnread: true),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final entry in [
    ('terms', 2430.0, '226598'),
    ('privacy', 2172.0, '226869'),
  ]) {
    for (final expand in [false, true]) {
      testWidgets('Legal ${entry.$1} source representation expand=$expand', (
        tester,
      ) async {
        await _pump(
          tester,
          doc: entry.$1,
          size: Size(402, expand ? entry.$2 : 874),
        );
        expect(find.text('Legal'), findsOneWidget);
        expect(find.text('The short version'), findsOneWidget);
        expect(find.text('CONTENTS'), findsOneWidget);
        final bar = find.byKey(const ValueKey('legal.back-bar.back.hit'));
        expect(tester.getRect(bar).top, 62);
        final tab = tester.getRect(find.byKey(const ValueKey('legal.terms')));
        expect(tab.height, 36);
        await captureProductEvidence(
          tester,
          find.byKey(const ValueKey('legal.capture')),
          'phase06-legal-${entry.$1}${expand ? '-expand' : ''}',
          configuration: {
            'sourceNode': expand
                ? entry.$3
                : (entry.$1 == 'terms' ? '226457' : '226739'),
            'locale': 'en',
            'theme': 'Dark',
            'scale': 1,
            'statusInset': 54,
            'homeInset': 12,
            'unreadNotifications': true,
          },
        );
        final scroll = tester
            .state<ScrollableState>(
              find.descendant(
                of: find.byKey(const ValueKey('legal.scroll')),
                matching: find.byType(Scrollable),
              ),
            )
            .position;
        scroll.jumpTo(scroll.maxScrollExtent);
        await tester.pumpAndSettle();
        expect(
          find.byKey(ValueKey('legal.footer.${entry.$1}')).hitTestable(),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final reduced in [false, true]) {
    testWidgets(
      'Legal contents scroll to real paragraphs and tabs reset reduced=$reduced',
      (tester) async {
        await _pump(tester, reduced: reduced);
        final toc = find.byKey(const ValueKey('legal.toc.terms.3'));
        await tester.ensureVisible(toc);
        await tester.pumpAndSettle();
        await tester.tap(toc);
        await tester.pumpAndSettle();
        final paragraph = find.byKey(const ValueKey('legal.section.terms.3'));
        expect(paragraph.hitTestable(), findsOneWidget);
        expect(tester.getRect(paragraph).top, greaterThanOrEqualTo(118));
        final scroll = tester
            .state<ScrollableState>(
              find.descendant(
                of: find.byKey(const ValueKey('legal.scroll')),
                matching: find.byType(Scrollable),
              ),
            )
            .position;
        expect(scroll.pixels, greaterThan(600));
        scroll.jumpTo(0);
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('legal.privacy')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('legal.toc.privacy.7')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('legal.toc.terms.0')), findsNothing);
        expect(scroll.pixels, 0);
        final indicator = tester.widget<AnimatedAlign>(
          find.byKey(const ValueKey('legal.indicator')),
        );
        expect(indicator.alignment, AlignmentDirectional.centerEnd);
        expect(
          indicator.duration,
          reduced ? Duration.zero : HtmlJourneyTokens.legalIndicator,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final rtl in [false, true]) {
    testWidgets('Legal 320px 2x content remains scrollable rtl=$rtl', (
      tester,
    ) async {
      await _pump(
        tester,
        doc: 'privacy',
        size: const Size(320, 640),
        scale: 2,
        rtl: rtl,
      );
      final scroll = tester
          .state<ScrollableState>(
            find.descendant(
              of: find.byKey(const ValueKey('legal.scroll')),
              matching: find.byType(Scrollable),
            ),
          )
          .position;
      expect(scroll.maxScrollExtent, greaterThan(640));
      scroll.jumpTo(scroll.maxScrollExtent);
      await tester.pumpAndSettle();
      final footer = tester.getRect(
        find.byKey(const ValueKey('legal.footer.privacy')),
      );
      expect(footer.left, greaterThanOrEqualTo(0));
      expect(footer.right, lessThanOrEqualTo(320));
      expect(footer.bottom, lessThanOrEqualTo(628));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Legacy Light reader is retained pending matching source', (
    tester,
  ) async {
    await _pump(tester, brightness: Brightness.light);
    expect(find.text('TL;DR'), findsOneWidget);
    expect(find.byKey(const ValueKey('legal.back-bar.back.hit')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
