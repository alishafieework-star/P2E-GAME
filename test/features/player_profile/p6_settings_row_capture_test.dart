import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/settings_group.dart';
import 'package:mygame_p2e/shared/widgets/settings_text_tone.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W2 row 25: SettingsRow against Master Settings Row 20686:198749. One
// group with every variant the 39 call sites use.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 840);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      String n(String en, String persian) => fa ? persian : en;
      const bell = AssetAppIcon(AppIconId.notifications, decorative: true);
      const phone = AssetAppIcon(AppIconId.phoneEnabled, decorative: true);
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          supportedLocales: const [Locale('en'), Locale('fa')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          home: Scaffold(
            body: UiIdentityScope(
              routeName: 'capture',
              child: RepaintBoundary(
                key: const ValueKey('capture'),
                child: ColoredBox(
                  color: productSkin
                      .valuesFor(Brightness.dark)
                      .color('Surface/Base'),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(14),
                    child: SettingsGroup(
                      elementId: 'capture.group',
                      sourceNode: '0:0',
                      title: n('Account', 'حساب'),
                      rows: [
                        SettingsRow(
                          elementId: 'capture.chevron',
                          sourceNode: '0:1',
                          icon: bell,
                          label: n('Notifications', 'اعلان‌ها'),
                          detail: n(
                            'What you get alerts for',
                            'هشدارهایی که می‌گیری',
                          ),
                          onPressed: () {},
                        ),
                        SettingsRow(
                          elementId: 'capture.value',
                          sourceNode: '0:2',
                          icon: phone,
                          label: n('Devices', 'دستگاه‌ها'),
                          value: n('3 devices', '۳ دستگاه'),
                          onPressed: () {},
                        ),
                        SettingsRow(
                          elementId: 'capture.intrinsic',
                          sourceNode: '0:3',
                          icon: phone,
                          label: n('Remove inactive', 'حذف غیرفعال'),
                          value: n('6 months', '۶ ماه'),
                          valueLayout: SettingsValueLayout.sourceIntrinsic,
                          onPressed: () {},
                        ),
                        SettingsRow(
                          elementId: 'capture.extended',
                          sourceNode: '0:4',
                          icon: phone,
                          label: n('Phone', 'تلفن'),
                          value: n('+98 912 000 0000', '۰۹۱۲ ۰۰۰ ۰۰۰۰'),
                          extendedValue: true,
                          showChevron: false,
                        ),
                        SettingsRow(
                          elementId: 'capture.switch',
                          sourceNode: '0:5',
                          icon: bell,
                          label: n('Sound', 'صدا'),
                          hasSwitch: true,
                          switchState: AppSwitchState.on,
                          onChanged: (_) {},
                        ),
                        SettingsRow(
                          elementId: 'capture.radio',
                          sourceNode: '0:6',
                          label: n('Dark', 'تیره'),
                          selected: true,
                          showChevron: false,
                          onPressed: () {},
                        ),
                        SettingsRow(
                          elementId: 'capture.none',
                          sourceNode: '0:7',
                          icon: phone,
                          label: n('This device', 'این دستگاه'),
                          detail: n('Active now', 'فعال'),
                          showChevron: false,
                        ),
                        SettingsRow(
                          elementId: 'capture.destructive',
                          sourceNode: '0:8',
                          icon: phone,
                          label: n('Sign out all', 'خروج از همه'),
                          destructive: true,
                          showChevron: false,
                          onPressed: () {},
                        ),
                        SettingsRow(
                          elementId: 'capture.gray',
                          sourceNode: '0:9',
                          icon: bell,
                          tone: SettingsTextTone.uniformGray,
                          label: n('Delete account', 'حذف حساب'),
                          value: n('Off', 'خاموش'),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-settings-row-$_state-$locale',
        configuration: {'locale': locale, 'theme': 'dark', 'state': _state},
      );
    });
  }
}
