import 'dart:ui' show SemanticsAction, Tristate;

import 'package:flutter/gestures.dart' show kPressTimeout;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_menu_item.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  Future<void> mount(
    WidgetTester tester, {
    String label = 'Your profile',
    TextDirection direction = TextDirection.ltr,
    double scale = 1,
    bool reducedMotion = false,
    VoidCallback? onPressed,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        home: MediaQuery(
          data: MediaQueryData(
            textScaler: TextScaler.linear(scale),
            disableAnimations: reducedMotion,
          ),
          child: Directionality(
            textDirection: direction,
            child: Scaffold(
              body: UiIdentityScope(
                routeName: 'account.menu',
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: SizedBox(
                    width: 374,
                    child: AccountMenuItem(
                      elementId: 'account.menu.profile',
                      label: label,
                      leadingIcon: const AssetAppIcon(AppIconId.person),
                      onPressed: onPressed,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('standard row keeps source height and directional geometry', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await mount(tester, direction: direction);
      final row = tester.getRect(find.byType(AccountMenuItem));
      final icon = tester.getRect(find.byType(AssetAppIcon));
      final label = tester.getRect(find.text('Your profile'));
      expect(row.height, 56);
      expect(icon.size, const Size(24, 24));
      expect(icon.top - row.top, 16);
      if (direction == TextDirection.ltr) {
        expect(icon.left - row.left, 18);
        expect(label.left - row.left, 56);
      } else {
        expect(row.right - icon.right, 18);
        expect(row.right - label.right, 56);
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('long scaled label grows without clipping', (tester) async {
    await mount(
      tester,
      label: 'نمایهٔ کاربر با نام طولانی برای بررسی نمایش کامل متن',
      direction: TextDirection.rtl,
      scale: 2,
    );
    expect(
      tester.getSize(find.byType(AccountMenuItem)).height,
      greaterThan(56),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('activation follows callback and Reduced Motion stays at rest', (
    tester,
  ) async {
    var taps = 0;
    await mount(tester, onPressed: () => taps++, reducedMotion: true);
    await tester.tap(find.text('Your profile'));
    await tester.pump();
    expect(taps, 1);
    final transform = tester.widget<Transform>(
      find.byKey(const ValueKey('app-button-press-transform')),
    );
    expect(transform.transform.getMaxScaleOnAxis(), 1);

    await mount(tester);
    await tester.tap(find.text('Your profile'));
    expect(taps, 1);
  });

  testWidgets('identity excludes supplied account text', (tester) async {
    await mount(tester, label: 'private_account_label');
    final identity = tester.widget<ElementIdentity>(
      find.byWidgetPredicate(
        (widget) =>
            widget is ElementIdentity &&
            widget.elementId == 'account.menu.profile',
      ),
    );
    expect(identity.declared, isEmpty);
    expect(
      identity.resolved.toString(),
      isNot(contains('private_account_label')),
    );
    expect(identity.status, 'provisional');
  });

  testWidgets('one button exposes keyboard and disabled semantics', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await mount(tester, onPressed: () => taps++);
    var data = tester.getSemantics(find.byType(TextButton)).getSemanticsData();
    expect(data.label, 'Your profile');
    expect(data.flagsCollection.isButton, isTrue);
    expect(data.flagsCollection.isEnabled, Tristate.isTrue);
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(taps, 1);

    await mount(tester);
    data = tester.getSemantics(find.byType(TextButton)).getSemanticsData();
    expect(data.flagsCollection.isEnabled, Tristate.isFalse);
    expect(data.hasAction(SemanticsAction.tap), isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(taps, 1);
    semantics.dispose();
  });

  testWidgets('row press changes paint scale while preserving hit geometry', (
    tester,
  ) async {
    await mount(tester, onPressed: () {});
    final resting = tester.getSize(find.byType(TextButton));
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(AccountMenuItem)),
    );
    await tester.pump(kPressTimeout);
    await tester.pump(ButtonMotion.pressDuration);
    final transform = tester.widget<Transform>(
      find.byKey(const ValueKey('app-button-press-transform')),
    );
    expect(
      transform.transform.entry(0, 0),
      closeTo(ButtonMotion.rowPressedScale, 0.0001),
    );
    expect(
      transform.transform.entry(1, 1),
      closeTo(ButtonMotion.rowPressedScale, 0.0001),
    );
    expect(tester.getSize(find.byType(TextButton)), resting);
    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
