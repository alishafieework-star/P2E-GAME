import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

class _Gateway implements AccountMenuGateway {
  Completer<AccountMenuData>? pending;
  int saves = 0;
  String name = 'First account';

  AccountMenuData get data => {
    'displayName': name,
    'username': 'server_user',
    'bio': '',
    'avatarTheme': 0,
    'discoverableByUsername': true,
    'online': true,
  };

  @override
  Future<AccountMenuData> load() async => data;

  @override
  Future<AccountMenuData> save(AccountMenuData values) {
    saves++;
    pending = Completer<AccountMenuData>();
    return pending!.future;
  }
}

Future<({ProviderContainer container, GoRouter router})> _open(
  WidgetTester tester,
  _Gateway gateway,
  String origin,
) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      accountMenuGatewayProvider.overrideWithValue(gateway),
      profileProvider.overrideWith((ref) async {
        ref.watch(sessionScopeProvider);
        return Profile(displayName: gateway.name, username: 'server_user');
      }),
    ],
  );
  addTearDown(container.dispose);
  container.read(sessionScopeProvider.notifier).advance('first');
  container
      .read(sessionControllerProvider.notifier)
      .update(SessionStatus.signedIn);
  final router = GoRouter(
    initialLocation: origin,
    routes: [
      GoRoute(
        path: '/profile',
        builder: (_, _) => const Scaffold(body: Text('Profile entry')),
      ),
      GoRoute(
        path: '/account',
        builder: (_, _) => const Scaffold(body: Text('Manage entry')),
      ),
      GoRoute(
        path: '/account/edit',
        builder: (_, _) => const UiIdentityScope(
          routeName: 'account.edit.fixture',
          child: AccountDestinationScreen(AccountDestination.edit),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  unawaited(router.push<void>('/account/edit'));
  await tester.pumpAndSettle();
  return (container: container, router: router);
}

Finder get _name => find.descendant(
  of: find.byKey(const ValueKey('account.edit.name.editor')),
  matching: find.byType(EditableText),
);

Future<void> _save(WidgetTester tester) async {
  final save = find.byWidgetPredicate(
    (w) => w is AppButton && w.elementId == 'account.edit.save',
  );
  await tester.ensureVisible(save);
  await tester.pumpAndSettle();
  await tester.tap(save);
  await tester.pump();
}

void main() {
  testWidgets('logout clears the draft and ignores a pending Save', (
    tester,
  ) async {
    final gateway = _Gateway();
    final host = await _open(tester, gateway, '/profile');
    await tester.enterText(_name, 'Private unsaved draft');
    await _save(tester);
    host.container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedOut);
    await tester.pumpAndSettle();
    expect(_name, findsNothing);
    expect(find.text('Private unsaved draft'), findsNothing);
    gateway.pending!.complete({...gateway.data, 'displayName': 'Old result'});
    await tester.pumpAndSettle();
    expect(host.container.read(profileSelectionProvider), isNull);
    expect(tester.takeException(), isNull);
  });

  for (final origin in ['/profile', '/account']) {
    testWidgets('Back discards draft and preserves $origin entry', (
      tester,
    ) async {
      final gateway = _Gateway();
      final host = await _open(tester, gateway, origin);
      await tester.enterText(_name, 'Unsaved draft');
      host.router.pop();
      await tester.pumpAndSettle();
      expect(host.router.state.uri.path, origin);
      expect(gateway.saves, 0);
      unawaited(host.router.push<void>('/account/edit'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(_name).controller.text,
        'First account',
      );
    });

    testWidgets('confirmed Save returns to $origin', (tester) async {
      final gateway = _Gateway();
      final host = await _open(tester, gateway, origin);
      await tester.enterText(_name, 'Confirmed name');
      await _save(tester);
      expect(host.router.state.uri.path, '/account/edit');
      gateway.pending!.complete({
        ...gateway.data,
        'displayName': 'Confirmed name',
      });
      await tester.pumpAndSettle();
      expect(host.router.state.uri.path, origin);
    });
  }

  testWidgets('failed Save and same-account refresh preserve the draft', (
    tester,
  ) async {
    final gateway = _Gateway();
    final host = await _open(tester, gateway, '/profile');
    await tester.enterText(_name, 'Keep this draft');
    await _save(tester);
    gateway.pending!.completeError(StateError('Controlled save failure'));
    await tester.pumpAndSettle();
    expect(host.router.state.uri.path, '/account/edit');
    expect(
      tester.widget<EditableText>(_name).controller.text,
      'Keep this draft',
    );
    gateway.name = 'Refreshed server name';
    host.container.invalidate(accountMenuDataProvider);
    await tester.pumpAndSettle();
    expect(
      tester.widget<EditableText>(_name).controller.text,
      'Keep this draft',
    );
  });

  for (final fail in [false, true]) {
    testWidgets(
      'old-account Save success/failure=$fail cannot affect replacement',
      (tester) async {
        final gateway = _Gateway();
        final host = await _open(tester, gateway, '/profile');
        await tester.enterText(_name, 'Old draft');
        await _save(tester);
        final first = gateway.pending!;
        gateway.name = 'Replacement account';
        host.container.read(sessionScopeProvider.notifier).advance('second');
        await tester.pumpAndSettle();
        expect(
          tester.widget<EditableText>(_name).controller.text,
          'Replacement account',
        );
        if (fail) {
          first.completeError(StateError('Old-account error'));
        } else {
          first.complete({
            ...gateway.data,
            'displayName': 'Old confirmed name',
          });
        }
        await tester.pumpAndSettle();
        expect(host.router.state.uri.path, '/account/edit');
        expect(
          tester.widget<EditableText>(_name).controller.text,
          'Replacement account',
        );
        expect(host.container.read(profileSelectionProvider), isNull);
        expect(tester.takeException(), isNull);
        await _save(tester);
        expect(gateway.saves, 2);
        gateway.pending!.complete(gateway.data);
        await tester.pumpAndSettle();
        expect(host.router.state.uri.path, '/profile');
      },
    );
  }
}
