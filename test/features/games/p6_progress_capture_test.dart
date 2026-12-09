import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 games Before/After: _ProgressTrack (Before, replicated) vs AppProgressBar brand.
Widget _before(BuildContext context, double fraction) {
  final colors = [
    GamesComponentPaints.progressStart.resolve(context),
    GamesComponentPaints.progressMid.resolve(context),
    GamesComponentPaints.progressEnd.resolve(context),
  ];
  return ClipRRect(
    borderRadius: BorderRadius.circular(GamesComponentMetrics.progressTrack),
    child: SizedBox(
      height: GamesComponentMetrics.progressTrack,
      width: double.infinity,
      child: ColoredBox(
        color: GameDetailsRoles.histogramFill.resolve(context),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: FractionallySizedBox(
            widthFactor: fraction,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: colors),
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('games progress before/after', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 140);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        home: Scaffold(
          body: UiIdentityScope(
            routeName: 'capture',
            child: RepaintBoundary(
              key: const ValueKey('capture'),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Builder(
                  builder: (context) => Column(
                    spacing: 20,
                    children: [
                      for (final f in [0.3, 0.75]) ...[
                        _before(context, f),
                        AppProgressBar(
                          elementId: 'capture.after.p${(f * 100).round()}',
                          value: f,
                          height: AppProgressHeight.sm,
                          tone: AppProgressTone.brand,
                          animated: false,
                        ),
                      ],
                    ],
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
    await captureProductEvidence(
      tester,
      find.byKey(const ValueKey('capture')),
      'p6-games-progress-before-after',
      configuration: {'rows': 'before, after, before, after'},
    );
  });
}
