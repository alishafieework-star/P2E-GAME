import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

// P4/FAM-10: Master Tabs 19875:200 (Items=2..5, EN/FA), opt-in style.
void main() {
  const enIds = {
    2: '19875:104',
    3: '19875:119',
    4: '19875:140',
    5: '19875:167',
  };
  const faIds = {
    2: '21059:3375',
    3: '21059:3379',
    4: '21059:3384',
    5: '21059:3390',
  };
  for (final fa in [false, true]) {
    for (final n in [2, 3, 4, 5]) {
      testWidgets('master tabs items=$n ${fa ? "FA" : "EN"}', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            home: UiIdentityScope(
              routeName: 'test.tabs',
              child: Directionality(
                textDirection: fa ? TextDirection.rtl : TextDirection.ltr,
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: SizedBox(
                    width: 370,
                    child: AppSegmentedTabs(
                      elementId: 'test.tabs.master',
                      style: AppSegmentedTabsStyle.master,
                      tabs: [
                        for (var i = 0; i < n; i++)
                          AppSegmentedTabItem(label: 'Tab $i'),
                      ],
                      selectedIndex: 1,
                      onChanged: (_) {},
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(
          tester.getSize(find.byKey(const ValueKey('tabs-master-row'))),
          const Size(370, 44),
        );
        final item = tester.getSize(
          find.byKey(const ValueKey('tabs-master-item-0')),
        );
        expect(item.height, 36);
        expect(item.width, closeTo((370 - 8 - 2.0 * (n - 1)) / n, 0.01));
        final id = tester.widget<ElementIdentity>(find.byType(ElementIdentity));
        expect(id.fileKey, DesignSource.masterFileKey);
        expect(id.componentSetId, '19875:200');
        expect(id.variantId, (fa ? faIds : enIds)[n]);
        expect(id.rawVariantName, 'Items=$n, Language=${fa ? 'FA' : 'EN'}');
      });
    }
  }
}
