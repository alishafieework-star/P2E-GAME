import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as image;
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/src/data/http_account_menu_gateway.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_menu_avatar.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_edit_avatar.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_edit_identity_fields.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_bio_field.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/backend/profile_avatar_media.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/platform/image_selection.dart';
import 'package:mygame_p2e/shared/platform/profile_photo.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

const _capture = ValueKey('profile.edit.capture');
const _name = ValueKey('account.edit.name.editor');
const _badge = ValueKey('account.edit.avatar.source-badge');
const _status = ValueKey('field-validation-indicator');

Future<MissionsApiResponse> _request(
  String? account, [
  Map<String, Object?>? updates,
]) => DevMissionsApi.handle(
  MissionsApiRequest(
    method: updates == null ? 'GET' : 'POST',
    path: '/v1/missions/account-menu',
    accountKey: account,
    accountUsername: 'ardeshir_r',
    body: updates == null ? '' : jsonEncode(updates),
  ),
);

Future<AccountMenuData> _get(String key, {String? fixture}) async {
  final response = fixture == null
      ? await _request(key)
      : await DevMissionsApi.handle(
          MissionsApiRequest(
            method: 'GET',
            path: '/v1/missions/account-menu',
            accountKey: key,
            accountUsername: 'ardeshir_r',
            headers: {'x-mission-fixture': fixture},
          ),
        );
  expect(response.status, 200);
  return Map<String, Object?>.from(jsonDecode(response.body) as Map);
}

Map<String, Object?> _png() => {
  'mimeType': 'image/png',
  'data': base64Encode(
    image.encodePng(
      image.Image(width: 20, height: 20)..clear(image.ColorRgb8(70, 130, 80)),
    ),
  ),
};

class _ReadyGateway implements AccountMenuGateway {
  const _ReadyGateway();
  @override
  Future<AccountMenuData> load() => _get('edit-ui');
  @override
  Future<AccountMenuData> save(AccountMenuData values) async => values;
}

class _MockTransport implements JsonHttpTransport {
  _MockTransport(this.account);

  final String account;
  final posts = <AccountMenuData>[];
  Completer<void>? saveGate;
  bool failSave = false;
  bool omitConfirmation = false;

  @override
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function() abort)? attachAbort,
  }) async {
    expect(uri.path, '/v1/missions/account-menu');
    final updates = body as AccountMenuData?;
    if (method == JsonMethod.post) {
      posts.add(updates!);
      await saveGate?.future;
      if (failSave) return const JsonHttpResponse(status: 503, body: '{}');
      if (omitConfirmation) {
        final response = await _request(account);
        return JsonHttpResponse(status: response.status, body: response.body);
      }
    }
    final response = await _request(account, updates);
    return JsonHttpResponse(status: response.status, body: response.body);
  }
}

SelectedImage _selectedPhoto() {
  final data = _png()['data']! as String;
  return SelectedImage(name: 'avatar.png', bytes: base64Decode(data));
}

class _PhotoPort implements ProfilePhotoPort {
  const _PhotoPort(this.onSelect);

  final Future<Result<SelectedImage?>> Function(ProfilePhotoSource) onSelect;

  @override
  Future<Result<SelectedImage?>> select(ProfilePhotoSource source) =>
      onSelect(source);
}

ImageProvider<Object>? _avatarImage(WidgetTester tester) =>
    tester.widget<AccountMenuAvatar>(find.byType(AccountMenuAvatar)).image;

Finder get _saveButton => find.byWidgetPredicate(
  (widget) => widget is AppButton && widget.elementId == 'account.edit.save',
);

