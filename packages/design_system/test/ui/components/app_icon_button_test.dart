import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

// FAM-02 / CR-01: AppIconButton is a facade; it must add no appearance.
void main() {
  const locator = UiRuntimeLocator(routeName: 'test', routeInstanceId: 'r1');

  Widget host(Widget child, {Brightness brightness = Brightness.dark}) =>
      MaterialApp(
        theme: AppThemeFactory.build(brightness: brightness),
        home: Scaffold(
          body: Align(alignment: Alignment.topLeft, child: child),
        ),
      );

  testWidgets('exposes the semantic label and renders an icon-only AppButton', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(
        AppIconButton(
          elementId: 'test.icon-button',
          runtimeLocator: locator,
          semanticLabel: 'Edit profile',
          icon: const AssetAppIcon(AppIconId.editSquare),
          onPressed: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Edit profile'), findsOneWidget);
    final button = tester.widget<AppButton>(find.byType(AppButton));
    expect(button.family, AppButtonFamily.icon);
    expect(button.iconMode, ButtonIconMode.fill);
    expect(find.text('Edit profile'), findsNothing);
    handle.dispose();
  });

  for (final size in AppButtonSize.values) {
    for (final brightness in Brightness.values) {
      testWidgets('matches the AppButton icon family pixel box (${size.name}, '
          '${brightness.name})', (tester) async {
        const icon = AssetAppIcon(AppIconId.editSquare);
        await tester.pumpWidget(
          host(
            AppIconButton(
              elementId: 'test.icon-button',
              runtimeLocator: locator,
              semanticLabel: 'Edit',
              icon: icon,
              size: size,
              onPressed: () {},
            ),
            brightness: brightness,
          ),
        );
        await tester.pumpAndSettle();
        final facade = tester.getSize(find.byType(AppButton));
        await tester.pumpWidget(
          host(
            AppButton(
              elementId: 'test.icon-button',
              runtimeLocator: locator,
              label: 'Edit',
              family: AppButtonFamily.icon,
              size: size,
              icon: icon,
              iconMode: ButtonIconMode.fill,
              onPressed: () {},
            ),
            brightness: brightness,
          ),
        );
        await tester.pumpAndSettle();
        expect(facade, tester.getSize(find.byType(AppButton)));
      });
    }
  }

  testWidgets('identity points at the Master Icon Button set', (tester) async {
    await tester.pumpWidget(
      host(
        AppIconButton(
          elementId: 'test.icon-button',
          runtimeLocator: locator,
          semanticLabel: 'Edit',
          icon: const AssetAppIcon(AppIconId.editSquare),
          onPressed: () {},
        ),
      ),
    );
    final identity = tester.widget<ElementIdentity>(
      find.byType(ElementIdentity),
    );
    expect(identity.fileKey, DesignSource.masterFileKey);
    expect(identity.rawSetName, 'Medium Icon Button');
  });

  testWidgets('a null callback disables the control', (tester) async {
    await tester.pumpWidget(
      host(
        const AppIconButton(
          elementId: 'test.icon-button',
          runtimeLocator: locator,
          semanticLabel: 'Edit',
          icon: AssetAppIcon(AppIconId.editSquare),
          onPressed: null,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<AppButton>(find.byType(AppButton)).onPressed, isNull);
  });
}
