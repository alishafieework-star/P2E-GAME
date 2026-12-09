import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

// FAM-07: Master Chip 19862:42707 (36px pill, Sky selected fill, icon, · count).
Widget _host(Widget child, {bool fa = false}) => MaterialApp(
  theme: AppThemeFactory.build(brightness: Brightness.dark, skin: productSkin),
  home: UiIdentityScope(
    routeName: 'test.chip',
    child: Localizations(
      locale: Locale(fa ? 'fa' : 'en'),
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: Directionality(
        textDirection: fa ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          body: Align(alignment: AlignmentDirectional.topStart, child: child),
        ),
      ),
    ),
  ),
);

void main() {
  for (final fa in [false, true]) {
    for (final selected in [false, true]) {
      testWidgets(
        'master chip ${selected ? "Selected" : "Default"} ${fa ? "FA" : "EN"}',
        (tester) async {
          await tester.pumpWidget(
            _host(
              AppFilterChip(
                elementId: 'test.chip',
                label: 'None',
                count: 12,
                selected: selected,
                onSelected: (_) {},
                leadingIcon: const AssetAppIcon(AppIconId.check),
                presentation: AppFilterChipPresentation.master,
              ),
              fa: fa,
            ),
          );
          await tester.pump();
          final frame = tester.getRect(
            find.byKey(const ValueKey('chip-master-frame')),
          );
          expect(frame.height, 36);
          final deco =
              tester
                      .widget<DecoratedBox>(
                        find
                            .ancestor(
                              of: find.byKey(
                                const ValueKey('chip-master-frame'),
                              ),
                              matching: find.byType(DecoratedBox),
                            )
                            .first,
                      )
                      .decoration
                  as BoxDecoration;
          expect(
            (deco.borderRadius! as BorderRadiusDirectional).topStart,
            const Radius.circular(18),
          );
          expect(deco.color!.toARGB32(), selected ? 0xFF024A71 : 0xFF262626);
          expect(deco.border, isNull);
          // Icon is 20px and sits at the start edge (12px inset).
          final icon = tester.getRect(find.byType(AssetAppIcon));
          expect(icon.size, const Size(20, 20));
          if (fa) {
            expect(frame.right - icon.right, closeTo(12, 0.5));
          } else {
            expect(icon.left - frame.left, closeTo(12, 0.5));
          }
          expect(find.text('·'), findsOneWidget);
          expect(find.byKey(const ValueKey('chip-count')), findsOneWidget);
          final label = tester.widget<Text>(find.text('None'));
          expect(
            label.style!.color!.toARGB32(),
            selected ? 0xFFDFF2FE : 0xFFA1A1A1,
          );
          expect(label.style!.fontSize, 14);
          expect(label.style!.fontWeight, FontWeight.w500);
          final identity = tester.widget<ElementIdentity>(
            find.byType(ElementIdentity),
          );
          expect(identity.fileKey, DesignSource.masterFileKey);
          expect(identity.componentSetId, '19862:42707');
          expect(identity.variantId, switch ((selected, fa)) {
            (true, false) => '19858:37010',
            (false, false) => '19862:42702',
            (true, true) => '21056:1608',
            (false, true) => '21056:1620',
          });
        },
      );
    }
  }
}
