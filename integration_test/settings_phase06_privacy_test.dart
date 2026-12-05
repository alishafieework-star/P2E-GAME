import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/settings_group.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

class _Ready extends StartupController {
  @override
  StartupState build() => StartupState.ready;
}

/// Real HTTP delegate with a deliberately lost response after the server commits.
class _LostResponse implements JsonHttpTransport {
  _LostResponse(this.delegate);
  final JsonHttpTransport delegate;
  bool loseNext = false;
  @override
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function())? attachAbort,
  }) async {
    final response = await delegate.send(
      uri: uri,
      method: method,
      headers: headers,
      body: body,
      timeout: timeout,
      attachAbort: attachAbort,
    );
    if (loseNext &&
        uri.path == '/v1/missions/account-actions' &&
        response.status == 200) {
      loseNext = false;
      return const JsonHttpResponse(status: 503, body: '{}');
    }
    return response;
  }
}

Finder _row(String id) =>
    find.byWidgetPredicate((w) => w is SettingsRow && w.elementId == id);
Finder _button(String id) =>
    find.byWidgetPredicate((w) => w is AppButton && w.elementId == id);
Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.hitTestable().evaluate().isEmpty) {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _capture(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('privacy.native.capture')),
  );
  final image = await boundary.toImage(pixelRatio: 1);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final binding = IntegrationTestWidgetsFlutterBinding.instance;
    final report = binding.reportData ??= <String, dynamic>{};
    final captures =
        report.putIfAbsent('privacyCaptures', () => <String, dynamic>{}) as Map;
    captures[name] = {
      'png': base64Encode(
        data!.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      ),
      'width': image.width,
      'height': image.height,
      'dpr': 1,
      'scope': 'Android app surface; no native status/home raster; source acceptance pending',
    };
  } finally {
    image.dispose();
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Android Privacy uses authenticated HTTP, source Sheet, cancel, lost-response Retry and account isolation',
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
      Future<IoJsonTransport> login(String phone) async {
        final io = IoJsonTransport(cookies: MemorySessionCookieStore());
        addTearDown(io.close);
        final response = await io.send(
          uri: base.resolve('auth/phone/password'),
          method: JsonMethod.post,
          body: {'phone': phone, 'password': DevOtpApi.phonePassword},
        );
        expect(response.status, 200);
        return io;
      }

      final active = await login('+989120001111'),
          other = await login('+989120002222');
      final transport = _LostResponse(active),
          otherGateway = HttpAccountMenuGateway(other, base);
      final identity = await HttpDevSessionClient(active, base).current();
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
      router.go('/account/settings');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: RepaintBoundary(
            key: const ValueKey('privacy.native.capture'),
            child: MaterialApp.router(
              routerConfig: router,
              theme: container.read(appDarkThemeProvider),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final s = AppLocalizations.of(
        tester.element(find.byType(PageScaffold).first),
      );
      final scope = container.read(sessionScopeProvider);
      final entry = find.text(s.accountProfilePrivacyV2);
      for (var i = 0; i < 8 && entry.hitTestable().evaluate().isEmpty; i++) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -350));
        await tester.pumpAndSettle();
      }
      await _tap(tester, entry);
      expect(router.state.uri.path, '/account/privacy');
      final points = _row('account.privacy.points');
      expect(tester.widget<SettingsRow>(points).value, s.accountPrivacyFriends);
      await _capture(tester, 'phase06-privacy-native-viewport');
      await _tap(tester, points);
      await _capture(tester, 'phase06-privacy-native-points');
      await _tap(tester, _row('account.privacy.audience.nobody'));
      await _tap(tester, _button('account.privacy.audience.cancel'));
      expect(tester.widget<SettingsRow>(points).value, s.accountPrivacyFriends);
      expect(
        ((await gateway.load())['profilePrivacy'] as Map)['points'],
        'friends',
      );
      await _tap(tester, points);
      await _tap(tester, _row('account.privacy.audience.nobody'));
      // Physical system Back must discard the draft just like Cancel.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(tester.widget<SettingsRow>(points).value, s.accountPrivacyFriends);
      await _tap(tester, points);
      await _tap(tester, _row('account.privacy.audience.nobody'));
      transport.loseNext = true;
      await _tap(tester, _button('account.privacy.audience.save'));
      expect(
        tester
            .widget<AppButton>(_button('account.privacy.audience.save'))
            .label,
        s.accountDetailRetry,
      );
      expect(
        ((await gateway.load())['profilePrivacy'] as Map)['points'],
        'nobody',
      );
      await _tap(tester, _button('account.privacy.audience.save'));
      expect(tester.widget<SettingsRow>(points).value, s.accountPrivacyNobody);
      final realName = find.byKey(
        const ValueKey('account.privacy.real-name.switch.track'),
      );
      await _tap(tester, realName);
      final confirmed = (await gateway.load())['profilePrivacy'] as Map;
      expect(confirmed['points'], 'nobody');
      expect(confirmed['realName'], true);
      final isolated = (await otherGateway.load())['profilePrivacy'] as Map;
      expect(isolated['points'], 'friends');
      expect(isolated['realName'], false);
      await _tap(
        tester,
        find.byKey(const ValueKey('account.privacy.app-bar.back')),
      );
      expect(router.state.uri.path, '/account/settings');
      expect(container.read(sessionScopeProvider), scope);
      expect(container.read(sessionControllerProvider), SessionStatus.signedIn);
      await tester.pumpWidget(const SizedBox.shrink());
      debugPrint(
        'Native Privacy: real authenticated HTTP, Cancel/system Back, lost committed response Retry, toggle readback, caller/session and second-account isolation passed.',
      );
    },
  );
}
