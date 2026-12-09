import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/auth/src/presentation/entry/widgets/auth_entry_widgets.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/auth_harness.dart';

void main() {
  final frames = jsonDecode(
    File('docs/snapshots/2026-10-23_auth-conformance/frames.json')
        .readAsStringSync(),
  ) as List;
  final results = <String, Object?>{};
  Map<String, double> rect(Rect r) => {
    'x': r.left,
    'y': r.top,
    'width': r.width,
    'height': r.height,
  };
  bool paints(Element element) {
    var visible = true;
    element.visitAncestorElements((ancestor) {
      final render = ancestor.renderObject;
      if (render is RenderOpacity && render.opacity == 0 ||
          render is RenderAnimatedOpacity && render.opacity.value == 0) {
        visible = false;
        return false;
      }
      return true;
    });
    return visible;
  }

  for (final name in ['idle', 'focusedEmpty', 'phone', 'email']) {
    testWidgets('402 source rects: $name', (tester) async {
      addTearDown(tester.view.reset);
      final frame = frames.singleWhere((f) => f['state'] == name) as Map;
      final nodes = frame['nodes'] as List;
      Map source(String nodeName) =>
          nodes.firstWhere(
                (n) => n['name'] == nodeName && n['visible'] == true,
              )['screenRect']
              as Map;
      await pumpAuth(
        tester,
        keyboard: name != 'idle',
        focused: name != 'idle',
        raw: switch (name) {
          'phone' => '+98 912 827 9503',
          'email' => 'me.ardeshir.rashidi@gmail.com',
          _ => '',
        },
      );
      final measurements = <String, Object?>{};
      void measure(
        String role,
        Rect actual,
        Map expected, {
        String? deviation,
      }) {
        final actualMap = rect(actual);
        final delta = {
          for (final key in actualMap.keys)
            key: actualMap[key]! - (expected[key] as num).toDouble(),
        };
        measurements[role] = {
          'source': expected,
          'actual': actualMap,
          'delta': delta,
          'documentedPolicy': ?deviation,
        };
      }

      final title = tester.getRect(
        find.byKey(const ValueKey('page-header-title')),
      );
      final subtitle = tester.getRect(
        find.byKey(const ValueKey('page-header-subtitle')),
      );
      measure(
        'title',
        title,
        source('Title'),
        deviation: 'Text intrinsic width uses the bundled source font; report exact metric delta.',
      );
      measure('subtitle', subtitle, source('Subtitle'));
      // D-441: the heading is the Master Page Header (19866:51565): 24/16
      // padding, title 30 and two subtitle lines of 20, under the hero (idle)
      // or the status inset (keyboard). The harness inset is 55, Master 54.
      final bodyTop = name == 'idle' ? 55.0 + 180 : 55.0;
      expect(title.left, closeTo(24, .5));
      expect(title.top, closeTo(bodyTop + 16, .5));
      expect(title.height, closeTo(30, .5));
      expect(subtitle.left, closeTo(24, .5));
      expect(subtitle.top, closeTo(bodyTop + 46, .5));
      expect(subtitle.height, closeTo(40, .5));
      final reward = find.byWidgetPredicate(
        (w) => w is ElementIdentity && w.elementId == 'auth.entry.reward',
      );
      measure(
        'reward',
        tester.getRect(reward),
        source('Points'),
        deviation: 'Intrinsic source-font metrics; never force a text width.',
      );
      final field = tester.getRect(find.byType(AppTextField));
      final fieldSource = source('Base Text Field - Dark Mode');
      measure('field', field, fieldSource);
      // Master Form: inset 16 after the 64 Welcome Bonus (20433:179918).
      expect(field.left, closeTo(16, .5));
      expect(field.top, closeTo(bodyTop + 182, .5));
      expect(field.width, closeTo(370, .5));
      final button = tester.getRect(
        find.byKey(const ValueKey('auth.continue')),
      );
      measure(
        'cta',
        button,
        source('Medium Fill Button - Dark Mode'),
        deviation: 'D-059: fixed Figma frame46; keyboard bottom gap20.',
      );
      expect(button.width, 370);
      expect(button.height, 46);
      if (name != 'idle') expect(874 - 331 - button.bottom, closeTo(16, .5));
      if (name == 'idle') {
        expect(
          tester.getRect(find.byType(LinkText)),
          const Rect.fromLTWH(24, 822, 354, 36),
        );
        // Master CTA is 12 under the field; the D-144 Remember me row
        // (8 + 48 tap extent, no Master twin) sits between them.
        expect(button.top, closeTo(field.bottom + 8 + 48, .5));
        measure(
          'hero',
          tester.getRect(find.byType(HeroBanner)),
          source('Background'),
        );
        measure(
          'rememberVisual',
          tester.getRect(find.byType(AppCheckbox)),
          source('Radio Button - Dark Mode'),
          deviation: 'D-144 replaces the old radio remember control with the current checkbox; source slot retained, independent hit target is48.',
        );
        measure(
          'divider',
          tester.getRect(find.byType(LabeledDivider)),
          source('Divider'),
          deviation:
              'D-059: fixed CTA frame restores source downstream positions.',
        );
        for (final brand in SocialAuthBrand.values) {
          final tile = find.byWidgetPredicate(
            (w) => w is SocialAuthTile && w.brand == brand,
          );
          measure(
            brand.name,
            tester.getRect(tile),
            source(switch (brand) {
              SocialAuthBrand.playStation => 'Play Station',
              SocialAuthBrand.xbox => 'Xbox',
              SocialAuthBrand.google => 'Google',
            }),
            deviation:
                'Source geometry; PlayStation spelling corrected by owner.',
          );
        }
        measure(
          'legal',
          tester.getRect(find.byType(LinkText)),
          source('Terms & Privacy'),
          deviation:
              'D-059: inline link exception; source14/18 two-line prose.',
        );
      }
      results[name] = {
        'frameNodeId': frame['nodeId'],
        'toleranceLogicalPx': .5,
        'measurements': measurements,
        'paragraphs': [
          for (final element in find.byType(RichText).evaluate())
            if (element.renderObject is RenderParagraph && paints(element))
              (() {
                final paragraph = element.renderObject! as RenderParagraph;
                final style = (paragraph.text as TextSpan).style!;
                final origin = paragraph.localToGlobal(Offset.zero);
                return {
                  'text': paragraph.text.toPlainText(),
                  'rect': rect(origin & paragraph.size),
                  'fontFamily': style.fontFamily,
                  'weight': style.fontWeight?.value,
                  'size': style.fontSize,
                  'height': style.height,
                  'letterSpacing': style.letterSpacing,
                  'color': style.color?.toARGB32().toRadixString(16),
                  'advance': paragraph.getMaxIntrinsicWidth(double.infinity),
                };
              })(),
        ],
        'editable': [
          for (final w in tester.widgetList<EditableText>(
            find.byType(EditableText),
          ))
            {
              'text': w.controller.text,
              'weight': w.style.fontWeight?.value,
              'color': w.style.color?.toARGB32().toRadixString(16),
              'size': w.style.fontSize,
              'caretRect': (() {
                final edit = tester.renderObject<RenderEditable>(
                  find
                      .byElementPredicate(
                        (e) =>
                            e is RenderObjectElement &&
                            e.renderObject is RenderEditable,
                      )
                      .first,
                );
                final offset = w.controller.selection.extentOffset < 0
                    ? w.controller.text.length
                    : w.controller.selection.extentOffset;
                return rect(
                  edit
                      .getLocalRectForCaret(TextPosition(offset: offset))
                      .shift(edit.localToGlobal(Offset.zero)),
                );
              })(),
              'rect': rect(
                tester.getRect(
                  find
                      .byElementPredicate(
                        (e) =>
                            e is RenderObjectElement &&
                            e.renderObject is RenderEditable,
                      )
                      .first,
                ),
              ),
              'advance': (TextPainter(
                text: TextSpan(text: w.controller.text, style: w.style),
                textDirection: TextDirection.ltr,
              )..layout()).maxIntrinsicWidth,
            },
        ],
        'icons': [
          for (final e
              in find.byWidgetPredicate((w) => w is AppIcon).evaluate())
            {
              'id': (e.widget as AppIcon).iconId,
              if (e.widget is AssetAppIcon)
                'color': (e.widget as AssetAppIcon).color
                    ?.toARGB32()
                    .toRadixString(16),
              'rect': rect(
                tester.getRect(find.byElementPredicate((x) => identical(x, e))),
              ),
            },
        ],
        'surfaces': [
          for (final e in find.byType(DecoratedBox).evaluate())
            if (e.widget is DecoratedBox &&
                (e.widget as DecoratedBox).decoration is BoxDecoration)
              {
                'rect': rect(
                  tester.getRect(
                    find.byElementPredicate((x) => identical(x, e)),
                  ),
                ),
                'color':
                    ((e.widget as DecoratedBox).decoration as BoxDecoration)
                        .color
                        ?.toARGB32()
                        .toRadixString(16),
              },
        ],
        'dividerLines': [
          for (final e
              in find
                  .descendant(
                    of: find.byType(LabeledDivider),
                    matching: find.byType(CustomPaint),
                  )
                  .evaluate())
            rect(
              tester.getRect(find.byElementPredicate((x) => identical(x, e))),
            ),
        ],
      };
      final output = Directory('build/auth-entry-preflight')
        ..createSync(recursive: true);
      File(
        '${output.path}/figma-conformance.json',
      ).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(results));
      expect(tester.takeException(), isNull);
    });
  }
}
