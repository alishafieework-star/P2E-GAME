import 'dart:ui' show PictureRecorder;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

// P4/FAM-13: Master Pager Dots 20490:43 and Tour Step Dot 20027:285.
Future<void> _mount(
  WidgetTester tester,
  AppPageIndicator child, {
  bool rtl = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppThemeFactory.build(
        brightness: Brightness.dark,
        skin: productSkin,
      ),
      home: UiIdentityScope(
        routeName: 'test.pager',
        child: Directionality(
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
          child: Align(alignment: AlignmentDirectional.topStart, child: child),
        ),
      ),
    ),
  );
  await tester.pump();
}

Size _dot(WidgetTester t, int i) =>
    t.getSize(find.byKey(ValueKey('page-indicator-dot-$i')));

// The bar paint (colour and cap overhang) is read through a probe canvas.
({Color color, Rect bounds}) _bar(WidgetTester t, int i) {
  final paint = t.widget<CustomPaint>(
    find.descendant(
      of: find.byKey(ValueKey('page-indicator-dot-$i')),
      matching: find.byType(CustomPaint),
    ),
  );
  final recorder = PictureRecorder();
  final canvas = _Probe(Canvas(recorder));
  paint.painter!.paint(canvas, _dot(t, i));
  recorder.endRecording().dispose();
  return (color: canvas.color!, bounds: canvas.bounds!);
}

Color _color(WidgetTester t, int i) => _bar(t, i).color;

class _Probe implements Canvas {
  _Probe(this._inner);
  final Canvas _inner;
  Color? color;
  Rect? bounds;
  @override
  void drawRRect(RRect rrect, Paint paint) {
    color = paint.color;
    bounds = rrect.outerRect;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Function.apply((_inner as dynamic).noSuchMethod, [invocation]);
}

void main() {
  const en = ['20490:31', '20490:35', '20490:39'];
  const fa = ['21058:75742', '21058:75746', '21058:75750'];
  for (final rtl in [false, true]) {
    for (var active = 0; active < 3; active++) {
      testWidgets('pager dots active=${active + 1} ${rtl ? "FA" : "EN"}', (
        tester,
      ) async {
        await _mount(
          tester,
          AppPageIndicator(
            elementId: 'test.pager',
            count: 3,
            index: active,
            style: AppPageIndicatorStyle.pager,
          ),
          rtl: rtl,
        );
        for (var i = 0; i < 3; i++) {
          expect(
            _dot(tester, i),
            i == active ? const Size(20, 6) : const Size(6, 6),
          );
        }
        // Master frame: 6 + 20 + 6 + 2 gaps of 6 = 44 x 6.
        expect(
          tester.getSize(find.byType(AppPageIndicator)),
          const Size(44, 6),
        );
        final id = tester.widget<ElementIdentity>(find.byType(ElementIdentity));
        expect(id.fileKey, DesignSource.masterFileKey);
        expect(id.componentSetId, '20490:43');
        expect(id.variantId, (rtl ? fa : en)[active]);
      });
    }
  }

  for (final compact in [false, true]) {
    testWidgets('tour step dots compact=$compact', (tester) async {
      await _mount(
        tester,
        AppPageIndicator(
          elementId: 'test.tour',
          count: 4,
          index: 1,
          style: compact
              ? AppPageIndicatorStyle.tourStepCompact
              : AppPageIndicatorStyle.tourStep,
        ),
      );
      final widths = [for (var i = 0; i < 4; i++) _dot(tester, i).width];
      expect(
        widths,
        compact ? [4.0, 12.0, 4.0, 4.0] : [16.0, 20.0, 16.0, 16.0],
      );
      expect(_dot(tester, 0).height, 4);
      // Master SVG: round caps overhang the slot by 2 on each side (D-403).
      final active = _bar(tester, 1).bounds;
      expect(active.left, -2);
      expect(active.width, compact ? 16 : 24);
      // Done and Active share the accent; Next differs.
      expect(_color(tester, 0), _color(tester, 1));
      expect(_color(tester, 2), isNot(_color(tester, 1)));
      final id = tester.widget<ElementIdentity>(find.byType(ElementIdentity));
      expect(id.componentSetId, '20027:285');
      expect(id.variantId, compact ? '20027:528' : '20027:278');
    });
  }

  testWidgets('animate eases width and colour; reduced motion jumps', (
    tester,
  ) async {
    AppPageIndicator at(int index) => AppPageIndicator(
      elementId: 'test.tour',
      count: 3,
      index: index,
      style: AppPageIndicatorStyle.tourStep,
      animate: true,
    );
    await _mount(tester, at(0));
    await _mount(tester, at(1));
    await tester.pump(const Duration(milliseconds: 100));
    final mid = _dot(tester, 1).width;
    expect(mid, greaterThan(16));
    expect(mid, lessThan(20));
    await tester.pumpAndSettle();
    expect(_dot(tester, 1).width, 20);

    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _mount(tester, at(2));
    expect(_dot(tester, 2).width, 20);
  });

  testWidgets('legacy default is unchanged', (tester) async {
    await _mount(
      tester,
      const AppPageIndicator(elementId: 'test.legacy', count: 3, index: 0),
    );
    expect(find.byKey(const ValueKey('page-indicator-dot-0')), findsNothing);
    expect(
      find.byKey(const ValueKey('collection.page-dot.active')),
      findsOneWidget,
    );
  });

  for (final rtl in [false, true]) {
    testWidgets('step wizard stretches equal slots, RTL=$rtl (D-438)', (
      tester,
    ) async {
      await _mount(
        tester,
        const AppPageIndicator(
          elementId: 'test.wizard',
          count: 5,
          index: 1,
          style: AppPageIndicatorStyle.stepWizard,
        ),
        rtl: rtl,
      );
      // Master 354 frame: (354 - 4 * 6) / 5 = 66 per slot.
      await tester.binding.setSurfaceSize(const Size(354, 100));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pump();
      for (var i = 0; i < 5; i++) {
        expect(_dot(tester, i), const Size(66, 4));
      }
      final first = tester.getTopLeft(
        find.byKey(const ValueKey('page-indicator-dot-0')),
      );
      expect(first.dx, rtl ? 288 : 0);
      expect(_color(tester, 0), _color(tester, 1));
      expect(_color(tester, 2), isNot(_color(tester, 1)));
      final id = tester.widget<ElementIdentity>(find.byType(ElementIdentity));
      expect(id.componentSetId, '20632:203392');
      expect(id.variantId, rtl ? '21056:365' : '20632:203270');
    });
  }

  testWidgets('animationStyle overrides the pager stretch timing (D-439)', (
    tester,
  ) async {
    AppPageIndicator at(int index) => AppPageIndicator(
      elementId: 'test.pager',
      count: 3,
      index: index,
      style: AppPageIndicatorStyle.pager,
      animate: true,
      animationStyle: const AnimationStyle(
        duration: Duration(milliseconds: 1000),
        curve: Curves.linear,
      ),
    );
    await _mount(tester, at(0));
    await _mount(tester, at(1));
    // Linear over 1000ms: halfway between the 6 dot and the 20 pill.
    await tester.pump(const Duration(milliseconds: 500));
    expect(_dot(tester, 1).width, closeTo(13, 0.5));
    await tester.pump(const Duration(milliseconds: 500));
    expect(_dot(tester, 1).width, 20);
  });
}
