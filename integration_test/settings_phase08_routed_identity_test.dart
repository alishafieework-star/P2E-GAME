import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/app.dart';
import 'package:mygame_p2e/app/config/app_config.dart';
import 'package:mygame_p2e/app/home_bindings.dart';
import 'package:mygame_p2e/app/platform/dev_fake_stack.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/app/platform/transports.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/app/startup/startup_controller.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/identity_document_capture_controller.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/navigation/app_locations.dart';
import 'package:mygame_p2e/shared/platform/identity_camera.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:path_provider/path_provider.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';

class _Ready extends StartupController {
  @override
  StartupState build() => StartupState.ready;
}

Finder _button(String id) => find.byWidgetPredicate(
  (widget) => widget is AppButton && widget.elementId == id,
);
Finder _key(String id) => find.byKey(ValueKey(id));

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  for (final fromShop in [false, true]) {
    testWidgets('routed Android identity from ${fromShop ? 'Shop' : 'Account'}', (
      tester,
    ) async {
      DevOtpApi.debugReset();
      final server = await bindDevApiServer(
        port: 0,
        mediaBase: 'http://127.0.0.1:8788',
        loadAsset: (key) async {
          try {
            return await rootBundle.load(key);
          } on FlutterError {
            return null;
          }
        },
      );
      addTearDown(() => server.close(force: true));
      final base = Uri.parse('http://127.0.0.1:${server.port}/');
      final io = IoJsonTransport(cookies: MemorySessionCookieStore());
      addTearDown(io.close);
      final phone = fromShop ? '+989130001111' : '+989120001111';
      expect(
        (await io.send(
          uri: base.resolve('auth/phone/password'),
          method: JsonMethod.post,
          body: {'phone': phone, 'password': DevOtpApi.phonePassword},
        )).status,
        200,
      );
      final identity = await HttpDevSessionClient(io, base).current();
      final container = ProviderContainer(
        overrides: [
          ...homeBindings(
            AppConfig(
              environment: AppEnvironment.dev,
              backendMode: BackendMode.fake,
              fakeApiBase: base.toString(),
            ),
          ),
          jsonHttpTransportProvider.overrideWithValue(io),
          startupControllerProvider.overrideWith(_Ready.new),
        ],
      );
      addTearDown(container.dispose);
      final port = container.read(identityCameraPortProvider)!;
      addTearDown(port.stopAll);
      addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));
      container.read(sessionScopeProvider.notifier).advance(identity.id);
      container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedIn);
      final routeSubscription = container.listen(appRouterProvider, (_, _) {});
      addTearDown(routeSubscription.close);
      final router = routeSubscription.read();
      final host = fromShop
          ? AppLocations.shopPrizeRedeem('iphone-18-pro')
          : AppLocations.accountMenu;
      router.go(host);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: RepaintBoundary(
            key: const ValueKey('routed-identity-evidence'),
            child: MaterialApp.router(
              theme: container.read(appDarkThemeProvider),
              routerConfig: router,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        ),
      );

      final origin = fromShop ? 'shop' : 'account';
      final measures = <String, Object?>{};
      IdentityVerificationSnapshot? snapshot() =>
          container.read(identityVerificationControllerProvider).snapshot;

      Future<void> until(
        bool Function() ready,
        String description, {
        int frames = 250,
      }) async {
        for (var i = 0; i < frames && !ready(); i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(
          ready(),
          isTrue,
          reason: '$origin $description; protocol ${snapshot()?.step.name}',
        );
      }

      Future<void> tap(Finder finder) async {
        await until(
          () => finder.evaluate().length == 1,
          'control mounts: $finder',
        );
        await tester.ensureVisible(finder);
        await until(
          () => finder.hitTestable().evaluate().length == 1,
          'control is reachable: $finder',
        );
        await tester.tap(finder);
        // Allow the enclosing routed transition or Sheet to release its input gate.
        for (var i = 0; i < 7; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      Future<void> checkKeyboard(
        String field,
        String sourceNode,
        String action,
      ) async {
        final editor = _key('account.identity.$field.editor');
        await tap(editor);
        final plate = _key('account.identity.$field.visual');
        var keyboardTop = 0.0;
        var inset = 0.0;
        var stable = 0;
        var previous = 0.0;
        await until(
          () {
            inset =
                tester.view.viewInsets.bottom / tester.view.devicePixelRatio;
            keyboardTop =
                tester.view.physicalSize.height / tester.view.devicePixelRatio -
                inset;
            stable = previous == inset && inset > 100 ? stable + 1 : 0;
            previous = inset;
            return stable >= 4 && tester.getRect(plate).bottom <= keyboardTop;
          },
          'actual $field IME settles with full plate visible',
          frames: 85,
        );
        expect(tester.widget<EditableText>(editor).focusNode.hasFocus, isTrue);
        final decoration =
            tester
                    .widget<DecoratedBox>(
                      find
                          .descendant(
                            of: plate,
                            matching: find.byType(DecoratedBox),
                          )
                          .first,
                    )
                    .decoration
                as BoxDecoration;
        expect(
          (decoration.border! as Border).top.color,
          SettingsAccountInstanceColors.primary,
        );
        expect(
          tester.getBottomLeft(find.text(action)).dy,
          lessThanOrEqualTo(keyboardTop),
        );
        measures[field] = {
          'source': sourceNode,
          'inset': inset,
          'keyboardTop': keyboardTop,
          'plateTop': tester.getTopLeft(plate).dy,
          'plateBottom': tester.getBottomLeft(plate).dy,
        };
        final directory = await getTemporaryDirectory();
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          _key('routed-identity-evidence'),
        );
        final picture = await boundary.toImage();
        try {
          final bytes = (await picture.toByteData(
            format: ui.ImageByteFormat.png,
          ))!;
          await File('${directory.path}/d332-$origin-$field.png').writeAsBytes(
            bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
          );
        } finally {
          picture.dispose();
        }
      }

      await tap(
        fromShop
            ? _key('shop.verify-first.start')
            : find.text('Identity verification'),
      );
      expect(router.state.uri.path, AppLocations.identityVerification);
      await tap(_button('account.identity.intro.start'));
      await tap(_button('account.identity.document.continue'));
      await tap(find.text('Take photo'));
      if (find.text('Allow').evaluate().length == 1) {
        debugPrint('D332_NATIVE_PERMISSION_REQUEST $origin');
        await tap(find.text('Allow'));
      }
      await until(
        () => _key('identity.camera.guide').evaluate().length == 1,
        'rear guide opens',
      );
      Future<void> checkNativeFocus(String stage) async {
        debugPrint('D376_FOCUS_WAITING $stage');
        await until(
          () =>
              WidgetsBinding.instance.lifecycleState ==
              AppLifecycleState.inactive,
          'actual native focus loss at $stage',
          frames: 500,
        );
        await until(
          () => !container.read(identityDocumentCaptureControllerProvider).busy,
          'native camera cleanup at $stage',
        );
        expect(
          container.read(identityDocumentCaptureControllerProvider).camera,
          isNull,
        );
        expect(snapshot()?.frontReference, isNull);
        debugPrint('D376_FOCUS_RETIRED $stage');
        await until(
          () =>
              WidgetsBinding.instance.lifecycleState ==
              AppLifecycleState.resumed,
          'actual native foreground return at $stage',
          frames: 500,
        );
        if (stage == 'preview') {
          expect(_key('identity.camera.guide'), findsNothing);
          await tap(find.text('Try again'));
          await until(
            () => _key('identity.camera.guide').evaluate().length == 1,
            'explicit rear-camera restart',
          );
        } else {
          expect(find.text('Yes, continue'), findsOneWidget);
          expect(
            container
                .read(identityDocumentCaptureControllerProvider)
                .photograph,
            isNotNull,
          );
        }
        debugPrint('D376_FOCUS_RESUMED $stage');
      }

      const verifyFocus = bool.fromEnvironment('VERIFY_KYC_FOCUS_LOSS');
      if (verifyFocus && !fromShop) await checkNativeFocus('preview');
      await tap(_key('account.identity.front-camera.capture'));
      await until(
        () => find.text('Yes, continue').evaluate().length == 1,
        'front review',
      );
      expect(snapshot()?.frontReference, isNull);
      if (verifyFocus && !fromShop) await checkNativeFocus('review');
      await tap(find.text('Yes, continue'));
      await tap(_key('account.identity.back-camera.capture'));
      await until(
        () => snapshot()?.step == IdentityVerificationStep.selfieTips,
        'back acknowledged',
      );
      await tap(find.text('Start selfie'));
      await until(
        () => snapshot()?.step == IdentityVerificationStep.name,
        'front clip acknowledged',
        frames: 620,
      );
      final captured = snapshot()!;
      expect(captured.frontReference, isNotEmpty);
      expect(captured.backReference, isNotEmpty);
      expect(captured.videoReference, isNotEmpty);
      expect(captured.feedback?.acceptedPoses.map((pose) => pose.name), [
        'centre',
        'left',
        'right',
      ]);

      if (!fromShop) {
        await checkKeyboard('first-name', '23168:227276', 'Continue');
      }
      FocusManager.instance.primaryFocus?.unfocus();
      await until(
        () => tester.view.viewInsets.bottom == 0,
        'name keyboard dismisses',
      );
      await tap(find.text('Continue'));
      await until(
        () => snapshot()?.step == IdentityVerificationStep.details,
        'name acknowledged',
      );
      if (!fromShop) {
        await checkKeyboard('document-number', '23168:227295', 'Submit');
      }
      FocusManager.instance.primaryFocus?.unfocus();
      await until(
        () => tester.view.viewInsets.bottom == 0,
        'details keyboard dismisses',
      );
      await tap(_key('account.identity.birth-date.visual'));
      await tap(find.text('Done'));
      await tap(find.text('Submit'));
      await until(
        () => find.text("You're verified").evaluate().length == 1,
        'backend provides verified result',
      );
      expect(snapshot()?.step, IdentityVerificationStep.verified);
      await tap(find.text('Done'));
      await until(
        () => router.state.uri.toString() == host,
        'returns to the same caller',
      );
      if (fromShop) {
        await until(
          () => _button('shop.physical.continue-redeem').evaluate().length == 1,
          'Shop eligibility readback',
        );
      } else {
        await until(
          () =>
              find.text('Identity verification').evaluate().length == 1 &&
              find.text('Verify now').evaluate().isEmpty,
          'Account eligibility readback',
        );
      }
      expect(container.read(sessionScopeProvider).userId, identity.id);
      debugPrint(
        'D332_ROUTED_ANDROID ${jsonEncode({
          'origin': origin,
          'freshServerVerified': true,
          'lens': 'Android Emulator system camera',
          'poses': ['centre', 'left', 'right'],
          'actorUnchanged': true,
          'keyboard': measures,
          if (verifyFocus && !fromShop) 'nativeFocusLossPreviewAndReview': true,
        })}',
      );
    });
  }
}
