import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/app/startup/startup_controller.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';
import '../../support/settings_capture.dart';

class _Ready extends StartupController {
  @override
  StartupState build() => StartupState.ready;
}

class _Gateway implements AccountDeletionGateway {
  int sends = 0, confirmations = 0;
  bool wrong = true, loseDelivery = false;
  final submissions = <({String code, String operation})>[];
  Completer<void>? optionsGate;
  Future<AccountDeletionReceipt> Function(String, String)? finish;
  @override
  Future<AccountDeletionOptions> options(AccountDeletionRequest request) async {
    await optionsGate?.future;
    return AccountDeletionOptions.fromJson({
      'reasons': AccountDeletionReason.values.map((v) => v.name).toList(),
      'channels': [
        {'channel': 'phone', 'label': '+98 912 ··· 9503'},
        {'channel': 'email', 'label': 'ar····@gmail.com'},
      ],
      'defaultReason': 'noLongerUsed',
      'defaultChannel': 'phone',
    });
  }

  @override
  Future<AccountDeletionChallenge> requestCode(
    AccountDeletionReason reason,
    AccountDeletionChannel channel,
    String requestId,
    AccountDeletionRequest request,
  ) async {
    sends++;
    if (loseDelivery) throw StateError('Controlled unknown delivery');
    final now = DateTime.now().toUtc();
    return AccountDeletionChallenge.fromJson({
      'challenge': 'test_challenge_$sends',
      'reason': reason.name,
      'channel': channel.name,
      'destination': channel == AccountDeletionChannel.phone
          ? '+98 912 827 9503'
          : 'ar····@gmail.com',
      'codePrefix': 'P',
      'expiresAt': now.add(const Duration(minutes: 5)).toIso8601String(),
      'resendAt': now.add(const Duration(seconds: 94)).toIso8601String(),
    });
  }

  @override
  Future<AccountDeletionReceipt> confirm(
    String challenge,
    String code,
    String operationId,
    AccountDeletionRequest request, {
    List<String> knownReferences = const [],
  }) async {
    confirmations++;
    submissions.add((code: code, operation: operationId));
    if (finish != null) return finish!(challenge, operationId);
    if (wrong) throw const AccountDeletionFailure('wrong_code');
    throw StateError('Controlled uncertain confirmation');
  }
}

Finder button(String id) =>
    find.byWidgetPredicate((w) => w is AppButton && w.elementId == id);
Future<void> tapButton(WidgetTester tester, String id) async {
  await tester.ensureVisible(button(id));
  await tester.tap(button(id));
  await tester.pumpAndSettle();
}