Future<void> _tapAvatar(
  WidgetTester tester, {
  ProfilePhotoSource? source = ProfilePhotoSource.library,
}) async {
  final action = find.descendant(
    of: find.byType(ProfileEditAvatar),
    matching: find.byType(PressAction),
  );
  if (action.hitTestable().evaluate().isEmpty) {
    await tester.ensureVisible(action);
  }
  await tester.pumpAndSettle();
  await tester.tap(action);
  await tester.pumpAndSettle();
  expect(find.text('Choose photo'), findsOneWidget);
  expect(find.text('Take photo'), findsOneWidget);
  if (source == null) return;
  await tester.tap(
    find.text(
      source == ProfilePhotoSource.library ? 'Choose photo' : 'Take photo',
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _waitForSelection(WidgetTester tester) async {
  for (var attempts = 0; attempts < 100; attempts++) {
    await tester.pump();
    final avatar = tester.widget<ProfileEditAvatar>(
      find.byType(ProfileEditAvatar),
    );
    if (avatar.onChoose != null) return;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
  }
  fail('Profile photo preparation did not finish');
}

Future<void> _tapSave(WidgetTester tester) async {
  await tester.ensureVisible(_saveButton);
  await tester.pumpAndSettle();
  await tester.tap(_saveButton);
  await tester.pump();
}

Future<({GoRouter router, ProviderContainer container})> _open(
  WidgetTester tester,
  Future<AccountMenuData> Function(SessionScope scope) load, {
  double width = 402,
  double height = 874,
  double scale = 1,
  bool persian = false,
  String route = '/account/edit',
  AccountMenuGateway gateway = const _ReadyGateway(),
  Future<Result<SelectedImage?>> Function(ProfilePhotoSource)? chooser,
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: 54, bottom: 12);
  tester.view.viewPadding = const FakeViewPadding(top: 54, bottom: 12);
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      accountMenuGatewayProvider.overrideWithValue(gateway),
      accountAvatarMediaProvider.overrideWithValue(
        chooser == null ? null : _PhotoPort(chooser),
      ),
      accountMenuDataProvider.overrideWith(
        (ref) => load(ref.watch(sessionScopeProvider)),
      ),
      profileProvider.overrideWith((ref) async {
        ref.watch(sessionScopeProvider);
        return const Profile(
          displayName: 'Ardeshir Rashidi',
          username: 'ardeshir_r',
        );
      }),
      balanceProvider.overrideWith(
        (_) async => const Balance(points: 12450, coins: 1450),
      ),
    ],
  );
  addTearDown(container.dispose);
  container.read(sessionScopeProvider.notifier).advance('first');
  container
      .read(sessionControllerProvider.notifier)
      .update(SessionStatus.signedIn);
  final router = GoRouter(
    initialLocation: route,
    routes: [
      GoRoute(
        path: '/account/edit',
        builder: (_, _) => const UiIdentityScope(
          routeName: 'account.edit',
          child: AccountDestinationScreen(AccountDestination.edit),
        ),
      ),
      GoRoute(
        path: '/profile',
        builder: (_, _) => const UiIdentityScope(
          routeName: 'profile',
          child: AccountDestinationScreen(AccountDestination.profile),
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
        locale: Locale(persian ? 'fa' : 'en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => RepaintBoundary(
          key: _capture,
          child: MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (router: router, container: container);
}

Future<void> _captureEdit(
  WidgetTester tester,
  String name,
  String frame, {
  bool keyboard = false,
  bool photoDraft = false,
}) => captureProductEvidence(
  tester,
  find.byKey(_capture),
  name,
  configuration: {
    'source': frame,
    'keyboardInsets': keyboard
        ? 'simulated ${tester.view.viewInsets.bottom / tester.view.devicePixelRatio} logical px'
        : 'none',
    if (photoDraft) 'photo': 'draft from injected native selection result',
    'incomplete': [
      'P03-SVG-02 groups',
      'P03-SVG-04 unread',
      'P03-SVG-07 Number Sign',
      'native camera and chooser',
      'raster',
    ],
  },
);

void main() {
  test(
    'photo save is authenticated, validated atomically and isolated by account',
    () async {
      const account = 'photo-write-first';
      final picture = _png();
      final otherBefore = await _get('photo-write-second');
      expect(otherBefore['avatarPhoto'], isNull);
      expect((await _request(null, {'avatarPhoto': picture})).status, 401);
      final good = await _request(account, {
        'displayName': 'Name after upload',
        'avatarPhoto': picture,
      });
      expect(good.status, 200);
      expect((await _get(account))['avatarPhoto'], picture);
      expect((await _get('photo-write-second'))['avatarPhoto'], isNull);
      final refused = await _request(account, {
        'displayName': 'Must not be saved',
        'avatarPhoto': {'mimeType': 'image/jpeg', 'data': picture['data']},
      });
      expect(refused.status, 400);
      final after = await _get(account);
      expect(after['displayName'], 'Name after upload');
      expect(after['avatarPhoto'], picture);
      final jpeg = {
        'mimeType': 'image/jpeg',
        'data': base64Encode(
          image.encodeJpg(image.Image(width: 12, height: 8)),
        ),
      };
      expect((await _request(account, {'avatarPhoto': jpeg})).status, 200);
      expect((await _get(account))['avatarPhoto'], jpeg);
      final tooWide = {
        'mimeType': 'image/jpeg',
        'data': base64Encode(
          image.encodeJpg(
            image.Image(width: ProfileAvatarMedia.maxExtent + 1, height: 8),
          ),
        ),
      };
      expect(() => ProfileAvatarMedia.fromJson(tooWide), throwsFormatException);
      expect((await _request(account, {'avatarPhoto': tooWide})).status, 400);
      expect((await _get(account))['avatarPhoto'], jpeg);
    },
  );

  for (final (width, height, scale, rtl, name, source) in [
    (402.0, 874.0, 1.0, false, 'edit-identity-en-402-1x', '23168:224630'),
    (
      402.0,
      1148.0,
      1.0,
      false,
      'edit-identity-expand-en-402-1x',
      '23168:224754',
    ),
    (
      320.0,
      874.0,
      2.0,
      true,
      'edit-identity-fa-320-2x',
      'Accessibility regression',
    ),
  ]) {
    testWidgets('source identity fields and avatar $name', (tester) async {
      final data = await _get(
        'edit-identity-source',
        fixture: 'settings-edit-reference',
      );
      await _open(
        tester,
        (_) async => data,
        width: width,
        height: height,
        scale: scale,
        persian: rtl,
      );
      expect(find.byType(ProfileDisplayNameField), findsOneWidget);
      expect(find.byType(ProfileUsernameField), findsOneWidget);
      expect(find.byKey(_status), findsOneWidget);
      expect(find.byType(ProfileEditAvatar), findsOneWidget);
      if (width == 402) {
        expect(
          tester.getSize(find.byType(ProfileEditAvatar)),
          const Size(402, 132),
        );
        expect(
          tester.getSize(find.byType(AccountMenuAvatar)),
          const Size.square(96),
        );
        expect(tester.getSize(find.byKey(_badge)), const Size.square(32));
        expect(
          tester.getSize(find.byType(ProfileDisplayNameField)).height,
          112,
        );
        expect(tester.getSize(find.byType(ProfileUsernameField)).height, 112);
        expect(find.text('Available'), findsOneWidget);
        final display = find.byKey(const ValueKey('account.edit.name.visual'));
        final username = find.byKey(
          const ValueKey('account.edit.username.visual'),
        );
        // D-417: the read-only username is the same Base Label input.
        final readout = find.byKey(
          const ValueKey('account.edit.username.editor'),
        );
        for (final style in [
          tester.widget<TextField>(find.byKey(_name)).style!,
          tester.widget<TextField>(readout).style!,
        ]) {
          expect(style.fontFamily, BundledTypography.outfitFamily);
          expect(style.fontSize, 16);
          expect(style.fontWeight, FontWeight.w600);
          expect(style.letterSpacing, -0.64);
        }
        expect(
          tester.getTopLeft(find.byKey(_name)).dy -
              tester.getTopLeft(display).dy,
          14,
        );
        expect(
          tester.getTopLeft(readout).dy - tester.getTopLeft(username).dy,
          14,
        );
      }
      if (source == '23168:224754') {
        expect(find.text('Ardeshir Rashidi'), findsOneWidget);
        expect(find.text('MONOPOLY'), findsNothing);
        final save = tester.getRect(_saveButton);
        expect(save.top, 1074);
        expect(save.bottom, lessThanOrEqualTo(1148 - 12));
      }
      expect(tester.takeException(), isNull);
      await _captureEdit(tester, name, source);
    });
  }

  testWidgets('focused name remains editable above the simulated keyboard', (
    tester,
  ) async {
    final data = await _get('edit-identity-keyboard');
    await _open(tester, (_) async => {...data, 'displayName': ''});
    final field = find.byKey(_name);
    await tester.tap(field);
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isTrue);
    tester.view.viewInsets = const FakeViewPadding(bottom: 331);
    tester.view.padding = const FakeViewPadding(top: 54);
    await tester.pumpAndSettle();
    final editor = tester.widget<EditableText>(
      find.descendant(of: field, matching: find.byType(EditableText)),
    );
    expect(editor.focusNode.hasFocus, isTrue);
    expect(editor.controller.text, isEmpty);
    expect(tester.getRect(field).bottom, lessThan(874 - 331));
    expect(tester.getRect(find.byKey(_status)).bottom, lessThan(874 - 331));
    await _captureEdit(
      tester,
      'edit-identity-keyboard-en-402-1x',
      '23168:224692',
      keyboard: true,
    );
    await tester.enterText(field, 'Ardeshir');
    await tester.pumpAndSettle();
    expect(editor.controller.text, 'Ardeshir');
  });

  testWidgets(
    'confirmed photo is shared on Profile and Edit and cleared when account changes',
    (tester) async {
      const key = 'photo-visible-account';
      expect((await _request(key, {'avatarPhoto': _png()})).status, 200);
      final first = await _get(key);
      final second = await _get('photo-replacement-account');
      final waiting = Completer<AccountMenuData>();
      final session = await _open(
        tester,
        (scope) =>
            scope.userId == 'first' ? Future.value(first) : waiting.future,
        route: '/profile',
      );
      final profileAvatar = tester.widget<AccountMenuAvatar>(
        find.byType(AccountMenuAvatar),
      );
      final provider = profileAvatar.image;
      expect(provider, isA<MemoryImage>());
      final avatarFinder = find.byType(AccountMenuAvatar);
      await tester.runAsync(
        () => precacheImage(provider!, tester.element(avatarFinder)),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<RawImage>(
              find.descendant(
                of: avatarFinder,
                matching: find.byType(RawImage),
              ),
            )
            .image,
        isNotNull,
      );
      unawaited(session.router.push<void>('/account/edit'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<AccountMenuAvatar>(find.byType(AccountMenuAvatar)).image,
        same(provider),
      );
      session.container.read(sessionScopeProvider.notifier).advance('second');
      await tester.pump();
      expect(find.byType(AccountMenuAvatar), findsNothing);
      waiting.complete({...second, 'username': 'different_user'});
      await tester.pumpAndSettle();
      expect(
        tester.widget<AccountMenuAvatar>(find.byType(AccountMenuAvatar)).image,
        isNull,
      );
      expect(find.byKey(_status), findsNothing);
    },
  );

  testWidgets('opening and resizing the keyboard reveals the full Bio plate', (
    tester,
  ) async {
    final data = await _get('edit-bio-keyboard');
    await _open(tester, (_) async => {...data, 'bio': ''});
    final field = find.byType(ProfileBioField);
    final plate = find.descendant(
      of: field,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).border != null,
      ),
    );
    final editor = find.descendant(
      of: field,
      matching: find.byType(EditableText),
    );
    await tester.ensureVisible(plate);
    final plateRect = tester.getRect(plate);
    final tapped = Offset(plateRect.center.dx, plateRect.bottom - 12);
    expect(tester.getRect(editor).contains(tapped), isFalse);
    await tester.tapAt(tapped);
    await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(editor).focusNode.hasFocus, isTrue);
    for (final inset in [331.0, 420.0]) {
      tester.view.viewInsets = FakeViewPadding(bottom: inset);
      tester.view.padding = const FakeViewPadding(top: 54);
      await tester.pumpAndSettle();
      expect(tester.getRect(plate).bottom, lessThanOrEqualTo(874 - inset - 8));
      expect(tester.widget<EditableText>(editor).focusNode.hasFocus, isTrue);
    }
    await tester.enterText(editor, 'A short profile bio.');
    await tester.pumpAndSettle();
    expect(
      tester.widget<EditableText>(editor).controller.text,
      'A short profile bio.',
    );
    await _captureEdit(
      tester,
      'edit-bio-keyboard-d327',
      '23168:224692',
      keyboard: true,
    );
  });

  testWidgets('photo remains a draft through cancellation, denial and Back', (
    tester,
  ) async {
    final transport = _MockTransport('photo-draft-discard');
    final gateway = HttpAccountMenuGateway(
      transport,
      Uri.parse('https://mock.test/'),
    );
    Result<SelectedImage?> result = Success(_selectedPhoto());
    final choices = <ProfilePhotoSource>[];
    final host = await _open(
      tester,
      (_) => gateway.load(),
      route: '/profile',
      gateway: gateway,
      chooser: (source) async {
        choices.add(source);
        return result;
      },
    );
    unawaited(host.router.push<void>('/account/edit'));
    await tester.pumpAndSettle();
    expect(_avatarImage(tester), isNull);
    await _tapAvatar(tester, source: null);
    expect(choices, isEmpty);
    expect(find.text('Profile photo'), findsOneWidget);
    for (final label in ['Choose photo', 'Take photo']) {
      final button = tester.widget<AppButton>(
        find.widgetWithText(AppButton, label),
      );
      expect(button.icon, isA<AssetAppIcon>());
      expect(button.backgroundColor, productSkin.dark.surfaceContainerHigh);
    }
    await captureProductEvidence(
      tester,
      find.byKey(_capture),
      'edit-photo-source-en-402-1x',
      configuration: {'source': 'Owner-approved D-247 AppSheet'},
    );
    Navigator.of(tester.element(find.text('Choose photo'))).pop();
    await tester.pumpAndSettle();
    expect(find.text('Choose photo'), findsNothing);
    expect(choices, isEmpty);
    await _tapAvatar(tester);
    await _waitForSelection(tester);
    final draft = _avatarImage(tester);
    expect(draft, isA<MemoryImage>());
    expect(transport.posts, isEmpty);
    await tester.runAsync(
      () =>
          precacheImage(draft!, tester.element(find.byType(AccountMenuAvatar))),
    );
    await tester.pumpAndSettle();
    await _captureEdit(
      tester,
      'edit-photo-draft-en-402-1x',
      '23168:224630',
      photoDraft: true,
    );

    result = const Success(null);
    await _tapAvatar(tester);
    expect(_avatarImage(tester), same(draft));
    result = const Failure(ForbiddenFailure());
    await _tapAvatar(tester, source: ProfilePhotoSource.camera);
    expect(_avatarImage(tester), same(draft));
    result = Success(SelectedImage(name: 'invalid.png', bytes: Uint8List(2)));
    await _tapAvatar(tester);
    await _waitForSelection(tester);
    expect(_avatarImage(tester), same(draft));
    expect(choices, [
      ProfilePhotoSource.library,
      ProfilePhotoSource.library,
      ProfilePhotoSource.camera,
      ProfilePhotoSource.library,
    ]);

    host.router.pop();
    await tester.pumpAndSettle();
    expect(host.router.state.uri.path, '/profile');
    expect(_avatarImage(tester), isNull);
    expect(transport.posts, isEmpty);
  });

  testWidgets(
    'photo Save waits for confirmation and retains a failed draft for retry',
    (tester) async {
      final transport = _MockTransport('photo-draft-save');
      final gateway = HttpAccountMenuGateway(
        transport,
        Uri.parse('https://mock.test/'),
      );
      final host = await _open(
        tester,
        (_) => gateway.load(),
        route: '/profile',
        gateway: gateway,
        chooser: (_) async => Success(_selectedPhoto()),
      );
      unawaited(host.router.push<void>('/account/edit'));
      await tester.pumpAndSettle();
      await _tapAvatar(tester);
      await _waitForSelection(tester);
      final draft = _avatarImage(tester);
      expect(draft, isA<MemoryImage>());

      transport.failSave = true;
      transport.saveGate = Completer<void>();
      await _tapSave(tester);
      expect(tester.widget<AppButton>(_saveButton).loading, isTrue);
      expect(host.router.state.uri.path, '/account/edit');
      expect((await _get(transport.account))['avatarPhoto'], isNull);
      transport.saveGate!.complete();
      await tester.pumpAndSettle();
      expect(host.router.state.uri.path, '/account/edit');
      expect(_avatarImage(tester), same(draft));
      expect(transport.posts.single['avatarPhoto'], _png());
      expect(tester.widget<AppButton>(_saveButton).loading, isFalse);

      transport.failSave = false;
      transport.omitConfirmation = true;
      await _tapSave(tester);
      await tester.pumpAndSettle();
      expect(host.router.state.uri.path, '/account/edit');
      expect(_avatarImage(tester), same(draft));

      transport.omitConfirmation = false;
      await _tapSave(tester);
      await tester.pumpAndSettle();
      expect(host.router.state.uri.path, '/profile');
      expect(transport.posts, hasLength(3));
      expect((await _get(transport.account))['avatarPhoto'], _png());
      expect(_avatarImage(tester), isA<MemoryImage>());
      expect(_avatarImage(tester), isNot(same(draft)));
    },
  );

  testWidgets(
    'late selection cannot attach the prior account photo to replacement',
    (tester) async {
      final transport = _MockTransport('photo-replacement-no-write');
      final gateway = HttpAccountMenuGateway(
        transport,
        Uri.parse('https://mock.test/'),
      );
      final waiting = Completer<Result<SelectedImage?>>();
      final replacement = Completer<AccountMenuData>();
      final secondAccount = await gateway.load();
      final host = await _open(
        tester,
        (scope) => scope.userId == 'first'
            ? _get('photo-selection-obsolete')
            : replacement.future,
        gateway: gateway,
        chooser: (_) => waiting.future,
        route: '/profile',
      );
      unawaited(host.router.push<void>('/account/edit'));
      await tester.pumpAndSettle();
      await _tapAvatar(tester);
      expect(
        tester
            .widget<ProfileEditAvatar>(find.byType(ProfileEditAvatar))
            .onChoose,
        isNull,
      );
      host.container.read(sessionScopeProvider.notifier).advance('second');
      await tester.pump();
      replacement.complete(secondAccount);
      waiting.complete(Success(_selectedPhoto()));
      await tester.pumpAndSettle();
      expect(_avatarImage(tester), isNull);
      await _tapSave(tester);
      await tester.pumpAndSettle();
      expect(transport.posts.single.containsKey('avatarPhoto'), isFalse);
    },
  );

  testWidgets(
    'old photo confirmation cannot exit or change the replacement account',
    (tester) async {
      final transport = _MockTransport('photo-upload-from-prior-account');
      final gateway = HttpAccountMenuGateway(
        transport,
        Uri.parse('https://mock.test/'),
      );
      const replacementKey = 'photo-upload-replacement-account';
      final replacementData = await _get(replacementKey);
      final replacement = Completer<AccountMenuData>();
      final host = await _open(
        tester,
        (scope) =>
            scope.userId == 'first' ? gateway.load() : replacement.future,
        route: '/profile',
        gateway: gateway,
        chooser: (_) async => Success(_selectedPhoto()),
      );
      unawaited(host.router.push<void>('/account/edit'));
      await tester.pumpAndSettle();
      await _tapAvatar(tester);
      await _waitForSelection(tester);
      expect(_avatarImage(tester), isA<MemoryImage>());

      transport.saveGate = Completer<void>();
      await _tapSave(tester);
      expect(tester.widget<AppButton>(_saveButton).loading, isTrue);
      host.container.read(sessionScopeProvider.notifier).advance('second');
      await tester.pump();
      replacement.complete(replacementData);
      await tester.pumpAndSettle();
      expect(_avatarImage(tester), isNull);

      transport.saveGate!.complete();
      await tester.pumpAndSettle();
      expect(host.router.state.uri.path, '/account/edit');
      expect(_avatarImage(tester), isNull);
      expect(transport.posts, hasLength(1));
      expect((await _get(transport.account))['avatarPhoto'], _png());
      expect((await _get(replacementKey))['avatarPhoto'], isNull);
    },
  );
}
