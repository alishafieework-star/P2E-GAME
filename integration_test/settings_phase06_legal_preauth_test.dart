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
import 'package:mygame_p2e/app/auth_bindings.dart';
import 'package:mygame_p2e/app/config/app_config.dart';
import 'package:mygame_p2e/app/platform/dev_fake_stack.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/app/platform/transports.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/app/startup/startup_controller.dart';
import 'package:mygame_p2e/features/auth/auth.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:path_provider/path_provider.dart';

class _Entry extends StartupController {
  @override
  StartupState build() => StartupState.entry;
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Android pre-auth Legal links retain guest draft and caller', (
    tester,
  ) async {
    const runId = String.fromEnvironment('SETTINGS_LEGAL_PREAUTH_RUN');
    expect(RegExp(r'^[a-f0-9]{32}$').hasMatch(runId), isTrue);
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
    final cookies = MemorySessionCookieStore();
    final transport = IoJsonTransport(cookies: cookies);
    addTearDown(transport.close);
    final container = ProviderContainer(
      overrides: [
        ...authBindings(
          AppConfig(
            environment: AppEnvironment.dev,
            backendMode: BackendMode.fake,
            fakeApiBase: 'http://127.0.0.1:${server.port}/',
            fakeMediaBase: 'http://127.0.0.1:8788',
          ),
        ).where((override) => override.origin != sessionCookieStoreProvider),
        sessionCookieStoreProvider.overrideWithValue(cookies),
        jsonHttpTransportProvider.overrideWithValue(transport),
        startupControllerProvider.overrideWith(_Entry.new),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));
    final originalScope = container.read(sessionScopeProvider);
    expect(originalScope.userId, isNull);
    expect(container.read(sessionControllerProvider), SessionStatus.signedOut);
    final sub = container.listen(appRouterProvider, (_, _) {});
    addTearDown(sub.close);
    final router = sub.read();
    router.go('/entry');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: RepaintBoundary(
          key: const ValueKey('legal.preauth.capture'),
          child: MaterialApp.router(
            routerConfig: router,
            theme: container.read(appDarkThemeProvider),
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      ),
    );
    Future<void> until(bool Function() condition) async {
      final deadline = DateTime.now().add(const Duration(seconds: 30));
      while (!condition() && DateTime.now().isBefore(deadline)) {
        await tester.pump(const Duration(milliseconds: 100));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
      }
      expect(condition(), isTrue);
    }

    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await until(
      () => container.read(authEntryControllerProvider).welcomeOffer != null,
    );
    await tester.pumpAndSettle();
    final entryState = tester.state(find.byType(AuthEntryScreen));
    final strings = AppLocalizations.of(
      tester.element(find.byType(AuthEntryScreen)),
    );
    final editor = find.byType(EditableText);
    const draft = 'settings-preauth@example.invalid';
    // Default AppTextField shows source hint chrome until the real field tap
    // activates its editor. Do not try to type into an unbuilt EditableText.
    await tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is AppTextField &&
            widget.elementId == 'auth.entry.identifier',
      ),
    );
    await until(() => editor.evaluate().isNotEmpty);
    await tester.enterText(editor, draft);
    FocusManager.instance.primaryFocus?.unfocus();
    await until(() => tester.view.viewInsets.bottom == 0);
    await tester.pumpAndSettle();
    final inputState = tester.state<EditableTextState>(editor);
    final authState = container.read(authEntryControllerProvider);
    expect(authState.raw, draft);
    expect(authState.submission, AuthSubmission.idle);
    expect(authState.destination, isNull);
    final captures = <String, dynamic>{};
    Future<void> capture(String name, String source) async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const ValueKey('legal.preauth.capture')),
      );
      final image = await boundary.toImage(pixelRatio: 1);
      try {
        final png = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        captures[name] = {
          'png': base64Encode(
            png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
          ),
          'runId': runId,
          'source': source,
          'width': image.width,
          'height': image.height,
          'scope': 'Actual Android guest caller; not source visual acceptance',
        };
      } finally {
        image.dispose();
      }
    }

    for (final (doc, label, source) in [
      ('terms', strings.authTerms, '23168:226457'),
      ('privacy', strings.authPrivacy, '23168:226739'),
    ]) {
      await tap(find.text(label).first);
      expect(router.state.uri.path, '/legal/$doc');
      expect(find.byKey(ValueKey('legal.toc.$doc.0')), findsOneWidget);
      await capture(doc, source);
      // Source contents navigation must work for the anonymous caller too.
      await tap(find.byKey(ValueKey('legal.toc.$doc.3')));
      expect(
        find.byKey(ValueKey('legal.section.$doc.3')).hitTestable(),
        findsOneWidget,
      );
      if (doc == 'terms') {
        await tap(find.byKey(const ValueKey('legal.back-bar.back.hit')));
      } else {
        // D-310: the host observes the actual app Activity before native Back.
        debugPrint('LEGAL_PREAUTH_NATIVE_BACK_$runId');
        await until(() => router.state.uri.path == '/entry');
        await tester.pumpAndSettle();
      }
      expect(router.state.uri.path, '/entry');
      expect(tester.state(find.byType(AuthEntryScreen)), same(entryState));
      expect(tester.state<EditableTextState>(editor), same(inputState));
      expect(tester.widget<EditableText>(editor).controller.text, draft);
      expect(container.read(authEntryControllerProvider), same(authState));
      expect(container.read(sessionScopeProvider), originalScope);
      expect(
        container.read(sessionControllerProvider),
        SessionStatus.signedOut,
      );
      expect(await cookies.readAll(), isEmpty);
      expect(container.read(authFlowProvider), isNull);
    }
    await capture('caller-return', 'existing Auth Entry caller');
    expect(tester.takeException(), isNull);
    binding.reportData = {
      'preauthRunId': runId,
      'preauthCaptures': captures,
      'preauthChecks': {
        'actualAuthLinksUsed': true,
        'initialDocumentsVerified': true,
        'contentsNavigationVerified': true,
        'termsSourceBackVerified': true,
        'privacyNativeBackVerified': true,
        'sameCallerAndEditorRetained': true,
        'draftAndAuthStateUnchanged': true,
        'guestScopeUnchanged': true,
        'noSessionCookiesCreated': true,
        'authenticationSubmitted': false,
      },
    };
    // Export only this test's three images. The host reads these exact paths
    // with run-as and removes only this nonce-owned directory after readback.
    final directory = Directory(
      '${(await getTemporaryDirectory()).path}/settings-legal-preauth-$runId',
    );
    expect(await directory.exists(), isFalse);
    await directory.create();
    final exported = <String, dynamic>{};
    for (final entry in captures.entries) {
      final metadata = Map<String, dynamic>.from(entry.value as Map);
      final bytes = base64Decode(metadata.remove('png') as String);
      await File('${directory.path}/${entry.key}.png').writeAsBytes(bytes);
      exported[entry.key] = metadata;
    }
    debugPrint(
      'LEGAL_PREAUTH_RESULT_$runId:${jsonEncode({'runId': runId, 'checks': binding.reportData!['preauthChecks'], 'captureDirectory': directory.path, 'captures': exported})}',
    );
    debugPrint('LEGAL_PREAUTH_CALLER_DRAFT_GUEST_CONFIRMED_$runId');
  }, timeout: const Timeout(Duration(minutes: 2)));
}
