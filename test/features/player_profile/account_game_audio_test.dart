import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_game_audio.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_sound_body.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/settings_group.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/preferences/device_game_audio.dart';
import 'package:mygame_p2e/shared/preferences/device_audio_preferences.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

class _Store implements GameAudioStore {
  GameAudioOverrides value = const {};
  bool fail = false;
  @override
  Future<GameAudioOverrides> read() async => value;
  @override
  Future<void> write(GameAudioOverrides next) async {
    if (fail) {
      fail = false;
      throw StateError('Disk write failed');
    }
    value = next;
  }
}

void main() {
  Finder button(String id) =>
      find.byWidgetPredicate((w) => w is AppButton && w.elementId == id);
  Finder game() => find.byWidgetPredicate(
    (w) => w is SettingsRow && w.elementId == 'account.sound.games.game-0',
  );
  testWidgets(
    'per-game roster distinguishes loading, Retry, empty and unavailable',
    (tester) async {
      final pending = Completer<List<AudioGameChoice>?>();
      var calls = 0;
      final host = ProviderContainer(
        overrides: [
          accountAudioGamesProvider.overrideWith((ref, lang) {
            calls++;
            return calls == 1
                ? pending.future
                : Future.value(calls == 2 ? [] : null);
          }),
        ],
      );
      addTearDown(host.dispose);
      host.read(sessionScopeProvider.notifier).advance('roster-test');
      host
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedIn);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: host,
          child: MaterialApp(
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: UiIdentityScope(
                routeName: 'audio.roster.fixture',
                child: SingleChildScrollView(child: AccountGameAudioSheet()),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      pending.completeError(StateError('Catalog offline'));
      await tester.pumpAndSettle();
      expect(button('account.sound.games.retry'), findsOneWidget);
      await tester.tap(button('account.sound.games.retry'));
      await tester.pumpAndSettle();
      expect(
        find.text('No supported HTML5 games are available.'),
        findsOneWidget,
      );
      host.invalidate(accountAudioGamesProvider('en'));
      await tester.pumpAndSettle();
      expect(
        find.text('Game sound settings are unavailable right now.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
  for (final rtl in [false, true]) {
    testWidgets(
      'per-game editor Cancel Retry Save reset and2x layout rtl=$rtl',
      (tester) async {
        tester.view.physicalSize = Size(rtl ? 320 : 402, 874);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final store = _Store();
        final host = ProviderContainer(
          overrides: [
            deviceGameAudioStoreProvider.overrideWithValue(store),
            accountAudioGamesProvider.overrideWith(
              (ref, lang) async => [(id: 'server-game', name: 'Server game')],
            ),
          ],
        );
        addTearDown(host.dispose);
        host.read(sessionScopeProvider.notifier).advance('test-account');
        host
            .read(sessionControllerProvider.notifier)
            .update(SessionStatus.signedIn);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: host,
            child: MaterialApp(
              builder: (context, child) => RepaintBoundary(
                key: const ValueKey('capture'),
                child: MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(rtl ? 2 : 1)),
                  child: child!,
                ),
              ),
              locale: Locale(rtl ? 'fa' : 'en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: AppThemeFactory.build(
                brightness: Brightness.dark,
                skin: productSkin,
              ),
              home: Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(rtl ? 2 : 1)),
                  child: UiIdentityScope(
                    routeName: 'audio.games.fixture',
                    child: RepaintBoundary(
                      key: const ValueKey('home.capture'),
                      child: Scaffold(
                        body: const SingleChildScrollView(
                          child: AccountSoundBody(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        Future<void> tap(Finder f) async {
          await tester.ensureVisible(f);
          await tester.pumpAndSettle();
          await tester.tap(f);
          await tester.pumpAndSettle();
        }

        await tester.pumpAndSettle();
        await tap(
          find.byWidgetPredicate(
            (w) => w is SettingsRow && w.elementId == 'account.sound.overrides',
          ),
        );
        await tap(game());
        final slider = find.byKey(
          const ValueKey('account.sound.games.volume.master.slider'),
        );
        Future<void> level(int value) async {
          tester.widget<Slider>(slider).onChangeEnd!(value.toDouble());
          await tester.pumpAndSettle();
        }

        await level(25);
        await tap(button('account.sound.games.cancel'));
        expect(store.value, isEmpty);
        await tap(game());
        await level(50);
        store.fail = true;
        await tap(button('account.sound.games.save'));
        expect(store.value, isEmpty);
        expect(
          tester.widget<AppButton>(button('account.sound.games.save')).label,
          AppLocalizations.of(tester.element(slider)).accountDetailRetry,
        );
        await tap(button('account.sound.games.save'));
        expect(store.value['server-game']![AudioVolume.master], 50);
        await tap(game());
        if (!rtl) {
          await captureProductEvidence(
            tester,
            find.byKey(const ValueKey('capture')),
            'phase04-per-game-editor',
            configuration: {
              'status': 'provisional AppSheet reuse; no editor Figma frame',
              'sourceEntry': '23168:227896',
              'locale': 'en',
              'theme': 'Dark',
              'scale': 1,
            },
          );
        }
        store.fail = true;
        await tap(button('account.sound.games.global'));
        expect(store.value, isNotEmpty);
        await tap(button('account.sound.games.save'));
        expect(store.value, isEmpty);
        await tap(game());
        await level(20);
        host.read(sessionScopeProvider.notifier).advance('replacement');
        await tester.pumpAndSettle();
        expect(button('account.sound.games.save'), findsNothing);
        expect(store.value, isEmpty);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
