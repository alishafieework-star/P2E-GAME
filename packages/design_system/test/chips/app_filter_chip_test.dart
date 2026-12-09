import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/src/tokens/generated/components/control_tokens.g.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  Color role(Brightness brightness, String name) =>
      productSkin.valuesFor(brightness).color(name);

  for (final brightness in Brightness.values) {
    for (final rtl in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          'Games recent chip source geometry $brightness rtl=$rtl scale=$scale',
          (tester) async {
            var taps = 0;
            final label = rtl ? 'شطرنج' : 'Chess';
            await tester.pumpWidget(
              _host(
                brightness,
                MediaQuery(
                  data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                  child: Directionality(
                    textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                    child: Center(
                      child: IntrinsicWidth(
                        child: AppFilterChip(
                          elementId: 'chip.test-recent',
                          label: label,
                          presentation: AppFilterChipPresentation.gamesRecent,
                          onSelected: (_) => taps++,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
            final chip = find.byType(AppFilterChip);
            final pill = find.descendant(
              of: chip,
              matching: find.byType(DecoratedBox),
            );
            final decoration =
                tester.widget<DecoratedBox>(pill).decoration as BoxDecoration;
            expect(
              decoration.color,
              role(brightness, 'Surface Container/High'),
            );
            expect(decoration.border, isNull);
            expect(
              decoration.borderRadius,
              const BorderRadiusDirectional.all(Radius.circular(18)),
            );
            final text = tester.widget<Text>(find.text(label));
            expect(text.style!.fontSize, 14);
            expect(text.style!.height, 18 / 14);
            expect(text.style!.letterSpacing, -0.56);
            expect(text.style!.fontWeight, FontWeight.w500);
            expect(text.style!.color, role(brightness, 'On Surface/Base'));
            expect(
              tester.getSize(pill).width -
                  tester.getSize(find.text(label)).width,
              closeTo(30, 0.01),
            );
            expect(tester.getSize(pill).height, greaterThanOrEqualTo(36));
            if (scale == 1 && !rtl) expect(tester.getSize(pill).height, 36);
            expect(tester.getSize(chip).height, greaterThanOrEqualTo(48));
            final identity = tester.widget<ElementIdentity>(
              find.descendant(of: chip, matching: find.byType(ElementIdentity)),
            );
            expect(identity.variantId, '23115:70291');
            expect(identity.variants['presentation'], 'gamesRecent');
            await tester.tap(find.text(label));
            expect(taps, 1);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }

  test('Games recent chip rejects combinations absent from Figma', () {
    expect(
      () => AppFilterChip(
        elementId: 'chip.invalid',
        label: 'Chess',
        presentation: AppFilterChipPresentation.gamesRecent,
        selected: true,
      ),
      throwsAssertionError,
    );
    expect(
      () => AppFilterChip(
        elementId: 'chip.invalid',
        label: 'Chess',
        presentation: AppFilterChipPresentation.gamesRecent,
        size: AppFilterChipSize.small,
      ),
      throwsAssertionError,
    );
  });

  testWidgets(
    'AppFilterChip displays label and count, and triggers onSelected',
    (tester) async {
      bool? selectedResult;
      await tester.pumpWidget(
        _host(
          Brightness.dark,
          AppFilterChip(
            elementId: 'chip.test-filter',
            label: 'This week',
            count: 14,
            selected: false,
            onSelected: (val) => selectedResult = val,
          ),
        ),
      );

      expect(find.text('This week'), findsOneWidget);
      expect(find.text('(14)'), findsOneWidget);

      await tester.tap(find.text('This week'));
      expect(selectedResult, isTrue);
    },
  );

  for (final brightness in Brightness.values) {
    testWidgets('AppFilterChip uses correct token colors in $brightness', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          brightness,
          Column(
            children: [
              AppFilterChip(
                elementId: 'chip.test-selected',
                label: 'Selected',
                selected: true,
                onSelected: (_) {},
              ),
              AppFilterChip(
                elementId: 'chip.test-unselected',
                label: 'Unselected',
                selected: false,
                onSelected: (_) {},
              ),
            ],
          ),
        ),
      );

      final selectedText = tester.widget<Text>(find.text('Selected'));
      final unselectedText = tester.widget<Text>(find.text('Unselected'));

      final expectedSelectedFg = role(
        brightness,
        brightness == Brightness.dark ? 'Alpha/Black' : 'Alpha/White',
      );
      final expectedUnselectedFg = role(brightness, 'On Surface/Base');

      expect(selectedText.style!.color, expectedSelectedFg);
      expect(unselectedText.style!.color, expectedUnselectedFg);
    });

    testWidgets('Selected Games chart chip resolves its $brightness roles', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          brightness,
          AppFilterChip(
            elementId: 'chip.test-chart-selected',
            label: 'Popular',
            presentation: AppFilterChipPresentation.gamesChart,
            selected: true,
            onSelected: (_) {},
          ),
        ),
      );

      final dark = brightness == Brightness.dark;
      final fill = role(
        brightness,
        dark ? 'Action/Accent' : 'Surface Container/Highest',
      );
      final ink = dark
          ? const Color(0xFFDFF2FE)
          : role(brightness, 'On Surface/Emphasis');
      final chip = find.byType(AppFilterChip);
      final decorations = tester.widgetList<DecoratedBox>(
        find.descendant(of: chip, matching: find.byType(DecoratedBox)),
      );
      expect(
        decorations.map((box) => box.decoration),
        contains(
          isA<BoxDecoration>().having(
            (decoration) => decoration.color,
            'color',
            dark
                ? FilterChipTokens.chartSelected.resolve(tester.element(chip))
                : fill,
          ),
        ),
      );
      expect(tester.widget<Text>(find.text('Popular')).style!.color, ink);
    });

    for (final withIcon in [false, true]) {
      testWidgets(
        'Games chart chip source typography and icon slot $brightness icon=$withIcon',
        (tester) async {
          await tester.pumpWidget(
            _host(
              brightness,
              Center(
                child: IntrinsicWidth(
                  child: AppFilterChip(
                    elementId: 'chip.test-chart-geometry',
                    label: 'Popular',
                    selected: true,
                    presentation: AppFilterChipPresentation.gamesChart,
                    // Only a test slot probe; this is not the missing Popular artwork.
                    leadingIcon: withIcon
                        ? const AssetAppIcon(AppIconId.check, decorative: true)
                        : null,
                    onSelected: (_) {},
                  ),
                ),
              ),
            ),
          );
          final chip = find.byType(AppFilterChip);
          final pill = find.descendant(
            of: chip,
            matching: find.byType(DecoratedBox),
          );
          final label = find.text('Popular');
          final style = tester.widget<Text>(label).style!;
          expect(style.fontSize, 14);
          expect(style.fontWeight, FontWeight.w500);
          expect(style.letterSpacing, -0.56);
          expect(tester.getSize(pill).height, 36);
          expect(
            tester.getSize(pill).width - tester.getSize(label).width,
            closeTo(withIcon ? 56 : 30, 0.01),
          );
          if (withIcon) {
            expect(
              tester.getSize(find.byType(AssetAppIcon)),
              const Size(20, 20),
            );
          }
          expect(tester.getSize(chip).height, greaterThanOrEqualTo(48));
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('Unselected Games chart chip resolves its $brightness fill', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          brightness,
          AppFilterChip(
            elementId: 'chip.test-chart-unselected',
            label: 'Trending',
            presentation: AppFilterChipPresentation.gamesChart,
            onSelected: (_) {},
          ),
        ),
      );

      final fill = role(
        brightness,
        brightness == Brightness.dark
            ? 'Surface Container/High'
            : 'Surface Container/Base',
      );
      final expected = brightness == Brightness.dark
          ? fill
          : fill.withValues(alpha: 0);
      final decorations = tester.widgetList<DecoratedBox>(
        find.descendant(
          of: find.byType(AppFilterChip),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect(
        decorations.map((box) => box.decoration),
        contains(
          isA<BoxDecoration>().having((box) => box.color, 'color', expected),
        ),
      );
    });
  }

  testWidgets(
    'AppFilterChip disabled state suppresses taps and dims appearance',
    (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(
          Brightness.dark,
          AppFilterChip(
            elementId: 'chip.test-disabled',
            label: 'Disabled',
            enabled: false,
            onSelected: (_) => taps++,
          ),
        ),
      );

      await tester.tap(find.text('Disabled'), warnIfMissed: false);
      expect(taps, 0);

      final disabledText = tester.widget<Text>(find.text('Disabled'));
      expect(
        disabledText.style!.color,
        role(Brightness.dark, 'On Surface/Disabled'),
      );
    },
  );

  testWidgets('AppFilterChip exposes ElementIdentity metadata', (tester) async {
    await tester.pumpWidget(
      _host(
        Brightness.dark,
        AppFilterChip(
          elementId: 'chip.test-identity',
          label: 'Quests',
          selected: true,
          count: 5,
          size: AppFilterChipSize.small,
          onSelected: (_) {},
        ),
      ),
    );

    final elementFinder = find.byWidgetPredicate(
      (w) => w is ElementIdentity && w.elementId == 'chip.test-identity',
    );
    expect(elementFinder, findsOneWidget);

    final identity = tester.widget<ElementIdentity>(elementFinder);
    expect(identity.componentId, 'chip.filter-chip');
    expect(identity.fileKey, '7BurKbCwclcabEGJ7cLcKz');
    expect(identity.variants['selected'], 'true');
    expect(identity.variants['size'], 'small');
    expect(identity.declared['label'], 'Quests');
    expect(identity.declared['count'], 5);
  });

  testWidgets('AppFilterBar arranges chips in row with gap and padding', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        Brightness.dark,
        AppFilterBar(
          elementId: 'chip.test-filter-bar',
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
          gap: 8,
          chips: [
            AppFilterChip(
              elementId: 'chip.test-bar-1',
              label: 'Tab 1',
              selected: true,
              onSelected: (_) {},
            ),
            AppFilterChip(
              elementId: 'chip.test-bar-2',
              label: 'Tab 2',
              selected: false,
              onSelected: (_) {},
            ),
          ],
        ),
      ),
    );

    expect(find.text('Tab 1'), findsOneWidget);
    expect(find.text('Tab 2'), findsOneWidget);

    final chip1Rect = tester.getRect(find.text('Tab 1'));
    final chip2Rect = tester.getRect(find.text('Tab 2'));

    expect(chip1Rect.left, greaterThanOrEqualTo(16));
    expect(chip2Rect.left, greaterThan(chip1Rect.right));
  });

  testWidgets('AppFilterBar scrolls horizontally in RTL', (tester) async {
    await tester.pumpWidget(
      _host(
        Brightness.dark,
        Directionality(
          textDirection: TextDirection.rtl,
          child: AppFilterBar(
            elementId: 'chip.test-filter-bar-rtl',
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
            gap: 8,
            chips: [
              AppFilterChip(
                elementId: 'chip.test-rtl-1',
                label: 'هفتگی',
                selected: true,
                onSelected: (_) {},
              ),
              AppFilterChip(
                elementId: 'chip.test-rtl-2',
                label: 'ماهانه',
                selected: false,
                onSelected: (_) {},
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('هفتگی'), findsOneWidget);
    expect(find.text('ماهانه'), findsOneWidget);

    final chip1Rect = tester.getRect(find.text('هفتگی'));
    final chip2Rect = tester.getRect(find.text('ماهانه'));

    // In RTL, first item starts near right edge
    expect(chip1Rect.right, lessThanOrEqualTo(800 - 16));
    expect(chip2Rect.right, lessThan(chip1Rect.left));
  });

  testWidgets('dismiss removes the chip without changing selection', (
    tester,
  ) async {
    var dismissed = false;
    bool? selectedResult;
    await tester.pumpWidget(
      _host(
        Brightness.dark,
        AppFilterChip(
          elementId: 'chip.test-dismiss',
          label: 'Coins',
          selected: true,
          leadingIcon: const AssetAppIcon(AppIconId.check, decorative: true),
          onSelected: (value) => selectedResult = value,
          onDismiss: () => dismissed = true,
          dismissLabel: 'Remove Coins',
        ),
      ),
    );

    expect(find.text('Coins'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Remove Coins'));
    await tester.pump();
    expect(dismissed, isTrue);
    expect(selectedResult, isNull);
  });

  testWidgets('inline dismiss shares its pill and keeps independent actions', (
    tester,
  ) async {
    var dismissals = 0;
    var selections = 0;
    await tester.pumpWidget(
      _host(
        Brightness.dark,
        AppFilterChip(
          elementId: 'chip.inline-recent',
          label: 'Chess',
          dismissLabel: 'Remove Chess',
          dismissPlacement: AppFilterChipDismissPlacement.inline,
          onSelected: (_) => selections++,
          onDismiss: () => dismissals++,
        ),
      ),
    );

    final chip = find.byType(AppFilterChip);
    final metadata = find.descendant(
      of: chip,
      matching: find.byType(ElementIdentity),
    );
    expect(tester.widget<ElementIdentity>(metadata).variantId, '19191:22241');
    final pill = find.descendant(of: chip, matching: find.byType(DecoratedBox));
    expect(tester.getSize(pill).height, 36);
    final remove = find.bySemanticsLabel('Remove Chess');
    expect(tester.getSize(remove), const Size(48, 48));
    await tester.tap(remove);
    expect(dismissals, 1);
    expect(selections, 0);
    await tester.tap(find.text('Chess'));
    expect(selections, 1);
  });
}

Widget _host(Brightness brightness, Widget child) => MaterialApp(
  theme: AppThemeFactory.build(brightness: brightness, skin: productSkin),
  home: UiIdentityScope(
    routeName: 'test.chips',
    child: Scaffold(body: child),
  ),
);
