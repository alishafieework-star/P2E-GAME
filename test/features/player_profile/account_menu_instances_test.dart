import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_menu_avatar.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_menu_badge.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_menu_stat.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

class _ControlledImage extends ImageProvider<_ControlledImage> {
  final result = Completer<ImageInfo>();
  @override
  Future<_ControlledImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);
  @override
  ImageStreamCompleter loadImage(
    _ControlledImage key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(result.future);
}

Future<void> _mount(
  WidgetTester tester,
  Widget child, {
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
  Color? backdrop,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppThemeFactory.build(
        brightness: Brightness.dark,
        skin: productSkin,
      ),
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Directionality(
          textDirection: direction,
          child: Scaffold(
            body: UiIdentityScope(
              routeName: 'account.menu',
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: RepaintBoundary(
                  key: const ValueKey('instances.capture'),
                  child: ColoredBox(
                    color: backdrop ?? productSkin.dark.surfaceContainerBase,
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('stat tile keeps90px source height and14px artwork slot', (
    tester,
  ) async {
    await _mount(
      tester,
      const SizedBox(
        width: 118,
        child: AccountMenuStat(
          elementId: 'account.stat.points',
          statistic: AccountMenuStatistic.points,
          value: '12,450',
          label: 'Points',
          icon: AssetAppIcon(AppIconId.crown),
        ),
      ),
    );
    expect(tester.getSize(find.byType(AccountMenuStat)), const Size(118, 90));
    expect(tester.getSize(find.byType(AssetAppIcon)), const Size.square(14));
    expect(
      tester.widget<Text>(find.text('12,450')).style!.fontWeight,
      FontWeight.w600,
    );
    expect(
      tester.widget<Text>(find.text('Points')).style!.fontWeight,
      FontWeight.w400,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('stat tile grows for long Persian values at2x', (tester) async {
    await _mount(
      tester,
      const SizedBox(
        width: 118,
        child: AccountMenuStat(
          elementId: 'account.stat.points',
          statistic: AccountMenuStatistic.points,
          value: '۱۲۳٬۴۵۶٬۷۸۹',
          label: 'امتیازهای شما',
          icon: AssetAppIcon(AppIconId.crown),
        ),
      ),
      direction: TextDirection.rtl,
      scale: 2,
    );
    expect(
      tester.getSize(find.byType(AccountMenuStat)).height,
      greaterThan(90),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'badge uses its source palette, typography and minimum geometry',
    (tester) async {
      await _mount(
        tester,
        const AccountMenuBadge(
          elementId: 'account.badge.verify',
          label: 'Verify now',
        ),
      );
      expect(tester.getSize(find.byType(AccountMenuBadge)).height, 22);
      final text = tester.widget<Text>(find.text('Verify now'));
      expect(text.style!.fontSize, 12);
      expect(text.style!.fontWeight, FontWeight.w600);
      expect(text.style!.height, 14 / 12);
      expect(text.style!.letterSpacing, -.48);
      expect(text.style!.color, const Color(0xff00a6f4));
      final paint =
          tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: find.byType(AccountMenuBadge),
                      matching: find.byType(DecoratedBox),
                    ),
                  )
                  .decoration
              as BoxDecoration;
      expect(paint.color!.a, closeTo(.1, .000001));
      expect(
        paint.borderRadius,
        const BorderRadiusDirectional.all(Radius.circular(6)),
      );
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('instances.capture')),
        'settings-v2-badge-en-1x',
        configuration: {
          'sourceNode': 'I23168:224148;20246:140052',
          'theme': 'dark',
          'locale': 'en',
          'scale': 1,
        },
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('bounded Persian badge wraps at2x without clipping', (
    tester,
  ) async {
    await _mount(
      tester,
      const SizedBox(
        width: 120,
        child: AccountMenuBadge(
          elementId: 'account.badge.saved',
          label: '۱۲۳ مورد ذخیره‌شده',
        ),
      ),
      direction: TextDirection.rtl,
      scale: 2,
    );
    expect(
      tester.getSize(find.byType(AccountMenuBadge)).height,
      greaterThan(22),
    );
    expect(tester.takeException(), isNull);
  });

  for (final usage in AccountMenuAvatarUsage.values) {
    testWidgets('avatar $usage preserves the exact source instance at1x', (
      tester,
    ) async {
      await _mount(
        tester,
        AccountMenuAvatar(
          elementId: 'account.avatar.current',
          initial: 'A',
          usage: usage,
        ),
        backdrop: usage == AccountMenuAvatarUsage.accountSwitcher
            ? productSkin.dark.surfaceContainerHigh
            : null,
      );
      final (
        extent,
        fontSize,
        lineHeight,
        tracking,
        sourceNode,
      ) = switch (usage) {
        AccountMenuAvatarUsage.identityCard => (
          48.0,
          22.0,
          28.0,
          -.88,
          '23168:224122',
        ),
        AccountMenuAvatarUsage.accountSwitcher => (
          40.0,
          18.0,
          24.0,
          -.72,
          '23168:224251',
        ),
        AccountMenuAvatarUsage.profile => (
          96.0,
          24.0,
          30.0,
          -.96,
          '23168:224353',
        ),
        AccountMenuAvatarUsage.editProfile => (
          96.0,
          24.0,
          30.0,
          -.96,
          '23168:224762',
        ),
        AccountMenuAvatarUsage.identityResult => (
          96.0,
          46.0,
          58.0,
          -2.3,
          '23168:227483',
        ),
      };
      expect(
        tester.getSize(find.byType(AccountMenuAvatar)),
        Size.square(extent),
      );
      final text = tester.widget<Text>(find.text('A'));
      expect(text.style!.fontSize, fontSize);
      expect(text.style!.height, lineHeight / fontSize);
      expect(text.style!.letterSpacing, tracking);
      final identity = tester.widget<ElementIdentity>(
        find.byType(ElementIdentity),
      );
      expect(identity.variants['usage'], usage.name);
      expect(identity.declared, isEmpty);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('instances.capture')),
        'settings-v2-avatar-${usage.name}-en-1x',
        configuration: {
          'sourceNode': sourceNode,
          'theme': 'dark',
          'locale': 'en',
          'scale': 1,
        },
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'avatar2x reserves its scaled line and never invents an initial',
    (tester) async {
      await _mount(
        tester,
        const AccountMenuAvatar(
          elementId: 'account.avatar.current',
          initial: 'م',
          usage: AccountMenuAvatarUsage.identityCard,
        ),
        direction: TextDirection.rtl,
        scale: 2,
      );
      expect(
        tester.getSize(find.byType(AccountMenuAvatar)),
        const Size.square(56),
      );
      expect(tester.takeException(), isNull);
      await _mount(
        tester,
        const AccountMenuAvatar(
          elementId: 'account.avatar.current',
          initial: '',
          usage: AccountMenuAvatarUsage.identityCard,
        ),
      );
      expect(find.text('A'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('pending and failed media preserve the same caller initial', (
    tester,
  ) async {
    final image = _ControlledImage();
    await _mount(
      tester,
      AccountMenuAvatar(
        elementId: 'account.avatar.current',
        initial: 'B',
        usage: AccountMenuAvatarUsage.accountSwitcher,
        image: image,
      ),
    );
    expect(find.text('B'), findsOneWidget);
    final pendingSize = tester.getSize(find.byType(AccountMenuAvatar));
    image.result.completeError(StateError('Media unavailable'));
    await tester.pumpAndSettle();
    expect(find.text('B'), findsOneWidget);
    expect(tester.getSize(find.byType(AccountMenuAvatar)), pendingSize);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a late image from the previous account cannot replace the new one',
    (tester) async {
      final first = _ControlledImage();
      final second = _ControlledImage();
      Widget avatar(String initial, ImageProvider<Object> image) =>
          AccountMenuAvatar(
            elementId: 'account.avatar.current',
            initial: initial,
            usage: AccountMenuAvatarUsage.identityCard,
            image: image,
          );
      await _mount(tester, avatar('A', first));
      await _mount(tester, avatar('B', second));
      final secondPixels = await tester.runAsync(
        () => createTestImage(width: 20, height: 24),
      );
      second.result.complete(ImageInfo(image: secondPixels!));
      await tester.pumpAndSettle();
      expect(find.text('A'), findsNothing);
      expect(find.text('B'), findsNothing);
      expect(tester.widget<RawImage>(find.byType(RawImage)).image!.width, 20);
      final firstPixels = await tester.runAsync(
        () => createTestImage(width: 10, height: 12),
      );
      first.result.complete(ImageInfo(image: firstPixels!));
      await tester.pumpAndSettle();
      expect(tester.widget<RawImage>(find.byType(RawImage)).image!.width, 20);
      expect(tester.takeException(), isNull);
    },
  );
}
