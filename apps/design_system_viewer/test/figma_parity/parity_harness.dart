// Shared T3 pixel-parity harness (ADR-DS-10, W5): renders a Design System
// widget at DPR 1 under the Dark skin and compares it with a read-only Master
// PNG (get_screenshot, scale 1x). Both images are composited over the Master
// page colour #0a0a0a; text and icon boxes are masked; per-pixel DeltaE76.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

const parityMaxDeltaE = 2.0;
const parityMaxMismatch = 0.01;
const parityWrite = bool.fromEnvironment('PARITY_WRITE');
const parityDump = bool.fromEnvironment('PARITY_DUMP');

class ParityRaster {
  ParityRaster(this.width, this.height, this.rgba);
  final int width, height;
  final Uint8List rgba;
}

Future<ParityRaster> parityDecode(Uint8List png) async {
  final codec = await ui.instantiateImageCodec(png);
  final image = (await codec.getNextFrame()).image;
  final data = (await image.toByteData(
    format: ui.ImageByteFormat.rawStraightRgba,
  ))!;
  return ParityRaster(image.width, image.height, data.buffer.asUint8List());
}

List<double> _lab(Uint8List px, int o, [int bg = 10]) {
  final a = px[o + 3] / 255.0;
  double ch(int v, int bg) => (v * a + bg * (1 - a)) / 255.0;
  double lin(double c) =>
      c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  final r = lin(ch(px[o], bg));
  final g = lin(ch(px[o + 1], bg));
  final b = lin(ch(px[o + 2], bg));
  final x = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047;
  final y = 0.2126 * r + 0.7152 * g + 0.0722 * b;
  final z = (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883;
  double f(double t) =>
      t > 0.008856 ? math.pow(t, 1 / 3).toDouble() : 7.787 * t + 16 / 116;
  final fx = f(x), fy = f(y), fz = f(z);
  return [116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz)];
}

double _de(List<double> m, List<double> c) => math.sqrt(
  math.pow(m[0] - c[0], 2) +
      math.pow(m[1] - c[1], 2) +
      math.pow(m[2] - c[2], 2),
);

/// [raster] without its first [dx] columns.
ParityRaster parityCropLeft(ParityRaster raster, int dx) {
  final w = raster.width - dx;
  final out = Uint8List(w * raster.height * 4);
  for (var y = 0; y < raster.height; y++) {
    out.setRange(
      y * w * 4,
      (y + 1) * w * 4,
      raster.rgba,
      (y * raster.width + dx) * 4,
    );
  }
  return ParityRaster(w, raster.height, out);
}

/// Compares the overlapping top-left region of two rasters outside [mask].
/// [interior] is the mismatch over Master pixels that are not on an edge (no
/// 4-neighbour differs by more than DeltaE 10): it separates anti-aliasing
/// residue from fill, colour and geometry deviations. T3 uses [mismatch].
({double worst, double mismatch, double interior, int compared}) parityCompare(
  ParityRaster master,
  ParityRaster code,
  List<Rect> mask, {
  int backdrop = 10,
}) {
  var bad = 0, compared = 0, inner = 0, innerBad = 0;
  var worst = 0.0;
  final w = math.min(master.width, code.width);
  final h = math.min(master.height, code.height);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final p = Offset(x + 0.5, y + 0.5);
      if (mask.any((r) => r.contains(p))) continue;
      final m = _lab(master.rgba, (y * master.width + x) * 4, backdrop);
      final c = _lab(code.rgba, (y * code.width + x) * 4, backdrop);
      final de = _de(m, c);
      compared++;
      if (de > parityMaxDeltaE) bad++;
      final edge = [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)].any(
        (n) =>
            n.$1 >= 0 &&
            n.$2 >= 0 &&
            n.$1 < master.width &&
            n.$2 < master.height &&
            _de(
                  m,
                  _lab(master.rgba, (n.$2 * master.width + n.$1) * 4, backdrop),
                ) >
                10,
      );
      if (!edge) {
        inner++;
        if (de > parityMaxDeltaE) innerBad++;
      }
      if (de > worst) worst = de;
    }
  }
  return (
    worst: worst,
    mismatch: compared == 0 ? 0 : bad / compared,
    interior: inner == 0 ? 0 : innerBad / inner,
    compared: compared,
  );
}

/// Text, icon artwork and raster images are masked (T3 text mask): copy,
/// glyphs and server-supplied media are verified elsewhere, not by pixels.
bool _masked(Widget w) =>
    w is RichText ||
    w is AppIcon ||
    w is RawImage ||
    (w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.contains('icon'));

/// One Master variant and the code that should reproduce it.
class ParityCase {
  const ParityCase({
    required this.family,
    required this.nodeId,
    required this.name,
    required this.size,
    required this.build,
    this.lang = 'en',
    this.hugWidth = false,
    this.width,
    this.frameKey,
    this.backdrop = 10,
    this.masterBleed = 0,
  });

  /// Registry family (FIG id and code component), e.g. `FIG-010 AppBadge`.
  final String family;
  final String nodeId, name, lang;

  /// Master node size from `get_metadata` (the PNG may include overflow such as
  /// shadows or outside strokes).
  final Size size;

  /// Width hugs placeholder copy that differs from Master ("None · Count"):
  /// only the height is a T3 size check, the width is reported.
  final bool hugWidth;

  /// Fixed host width for fill-width components (Divider, Progress Bar).
  final double? width;
  final Widget Function() build;

  /// Key of the visible frame when the widget box is larger (touch target).
  final Key? frameKey;

  /// Grey level both rasters are composited over. Master renders some
  /// unfilled frames over their section's Surface Container/Base (#171717,
  /// 23) instead of the page colour (#0a0a0a, 10).
  final int backdrop;

