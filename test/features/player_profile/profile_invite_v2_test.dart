import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as image;
import 'package:mygame_p2e/app/platform/account_managed_cache.dart';
import 'package:mygame_p2e/app/platform/account_download_cache.dart';
import 'package:mygame_p2e/app/platform/account_profile_media_cache.dart';
import 'package:mygame_p2e/app/platform/game_details_store.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/core/storage/json_store.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/src/data/account_menu_content_codec.dart';
import 'package:mygame_p2e/features/player_profile/src/domain/account_invite_data.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_invite_card.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_invite_groups.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/platform/invite_gallery.dart';
import 'package:mygame_p2e/shared/platform/managed_cache.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:qr/qr.dart';

import '../../support/product_capture.dart';
import '../../../tool/settings/qr_decode_verifier.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';

Future<AccountMenuData> _data(String key, {bool alternate = false}) async {
  final result = await DevMissionsApi.handle(
    MissionsApiRequest(
      method: 'GET',
      path: '/v1/missions/account-menu',
      accountKey: key,
      headers: alternate ? const {'x-mission-fixture': 'beta'} : const {},
    ),
  );
  expect(result.status, 200);
  return Map<String, Object?>.from(jsonDecode(result.body) as Map);
}

class _Gallery implements InviteGalleryPort {
  _Gallery(this.access);
  final Future<bool> Function() access;
  final saved = <Uint8List>[];

  @override
  Future<bool> ensureAccess() => access();

  @override
  Future<void> savePng(Uint8List bytes) async => saved.add(bytes);
}

class _RouteGateway implements AccountMenuGateway {
  const _RouteGateway(this._load);

  final Future<AccountMenuData> Function() _load;

  @override
  Future<AccountMenuData> load() => _load();

  @override
  Future<AccountMenuData> save(AccountMenuData values) =>
      throw UnimplementedError();
}

class _MediaFixtureStore implements ConditionalJsonStore {
  final _entries = <String, String>{};

  @override
  Future<String?> read(String key) async => _entries[key];