Future<ProviderContainer> _mount(
  WidgetTester tester,
  _Gateway gateway, {
  double scale = 1,
  bool rtl = false,
  Locale? locale,
  Size size = const Size(402, 874),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: 54, bottom: 12);
  tester.view.viewPadding = const FakeViewPadding(top: 54, bottom: 12);
  addTearDown(tester.view.reset);
  final c = ProviderContainer(
    overrides: [
      startupControllerProvider.overrideWith(_Ready.new),
      accountDeletionGatewayProvider.overrideWithValue(gateway),
      accountMenuDataProvider.overrideWith(
        (_) async => const {
          'hasUnreadNotifications': true,
          'twoStepVerification': true,
          'activeDeviceCount': 2,
          'linkedAccountCount': 3,
          'settingsVersion': '2.0.0',
          'supportHours': {'start': '9:00', 'end': '21:00'},
          'settingsSections': [
            {
              'kind': 'preferences',
              'rows': ['notifications', 'sound', 'appearance', 'language'],
            },
            {
              'kind': 'play',
              'rows': ['responsiblePlay', 'tours'],
            },
            {
              'kind': 'privacyAndSecurity',
              'rows': [
                'security',
                'twoStep',
                'devices',
                'privacy',
                'linkedAccounts',
              ],
            },
            {
              'kind': 'data',
              'rows': ['storage'],
            },
            {
              'kind': 'about',
              'rows': ['support', 'legal', 'about'],
            },
          ],
        },
      ),
    ],
  );
  addTearDown(c.dispose);
  c.read(sessionScopeProvider.notifier).advance('fixture_account_a');
  c.read(sessionControllerProvider.notifier).update(SessionStatus.signedIn);
  final keep = c.listen(appRouterProvider, (_, _) {});
  addTearDown(keep.close);
  final router = c.read(appRouterProvider);
  router.go(AccountDeletionLocations.settings);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp.router(
        routerConfig: router,
        locale: locale,
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: true,
            textScaler: TextScaler.linear(scale),
          ),
          child: Builder(
            builder: (context) => Directionality(
              textDirection: rtl
                  ? TextDirection.rtl
                  : Directionality.of(context),
              child: RepaintBoundary(
                key: const ValueKey('deletion.capture'),
                child: child!,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.ensureVisible(button('account.settings.delete'));
  await tester.tap(button('account.settings.delete'));
  await tester.pumpAndSettle();
  return c;
}

Future<void> capture(WidgetTester tester, String name, String source) =>
    captureProductEvidence(
      tester,
      find.byKey(const ValueKey('deletion.capture')),
      name,
      configuration: {
        'source': source,
        'locale': 'en',
        'theme': 'dark',
        'scope': 'real router and screens with explicit test gateway; not native server/keyboard acceptance',
      },
    );

Future<void> toCode(WidgetTester tester) async {
  await tapButton(tester, 'account.deletion.intro.primary');
  await tapButton(tester, 'account.deletion.reason.continue');
  await tapButton(tester, 'account.deletion.send');
}

void main() {
  testWidgets(
    'root confirming refresh preserves the mounted code and rejection state',
    (tester) async {
      final g = _Gateway();
      final c = await _mount(tester, g);
      await toCode(tester);
      final response = Completer<AccountDeletionReceipt>();
      g.finish = (challenge, operation) {
        c
            .read(accountDeletionCompletionProvider.notifier)
            .begin(c.read(sessionScopeProvider), operation);
        return response.future;
      };
      await tester.enterText(find.byType(EditableText), 'P12345');
      await tester.pumpAndSettle();
      final editorState = tester.state(find.byType(EditableText));
      await tester.tap(button('account.deletion.submit'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.state(find.byType(EditableText)), same(editorState));
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        'P12345',
      );
      c.read(accountDeletionCompletionProvider.notifier).clear();
      response.completeError(const AccountDeletionFailure('wrong_code'));
      await tester.pumpAndSettle();
      expect(find.text('That Code doesn’t match.'), findsOneWidget);
      expect(c.read(accountDeletionControllerProvider).options, isNotNull);
    },
  );
  testWidgets(
    'real asynchronous loading keeps accessible progress label and blocks duplicate Continue',
    (tester) async {
      final g = _Gateway()..optionsGate = Completer<void>();
      final c = await _mount(tester, g);
      await tester.tap(button('account.deletion.intro.primary'));
      await tester.pump();
      final primary = tester.widget<AppButton>(
        button('account.deletion.intro.primary'),
      );
      expect(primary.loading, isTrue);
      expect(primary.loadingSemanticsLabel, isNotEmpty);
      expect(c.read(accountDeletionControllerProvider).busy, isTrue);
      g.optionsGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Why are you leaving?'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Cancel/Back preserve caller; returning to a valid challenge does not resend',
    (tester) async {
      final g = _Gateway();
      final c = await _mount(tester, g);
      await tapButton(tester, 'account.deletion.intro.secondary');
      expect(
        c.read(appRouterProvider).state.uri.path,
        AccountDeletionLocations.settings,
      );
      expect(g.sends, 0);
      await tester.ensureVisible(button('account.settings.delete'));
      await tester.tap(button('account.settings.delete'));
      await tester.pumpAndSettle();
      await toCode(tester);
      await tester.tap(
        find.byKey(const ValueKey('account.delete-code.app-bar.back.hit')),
      );
      await tester.pumpAndSettle();
      await tapButton(tester, 'account.deletion.send');
      expect(g.sends, 1);
      await tester.tap(
        find.byKey(const ValueKey('account.delete-code.app-bar.back.hit')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('account.delete-confirm.app-bar.back.hit')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('account.delete-reason.app-bar.back.hit')),
      );
      await tester.pumpAndSettle();
      expect(
        c.read(appRouterProvider).state.uri.path,
        AccountDeletionLocations.settings,
      );
      expect(c.read(accountDeletionControllerProvider).options, isNull);
      expect(g.confirmations, 0);
      expect(tester.takeException(), isNull);
    },
  );
  test(
    'prefixed code input normalizes digits, rejects another prefix and clears',
    () {
      const f = DeletionCodeFormatter('P');
      const empty = TextEditingValue.empty;
      expect(
        f.formatEditUpdate(empty, const TextEditingValue(text: '۴۶۸۸۳')).text,
        'P46883',
      );
      expect(
        f
            .formatEditUpdate(empty, const TextEditingValue(text: 'p-46 883'))
            .text,
        'P46883',
      );
      expect(
        f.formatEditUpdate(empty, const TextEditingValue(text: 'Q46883')),
        empty,
      );
      expect(
        f.formatEditUpdate(empty, const TextEditingValue(text: '123456')),
        empty,
      );
      expect(
        f.formatEditUpdate(const TextEditingValue(text: 'P1'), empty),
        empty,
      );
    },
  );

  testWidgets(
    'real source routes render intro/contact/code; wrong code never opens Deleted',
    (tester) async {
      final g = _Gateway();
      final c = await _mount(tester, g);
      await capture(tester, 'phase10-deletion-intro', '23168:229349');
      await tapButton(tester, 'account.deletion.intro.primary');
      await capture(tester, 'phase10-deletion-reason-route', '23168:229193');
      await tapButton(tester, 'account.deletion.reason.continue');
      expect(find.text('Confirm it’s you'), findsOneWidget);
      await capture(tester, 'phase10-deletion-confirm', '23168:229225');
      await tapButton(tester, 'account.deletion.send');
      expect(g.sends, 1);
      tester.view.viewInsets = const FakeViewPadding(bottom: 331);
      tester.view.padding = const FakeViewPadding(top: 54);
      await tester.pumpAndSettle();
      expect(find.text('01:34'), findsOneWidget);
      expect(
        tester.getRect(button('account.deletion.submit')).bottom,
        lessThanOrEqualTo(543),
      );
      await capture(tester, 'phase10-deletion-code-empty', '23168:229247');
      await tester.enterText(find.byType(EditableText), 'P12345');
      await tester.pumpAndSettle();
      await capture(tester, 'phase10-deletion-code-filled', '23168:229273');
      await tapButton(tester, 'account.deletion.submit');
      expect(g.confirmations, 1);
      expect(find.text('That Code doesn’t match.'), findsOneWidget);
      expect(
        c.read(appRouterProvider).state.uri.path,
        AccountDeletionLocations.code,
      );
      expect(c.read(accountDeletionCompletionProvider).confirmed, isFalse);
      await capture(tester, 'phase10-deletion-code-error', '23168:229299');
      expect(
        tester.widget<AppButton>(button('account.deletion.submit')).onPressed,
        isNull,
      );
      await tester.enterText(find.byType(EditableText), 'P12344');
      await tester.pumpAndSettle();
      expect(find.text('That Code doesn’t match.'), findsNothing);
      expect(
        tester.widget<AppButton>(button('account.deletion.submit')).onPressed,
        isNotNull,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'uncertain confirmation retries immutable code/operation; route result requires server ACK',
    (tester) async {
      final g = _Gateway()..wrong = false;
      final c = await _mount(tester, g);
      await toCode(tester);
      await tester.enterText(find.byType(EditableText), 'P12345');
      await tester.pumpAndSettle();
      await tapButton(tester, 'account.deletion.submit');
      expect(
        c.read(accountDeletionControllerProvider).confirmationUncertain,
        isTrue,
      );
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).readOnly,
        isTrue,
      );
      await tapButton(tester, 'account.deletion.submit');
      expect(g.submissions.length, 2);
      expect(g.submissions[0], g.submissions[1]);
      final root = c.read(accountDeletionCompletionProvider.notifier);
      root.begin(c.read(sessionScopeProvider), g.submissions.last.operation);
      c.read(appRouterProvider).go('/account/settings');
      await tester.pumpAndSettle();
      expect(
        c.read(appRouterProvider).state.uri.path,
        AccountDeletionLocations.code,
      );
      final receipt = AccountDeletionReceipt.fromJson({
        'deleted': true,
        'operationId': g.submissions.last.operation,
        'challenge': 'test_challenge_1',
        'userId': 'fixture_account_a',
        'pushUnbound': true,
        'pending': <String>[],
        'resolved': <String>[],
      });
      root.confirmed(receipt);
      await tester.pumpAndSettle();
      expect(find.text('Your account is deleted'), findsOneWidget);
      expect(
        tester
            .widget<AppButton>(button('account.deletion.result.start'))
            .onPressed,
        isNull,
      );
      root.complete(receipt);
      await tester.pumpAndSettle();
      await capture(tester, 'phase10-deletion-deleted', '23168:229325');
      expect(
        tester
            .widget<AppButton>(button('account.deletion.result.start'))
            .onPressed,
        isNotNull,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '2x RTL contact/code scroll safely; alternate delivery uncertainty has explicit Retry',
    (tester) async {
      final g = _Gateway();
      final c = await _mount(tester, g, scale: 2, rtl: true);
      await toCode(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 331);
      tester.view.padding = const FakeViewPadding(top: 54);
      await tester.pumpAndSettle();
      final alternate = find.text('Send it by email');
      await tester.ensureVisible(alternate);
      g.loseDelivery = true;
      await tester.tap(alternate);
      await tester.pumpAndSettle();
      expect(
        c.read(accountDeletionControllerProvider).deliveryUncertain,
        isTrue,
      );
      expect(
        tester.widget<AppButton>(button('account.deletion.submit')).onPressed,
        isNull,
      );
      g.loseDelivery = false;
      await tapButton(tester, 'account.deletion.delivery-retry');
      expect(
        c.read(accountDeletionControllerProvider).challenge!.channel,
        AccountDeletionChannel.email,
      );
      expect(
        c.read(accountDeletionControllerProvider).deliveryUncertain,
        isFalse,
      );
      await tester.ensureVisible(button('account.deletion.submit'));
      expect(button('account.deletion.submit').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Persian flow: wrong code stays, server confirmation opens Deleted',
    (tester) async {
      final g = _Gateway();
      final c = await _mount(tester, g, locale: const Locale('fa'));
      await captureSettings(tester, 'p5-delete-intro-fa');
      await tapButton(tester, 'account.deletion.intro.primary');
      expect(find.text('چرا می‌روی؟'), findsOneWidget);
      await captureSettings(tester, 'p5-delete-reason-fa');
      await tapButton(tester, 'account.deletion.reason.continue');
      expect(find.text('تأیید کن خودت هستی'), findsOneWidget);
      await captureSettings(tester, 'p5-delete-confirm-fa');
      await tapButton(tester, 'account.deletion.send');
      await captureSettings(tester, 'p5-delete-code-empty-fa');
      await tester.enterText(find.byType(EditableText), '۱۲۳۴۵');
      await tester.pumpAndSettle();
      await captureSettings(tester, 'p5-delete-code-filled-fa');
      await tapButton(tester, 'account.deletion.submit');
      expect(g.submissions.single.code, 'P12345');
      expect(find.text('کد درست نیست.'), findsOneWidget);
      expect(c.read(accountDeletionCompletionProvider).confirmed, isFalse);
      await captureSettings(tester, 'p5-delete-code-error-fa');

      final root = c.read(accountDeletionCompletionProvider.notifier);
      late AccountDeletionReceipt receipt;
      g.finish = (challenge, operation) async {
        root.begin(c.read(sessionScopeProvider), operation);
        return receipt = AccountDeletionReceipt.fromJson({
          'deleted': true,
          'operationId': operation,
          'challenge': challenge,
          'userId': 'fixture_account_a',
          'pushUnbound': true,
          'pending': <String>[],
          'resolved': <String>[],
        });
      };
      await tester.enterText(find.byType(EditableText), '۱۲۳۴۴');
      await tester.pumpAndSettle();
      await tester.tap(button('account.deletion.submit'));
      await tester.pumpAndSettle();
      root.confirmed(receipt);
      root.complete(receipt);
      await tester.pumpAndSettle();
      expect(find.text('حسابت حذف شد'), findsOneWidget);
      await captureSettings(tester, 'p5-delete-deleted-fa');
      await tapButton(tester, 'account.deletion.result.start');
      expect(c.read(accountDeletionCompletionProvider).confirmed, isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Persian flow stays usable at 320 2x with the keyboard open', (
    tester,
  ) async {
    final g = _Gateway();
    await _mount(
      tester,
      g,
      locale: const Locale('fa'),
      scale: 2,
      size: const Size(320, 640),
    );
    await toCode(tester);
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '۱۲۳۴۵');
    await tester.pumpAndSettle();
    await tapButton(tester, 'account.deletion.submit');
    expect(find.text('کد درست نیست.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'direct code/result links cannot bypass verification prerequisites',
    (tester) async {
      final c = await _mount(tester, _Gateway());
      final router = c.read(appRouterProvider);
      router.go(AccountDeletionLocations.deleted);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AccountDeletionLocations.settings);
      router.go(AccountDeletionLocations.code);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AccountDeletionLocations.settings);
      expect(find.text('Your account is deleted'), findsNothing);
    },
  );
}
