import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/widgets/game_list_row.dart';
import 'package:p2e_design_system/design_system.dart';

// P5/FAM-23: Master Game List Row 19914:397 (Dark).
final _image = MemoryImage(
  Uint8List.fromList(const [
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
    0x00,
    0x00,
    0x00,
    0x0D,
    0x49,
    0x48,
    0x44,
    0x52,
    0x00,
    0x00,
    0x00,
    0x01,
    0x00,
    0x00,
    0x00,
    0x01,
    0x08,
    0x06,
    0x00,
    0x00,
    0x00,
    0x1F,
    0x15,
    0xC4,
    0x89,
    0x00,
    0x00,
    0x00,
    0x0D,
    0x49,
    0x44,
    0x41,
    0x54,
    0x78,
    0x9C,
    0x63,
    0xF8,
    0xFF,
    0xFF,
    0x3F,
    0x00,
    0x05,
    0xFE,
    0x02,
    0xFE,
    0xA7,
    0x35,
    0x81,
    0x84,
    0x00,
    0x00,
    0x00,
    0x00,
    0x49,
    0x45,
    0x4E,
    0x44,
    0xAE,
    0x42,
    0x60,
    0x82,
  ]),
);

Future<void> _mount(
  WidgetTester tester,
  GameListRow row, {
  bool fa = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppThemeFactory.build(
        brightness: Brightness.dark,
        skin: productSkin,
      ),
      home: UiIdentityScope(
        routeName: 'test.rows',
        child: Localizations(
          locale: Locale(fa ? 'fa' : 'en'),
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: Directionality(
            textDirection: fa ? TextDirection.rtl : TextDirection.ltr,
            child: Scaffold(
              body: Align(
                alignment: AlignmentDirectional.topStart,
                child: SizedBox(width: 370, child: row),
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

GameListRow _row(GameListRowState state) => GameListRow(
  elementId: 'test.row',
  state: state,
  image: _image,
  name: 'Game name',
  studio: 'Studio',
  genre: 'details',
  rating: '4.5',
  size: '1.2 GB',
  progress: state == GameListRowState.downloading ? 0.4 : null,
  progressLabel: '40%',
  actionLabel: 'Open',
  onAction: () {},
  queuedLabel: 'Queued',
  toggleLabel: 'Pause',
  onToggle: () {},
  cancelLabel: 'Cancel',
  onCancel: () {},
  removeLabel: 'Remove',
  onRemove: () {},
);

void main() {
  const ids = {
    GameListRowState.downloading: ('19914:274', '21059:2'),
    GameListRowState.waiting: ('19914:300', '21059:38'),
    GameListRowState.update: ('19914:325', '21059:73'),
    GameListRowState.installed: ('19914:351', '21059:107'),
    GameListRowState.bookmarked: ('19914:375', '21059:141'),
  };
  for (final fa in [false, true]) {
    for (final state in GameListRowState.values) {
      testWidgets('${state.name} ${fa ? 'FA' : 'EN'} identity and height', (
        tester,
      ) async {
        await _mount(tester, _row(state), fa: fa);
        final id = tester.widget<ElementIdentity>(
          find.byType(ElementIdentity).first,
        );
        expect(id.fileKey, DesignSource.masterFileKey);
        expect(id.componentSetId, '19914:397');
        expect(id.variantId, fa ? ids[state]!.$2 : ids[state]!.$1);
        final height = tester.getSize(find.byType(GameListRow)).height;
        // Master: Downloading 86 (EN), non-downloading 78. FA downloading is
        // 90 in Master because its divider line is 22 tall.
        expect(
          height,
          state == GameListRowState.downloading ? (fa ? 90 : 86) : 78,
        );
      });
    }

    testWidgets('icon sits on the start side ${fa ? 'FA' : 'EN'}', (
      tester,
    ) async {
      await _mount(tester, _row(GameListRowState.update), fa: fa);
      final host = tester.getRect(find.byType(GameListRow));
      final image = tester.getRect(find.byType(Image));
      expect(fa ? host.right - image.right : image.left - host.left, 12);
      expect(image.width, 54); // D-449: Master Game Icon 54x54.
    });

    testWidgets('meta items are bidi isolates ${fa ? 'FA' : 'EN'}', (
      tester,
    ) async {
      await _mount(tester, _row(GameListRowState.installed), fa: fa);
      // D-449: isolated items follow the paragraph direction, so Latin
      // server text still reads Studio first from the start edge in FA.
      final meta = tester
          .widgetList<RichText>(find.byType(RichText))
          .map((t) => t.text.toPlainText())
          .firstWhere((t) => t.contains('Studio'));
      expect(meta, startsWith('\u2068Studio\u2069 · \u2068details\u2069'));
      expect(meta, contains('\u20681.2 GB\u2069'));
    });
  }
}
