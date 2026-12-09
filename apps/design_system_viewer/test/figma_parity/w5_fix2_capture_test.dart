// W5 fix 2 evidence (D-392 Before/After): OTP Error, Password Default and Base
// Label Text Field in EN and FA, Dark, DPR 1. Run with `--dart-define=CAPTURE_STATE=before|after`;
// without it the test only checks that the sheet builds.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

const _state = String.fromEnvironment('CAPTURE_STATE');
const _locator = UiRuntimeLocator(routeName: 'capture', routeInstanceId: 'c1');

const _requirement = FieldRequirementLabels(
  required: '(Required)',
  optional: '(Optional)',
);

Widget _sheet() => Padding(
  padding: const EdgeInsetsDirectional.all(16),
  child: SizedBox(
    width: 370,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        AppOtpField(
          elementId: 'capture.otp',
          runtimeLocator: _locator,
          label: 'Code',
          controller: TextEditingController(text: 'P46883'),
          sourceDivider: true,
          feedback: FieldFeedback.error("That Code doesn't match."),
        ),
        AppPasswordField(
          elementId: 'capture.password',
          runtimeLocator: _locator,
          label: 'Password Field Label',
          showPasswordLabel: 'Show password',
          hidePasswordLabel: 'Hide password',
          options: FieldInputOptions(
            controller: TextEditingController(),
            hint: 'Place Holder',
            supportingText: "That password doesn't match.",
            showRequirement: true,
            requirementLabels: _requirement,
          ),
        ),
        AppTextField(
          elementId: 'capture.labeled',
          runtimeLocator: _locator,
          label: 'Text Field Label',
          options: FieldInputOptions(
            controller: TextEditingController(),
            presentation: FieldInputPresentation.labeled,
            leading: const AssetAppIcon(AppIconId.person, decorative: true),
            hint: 'Text Field Place Holder',
            supportingText: 'Supporting text.',
            multiline: true,
            showRequirement: true,
            requirementLabels: _requirement,
          ),
        ),
      ],
    ),
  ),
);

void main() {
  for (final lang in const ['en', 'fa']) {
    testWidgets('[$lang] W5 fix 2 capture sheet ($_state)', (tester) async {
      final boundary = GlobalKey();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 460);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: Locale(lang),
          supportedLocales: const [Locale('en'), Locale('fa')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppThemeFactory.build(brightness: Brightness.dark),
          home: Material(
            color: const Color(
              0xFF0A0A0A,
            ), // Master page colour (test backdrop)
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: RepaintBoundary(
                key: boundary,
                child: ColoredBox(
                  color: const Color(
                    0xFF0A0A0A,
                  ), // Master page colour (test backdrop)
                  child: _sheet(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppOtpField), findsOneWidget);
      if (_state.isEmpty) return;
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await render.toImage(pixelRatio: 1);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        Directory('build/w5-fix2').createSync(recursive: true);
        File('build/w5-fix2/$_state-$lang.png')
            .writeAsBytesSync(png!.buffer.asUint8List());
      });
    });
  }
}