  /// Columns the Master PNG extends left of the node (an outside stroke makes
  /// the render start at x = -bleed); they are cropped before comparison.
  final int masterBleed;
}

/// Registers one widget test per case with a ratchet baseline at
/// `test/figma_parity/<baselineName>.json`.
void parityGroup({
  required String rendersDir,
  required String baselineName,
  required List<ParityCase> cases,
}) {
  final manifest = jsonDecode(
    File('$rendersDir/manifest.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final available = {
    for (final f in (manifest['files'] as List).cast<Map<String, Object?>>())
      f['nodeId'] as String: f['file'] as String,
  };
  test('Master renders are read-only Master evidence', () {
    expect(manifest['fileKey'], DesignSource.masterFileKey);
    expect(manifest['readOnly'], isTrue);
    for (final c in cases) {
      expect(available, contains(c.nodeId), reason: c.name);
    }
  });

  final measured = <String, Map<String, Object?>>{};
  final baselineFile = File('test/figma_parity/$baselineName.json');
  final baseline = baselineFile.existsSync()
      ? (jsonDecode(baselineFile.readAsStringSync()) as Map<String, Object?>)
            .map((k, v) => MapEntry(k, v! as Map<String, Object?>))
      : <String, Map<String, Object?>>{};
  tearDownAll(() {
    if (!parityWrite) return;
    final keys = measured.keys.toList()..sort();
    final json = const JsonEncoder.withIndent('  ')
        .convert({for (final k in keys) k: measured[k]});
    baselineFile.writeAsStringSync('$json\n');
  });

  for (final c in cases) {
    testWidgets('[${c.lang}] ${c.family} ${c.name} pixel parity (dark)', (
      tester,
    ) async {
      final boundary = GlobalKey();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(420, 320);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          // fa must be a supported locale, otherwise MaterialApp falls back to
          // en and the FA twin would render LTR.
          locale: Locale(c.lang),
          supportedLocales: const [Locale('en'), Locale('fa')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppThemeFactory.build(brightness: Brightness.dark),
          // Transparent Material host: product screens always provide one.
          home: Material(
            type: MaterialType.transparency,
            child: Align(
              alignment: Alignment.topLeft,
              child: RepaintBoundary(
                key: boundary,
                child: c.width == null
                    ? c.build()
                    : SizedBox(width: c.width, child: c.build()),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final decoded = (await tester.runAsync(
        () async => parityDecode(
          File('$rendersDir/${available[c.nodeId]}').readAsBytesSync(),
        ),
      ))!;
      final master = c.masterBleed == 0
          ? decoded
          : parityCropLeft(decoded, c.masterBleed);
      final origin = render.localToGlobal(Offset.zero);
      final frame = c.frameKey == null
          ? Offset.zero & render.size
          : () {
              final box = tester.renderObject<RenderBox>(
                find.byKey(c.frameKey!),
              );
              return (box.localToGlobal(Offset.zero) - origin) & box.size;
            }();
      final code = (await tester.runAsync(() async {
        final full = await render.toImage(pixelRatio: 1);
        final recorder = ui.PictureRecorder();
        Canvas(recorder).drawImage(full, -frame.topLeft, Paint());
        final image = await recorder.endRecording().toImage(
          frame.width.ceil(),
          frame.height.ceil(),
        );
        if (parityDump) {
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          Directory('build/parity').createSync(recursive: true);
          final id = c.nodeId.replaceAll(':', '-');
          File('build/parity/$id-code.png')
              .writeAsBytesSync(png!.buffer.asUint8List());
          File('$rendersDir/${available[c.nodeId]}')
              .copySync('build/parity/$id-master.png');
        }
        final data = (await image.toByteData(
          format: ui.ImageByteFormat.rawStraightRgba,
        ))!;
        return ParityRaster(
          image.width,
          image.height,
          data.buffer.asUint8List(),
        );
      }))!;
      // Text mask: every text and icon box, inflated by 1px for anti-aliasing.
      final mask = <Rect>[
        for (final box in tester.renderObjectList<RenderBox>(
          find.descendant(
            of: find.byKey(boundary),
            matching: find.byWidgetPredicate(_masked),
          ),
        ))
          ((box.localToGlobal(Offset.zero) - origin - frame.topLeft) & box.size)
              .inflate(1),
      ];
      final r = parityCompare(master, code, mask, backdrop: c.backdrop);
      final dw = c.hugWidth ? 0 : (frame.width - c.size.width).round();
      final dh = (frame.height - c.size.height).round();
      measured[c.nodeId] = {
        'name': '${c.family} ${c.name} [${c.lang}]',
        'dw': dw,
        'dh': dh,
        'codeSize': '${frame.width}x${frame.height}',
        'mismatchPct': double.parse((r.mismatch * 100).toStringAsFixed(2)),
        'worstDeltaE': double.parse(r.worst.toStringAsFixed(2)),
        'interiorMismatchPct': double.parse(
          (r.interior * 100).toStringAsFixed(2),
        ),
      };
      if (parityWrite) return;
      // T3: size +-0px and mismatch <= 1%. A miss is a recorded deviation in
      // the baseline and may not get worse (ratchet, +0.25pp tolerance).
      if (dw == 0 && dh == 0 && r.mismatch <= parityMaxMismatch) return;
      final base = baseline[c.nodeId];
      expect(base, isNotNull, reason: '${c.nodeId} misses T3, no baseline');
      expect(
        (dw, dh),
        ((base!['dw'] as num).toInt(), (base['dh'] as num).toInt()),
      );
      expect(
        r.mismatch * 100,
        lessThanOrEqualTo((base['mismatchPct'] as num) + 0.25),
        reason: 'pixel mismatch grew for ${c.name}',
      );
    });
  }
}
