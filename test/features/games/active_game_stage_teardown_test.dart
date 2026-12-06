import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/games/src/stage/active_game_sessions.dart';
import 'package:mygame_p2e/features/games/src/stage/game_bridge_controller.dart';
import 'package:mygame_p2e/features/games/src/stage/html5_game_stage.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/platform/responsible_break.dart';

// Native WebView boundary only; the mounted Stage, Navigator, bridge and
// account-change registry below are the product implementations.
final class _WebPlatform extends InAppWebViewPlatform {
  @override
  PlatformInAppWebViewWidget createPlatformInAppWebViewWidget(
    PlatformInAppWebViewWidgetCreationParams params,
  ) => _WebWidget(params);
}

final class _WebWidget extends PlatformInAppWebViewWidget {
  _WebWidget(super.params) : super.implementation();
  @override
  Widget build(BuildContext context) => const SizedBox.expand();
  @override
  T controllerFromPlatform<T>(PlatformInAppWebViewController controller) =>
      params.controllerFromPlatform!(controller) as T;
  @override
  void dispose() {}
}

final class _WebController extends PlatformInAppWebViewController {
  _WebController()
    : super.implementation(
        const PlatformInAppWebViewControllerCreationParams(id: 'stage-test'),
      );
  final handlers = <String, JavaScriptHandlerCallback>{};
  final stopping = Completer<void>();
  final stopped = Completer<void>();
  @override
  void addJavaScriptHandler({
    required String handlerName,
    required JavaScriptHandlerCallback callback,
  }) => handlers[handlerName] = callback;
  @override
  Future<void> stopLoading() {
    stopping.complete();
    return stopped.future;
  }
}

void main() {
  for (final (startBreak, failStop) in [
    (false, false),
    (false, true),
    (true, false),
    (true, true),
  ]) {
    testWidgets('mounted Stage rejects late events '
        '(confirmed break: $startBreak, native stop fails: $failStop)', (
      tester,
    ) async {
      final previousPlatform = InAppWebViewPlatform.instance;
      InAppWebViewPlatform.instance = _WebPlatform();
      if (previousPlatform != null) {
        addTearDown(() => InAppWebViewPlatform.instance = previousPlatform);
      }
      final container = ProviderContainer();
      addTearDown(container.dispose);
      // Keep state observable after the Stage route disappears.
      final subscription = container.listen(gameBridgeProvider, (_, _) {});
      addTearDown(subscription.close);
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            navigatorKey: navigator,
            theme: ThemeData.dark(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: SizedBox.expand()),
          ),
        ),
      );
      unawaited(
        navigator.currentState!.push<void>(
          MaterialPageRoute<void>(
            builder: (_) => Html5GameStage(
              gameId: 'stage-test',
              url: Uri.parse('https://games.example.test/stage'),
              gameName: 'Test game',
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final params = tester
          .widget<InAppWebView>(find.byType(InAppWebView))
          .platform
          .params;
      final native = _WebController();
      final controller = InAppWebViewController.fromPlatform(platform: native);
      params.onWebViewCreated!(controller);
      native.handlers['onScore']!([42]);
      native.handlers['onReward']!([7]);
      expect(container.read(gameBridgeProvider).score, 42);
      expect(container.read(gameBridgeProvider).rewardPoints, 7);

      Future<void>? outcome;
      if (startBreak) {
        container
            .read(responsibleBreakStartedProvider.notifier)
            .publish(DateTime.utc(2026, 12, 5, 15));
      } else {
        final ending = container.read(activeGameSessionsProvider).endAll();
        outcome = failStop ? expectLater(ending, throwsStateError) : ending;
      }
      await tester.pump();
      expect(native.stopping.isCompleted, isTrue);
      expect(find.byType(Html5GameStage), findsOneWidget);
      expect(container.read(gameBridgeProvider).score, 0);
      // Old native callbacks may already be queued when stopLoading begins.
      native.handlers['onGameReady']!([]);
      native.handlers['onScore']!([999]);
      native.handlers['onReward']!([999]);
      native.handlers['onGameOver']!([]);
      params.onLoadStop!(controller, null);
      expect(container.read(gameBridgeProvider).isReady, isFalse);
      expect(container.read(gameBridgeProvider).isGameOver, isFalse);
      expect(container.read(gameBridgeProvider).score, 0);
      expect(container.read(gameBridgeProvider).rewardPoints, 0);
      if (failStop) {
        native.stopped.completeError(StateError('Native stop failed'));
      } else {
        native.stopped.complete();
      }
      await tester.pump();
      await outcome;
      await tester.pump();
      expect(find.byType(Html5GameStage), findsNothing);
      expect(navigator.currentState!.canPop(), isFalse);
      native.handlers['onScore']!([888]);
      expect(container.read(gameBridgeProvider).score, 0);
      await container.read(activeGameSessionsProvider).endAll();
      expect(tester.takeException(), isNull);
    });
  }
}