  @override
  Future<void> write(String key, String value) async {
    _entries[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _entries.remove(key);
  }

  @override
  Future<List<String>> keys() async => _entries.keys.toList();

  @override
  Future<bool> deleteIfUnchanged(String key, String expected) async {
    if (_entries[key] != expected) return false;
    _entries.remove(key);
    return true;
  }
}

Future<({ProviderContainer container, GoRouter router})> _mount(
  WidgetTester tester,
  Future<AccountMenuData> Function(SessionScope) load, {
  double width = 402,
  double height = 874,
  double scale = 1,
  bool persian = false,
  bool reduced = false,
  bool fromMenu = false,
  Future<void> Function(Uri, Rect?)? share,
  Future<void> Function(Uint8List, Rect?)? shareImage,
  InviteGalleryPort? gallery,
  ConditionalJsonStore? mediaStore,
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  const root = ValueKey('invite.capture');
  final container = ProviderContainer(
    overrides: [
      if (mediaStore != null) ...[
        accountDownloadCacheProvider.overrideWithValue(null),
        gameDetailsCacheStoreProvider.overrideWithValue(mediaStore),
        profileMediaCacheProvider.overrideWith(
          (ref) => ref.watch(accountProfileMediaCacheProvider),
        ),
        accountMenuGatewayProvider.overrideWith(
          (ref) => _RouteGateway(() => load(ref.read(sessionScopeProvider))),
        ),
      ] else
        accountMenuDataProvider.overrideWith(
          (ref) => load(ref.watch(sessionScopeProvider)),
        ),
      accountInviteShareProvider.overrideWithValue(share),
      accountInviteShareImageProvider.overrideWithValue(shareImage),
      accountInviteGalleryProvider.overrideWithValue(gallery),
    ],
  );
  addTearDown(container.dispose);
  container.read(sessionScopeProvider.notifier).advance('first');
  container
      .read(sessionControllerProvider.notifier)
      .update(SessionStatus.signedIn);
  final router = GoRouter(
    initialLocation: fromMenu ? '/account' : '/account/invite',
    routes: [
      GoRoute(
        path: '/account',
        builder: (_, _) => const UiIdentityScope(
          routeName: 'account.menu',
          child: AccountMenuScreen(),
        ),
      ),
      GoRoute(
        path: '/account/invite',
        builder: (_, _) => const UiIdentityScope(
          routeName: 'account.invite',
          child: AccountDestinationScreen(AccountDestination.invite),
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
          key: root,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
              disableAnimations: reduced,
              padding: const EdgeInsets.only(top: 54, bottom: 12),
              viewPadding: const EdgeInsets.only(top: 54, bottom: 12),
            ),
            child: child!,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (container: container, router: router);
}

Finder _button(String id) => find.byWidgetPredicate(
  (widget) => widget is AppButton && widget.elementId == id,
);

Future<void> _decode(WidgetTester tester, Finder qr) async {
  final widget = tester.widget<ProfileInviteQr>(qr);
  final context = tester.element(qr);
  await tester.runAsync(() => precacheImage(widget.image!, context));
  await tester.pumpAndSettle();
  expect(
    tester
        .widget<RawImage>(
          find.descendant(of: qr, matching: find.byType(RawImage)),
        )
        .image,
    isNotNull,
  );
  // Decode the displayed pixels, including source-sized scaling and ClipRRect.
  // Loading a valid PNG alone does not prove that its QR is readable.
  final source = widget.image! as MemoryImage;
  final root = find.byKey(const ValueKey('invite.capture'));
  final boundary = tester.renderObject<RenderRepaintBoundary>(root);
  final rect = tester.getRect(qr).shift(-tester.getTopLeft(root));
  final screenshot = await tester.runAsync(() async {
    final frame = await boundary.toImage(pixelRatio: 1);
    try {
      final bytes = await frame.toByteData(format: ui.ImageByteFormat.png);
      return image.decodePng(bytes!.buffer.asUint8List())!;
    } finally {
      frame.dispose();
    }
  });
  final rendered = image.copyCrop(
    screenshot!,
    x: rect.left.round(),
    y: rect.top.round(),
    width: rect.width.round(),
    height: rect.height.round(),
  );
  expect(decodeQrRaster(rendered), decodeQrPng(source.bytes));
}

void main() {
  testWidgets(
    'verified account opens its saved QR offline and Images cleanup closes the sheet',
    (tester) async {
      final online = await _data('first');
      var offline = false;
      final galleryAccess = Completer<bool>();
      final gallery = _Gallery(() => galleryAccess.future);
      final host = await _mount(
        tester,
        (_) async {
          if (offline) throw const OfflineFailure();
          return online;
        },
        mediaStore: _MediaFixtureStore(),
        gallery: gallery,
      );
      final cache = host.container.read(accountProfileMediaCacheProvider)!;
      final original = (await cache.readInvite())!;
      offline = true;
      host.container.invalidate(accountMenuDataProvider);
      for (var step = 0; step < 6; step++) {
        await tester.pump(const Duration(seconds: 2));
      }
      await tester.pumpAndSettle();
      expect(
        find.text('Showing your saved invitation. Reconnect to refresh it.'),
        findsOneWidget,
      );
      expect(find.byType(ProfileInviteStats), findsNothing);
      await tester.tap(_button('account.invite.show-qr'));
      await tester.pumpAndSettle();
      final sheet = find.byType(ProfileInviteQrSheet);
      expect(sheet, findsOneWidget);
      expect(
        (tester.widget<ProfileInviteQrSheet>(sheet).image as MemoryImage).bytes,
        original.png,
      );
      await _decode(
        tester,
        find.descendant(of: sheet, matching: find.byType(ProfileInviteQr)),
      );
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('invite.capture')),
        'phase03-invite-cache-qr-d345',
        configuration: {
          'source': '23168:225620',
          'scope': 'Last confirmed mock invitation and PNG while offline',
        },
      );

      await tester.tap(_button('account.invite.qr.save'));
      await tester.pump();
      final managed = host.container.read(accountManagedCacheProvider)!;
      final result = await managed.clear({ManagedCacheCategory.images});
      expect(result.deletedFiles, 1);
      await tester.pumpAndSettle();
      galleryAccess.complete(true);
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(gallery.saved, isEmpty);
      expect(_button('account.invite.show-qr'), findsNothing);
      expect(await cache.readInvite(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      host.container.dispose();
    },
  );
  test('mock PNG encodes the exact account link with a quiet zone', () async {
    final first = decodeAccountInviteData(await _data('qr-contract-one'));
    final second = decodeAccountInviteData(
      await _data('qr-contract-two', alternate: true),
    );
    expect(first.link, isNot(second.link));
    expect(first.code, isNot(second.code));
    expect(second.sections, [
      InviteSection.invite,
      InviteSection.activity,
      InviteSection.stats,
      InviteSection.instructions,
    ]);
    expect(second.joined, 0);
    expect(decodeQrPng(first.qrPng!), first.link.toString());
    expect(decodeQrPng(second.qrPng!), second.link.toString());
    final raster = image.decodePng(first.qrPng!)!;
    final matrix = QrImage(
      QrCode(3, QrErrorCorrectLevel.M)..addData(first.link.toString()),
    );
    final module = raster.width ~/ (matrix.moduleCount + 8);
    final center = module ~/ 2;
    expect(raster.getPixel(module * 3, module * 3).r, 255);
    for (var row = 0; row < matrix.moduleCount; row++) {
      for (var column = 0; column < matrix.moduleCount; column++) {
        expect(
          raster
                  .getPixel(
                    (column + 4) * module + center,
                    (row + 4) * module + center,
                  )
                  .r <
              128,
          matrix.isDark(row, column),
          reason: 'module ($column, $row)',
        );
      }
    }
  });

  test(
    'unsupported composition, unsafe link and malformed QR are rejected',
    () {
      for (final data in <AccountMenuData>[
        {
          'inviteSections': ['invite', 'invite'],
        },
        {
          'inviteSections': ['unknown'],
        },
        {'inviteLink': 'https://username:password@example.com/i/one'},
        {'inviteQrPng': 'aGVsbG8='},
        {'invited': -1},
        {
          'inviteRewardsV2': [
            {'kind': 'mission', 'label': 'Mission', 'amount': 200},
          ],
        },
      ]) {
        expect(() => decodeAccountInviteData(data), throwsFormatException);
      }
      final empty = decodeAccountInviteData({});
      expect(empty.sections, isEmpty);
      expect(empty.qrPng, isNull);
    },
  );

  for (final (width, height, scale, persian, name) in [
    (402.0, 874.0, 1.0, false, 'invite-en-402-1x'),
    (402.0, 1645.0, 1.0, false, 'invite-expand-en-402-1x'),
    (320.0, 700.0, 2.0, false, 'invite-en-320-2x'),
    (320.0, 700.0, 2.0, true, 'invite-fa-320-2x'),
  ]) {
    testWidgets('render and QR sheet $name', (tester) async {
      final data = await _data('invite-visual');
      final host = await _mount(
        tester,
        (_) async => data,
        width: width,
        height: height,
        scale: scale,
        persian: persian,
        reduced: persian,
        gallery: _Gallery(() async => true),
        share: (_, _) async {},
        shareImage: (_, _) async {},
      );
      final qr = find.byType(ProfileInviteQr);
      await _decode(tester, qr);
      if (width == 402) {
        expect(tester.getSize(qr), const Size.square(178));
        expect(tester.getTopLeft(find.byType(ProfileInviteCard)).dy, 200);
        expect(tester.getSize(find.byType(ProfileInviteStats)).height, 70);
      }
      expect(find.byType(ProfileInviteStats), findsOneWidget);
      expect(tester.takeException(), isNull);
      final capture = find.byKey(const ValueKey('invite.capture'));
      Rect? signupGlyphBounds;
      if (height == 1645) {
        final signupGlyph = find.byWidgetPredicate(
          (widget) =>
              widget is AccountSourceArtwork &&
              widget.artwork == SettingsAccountArtwork.invite,
        );
        expect(signupGlyph, findsOneWidget);
        expect(tester.getSize(signupGlyph), const Size.square(24));
        final origin = tester.getTopLeft(capture);
        signupGlyphBounds = tester.getRect(signupGlyph).shift(-origin);
      }
      await captureProductEvidence(
        tester,
        capture,
        name,
        configuration: {
          'source': '23168:224992/225306',
          'textScale': scale,
          'language': persian ? 'fa' : 'en',
          if (signupGlyphBounds != null)
            'signupGlyphBounds': [
              signupGlyphBounds.left,
              signupGlyphBounds.top,
              signupGlyphBounds.width,
              signupGlyphBounds.height,
            ],
          'knownDifferences': [
            'server QR payload',
            'P03-SVG-06 original Clipboard and Recruiter glyphs',
            'native OS chrome omitted',
          ],
        },
      );
      final trigger = _button('account.invite.show-qr');
      if (width != 402) await tester.ensureVisible(trigger);
      await tester.pumpAndSettle();
      final before = tester.getTopLeft(trigger);
      await tester.tap(trigger);
      await tester.pumpAndSettle();
      final sheet = find.byType(ProfileInviteQrSheet);
      final overlay = ModalRoute.of(tester.element(sheet))!;
      expect(overlay.barrierColor!.a, closeTo(0.7, 0.001));
      final sheetQr = find.descendant(of: sheet, matching: qr);
      await _decode(tester, sheetQr);
      expect(tester.getSize(sheetQr), const Size.square(238));
      expect(host.router.state.uri.path, '/account/invite');
      expect(tester.takeException(), isNull);
      if (width == 402 && height == 874) {
        expect(tester.getTopLeft(sheet).dy, 374);
        await captureProductEvidence(
          tester,
          find.byKey(const ValueKey('invite.capture')),
          'invite-qr-en-402-1x',
          configuration: {
            'source': '23168:225620',
            'textScale': 1,
            'language': 'en',
            'knownDifferences': [
              'server QR payload',
              'P03-SVG-06 original Clipboard and Recruiter glyphs',
              'native OS chrome omitted',
            ],
          },
        );
      }
      await tester.tapAt(const Offset(6, 40));
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(tester.getTopLeft(trigger), before);
    });
  }

  testWidgets(
    'copy and both share actions use server values; See all stays inactive',
    (tester) async {
      final data = await _data('invite-actions');
      final copies = <String>[];
      final shared = <Uri>[];
      final sharedQr = <Uint8List>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              copies.add((call.arguments as Map)['text'] as String);
            }
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null),
      );
      final host = await _mount(
        tester,
        (_) async => data,
        fromMenu: true,
        share: (link, origin) async {
          expect(origin?.isEmpty, isFalse);
          shared.add(link);
        },
        shareImage: (png, origin) async {
          expect(origin?.isEmpty, isFalse);
          sharedQr.add(png);
        },
      );
      final entry = find.text('Invite friends');
      await tester.ensureVisible(entry);
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(host.router.state.uri.path, '/account/invite');
      await tester.tap(find.byKey(const ValueKey('account.invite.copy-link')));
      await tester.pumpAndSettle();
      expect(copies, [data['inviteLink']]);
      await tester.tap(_button('account.invite.share-link'));
      await tester.pumpAndSettle();
      expect(shared, [Uri.parse(data['inviteLink'] as String)]);
      await tester.tap(_button('account.invite.show-qr'));
      await tester.pumpAndSettle();
      await tester.tap(_button('account.invite.qr.share'));
      await tester.pumpAndSettle();
      expect(sharedQr.single, base64Decode(data['inviteQrPng'] as String));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      final all = find.text('See all 12 invites');
      await tester.ensureVisible(all);
      await tester.tap(all);
      await tester.pumpAndSettle();
      expect(host.router.state.uri.path, '/account/invite');
      expect(find.byType(ProfileInviteQrSheet), findsNothing);
    },
  );

  testWidgets('missing link and image disables actions without fake media', (
    tester,
  ) async {
    await _mount(
      tester,
      (_) async => {
        'inviteSections': ['invite'],
      },
    );
    expect(
      tester.widget<ProfileInviteQr>(find.byType(ProfileInviteQr)).image,
      isNull,
    );
    expect(
      tester.widget<AppButton>(_button('account.invite.show-qr')).onPressed,
      isNull,
    );
    expect(
      tester.widget<AppButton>(_button('account.invite.share-link')).onPressed,
      isNull,
    );
  });

  testWidgets(
    'a truncated server QR stays unavailable until a successful retry',
    (tester) async {
      final data = await _data('invite-gallery-retry');
      final original = base64Decode(data['inviteQrPng'] as String);
      final truncated = base64Encode(original.sublist(0, 33));
      final gallery = _Gallery(() async => true);
      var requests = 0;
      await _mount(
        tester,
        (_) async =>
            ++requests == 1 ? {...data, 'inviteQrPng': truncated} : data,
        gallery: gallery,
      );

      expect(find.byType(ProfileInviteQr), findsNothing);
      expect(_button('account.invite.show-qr'), findsNothing);
      expect(gallery.saved, isEmpty);

      await tester.tap(_button('account.invite.retry'));
      await tester.pumpAndSettle();
      expect(requests, 2);
      await tester.tap(_button('account.invite.show-qr'));
      await tester.pumpAndSettle();
      await tester.tap(_button('account.invite.qr.save'));
      await tester.pumpAndSettle();

      expect(gallery.saved.single, original);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'gallery denial keeps QR open and a retry saves only the server PNG',
    (tester) async {
      final data = await _data('invite-gallery');
      var permission = false;
      final gallery = _Gallery(() async => permission);
      await _mount(tester, (_) async => data, gallery: gallery);
      await tester.tap(_button('account.invite.show-qr'));
      await tester.pumpAndSettle();
      final action = _button('account.invite.qr.save');
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(gallery.saved, isEmpty);
      expect(find.byType(ProfileInviteQrSheet), findsOneWidget);
      permission = true;
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(gallery.saved.single, base64Decode(data['inviteQrPng'] as String));
    },
  );

  testWidgets(
    'permission completing after account switch cannot export previous PNG',
    (tester) async {
      final first = await _data('invite-old');
      final second = await _data('invite-new', alternate: true);
      final decision = Completer<bool>();
      final gallery = _Gallery(() => decision.future);
      final host = await _mount(
        tester,
        (scope) async => scope.userId == 'first' ? first : second,
        gallery: gallery,
      );
      await tester.tap(_button('account.invite.show-qr'));
      await tester.pumpAndSettle();
      await tester.tap(_button('account.invite.qr.save'));
      await tester.pump();
      host.container.read(sessionScopeProvider.notifier).advance('second');
      await tester.pumpAndSettle();
      expect(find.byType(ProfileInviteQrSheet), findsNothing);
      decision.complete(true);
      await tester.pumpAndSettle();
      expect(gallery.saved, isEmpty);
      final card = tester.widget<ProfileInviteCard>(
        find.byType(ProfileInviteCard),
      );
      expect(
        card.link,
        (second['inviteLink'] as String).substring('https://'.length),
      );
      expect(find.text('Rewards'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
