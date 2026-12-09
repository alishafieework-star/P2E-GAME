import 'dart:convert';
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
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/address_input_field.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_bio_field.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

import '../test/support/raster_map_fixture.dart';

class _Ready extends StartupController {
  @override
  StartupState build() => StartupState.ready;
}

Finder _button(String id) =>
    find.byWidgetPredicate((w) => w is AppButton && w.elementId == id);
Finder _field(String id) => find.descendant(
  of: find.byKey(ValueKey('account.address.$id.editor')),
  matching: find.byType(EditableText),
);

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Android address Details and Manual use actual keyboard insets and confirmed HTTP Save',
    (tester) async {
      DevOtpApi.debugReset();
      DevMissionsApi.debugReset();
      final server = await bindDevApiServer(
        port: 0,
        mediaBase: 'http://127.0.0.1:8788',
        loadAsset: (key) async {
          try {
            return await rootBundle.load(key);
          } catch (_) {
            return null;
          }
        },
      );
      addTearDown(() => server.close(force: true));
      final base = Uri.parse('http://127.0.0.1:${server.port}/');
      final io = IoJsonTransport(cookies: MemorySessionCookieStore());
      addTearDown(io.close);
      expect(
        (await io.send(
          uri: base.resolve('auth/phone/password'),
          method: JsonMethod.post,
          body: {'phone': '+989120001111', 'password': DevOtpApi.phonePassword},
        )).status,
        200,
      );
      final identity = await HttpDevSessionClient(io, base).current();
      final fixture = FixtureRasterMapSource();
      addTearDown(fixture.dispose);
      DevAddressRasterFixture.install(
        identity.id,
        fixture.configuration,
        'Diagnostic keyboard grid - no provider data',
        fixture.loadTile,
      );
      final container = ProviderContainer(
        overrides: [
          ...homeBindings(
            AppConfig(
              environment: AppEnvironment.dev,
              backendMode: BackendMode.fake,
              fakeApiBase: base.toString(),
              fakeMediaBase: 'http://127.0.0.1:8788',
            ),
          ),
          jsonHttpTransportProvider.overrideWithValue(io),
          startupControllerProvider.overrideWith(_Ready.new),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));
      container.read(sessionScopeProvider.notifier).advance(identity.id);
      container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedIn);
      final scope = container.read(sessionScopeProvider);
      final sub = container.listen(appRouterProvider, (_, _) {});
      addTearDown(sub.close);
      final router = sub.read();
      router.go('/account/addresses');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: RepaintBoundary(
            key: const ValueKey('address.keyboard.capture'),
            child: MaterialApp.router(
              routerConfig: router,
              theme: container.read(appDarkThemeProvider),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        ),
      );
      Future<void> until(bool Function() done) async {
        for (var i = 0; i < 150 && !done(); i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(done(), isTrue);
      }

      Future<void> tap(Finder target) async {
        if (target.hitTestable().evaluate().isEmpty) {
          await tester.ensureVisible(target);
        }
        await tester.tap(target);
        await tester.pumpAndSettle(
          const Duration(milliseconds: 100),
          EnginePhase.sendSemanticsUpdate,
          const Duration(seconds: 20),
        );
      }

      double keyboardInset() =>
          tester.view.viewInsets.bottom / tester.view.devicePixelRatio;
      Finder plate(Type fieldType, Finder editor) => find.descendant(
        of: find.ancestor(of: editor, matching: find.byType(fieldType)),
        matching: find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).border != null,
        ),
      );
      Future<void> capture(String kind, String source) async {
        // Platform IME replies can arrive after pumpAndSettle sees an idle
        // Flutter frame. Require stable actual metrics before measuring, and
        // freeze that same sample in the PNG metadata across async encoding.
        var previousInset = -1.0;
        var previousSize = Size.zero;
        var stable = 0;
        for (var i = 0; i < 30 && stable < 5; i++) {
          await tester.pump(const Duration(milliseconds: 100));
          final inset = keyboardInset();
          final size = tester.view.physicalSize / tester.view.devicePixelRatio;
          stable = inset > 100 && inset == previousInset && size == previousSize
              ? stable + 1
              : 0;
          previousInset = inset;
          previousSize = size;
        }
        expect(stable, greaterThanOrEqualTo(5));
        final measuredInset = keyboardInset();
        final measuredSize =
            tester.view.physicalSize / tester.view.devicePixelRatio;
        expect(
          measuredInset,
          greaterThan(100),
          reason: 'Actual OS IME must be open; no synthetic viewInsets',
        );
        final save = tester.getRect(_button('account.address.save'));
        final availableBottom = measuredSize.height - measuredInset;
        final editor = _field(
          kind.endsWith('-postal') ? 'postal-code' : 'address',
        );
        final inputPlate = tester.getRect(plate(AddressInputField, editor));
        expect(tester.widget<EditableText>(editor).focusNode.hasFocus, isTrue);
        expect(inputPlate.bottom, lessThanOrEqualTo(availableBottom));
        expect(save.bottom, lessThanOrEqualTo(availableBottom));
        expect(save.height, greaterThan(0));
        expect(_button('account.address.save').hitTestable(), findsOneWidget);
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('address.keyboard.capture')),
        );
        final image = await boundary.toImage(pixelRatio: 1);
        try {
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          final report = binding.reportData ??= <String, dynamic>{};
          final captures = report.putIfAbsent(
            'addressKeyboardCaptures',
            () => <String, dynamic>{},
          ) as Map;
          captures['phase07-$kind-native-keyboard'] = {
            'png': base64Encode(
              data!.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
            ),
            'width': image.width,
            'height': image.height,
            'pixelRatio': 1,
            'sourceNode': source,
            'actualKeyboardInset': measuredInset,
            'inputPlateBottom': inputPlate.bottom,
            'viewWidth': measuredSize.width,
            'viewHeight': measuredSize.height,
            'saveTop': save.top,
            'saveBottom': save.bottom,
            'keyboardTop': availableBottom,
            'scope': 'Actual Android app surface and IME metrics; OS keyboard pixels excluded; no iOS or source acceptance claim',
          };
        } finally {
          image.dispose();
        }
      }

      await until(() => container.read(addressMapRendererProvider) != null);
      final gateway = HttpAccountMenuGateway(io, base);
      final before = AccountAddress.readList(
        (await gateway.load())['addresses'],
      );
      await tap(_button('account.addresses.add'));
      await until(
        () =>
            _button('account.address-map.confirm').evaluate().isNotEmpty &&
            tester
                    .widget<AppButton>(_button('account.address-map.confirm'))
                    .onPressed !=
                null,
      );
      await tap(_button('account.address-map.confirm'));
      await until(() => _field('address').evaluate().isNotEmpty);
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 20),
      );
      // Tapping the real editable opens the installed OS IME. Input below uses
      // Flutter's standard integration text helper; insets are never assigned.
      await tap(_field('address'));
      await until(() => keyboardInset() > 100);
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 20),
      );
      await capture('details', '23168:227413');
      await tap(_field('postal-code'));
      await until(
        () => tester
            .widget<EditableText>(_field('postal-code'))
            .focusNode
            .hasFocus,
      );
      expect(_field('postal-code').hitTestable(), findsOneWidget);
      await capture('details-postal', '23168:227413');
      await tap(_button('account.address.save'));
      await until(() => router.state.uri.path == '/account/addresses');
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 20),
      );
      final detailsRows = AccountAddress.readList(
        (await gateway.load())['addresses'],
      );
      final detailSaved = detailsRows
          .where((row) => before.every((old) => old.id != row.id))
          .single;
      expect(detailSaved.selectionId, isNotNull);
      debugPrint(
        'ADDRESS_KEYBOARD_NATIVE_DETAILS_POSTAL_REACHABLE_SAVE_ABOVE_REAL_IME_HTTP_CONFIRMED',
      );
      // Re-enter through the actual source Add/Map/Manual controls after the
      // prior Save/readback settles; never tap a temporarily inactive Add.
      await until(
        () =>
            tester
                .widget<AppButton>(_button('account.addresses.add'))
                .onPressed !=
            null,
      );
      await tap(_button('account.addresses.add'));
      await until(
        () => _button('account.address-map.manual').evaluate().isNotEmpty,
      );
      await tap(_button('account.address-map.manual'));
      await until(() => _field('address').evaluate().isNotEmpty);
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 20),
      );
      await tap(_field('address'));
      await until(() => keyboardInset() > 100);
      await capture('manual', '23168:227447');
      for (final (id, value) in [
        ('address', 'Native keyboard avenue'),
        ('plaque', '12'),
        ('unit', '3'),
        ('postal-code', '12345-67890'),
      ]) {
        await tester.ensureVisible(_field(id));
        await tester.enterText(_field(id), value);
        await tester.pumpAndSettle(
          const Duration(milliseconds: 100),
          EnginePhase.sendSemanticsUpdate,
          const Duration(seconds: 20),
        );
        expect(tester.widget<EditableText>(_field(id)).controller.text, value);
        expect(_field(id).hitTestable(), findsOneWidget);
      }
      await capture('manual-postal', '23168:227447');
      await tap(_button('account.address.save'));
      await until(() => router.state.uri.path == '/account/addresses');
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 20),
      );
      final manualSaved = AccountAddress.readList(
        (await gateway.load())['addresses'],
      ).singleWhere((row) => row.address == 'Native keyboard avenue');
      expect(manualSaved.postalCode, '1234567890');
      expect(manualSaved.coordinate, isNull);
      expect(manualSaved.selectionId, isNull);
      expect(container.read(sessionScopeProvider), scope);
      expect(container.read(sessionControllerProvider), SessionStatus.signedIn);
      expect((await HttpDevSessionClient(io, base).current()).id, identity.id);
      expect(tester.takeException(), isNull);
      debugPrint(
        'ADDRESS_KEYBOARD_NATIVE_MANUAL_ALL_FIELDS_SAVE_ABOVE_REAL_IME_HTTP_CALLER_SESSION_CONFIRMED',
      );

      // Exercise the owner-reported case on the same real router and OS IME.
      await until(() => keyboardInset() == 0);
      router.go('/account/edit');
      final bio = find.byType(ProfileBioField);
      await until(() => bio.evaluate().isNotEmpty);
      await tester.pumpAndSettle();
      final bioEditor = find.descendant(
        of: bio,
        matching: find.byType(EditableText),
      );
      await tester.ensureVisible(bioEditor);
      await tester.pumpAndSettle();
      expect(bioEditor.hitTestable(), findsOneWidget);
      await tap(bioEditor);
      await until(() => keyboardInset() > 100);
      await tester.pumpAndSettle();
      final bioPlate = tester.getRect(plate(ProfileBioField, bioEditor));
      final keyboardTop =
          tester.view.physicalSize.height / tester.view.devicePixelRatio -
          keyboardInset();
      expect(bioPlate.bottom, lessThanOrEqualTo(keyboardTop));
      expect(tester.widget<EditableText>(bioEditor).focusNode.hasFocus, isTrue);
      await tester.enterText(bioEditor, 'Keyboard visibility check');
      expect(
        tester.widget<EditableText>(bioEditor).controller.text,
        'Keyboard visibility check',
      );
      debugPrint(
        'PROFILE_BIO_FULL_PLATE_ABOVE_NATIVE_IME bottom=${bioPlate.bottom} imeTop=$keyboardTop',
      );
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
