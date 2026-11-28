import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  Color role(Brightness brightness, String name) =>
      productSkin.valuesFor(brightness).color(name);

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
        dark ? 'On Surface/Emphasis' : 'Surface Container/Highest',
      );
      final ink = role(
        brightness,
        dark ? 'Alpha/Black' : 'On Surface/Emphasis',
      );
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
            fill,
          ),
        ),
      );
      expect(tester.widget<Text>(find.text('Popular')).style!.color, ink);
    });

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

      final fill = role(brightness, 'Surface Container/Base');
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
