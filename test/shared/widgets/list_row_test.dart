import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/widgets/list_row.dart';
import 'package:mygame_p2e/shared/widgets/price_tag.dart';
import 'package:p2e_design_system/design_system.dart';

// P5/FAM-17: Master Settings Row 20686:198749 (Dark).
Future<void> _mount(
  WidgetTester tester,
  Widget child, {
  bool fa = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppThemeFactory.build(
        brightness: Brightness.dark,
        skin: productSkin,
      ),
      home: UiIdentityScope(
        routeName: 'test.list-row',
        child: Localizations(
          locale: Locale(fa ? 'fa' : 'en'),
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: Directionality(
            textDirection: fa ? TextDirection.rtl : TextDirection.ltr,
            child: Scaffold(
              body: Align(
                alignment: AlignmentDirectional.topStart,
                child: SizedBox(width: 374, child: child),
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

void main() {
  for (final fa in [false, true]) {
    final lang = fa ? 'FA' : 'EN';
    testWidgets('chevron + value $lang', (tester) async {
      await _mount(
        tester,
        ListRow(
          elementId: 'test.row',
          label: 'Notifications',
          detail: 'What you get alerts for',
          icon: AppIconId.notifications,
          value: 'On',
        ),
        fa: fa,
      );
      final id = tester.widget<ElementIdentity>(find.byType(ElementIdentity));
      expect(id.fileKey, DesignSource.masterFileKey);
      expect(id.componentSetId, '20686:198749');
      expect(id.variantId, fa ? '21059:334' : '20686:198681');
      final host = tester.getRect(find.byType(ListRow));
      expect(host.height, greaterThanOrEqualTo(56));
      final label = tester.getRect(
        find.byKey(const ValueKey('list-row-label')),
      );
      // icon 24 + gap 14 + padding 18 on the start side.
      expect(
        fa ? host.right - label.right : label.left - host.left,
        18 + 24 + 14,
      );
      final value = tester.widget<Text>(
        find.byKey(const ValueKey('list-row-value')),
      );
      expect(value.style!.fontSize, 14);
      final l = tester.widget<Text>(
        find.byKey(const ValueKey('list-row-label')),
      );
      expect(l.style!.fontSize, 16);
      expect(l.style!.fontWeight, FontWeight.w500);
    });

    testWidgets('toggle on/off ids $lang', (tester) async {
      for (final on in [true, false]) {
        await _mount(
          tester,
          ListRow(
            elementId: 'test.row',
            label: 'Notifications',
            trailing: ListRowTrailing.toggle,
            toggled: on,
            onToggle: (_) {},
          ),
          fa: fa,
        );
        final ids = tester
            .widgetList<ElementIdentity>(find.byType(ElementIdentity))
            .map((e) => e.variantId)
            .toList();
        expect(
          ids.first,
          fa
              ? (on ? '21059:355' : '21059:364')
              : (on ? '20686:198705' : '20686:198718'),
        );
      }
    });
  }

  testWidgets('radio and reward trailing', (tester) async {
    await _mount(
      tester,
      ListRow(
        elementId: 'test.row',
        label: 'Choice',
        trailing: ListRowTrailing.radio,
        selected: true,
      ),
    );
    // The row identity; the radio mark carries its own (D-408).
    expect(
      tester
          .widgetList<ElementIdentity>(find.byType(ElementIdentity))
          .singleWhere((id) => id.elementId == 'test.row')
          .variantId,
      '20686:198729',
    );
    await _mount(
      tester,
      ListRow(
        elementId: 'test.row',
        label: 'Reward',
        trailing: ListRowTrailing.reward,
        rewardAmount: '+200',
        rewardUnit: 'pts',
      ),
    );
    expect(find.byType(PriceTag), findsOneWidget);
    expect(tester.getSize(find.byType(PriceTag)).height, 24);
  });

  testWidgets('tap fires only when onPressed is set', (tester) async {
    var taps = 0;
    await _mount(
      tester,
      ListRow(elementId: 'test.row', label: 'Tap me', onPressed: () => taps++),
    );
    await tester.tap(find.text('Tap me'));
    expect(taps, 1);
  });
}
