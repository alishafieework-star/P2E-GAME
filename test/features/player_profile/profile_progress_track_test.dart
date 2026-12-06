import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_progress_track.dart';
import 'package:p2e_design_system/design_system.dart';

Future<void> _show(
  WidgetTester tester,
  double value, {
  bool reduced = false,
  bool accessible = false,
  bool rtl = false,
  double scale = 1,
  double width = 200,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppThemeFactory.build(
        brightness: Brightness.dark,
        skin: productSkin,
      ),
      home: Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(
            disableAnimations: reduced,
            accessibleNavigation: accessible,
            textScaler: TextScaler.linear(scale),
          ),
          child: UiIdentityScope(
            routeName: 'progress.fixture',
            child: Scaffold(
              body: Align(
                alignment: AlignmentDirectional.topStart,
                child: SizedBox(
                  width: width,
                  child: ProfileProgressTrack(
                    elementId: 'progress.fixture',
                    kind: ProfileProgressKind.aggregate,
                    value: value,
                    label: 'Progress',
                    valueLabel: '$value',
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

double _value(WidgetTester tester) => tester
    .widget<FractionallySizedBox>(
      find.byKey(const ValueKey('progress.fixture.fill')),
    )
    .widthFactor!;

void main() {
  testWidgets(
    'D-244 reveal and changed value continue from actual presentation',
    (tester) async {
      await _show(tester, .75);
      expect(_value(tester), 0);
      await tester.pump(const Duration(milliseconds: 280));
      final before = _value(tester);
      expect(before, inExclusiveRange(0, .75));
      await _show(tester, .25);
      expect(_value(tester), before);
      await tester.pump(const Duration(milliseconds: 560));
      expect(_value(tester), .25);
      await _show(tester, .25, width: 300, scale: 2);
      expect(_value(tester), .25);
      await tester.pump(const Duration(milliseconds: 100));
      expect(_value(tester), .25);
    },
  );
  testWidgets('Reduced Motion and accessible navigation are immediate', (
    tester,
  ) async {
    await _show(tester, .8, reduced: true);
    expect(_value(tester), .8);
    await _show(tester, .25, reduced: true);
    expect(_value(tester), .25);
    await _show(tester, .5, accessible: true);
    expect(_value(tester), .5);
  });
  testWidgets(
    'enabling Reduced Motion finishes current animation without replay',
    (tester) async {
      await _show(tester, .8);
      await tester.pump(const Duration(milliseconds: 100));
      expect(_value(tester), inExclusiveRange(0, .8));
      await _show(tester, .8, reduced: true);
      expect(_value(tester), .8);
      await _show(tester, .8);
      expect(_value(tester), .8);
      await tester.pumpAndSettle();
      expect(_value(tester), .8);
    },
  );
  testWidgets(
    'RTL fills from logical start and preserves the exact final ratio',
    (tester) async {
      await _show(tester, .25, reduced: true, rtl: true);
      final track = tester.getRect(find.byType(ProfileProgressTrack));
      final fill = tester.getRect(
        find.byKey(const ValueKey('progress.fixture.fill')),
      );
      expect(fill.width, 50);
      expect(fill.right, track.right);
    },
  );
  testWidgets('disposing an active reveal leaves no ticker', (tester) async {
    await _show(tester, .9);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });
}
