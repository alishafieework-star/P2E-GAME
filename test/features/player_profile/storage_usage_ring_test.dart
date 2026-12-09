import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/storage_usage_ring.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';

StorageRingValues values(List<double> shares) => StorageRingValues({
  for (final (index, slice) in StorageRingSlice.values.indexed)
    slice: shares[index],
});

Widget host(
  StorageRingValues? data, {
  bool reduced = false,
  bool rtl = false,
}) => MaterialApp(
  theme: AppThemeFactory.build(brightness: Brightness.dark, skin: productSkin),
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduced),
    child: Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: UiIdentityScope(
        routeName: 'storage.ring.fixture',
        child: Center(
          child: RepaintBoundary(
            key: const ValueKey('storage.ring.capture'),
            child: StorageUsageRing(
              key: const ValueKey('storage.ring'),
              values: data,
            ),
          ),
        ),
      ),
    ),
  ),
);

StorageRingPainter painter(WidgetTester tester) => tester
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .map((w) => w.painter)
    .whereType<StorageRingPainter>()
    .single;

// Invert only the approved curve to sample the real controller on either side
// of category boundaries; no product timing or easing is substituted.
int millisecondsAt(double progress) {
  var low = 0.0;
  var high = 1.0;
  for (var i = 0; i < 50; i++) {
    final mid = (low + high) / 2;
    if (AccountMenuTokens.enterCurve.transform(mid) < progress) {
      low = mid;
    } else {
      high = mid;
    }
  }
  return ((low + high) / 2 * AccountMenuTokens.pagePush.inMilliseconds).round();
}

void main() {
  final sourceData = values([.52, .15, .14, .09, .10]);

  testWidgets(
    'real controller paints only blue, then green, red, yellow, gray',
    (tester) async {
      await tester.pumpWidget(host(sourceData));
      await tester.pump();
      expect(painter(tester).visible.values, everyElement(0));
      var elapsed = 0;
      final checkpoints = [.26, .595, .74, .855, .95];
      for (final (index, progress) in checkpoints.indexed) {
        final next = millisecondsAt(progress);
        await tester.pump(Duration(milliseconds: next - elapsed));
        elapsed = next;
        final rendered = painter(tester).visible;
        for (final (i, slice) in StorageRingSlice.values.indexed) {
          if (i < index) {
            expect(rendered[slice], sourceData.fractions[slice]);
          } else if (i == index) {
            expect(rendered[slice], greaterThan(0));
            expect(rendered[slice], lessThan(sourceData.fractions[slice]!));
          } else {
            expect(rendered[slice], 0);
          }
        }
        await captureProductEvidence(
          tester,
          find.byKey(const ValueKey('storage.ring.capture')),
          'phase09-storage-ring-step-${index + 1}',
          configuration: {
            'source': '23168:228186',
            'decision': 'D-317',
            'activeSlice': StorageRingSlice.values[index].name,
            'elapsedMs': elapsed,
            'scope': 'isolated actual animated chart, not live Storage flow',
          },
        );
      }
      await tester.pump(AccountMenuTokens.pagePush);
      expect(painter(tester).visible, sourceData.fractions);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('storage.ring.capture')),
        'phase09-storage-ring-complete',
        configuration: {'source': '23168:228186', 'decision': 'D-317'},
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'first valid payload enters once; equal rebuild does not restart',
    (tester) async {
      await tester.pumpWidget(host(null));
      await tester.pump(AccountMenuTokens.pagePush);
      expect(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is StorageRingPainter,
        ),
        findsNothing,
      );
      await tester.pumpWidget(host(sourceData));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final visible = Map.of(painter(tester).visible);
      await tester.pumpWidget(host(values([.52, .15, .14, .09, .10])));
      expect(painter(tester).visible, visible);
      await tester.pump(AccountMenuTokens.pagePush);
      expect(painter(tester).visible, sourceData.fractions);
      await tester.pumpWidget(host(sourceData));
      expect(painter(tester).visible, sourceData.fractions);
    },
  );

  testWidgets(
    'new values retarget from actual mid-entrance and completed frame',
    (tester) async {
      await tester.pumpWidget(host(sourceData));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final before = painter(tester);
      final target = values([.20, .20, .20, .20, .20]);
      await tester.pumpWidget(host(target));
      expect(painter(tester).visible, before.visible);
      expect(painter(tester).layout, before.layout);
      await tester.pump();
      await tester.pump(AccountMenuTokens.pagePush);
      expect(painter(tester).visible, target.fractions);
      await tester.pumpWidget(host(sourceData));
      expect(painter(tester).visible, target.fractions);
      await tester.pump();
      await tester.pump(AccountMenuTokens.pagePush);
      expect(painter(tester).visible, sourceData.fractions);
    },
  );

  testWidgets('Reduced Motion completes immediately, including mid-motion', (
    tester,
  ) async {
    await tester.pumpWidget(host(sourceData, reduced: true));
    expect(painter(tester).visible, sourceData.fractions);
    final target = values([0, .5, 0, .5, 0]);
    await tester.pumpWidget(host(target, reduced: true, rtl: true));
    expect(painter(tester).visible, target.fractions);
    await tester.pumpWidget(host(sourceData));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(host(sourceData, reduced: true));
    expect(painter(tester).visible, sourceData.fractions);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'temporary unavailable data hides ring and resumes same entrance',
    (tester) async {
      await tester.pumpWidget(host(sourceData));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final before = Map.of(painter(tester).visible);
      await tester.pumpWidget(host(null));
      await tester.pump(AccountMenuTokens.pagePush);
      expect(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is StorageRingPainter,
        ),
        findsNothing,
      );
      await tester.pumpWidget(host(sourceData));
      expect(painter(tester).visible, before);
      await tester.pump();
      await tester.pump(AccountMenuTokens.pagePush);
      expect(painter(tester).visible, sourceData.fractions);
    },
  );

  test(
    'unknown/invalid prepared proportions are rejected; true zero is valid',
    () {
      expect(() => StorageRingValues({}), throwsFormatException);
      expect(() => values([1, 1, 1, 1, 1]), throwsFormatException);
      expect(() => values([double.nan, 0, 0, 0, 0]), throwsFormatException);
      expect(() => values([-1, 1, 1, 0, 0]), throwsFormatException);
      expect(values([0, 0, 0, 0, 0]).fractions.values, everyElement(0));
    },
  );
}
