import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/features/auth/auth.dart';
import 'package:mygame_p2e/features/auth/src/presentation/entry/widgets/auth_entry_widgets.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/preferences/device_preferences.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/auth_harness.dart';
import '../../support/persian_auth_home_capture.dart';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('both narrow Legal links work independently in $locale', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      await pumpAuth(tester, locale: locale, width: 320, scale: 2);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AuthEntryScreen)),
      );
      final router = container.read(appRouterProvider);
      final strings = lookupAppLocalizations(Locale(locale));
      for (final (label, path) in [
        (strings.authTerms, '/legal/terms'),
        (strings.authPrivacy, '/legal/privacy'),
      ]) {
        final link = find.text(label).first;
        await tester.ensureVisible(link);
        await tester.tap(link);
        await tester.pumpAndSettle();
        expect(router.state.uri.path, path);
        router.pop();
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '/entry');
        expect(tester.takeException(), isNull);
      }
    });
    for (final (step, title) in [
      (AuthStep.username, (AppLocalizations s) => s.authUsernameTitle),
      (AuthStep.avatar, (AppLocalizations s) => s.authAvatarTitle),
      (AuthStep.notifications, (AppLocalizations s) => s.authNotifyTitle),
      (AuthStep.allSet, (AppLocalizations s) => s.authAllSetTitle),
      (AuthStep.welcomeBack, (AppLocalizations s) => s.authWelcomeTitle),
    ]) {
      testWidgets('${step.name} shows its localized heading in $locale', (
        tester,
      ) async {
        addTearDown(tester.view.reset);
        await pumpAuth(tester, locale: locale, width: 320, scale: 2);
        final container = ProviderScope.containerOf(
          tester.element(find.byType(AuthEntryScreen)),
        );
        container
            .read(authFlowProvider.notifier)
            .accept(AccountJourney(step, username: 'Nova512'));
        container.read(appRouterProvider).go(authStepPath(step));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        final strings = lookupAppLocalizations(Locale(locale));
        expect(find.text(title(strings)), findsOneWidget);
        expect(tester.takeException(), isNull);
        await capturePersianAuthHome(
          tester,
          '${step.name}-$locale-dark-320-2x',
        );
        if (step == AuthStep.allSet || step == AuthStep.welcomeBack) {
          final label = step == AuthStep.allSet
              ? strings.authStartPlaying
              : strings.authLetsPlay;
          final action = find.widgetWithText(AppButton, label);
          await tester.ensureVisible(action);
          await tester.tap(action);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 600));
          expect(container.read(appRouterProvider).state.uri.path, '/home');
          expect(tester.takeException(), isNull);
        }
      });
    }
  }
  for (final locale in ['en', 'fa']) {
    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 2.0]) {
        for (final width in [320.0, 402.0, 744.0, 1024.0]) {
          for (final state in ['idle', 'focused', 'phone', 'email']) {
            for (final keyboard in [false, true]) {
              testWidgets(
                '$locale $brightness scale$scale width$width $state keyboard$keyboard',
                (tester) async {
                  addTearDown(tester.view.reset);
                  await pumpAuth(
                    tester,
                    width: width,
                    locale: locale,
                    brightness: brightness,
                    scale: scale,
                    keyboard: keyboard,
                    focused: state != 'idle',
                    raw: switch (state) {
                      'phone' => '۰۹۱۲۳۴۵۶۷۸۹',
                      'email' => 'User12@EXAMPLE.COM',
                      _ => '',
                    },
                  );
                  expect(tester.takeException(), isNull);
                  if (width == 402 &&
                      scale == 1 &&
                      state == 'idle' &&
                      !keyboard &&
                      brightness == Brightness.dark) {
                    await capturePersianAuthHome(
                      tester,
                      'login-$locale-dark-402-1x',
                    );
                  }
                  final field = tester.widget<AppTextField>(
                    find.byType(AppTextField),
                  );
                  expect(field.options.textDirection, TextDirection.ltr);
                  // R7: typed identifiers are LTR; the empty Persian hint
                  // sits at the reading start (right).
                  expect(
                    field.options.textAlign,
                    locale == 'fa' && field.options.controller!.text.isEmpty
                        ? TextAlign.right
                        : TextAlign.left,
                  );
                  expect(field.options.autocorrect, false);
                  expect(field.options.enableSuggestions, false);
                  expect(field.options.identifierPrivacy, true);
                  expect(
                    find.byType(HeroBanner),
                    keyboard ? findsNothing : findsOneWidget,
                  );
                  expect(
                    find.byWidgetPredicate(
                      (w) =>
                          w is ElementIdentity &&
                          w.elementId == 'auth.entry.reward',
                    ),
                    findsOneWidget,
                  );
                  for (final element in find.byType(RichText).evaluate()) {
                    final render = element.renderObject;
                    if (render is RenderParagraph) {
                      expect(render.didExceedMaxLines, false);
                    }
                  }
                  await tester.pumpWidget(const SizedBox.shrink());
                  await tester.pumpAndSettle();
                },
              );
            }
          }
        }
      }
    }
  }
  testWidgets(
    'submit routes through flow provider and Back preserves input/remember',
    (tester) async {
      addTearDown(tester.view.reset);
      await pumpAuth(tester, raw: 'user@example.com', focused: true);
      // D-486: there is no Remember me control; sign-in is always saved.
      expect(find.byType(AppCheckbox), findsNothing);
      await tester.ensureVisible(find.byKey(const ValueKey('auth.continue')));
      await tester.tap(find.byKey(const ValueKey('auth.continue')));
      await tester.pumpAndSettle();
      expect(find.text('Enter Your Password'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('auth.password.app-bar.back.hit')),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<AppTextField>(find.byType(AppTextField))
            .options
            .controller!
            .text,
        'user@example.com',
      );
    },
  );

  const rememberedPhone = '0912 123 4567';

  Future<void> showRemembered(
    WidgetTester tester, {
    String locale = 'en',
    double width = 402,
    double scale = 1,
    Brightness brightness = Brightness.dark,
  }) {
    return pumpAuth(
      tester,
      locale: locale,
      width: width,
      scale: scale,
      brightness: brightness,
      preferences: const DevicePreferences(
        onboardingSeen: true,
        rememberedRaw: '09121234567',
        rememberedLabel: rememberedPhone,
      ),
    );
  }

  testWidgets('continue as shows the stored number unchanged', (tester) async {
    addTearDown(tester.view.reset);
    await showRemembered(tester, brightness: Brightness.light);
    final number = tester.widget<Text>(
      find.byKey(const ValueKey('auth.continue-as.label')),
    );
    expect(number.data, '\u2066$rememberedPhone\u2069');
    expect(number.maxLines, 1);
    expect(number.style!.letterSpacing, 0);
    expect(find.text('Continue as'), findsOneWidget);
    expect(find.textContaining('+98'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('continue as keeps the stored digits in Persian layout', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await showRemembered(tester, locale: 'fa', width: 320, scale: 2);
    final number = tester.widget<Text>(
      find.byKey(const ValueKey('auth.continue-as.label')),
    );
    expect(number.data, contains(rememberedPhone));
    expect(find.textContaining('۰۹۱۲'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('not you removes the remembered account', (tester) async {
    addTearDown(tester.view.reset);
    await showRemembered(tester);
    await tester.tap(find.byKey(const ValueKey('auth.not-you')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('auth.continue-as.label')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('continue as submits the stored account', (tester) async {
    addTearDown(tester.view.reset);
    await showRemembered(tester);
    await tester.tap(find.byKey(const ValueKey('auth.continue-as.label')));
    await tester.pumpAndSettle();
    expect(find.text('Check Your Messages'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
