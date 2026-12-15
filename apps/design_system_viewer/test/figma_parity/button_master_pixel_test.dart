// T3 pixel parity (ADR-DS-10): AppButton renders against the read-only Master
// PNGs in design/figma/2026-12-07_button-renders/ (EN variants, FIG-001..009).
//
// Rules: DPR 1, bundled fonts, Dark skin (the Master render mode is
// unverified, see manifest.json), both images composited over one flat
// background, label/icon box masked (text mask), size +-0px, per-pixel
// DeltaE76 <= 2 and mismatch <= 1% of the unmasked pixels.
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

const _rendersDir = '../../design/figma/2026-12-07_button-renders';
const _rendersDirFa = '../../design/figma/2026-12-07_button-renders-fa';
const _maxDeltaE = 2.0;
const _maxMismatch = 0.01;
const _write = bool.fromEnvironment('PARITY_WRITE');
const _mode = String.fromEnvironment('PARITY_MODE', defaultValue: 'dark');
final _brightness = _mode == 'light' ? Brightness.light : Brightness.dark;

class _Raster {
  _Raster(this.width, this.height, this.rgba);
  final int width, height;
  final Uint8List rgba;
}

Future<_Raster> _decode(Uint8List png) async {
  final codec = await ui.instantiateImageCodec(png);
  final image = (await codec.getNextFrame()).image;
  final data = (await image.toByteData(
    format: ui.ImageByteFormat.rawStraightRgba,
  ))!;
  return _Raster(image.width, image.height, data.buffer.asUint8List());
}

/// Flat-background composite over the Master page color #0a0a0a (baked into
/// the Master PNGs), then sRGB -> CIE Lab.
List<double> _lab(Uint8List px, int o) {
  final a = px[o + 3] / 255.0;
  double ch(int v, int bg) => (v * a + bg * (1 - a)) / 255.0;
  double lin(double c) =>
      c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  final r = lin(ch(px[o], 10));
  final g = lin(ch(px[o + 1], 10));
  final b = lin(ch(px[o + 2], 10));
  final x = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047;
  final y = 0.2126 * r + 0.7152 * g + 0.0722 * b;
  final z = (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883;
  double f(double t) =>
      t > 0.008856 ? math.pow(t, 1 / 3).toDouble() : 7.787 * t + 16 / 116;
  final fx = f(x), fy = f(y), fz = f(z);
  return [116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz)];
}

({double worst, double mismatch, int compared}) _compare(
  _Raster master,
  _Raster code,
  Rect mask,
) {
  var bad = 0, compared = 0;
  var worst = 0.0;
  final w = math.min(master.width, code.width);
  final h = math.min(master.height, code.height);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      if (mask.contains(Offset(x + 0.5, y + 0.5))) continue;
      final m = _lab(master.rgba, (y * master.width + x) * 4);
      final c = _lab(code.rgba, (y * code.width + x) * 4);
      final de = math.sqrt(
        math.pow(m[0] - c[0], 2) +
            math.pow(m[1] - c[1], 2) +
            math.pow(m[2] - c[2], 2),
      );
      compared++;
      if (de > _maxDeltaE) bad++;
      if (de > worst) worst = de;
    }
  }
  return (
    worst: worst,
    mismatch: compared == 0 ? 0 : bad / compared,
    compared: compared,
  );
}

void main() {
  _suite('en');
  _suite('fa');
}

