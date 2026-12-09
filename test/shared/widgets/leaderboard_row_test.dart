import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/widgets/leaderboard_row.dart';
import 'package:p2e_design_system/design_system.dart';

// P5/FAM-27: Master Leaderboard Row 20247:143755 (Dark).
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
        routeName: 'test.leaderboard',
        child: Localizations(
          locale: Locale(fa ? 'fa' : 'en'),
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: Directionality(
            textDirection: fa ? TextDirection.rtl : TextDirection.ltr,
            child: Scaffold(
              body: Align(
                alignment: AlignmentDirectional.topStart,
                child: SizedBox(width: 302, child: child),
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
    final lang = fa ? 'FA' : 'EN';
    for (final skeleton in [false, true]) {
      testWidgets('row ${skeleton ? 'skeleton' : 'default'} $lang', (
        tester,
      ) async {
        await _mount(
          tester,
          LeaderboardRow(
            elementId: 'test.lb',
            rank: '26',
            avatarLetter: 'K',
            name: skeleton ? null : 'Kian Rostami',
            points: '630',
            pointsUnit: fa ? 'امتیاز' : 'pts',
          ),
          fa: fa,
        );
        expect(tester.getSize(find.byType(LeaderboardRow)).height, 64);
        final id = tester.widget<ElementIdentity>(
          find.byType(ElementIdentity).first,
        );
        expect(id.fileKey, DesignSource.masterFileKey);
        expect(id.componentSetId, '20247:143755');
        expect(id.variantId, switch ((skeleton, fa)) {
          (false, false) => '19864:42716',
          (true, false) => '20247:143742',
          (false, true) => '21058:2',
          (true, true) => '21058:15',
        });
        expect(
          find.byKey(const ValueKey('leaderboard-skeleton')),
          skeleton ? findsOneWidget : findsNothing,
        );
        final host = tester.getRect(find.byType(LeaderboardRow));
        final rank = tester.getRect(
          find.byKey(const ValueKey('leaderboard-rank')),
        );
        // D-448: a two-digit rank stays whole on one line.
        final rankText = tester.renderObject<RenderParagraph>(
          find.byKey(const ValueKey('leaderboard-rank')),
        );
        expect(rankText.didExceedMaxLines, isFalse);
        // 16 padding + 10 label inset inside the 38 wide rank cell.
        expect(fa ? host.right - rank.right : rank.left - host.left, 26);
      });
    }
  }
}
