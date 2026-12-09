// W5 fix evidence (D-392 Before/After): Radio marks and Outlined Badges in EN
// and FA, Dark, DPR 1. Run with `--dart-define=CAPTURE_STATE=before|after`;
// without it the test only checks that the sheet builds.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

const _state = String.fromEnvironment('CAPTURE_STATE');
const _locator = UiRuntimeLocator(routeName: 'capture', routeInstanceId: 'c1');

Widget _sheet() => Padding(
  padding: const EdgeInsetsDirectional.all(16),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      Row(
        spacing: 16,
        children: [
          for (final (selected, enabled) in const [
            (true, true),
            (false, true),
            (true, false),
            (false, false),
          ])
            AppRadioMark(
              elementId: 'capture.radio',
              runtimeLocator: _locator,
              selected: selected,
              enabled: enabled,
            ),
        ],
      ),
      for (final size in BadgeSize.values)
        Row(
          spacing: 16,
          children: [
            for (final appearance in const [
              BadgeAppearance.filled,
              BadgeAppearance.outlined,
            ])
              AppBadge(
                elementId: 'capture.badge',
                runtimeLocator: _locator,
                label: 'Text Label',
                size: size,
                appearance: appearance,
                iconMode: BadgeIconMode.fill,
              ),
          ],
        ),
    ],
  ),
);

void main() {
  for (final lang in const ['en', 'fa']) {
    testWidgets('[$lang] W5 fix capture sheet ($_state)', (tester) async {
      final boundary = GlobalKey();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 200);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: Locale(lang),
          supportedLocales: const [Locale('en'), Locale('fa')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppThemeFactory.build(brightness: Brightness.dark),
          home: Material(
            color: const Color(
              0xFF0A0A0A,
            ), // Master page colour (test backdrop)
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: RepaintBoundary(key: boundary, child: _sheet()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppRadioMark), findsNWidgets(4));
      if (_state.isEmpty) return;
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await render.toImage(pixelRatio: 1);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        Directory('build/w5-fix').createSync(recursive: true);
        File('build/w5-fix/$_state-$lang.png')
            .writeAsBytesSync(png!.buffer.asUint8List());
      });
    });
  }
}