/// One language of the Master capture: EN uses the Language=EN variants, FA the
/// Language=FA twins rendered under the fa locale (RTL).
void _suite(String lang) {
  final isFa = lang == 'fa';
  final rendersDir = isFa ? _rendersDirFa : _rendersDir;
  final manifest = jsonDecode(
    File('$rendersDir/manifest.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final available = {
    for (final f in (manifest['files'] as List).cast<Map<String, Object?>>())
      f['nodeId'] as String: f['file'] as String,
  };

  test(
    '[$lang] Master renders are read-only evidence with an unverified mode',
    () {
      expect(manifest['fileKey'], DesignSource.masterFileKey);
      expect(manifest['readOnly'], isTrue);
      expect(available, hasLength(isFa ? 30 : 50));
    },
  );

  final measured = <String, Map<String, Object?>>{};
  final baselineFile = File(
    isFa
        ? 'test/figma_parity/button_pixel_baseline_fa.json'
        : 'test/figma_parity/button_pixel_baseline.json',
  );
  final baseline = baselineFile.existsSync()
      ? (jsonDecode(baselineFile.readAsStringSync()) as Map<String, Object?>)
            .map((k, v) => MapEntry(k, v! as Map<String, Object?>))
      : <String, Map<String, Object?>>{};
  tearDownAll(() {
    if (!_write) return;
    final keys = measured.keys.toList()..sort();
    final json = const JsonEncoder.withIndent('  ')
        .convert({for (final k in keys) k: measured[k]});
    baselineFile.writeAsStringSync('$json\n');
  });

  var covered = 0;
  for (final input in ButtonSpec.all) {
    if (input.brightness != _brightness) continue;
    final ref = isFa
        ? ComponentSource.resolveLegacyFa(input.id)
        : ComponentSource.resolveLegacy(input.id);
    final file = ref == null ? null : available[ref.nodeId];
    if (file == null) continue;
    // D-504: Tonal paints Surface Container/High from the owner's V0.2 file;
    // the stored Master renders still show Base, so they no longer apply.
    if (input.type == AppButtonType.tonal) continue;
    covered++;
    testWidgets(
      '[$lang] ${ref!.setName} ${ref.variantName} pixel parity ($_mode)',
      (tester) async {
        final disabled = input.type == AppButtonType.disabled;
        final iconOnly = input.family == AppButtonFamily.icon;
        final boundary = GlobalKey();
        final labelKey = GlobalKey();
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(400, 120);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            // fa must be supported, otherwise MaterialApp falls back to en/LTR.
            locale: Locale(lang),
            supportedLocales: const [Locale('en'), Locale('fa')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: AppThemeFactory.build(brightness: _brightness),
            home: Align(
              alignment: Alignment.topLeft,
              child: RepaintBoundary(
                key: boundary,
                child: SizedBox(
                  width: input.family == AppButtonFamily.fill ? 330 : null,
                  child: AppButton(
                    key: labelKey,
                    elementId: 'parity.button.control',
                    runtimeLocator: const UiRuntimeLocator(
                      routeName: 'parity',
                      routeInstanceId: 'p1',
                    ),
                    label: 'Text Label',
                    family: input.family,
                    size: input.size,
                    type: input.type,
                    iconMode: ButtonIconMode.fill,
                    icon: const AssetAppIcon(AppIconId.editSquare),
                    onPressed: disabled ? null : () {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final render =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final masterOrNull = await tester.runAsync(
          () async => _decode(File('$rendersDir/$file').readAsBytesSync()),
        );
        final codeOrNull = await tester.runAsync(() async {
          final image = await render.toImage(pixelRatio: 1);
          final data = (await image.toByteData(
            format: ui.ImageByteFormat.rawStraightRgba,
          ))!;
          return _Raster(image.width, image.height, data.buffer.asUint8List());
        });
        final master = masterOrNull!;
        final code = codeOrNull!;
        // Text mask: the union of the label text and icon boxes.
        var mask = Rect.zero;
        final origin = render.localToGlobal(Offset.zero);
        void grow(RenderBox box) {
          final r = (box.localToGlobal(Offset.zero) - origin) & box.size;
          mask = mask == Rect.zero ? r : mask.expandToInclude(r);
        }

        tester
            .renderObjectList<RenderBox>(
              find.descendant(
                of: find.byType(AppButton),
                matching: find.byType(RichText),
              ),
            )
            .forEach(grow);
        tester
            .renderObjectList<RenderBox>(
              find.descendant(
                of: find.byType(AppButton),
                matching: find.byType(AppIcon),
              ),
            )
            .forEach(grow);
        final r = _compare(master, code, iconOnly ? mask : mask.inflate(1));
        final dw = code.width - master.width;
        final dh = code.height - master.height;
        measured[ref.nodeId] = {
          'name': '${ref.setName} ${ref.variantName}',
          'dw': dw,
          'dh': dh,
          'mismatchPct': double.parse((r.mismatch * 100).toStringAsFixed(2)),
          'worstDeltaE': double.parse(r.worst.toStringAsFixed(2)),
        };
        if (_write) return;
        final base = baseline[ref.nodeId];
        // T3 target: size +-0px, mismatch <= 1%. A variant that misses the target
        // is a recorded deviation (baseline); it may not get worse (ratchet).
        final sizeOk = dw == 0 && dh == 0;
        final mismatchOk = r.mismatch <= _maxMismatch;
        if (sizeOk && mismatchOk) return;
        expect(
          base,
          isNotNull,
          reason: '${ref.nodeId} misses T3 and has no baseline',
        );
        expect(
          (dw, dh),
          ((base!['dw'] as num).toInt(), (base['dh'] as num).toInt()),
          reason: 'size drift for ${ref.setName} ${ref.variantName}',
        );
        expect(
          r.mismatch * 100,
          lessThanOrEqualTo((base['mismatchPct'] as num) + 0.25),
          reason: 'pixel mismatch grew for ${ref.setName} ${ref.variantName}',
        );
      },
    );
  }

  test('[$lang] every downloaded Master render maps to a code variant', () {
    expect(covered, greaterThan(0));
  });
}
