import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/bootstrap.dart';
import 'package:mygame_p2e/app/config/app_config.dart';
import 'package:mygame_p2e/app/platform/dev_otp_transport.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/app/platform/transports.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/navigation/app_locations.dart';
import 'package:mygame_p2e/shared/preferences/device_preferences.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:mygame_p2e/shared/session/session.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Home avatar opens Account and system Back returns Home', (
    tester,
  ) async {
    final avatar = await _mountHome(tester);
    await tester.tap(avatar);
    await tester.pumpAndSettle();
    expect(find.byType(AccountMenuScreen), findsOneWidget);
    expect(find.text('ardeshir_r'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AccountMenuScreen),
        matching: find.text('5,325'),
      ),
      findsOneWidget,
    );
    expect(find.text(r'$12.00'), findsOneWidget);
    final router = GoRouter.of(tester.element(find.byType(AccountMenuScreen)));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(AccountMenuScreen)),
    );
    final scroll = find.descendant(
      of: find.byKey(const ValueKey('account.menu.scroll')),
      matching: find.byType(Scrollable),
    );

    if (const bool.fromEnvironment('CAPTURE_ACCOUNT_MENU')) {
      await binding.convertFlutterSurfaceToImage();
      await tester.pump();
      await binding.takeScreenshot('account-menu');
    }

    await tester.tap(find.byKey(const ValueKey('account.menu.switch')));
    await tester.tap(find.byKey(const ValueKey('account.menu.switch')));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/account/switch');
    expect(find.byType(AccountDestinationScreen), findsOneWidget);
    if (const bool.fromEnvironment('CAPTURE_ACCOUNT_MENU')) {
      await binding.takeScreenshot('account-switch');
    }
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    for (final (label, destination) in [
      ('Manage your My Game account', AccountDestination.edit),
      ('Get My Game Plus', AccountDestination.plus),
      ('Your profile', '/profile'),
      ('Wallet', AccountDestination.wallet),
      ('My games', AccountDestination.games),
      ('Invite friends', AccountDestination.invite),
      ('Purchase history', '/shop/history'),
      ('Language', AccountDestination.settings),
      ('Settings', AccountDestination.settings),
      ('Help & support', AccountDestination.help),
      ('Sign out', AccountDestination.signout),
      ('Terms of Use', '/legal/terms'),
      ('Privacy', '/legal/privacy'),
    ]) {
      final row = find.text(label);
      await tester.scrollUntilVisible(row, 160, scrollable: scroll);
      final menuOffset = tester.state<ScrollableState>(scroll).position.pixels;
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(
        router.state.uri.path,
        destination is AccountDestination
            ? '/account/${destination.slug}'
            : destination,
      );
      if (destination == AccountDestination.games) {
        expect(find.text('Clash of Clans'), findsOneWidget);
        expect(find.text('Installed'), findsWidgets);
      } else if (destination == AccountDestination.wallet) {
        expect(find.text(r'$12.00'), findsOneWidget);
        expect(find.text('Payment methods'), findsOneWidget);
        expect(find.text('Bought 220 coins'), findsOneWidget);
        expect(find.text('Season reward'), findsOneWidget);
        expect(find.text('Top-up'), findsNWidgets(2));
      } else if (destination == AccountDestination.invite) {
        expect(find.text('MG-ARDE-7Q'), findsOneWidget);
        expect(find.byType(LinearProgressIndicator), findsNWidgets(4));
      }
      if (const bool.fromEnvironment('CAPTURE_ACCOUNT_MENU') &&
          label != 'Language' &&
          (destination is AccountDestination || destination == '/profile')) {
        final slug = destination is AccountDestination
            ? destination.slug
            : (destination as String).split('/').last;
        await binding.takeScreenshot('account-$slug');
        if (destination == AccountDestination.invite ||
            destination == AccountDestination.settings ||
            destination == AccountDestination.wallet) {
          final anchor = switch (destination) {
            AccountDestination.invite => 'account.invite.ambassador-section',
            AccountDestination.wallet => 'account.wallet.activity-section',
            _ => 'account.settings.account-section',
          };
          await tester.ensureVisible(find.byKey(ValueKey(anchor)));
          await tester.pumpAndSettle();
          await binding.takeScreenshot('account-$slug-bottom');
        }
      }
      if (destination == '/profile') {
        final profile = find.byKey(const PageStorageKey('profile.figma'));
        expect(profile, findsOneWidget);
        expect(find.text('Recently played'), findsOneWidget);
        final achievements = find.byKey(
          const ValueKey('profile.achievements.open'),
        );
        await tester.ensureVisible(achievements);
        await tester.pumpAndSettle();
        await tester.tap(achievements);
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '/account/achievements');
        expect(find.text('Achievement progress'), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '/profile');
      }
      if (destination == AccountDestination.invite) {
        await tester.ensureVisible(find.text('Copy code'));
        await tester.tap(find.text('Copy code'));
        await tester.pumpAndSettle();
        expect(find.text('Invite code copied'), findsOneWidget);
        expect(
          (await Clipboard.getData(Clipboard.kTextPlain))?.text,
          'MG-ARDE-7Q',
        );
      }
      if (destination == AccountDestination.settings && label == 'Settings') {
        final row = find.text('Mission alerts');
        await tester.ensureVisible(row);
        await tester.tap(row);
        for (var i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 100));
          final account = container.read(accountMenuDataProvider).value;
          if (account?['missionAlerts'] == false) break;
        }
        expect(
          container.read(accountMenuDataProvider).value?['missionAlerts'],
          false,
        );
      }
      if (destination == AccountDestination.edit) {
        await tester.enterText(
          find.byType(EditableText).first,
          'Updated player',
        );
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        final save = find.text('Save changes');
        await tester.ensureVisible(save);
        if (const bool.fromEnvironment('CAPTURE_ACCOUNT_MENU')) {
          await tester.pumpAndSettle();
          await binding.takeScreenshot('account-edit-bottom');
        }
        await tester.tap(save);
        for (var i = 0; i < 40 && router.state.uri.path != '/account'; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(router.state.uri.path, '/account');
        await tester.pumpAndSettle();
        expect(
          container.read(accountMenuDataProvider).value?['displayName'],
          'Updated player',
        );
        continue;
      }
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(AccountMenuScreen), findsOneWidget);
      if (destination == AccountDestination.wallet) {
        expect(
          tester.state<ScrollableState>(scroll).position.pixels,
          closeTo(menuOffset, 0.5),
        );
      }
    }

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(AccountMenuScreen), findsNothing);
    expect(avatar, findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(avatar);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Sign out'),
      160,
      scrollable: scroll,
    );
    final signOut = find.text('Sign out');
    await tester.ensureVisible(signOut);
    await tester.pumpAndSettle();
    await tester.tap(signOut.hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exit'));
    await tester.pumpAndSettle();
    expect(container.read(sessionControllerProvider), SessionStatus.signedOut);
    expect(find.byType(AccountMenuScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Account follow-ups navigate, cancel, and commit in development',
    (tester) async {
      final avatar = await _mountHome(tester);
      final router = GoRouter.of(tester.element(avatar));
      final container = ProviderScope.containerOf(tester.element(avatar));

      Future<void> tap(String label) async {
        final finder = find.text(label).last;
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      Future<void> backTo(String path) async {
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(router.state.uri.path, path);
      }

      await tester.tap(avatar);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('account.menu.switch')));
      await tester.pumpAndSettle();
      await tap('Add another account');
      expect(router.state.uri.path, '/account/add-account');
      await backTo('/account/switch');
      await backTo('/account');

      await tap('Wallet');
      await tap('Top up');
      expect(router.state.uri.path, '/account/top-up');
      await tap('Cancel');
      expect(router.state.uri.path, '/account/wallet');
      await tap('Top up');
      await tap(r'Top up $10.00');
      for (
        var i = 0;
        i < 40 && router.state.uri.path != '/account/wallet';
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/wallet');
      expect(find.text(r'$22.00'), findsOneWidget);
      await backTo('/account');

      await tap('Settings');
      await tap('Password & security');
      expect(router.state.uri.path, '/account/security');
      await tap('Change password');
      expect(router.state.uri.path, '/account/change-password');
      await tap('Cancel');
      expect(router.state.uri.path, '/account/security');
      await tap('Sign out other devices');
      expect(router.state.uri.path, '/account/other-devices');
      await backTo('/account/security');
      await backTo('/account/settings');
      await tap('Linked accounts');
      expect(router.state.uri.path, '/account/linked-accounts');
      await backTo('/account/settings');
      await tap('Responsible play');
      await tap('Take a break');
      expect(router.state.uri.path, '/account/take-a-break');
      await tap('Cancel');
      expect(router.state.uri.path, '/account/responsible-play');
      await backTo('/account/settings');
      await tap('Terms & privacy');
      expect(router.state.uri.path, '/legal/terms');
      await backTo('/account/settings');
      await tap('Delete account');
      expect(router.state.uri.path, '/account/delete-account');
      await tap('Cancel');
      expect(router.state.uri.path, '/account/settings');
      await backTo('/account');
      await tap('Help & support');
      await tap('Contact Support');
      expect(router.state.uri.path, '/account/support-chat');
      await backTo('/account/help');
      await backTo('/account');
      router.go('/account/top-up');
      await tester.pumpAndSettle();
      await tap('Cancel');
      expect(router.state.uri.path, '/account/wallet');

      router.go('/account/add-account');
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/account/add-account');
      await tap('Phone number');
      await tester.enterText(
        find.byKey(const ValueKey('account.add-account.phone.editor')),
        '+989123456789',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tap('Send verification code');
      for (
        var i = 0;
        i < 40 && find.text('Verification code').evaluate().isEmpty;
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Verification code'), findsOneWidget);
      await tap('Verification code');
      await tester.enterText(
        find.byKey(const ValueKey('account.add-account.code.editor')),
        DevOtpApi.acceptedCode,
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tap('Sign in');
      for (
        var i = 0;
        i < 40 && router.state.uri.path != AppLocations.home;
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(router.state.uri.path, AppLocations.home);
      expect(container.read(sessionControllerProvider), SessionStatus.signedIn);
      final account = await container.read(accountMenuDataProvider.future);
      expect(account?['walletMinor'], 1200);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Mission Platform opens Your profile and Back restores Mission', (
    tester,
  ) async {
    final avatar = await _mountHome(tester);
    final router = GoRouter.of(tester.element(avatar));
    router.go(AppLocations.missionPlatform);
    final missionScroll = find.descendant(
      of: find.byType(PlatformScreen),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Scrollable && widget.axisDirection == AxisDirection.down,
      ),
    );
    for (var i = 0; i < 60 && missionScroll.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(missionScroll, findsWidgets);
    final profileLink = find.text('Complete your profile');
    await tester.scrollUntilVisible(
      profileLink,
      300,
      scrollable: missionScroll.first,
    );
    await tester.ensureVisible(profileLink);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(profileLink);
    await tester.pump(const Duration(milliseconds: 600));
    expect(router.state.uri.path, AppLocations.profile);
    expect(find.byKey(const PageStorageKey('profile.figma')), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 600));
    expect(router.state.uri.path, AppLocations.missionPlatform);
    expect(tester.takeException(), isNull);
  });
}

Future<Finder> _mountHome(WidgetTester tester) async {
  const config = AppConfig(environment: AppEnvironment.dev);
  await startDevFakeStack(config);
  final transport = IoJsonTransport(cookies: MemorySessionCookieStore());
  addTearDown(transport.close);
  final auth = await IoDevOtpTransport.shared(transport).post(
    Uri.parse(config.fakeApiBase).resolve('auth/otp/verify'),
    jsonEncode({
      'challengeId': 'dev-challenge-1',
      'code': DevOtpApi.acceptedCode,
    }),
    null,
  );
  expect(auth.status, 200);
  await tester.pumpWidget(
    composeApp(
      config: config,
      providerOverrides: [
        jsonHttpTransportProvider.overrideWithValue(transport),
        sessionControllerProvider.overrideWith(_SignedIn.new),
        devicePreferencesRepositoryProvider.overrideWithValue(
          EphemeralDevicePreferences(),
        ),
        profileProvider.overrideWith(
          (_) async =>
              const Profile(displayName: 'Ardeshir', username: 'ardeshir_r'),
        ),
        balanceProvider.overrideWith(
          (_) async => const Balance(points: 5325, coins: 150),
        ),
      ],
    ),
  );
  final avatar = find.byKey(const ValueKey('home.app-bar.profile.hit'));
  for (var i = 0; i < 100 && avatar.hitTestable().evaluate().isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(avatar.hitTestable(), findsOneWidget);
  return avatar;
}

class _SignedIn extends SessionController {
  @override
  SessionStatus build() => SessionStatus.signedIn;
}
