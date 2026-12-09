import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

// FAM-08 / CR-03: Master Thumbnail 20119:661 (46x46, radius 10).
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

Widget _host(Widget child, {bool fa = false}) => MaterialApp(
  theme: AppThemeFactory.build(brightness: Brightness.dark, skin: productSkin),
  home: UiIdentityScope(
    routeName: 'test.thumbnail',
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
    testWidgets('image tile is 46x46 with radius 10 (${fa ? "FA" : "EN"})', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          AppThumbnail.image(
            elementId: 'test.thumbnail',
            image: MemoryImage(_png),
            semanticLabel: 'Game cover',
          ),
          fa: fa,
        ),
      );
      await tester.pump();
      expect(
        tester.getSize(find.byKey(const ValueKey('thumbnail-frame'))),
        const Size(46, 46),
      );
      final clip = tester.widget<ClipRRect>(find.byType(ClipRRect));
      expect(
        clip.borderRadius.resolve(TextDirection.ltr),
        BorderRadius.circular(10),
      );
      final image = tester.widget<Image>(find.byType(Image));
      expect(image.fit, BoxFit.cover);
      final identity = tester.widget<ElementIdentity>(
        find.byType(ElementIdentity),
      );
      expect(identity.fileKey, DesignSource.masterFileKey);
      expect(identity.componentSetId, '20119:661');
      expect(identity.variantId, fa ? '21032:113383' : '20119:656');
      expect(
        identity.rawVariantName,
        'Type=Image, Language=${fa ? 'FA' : 'EN'}',
      );
    });

    testWidgets(
      'icon tile uses Container/Emerald and a 20px slot (${fa ? "FA" : "EN"})',
      (tester) async {
        await tester.pumpWidget(
          _host(
            const AppThumbnail.icon(
              elementId: 'test.thumbnail',
              icon: AssetAppIcon(AppIconId.add),
            ),
            fa: fa,
          ),
        );
        expect(
          tester.getSize(find.byKey(const ValueKey('thumbnail-frame'))),
          const Size(46, 46),
        );
        expect(
          tester.getSize(find.byKey(const ValueKey('thumbnail-icon-slot'))),
          const Size(20, 20),
        );
        final fill = tester.widget<ColoredBox>(
          find.byKey(const ValueKey('thumbnail-icon-fill')),
        );
        expect(fill.color.toARGB32(), 0xFFA1F2DC);
        final identity = tester.widget<ElementIdentity>(
          find.byType(ElementIdentity),
        );
        expect(identity.variantId, fa ? '21032:113385' : '20119:658');
      },
    );
  }

  testWidgets('a failing image shows the neutral placeholder', (tester) async {
    await tester.pumpWidget(
      _host(
        AppThumbnail.image(
          elementId: 'test.thumbnail',
          image: MemoryImage(Uint8List.fromList([1, 2, 3])),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const ValueKey('thumbnail-placeholder')), findsOneWidget);
    tester.takeException();
  });
}
