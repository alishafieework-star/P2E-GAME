import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/app.dart';
import 'package:mygame_p2e/app/platform/dev_fake_stack.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/app/startup/startup_controller.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

class _Ready extends StartupController {
  @override
  StartupState build() => StartupState.ready;
}

Finder _button(String id) => find.byWidgetPredicate(
  (widget) => widget is AppButton && widget.elementId == id,
);
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Android manual address uses real HTTP, native keyboard and server readback',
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
      final transport = IoJsonTransport(cookies: MemorySessionCookieStore());
      addTearDown(transport.close);
      final login = await transport.send(
        uri: base.resolve('auth/phone/password'),
        method: JsonMethod.post,
        body: {'phone': '+989120001111', 'password': DevOtpApi.phonePassword},
      );
      expect(login.status, 200);
      final identity = await HttpDevSessionClient(transport, base).current();
      final gateway = HttpAccountMenuGateway(transport, base);
      final container = ProviderContainer(
        overrides: [
          startupControllerProvider.overrideWith(_Ready.new),
          accountMenuGatewayProvider.overrideWithValue(gateway),
          accountOperationsProvider.overrideWithValue(gateway),
        ],
      );
      addTearDown(container.dispose);
      container.read(sessionScopeProvider.notifier).advance(identity.id);
      container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedIn);
      final subscription = container.listen(appRouterProvider, (_, _) {});
      addTearDown(subscription.close);
      final router = subscription.read();
      router.go('/account/address-manual');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: router,
            theme: container.read(appDarkThemeProvider),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final field = find.descendant(
        of: find.byKey(const ValueKey('account.address.address.editor')),
        matching: find.byType(EditableText),
      );
      await tester.ensureVisible(field);
      await tester.tap(field);
      await tester.pumpAndSettle();
      expect(tester.widget<EditableText>(field).focusNode.hasFocus, isTrue);
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (View.of(tester.element(field)).viewInsets.bottom > 0) break;
      }
      await tester.pumpAndSettle();
      final view = View.of(tester.element(field));
      // Scaffold consumes the body MediaQuery inset after resizing its viewport.
      // Read the native FlutterView rather than mistaking that consumed zero for
      // an absent OS keyboard.
      final keyboard = view.viewInsets.bottom / view.devicePixelRatio;
      expect(keyboard, greaterThan(0));
      final screenHeight = view.physicalSize.height / view.devicePixelRatio;
      expect(
        tester.getBottomLeft(_button('account.address.save')).dy,
        lessThanOrEqualTo(screenHeight - keyboard),
      );
      debugPrint('Native address IME opened and Save remains above keyboard');
      for (final entry in {
        'address': 'Native address verification avenue',
        'plaque': '24',
        'unit': '7',
        'postal-code': '1234567890',
      }.entries) {
        final input = find.descendant(
          of: find.byKey(ValueKey('account.address.${entry.key}.editor')),
          matching: find.byType(EditableText),
        );
        await tester.ensureVisible(input);
        await tester.pumpAndSettle();
        await tester.enterText(input, entry.value);
        await tester.pumpAndSettle();
      }
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.tap(_button('account.address.save'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/addresses');
      expect(find.text('Native address verification avenue'), findsOneWidget);
      final rows = (await gateway.load())['addresses'] as List;
      expect(rows, hasLength(3));
      final saved = rows.singleWhere(
        (row) =>
            (row as Map)['address'] == 'Native address verification avenue',
      ) as Map;
      expect(saved['postalCode'], '1234567890');
      expect(saved['coordinate'], isNull);
      expect(saved['lastRequestId'], isNotEmpty);
      expect(saved['isDefault'], isTrue);
      expect(
        rows.where((row) => (row as Map)['isDefault'] == true),
        hasLength(1),
      );
      expect(tester.takeException(), isNull);
      debugPrint(
        'Native manual address Save and actual authenticated HTTP readback passed; no geocoding/provider result fabricated',
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
