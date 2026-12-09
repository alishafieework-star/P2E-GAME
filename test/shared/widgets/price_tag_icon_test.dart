import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/tokens/price_tag_tokens.dart';
import 'package:mygame_p2e/shared/widgets/price_tag.dart';
import 'package:mygame_p2e/shared/widgets/price_tag_icon.dart';
import 'package:p2e_design_system/design_system.dart';

// D-407: Master Price Tag / Icon (`20078:314`), Type × Size.
void main() {
  final roles = productSkin.valuesFor(Brightness.dark);

  Future<void> mount(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      theme: AppThemeFactory.build(
        brightness: Brightness.dark,
        skin: productSkin,
      ),
      home: UiIdentityScope(
        routeName: 'test.price-tag-icon',
        child: Center(child: child),
      ),
    ),
  );

  test('Master On Container roles exist in the product skin', () {
    expect(roles.color('On Container/Purple').toARGB32(), 0xff604598);
    expect(roles.color('On Container/Teal').toARGB32(), 0xff014f5a);
    expect(roles.color('Countainer/Teal').toARGB32(), 0xffd3f7ff);
  });

  const plates = {
    PriceTagIconSize.small: (16.0, 14.0),
    PriceTagIconSize.medium: (20.0, 18.0),
    PriceTagIconSize.large: (24.0, 20.0),
    PriceTagIconSize.xLarge: (48.0, 42.0),
  };
  const ids = {
    PriceTagIconType.points: ['20078:302', '20288:10', '20288:13', '20288:16'],
    PriceTagIconType.coins: ['20078:305', '20288:19', '20288:22', '20288:25'],
    PriceTagIconType.token: ['20078:308', '20288:28', '20288:31', '20288:34'],
    PriceTagIconType.level: ['20078:311', '20288:37', '20288:40', '20288:43'],
    PriceTagIconType.rial: ['20288:6', '20288:46', '20288:49', '20288:52'],
  };

  for (final type in PriceTagIconType.values) {
    for (final size in PriceTagIconSize.values) {
      testWidgets('${type.name} ${size.name}', (tester) async {
        final icon = PriceTagIcon(type, size: size);
        expect(icon.sourceNodeId, ids[type]![size.index]);
        await mount(tester, icon);
        final (plate, glyph) = plates[size]!;
        expect(tester.getSize(find.byType(PriceTagIcon)), Size.square(plate));
        final box = tester.widget<DecoratedBox>(
          find.descendant(
            of: find.byType(PriceTagIcon),
            matching: find.byType(DecoratedBox),
          ),
        );
        final decoration = box.decoration as BoxDecoration;
        expect(decoration.shape, BoxShape.circle);
        expect(
          decoration.color,
          roles.color(PriceTagIconTokens.plateRole(type)),
        );
        final ink = roles.color(PriceTagIconTokens.glyphRole(type));
        switch (type) {
          case PriceTagIconType.points || PriceTagIconType.coins:
            final art = tester.widget<AssetAppIcon>(find.byType(AssetAppIcon));
            expect(
              art.id,
              type == PriceTagIconType.points
                  ? AppIconId.crown
                  : AppIconId.pokerChip,
            );
            expect(art.style, AppIconStyle.fill);
            expect(art.color, ink);
            expect(tester.getSize(find.byType(AssetAppIcon)).width, glyph);
          case _:
            final art = tester.widget<SvgPicture>(find.byType(SvgPicture));
            expect(art.width, glyph);
            expect(art.colorFilter, ColorFilter.mode(ink, BlendMode.srcIn));
        }
      });
    }
  }

  testWidgets('PriceTag renders the matching Price Tag / Icon', (tester) async {
    await mount(
      tester,
      const PriceTag(
        elementId: 'test.price-tag',
        amount: '120',
        unit: 'Coins',
        type: PriceTagType.coins,
        size: PriceTagSize.large,
      ),
    );
    final icon = tester.widget<PriceTagIcon>(find.byType(PriceTagIcon));
    expect(icon.type, PriceTagIconType.coins);
    expect(icon.size, PriceTagIconSize.large);
  });

  testWidgets('Rial Price Tag has no icon', (tester) async {
    await mount(
      tester,
      const PriceTag(
        elementId: 'test.price-tag.rial',
        amount: '120',
        unit: 'Rial',
        type: PriceTagType.rial,
      ),
    );
    expect(find.byType(PriceTagIcon), findsNothing);
  });
}
