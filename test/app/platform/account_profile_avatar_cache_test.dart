import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;
import 'package:mygame_p2e/app/platform/account_managed_cache.dart';
import 'package:mygame_p2e/app/platform/account_profile_media_cache.dart';
import 'package:mygame_p2e/app/platform/game_details_store.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/core/storage/account_json_store.dart';
import 'package:mygame_p2e/core/storage/file_json_store.dart';
import 'package:mygame_p2e/core/storage/memory_json_store.dart';
import 'package:mygame_p2e/core/time/clock.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/shared/backend/profile_avatar_media.dart';
import 'package:mygame_p2e/shared/platform/managed_cache.dart';
import 'package:mygame_p2e/shared/session/session.dart';

class _Gateway implements AccountMenuGateway {
  Object? photo;
  Object? failure;

  @override
  Future<AccountMenuData> load() async {
    if (failure case final error?) throw error;
    return {'avatarPhoto': photo};
  }

  @override
  Future<AccountMenuData> save(AccountMenuData values) =>
      throw UnimplementedError();
}

class _Clock implements Clock {
  DateTime value = DateTime.utc(2026, 12, 1);
  @override
  DateTime now() => value;
}

Future<FileJsonStore> _disk() async {
  final root = await Directory.systemTemp.createTemp('p2e-avatar-cache-');
  addTearDown(() => root.delete(recursive: true));
  return FileJsonStore(Future.value(root));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final png = Uint8List.fromList(
    image.encodePng(image.Image(width: 4, height: 4)),
  );
  final photo = ProfileAvatarMedia.fromSelection(png).toJson();

  test(
    'retention persists and expires unchanged confirmed media at the boundary',
    () async {
      final disk = await _disk();
      final store = AccountJsonStore(disk, 'retention-account');
      final other = AccountJsonStore(disk, 'other-account');
      final clock = _Clock();
      final cache = AccountProfileMediaCache(
        store,
        current: () => true,
        clock: clock,
      );
      await other.write(
        AccountProfileMediaCache.avatarKey,
        'protected other photo',
      );
      expect(await cache.readRetention(), CacheRetention.never);
      await cache.recordAvatar(
        photo,
        revision: cache.revision,
        stillCurrent: () => true,
      );
      await cache.saveRetention(CacheRetention.week);
      await cache.recordInvite(
        {
          'inviteSections': ['invite'],
          'inviteLink': 'https://example.test/confirmed',
          'inviteQrPng': base64Encode(
            image.encodePng(image.Image(width: 64, height: 64)),
          ),
        },
        revision: cache.revision,
        stillCurrent: () => true,
      );
      clock.value = clock.value.add(const Duration(days: 6));
      await cache.recordAvatar(
        photo,
        revision: cache.revision,
        stillCurrent: () => true,
      );
      expect(await cache.readAvatar(), isNotNull);
      clock.value = clock.value.add(const Duration(days: 1));
      expect(await cache.readAvatar(), isNull);
      expect(await cache.readInvite(), isNull);
      expect(await store.read(AccountProfileMediaCache.avatarKey), isNull);
      expect(
        await other.read(AccountProfileMediaCache.avatarKey),
        'protected other photo',
      );
      final reopened = AccountProfileMediaCache(
        store,
        current: () => true,
        clock: clock,
      );
      expect(await reopened.readRetention(), CacheRetention.week);
      await reopened.recordAvatar(
        photo,
        revision: reopened.revision,
        stillCurrent: () => true,
      );
      expect(await reopened.readAvatar(), isNotNull);
    },
  );

  test(
    'legacy media receives an age and Never retains it across long intervals',
    () async {
      final store = MemoryJsonStore();
      final clock = _Clock();
      final cache = AccountProfileMediaCache(
        store,
        current: () => true,
        clock: clock,
      );
      await store.write(AccountProfileMediaCache.avatarKey, jsonEncode(photo));
      await cache.saveRetention(CacheRetention.month);
      expect(
        jsonDecode(
          (await store.read(AccountProfileMediaCache.avatarKey))!,
        )['_cachedAt'],
        clock.now().toIso8601String(),
      );
      clock.value = clock.value.add(const Duration(days: 29));
      expect(await cache.readAvatar(), isNotNull);
      await cache.saveRetention(CacheRetention.never);
      clock.value = clock.value.add(const Duration(days: 400));
      expect(await cache.readAvatar(), isNotNull);
      await cache.saveRetention(CacheRetention.month);
      expect(await cache.readAvatar(), isNull);
      await cache.clear();
      expect(await cache.readRetention(), CacheRetention.month);
    },
  );

  test('confirmed download repairs a corrupt cache and sweep removes corrupt owned media', () async {
    final store = MemoryJsonStore();
    final cache = AccountProfileMediaCache(store, current: () => true);
    await store.write(AccountProfileMediaCache.avatarKey, 'broken envelope');
    await cache.recordAvatar(
      photo,
      revision: cache.revision,
      stillCurrent: () => true,
    );
    expect(await cache.readAvatar(), isNotNull);
    await store.write(AccountProfileMediaCache.inviteKey, 'broken invitation');
    await cache.saveRetention(CacheRetention.week);
    expect(await store.read(AccountProfileMediaCache.inviteKey), isNull);
    expect(await cache.readAvatar(), isNotNull);
  });

  test('a confirmed account photo survives provider rebuild and can be reused offline', () async {
    final store = await _disk();
    final gateway = _Gateway()..photo = photo;
    final container = ProviderContainer(
      overrides: [
        gameDetailsCacheStoreProvider.overrideWithValue(store),
        profileMediaCacheProvider.overrideWith(
          (ref) => ref.watch(accountProfileMediaCacheProvider),
        ),
        accountMenuGatewayProvider.overrideWithValue(gateway),
      ],
    );
    addTearDown(container.dispose);
    final scope = container.read(sessionScopeProvider.notifier);
    scope.advance('first');
    container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedIn);
    final account = container.listen(accountMenuDataProvider, (_, _) {});
    final avatar = container.listen(
      accountProfileAvatarImageProvider,
      (_, _) {},
    );
    addTearDown(account.close);
    addTearDown(avatar.close);
    await container.read(accountMenuDataProvider.future);
    final cache = container.read(accountProfileMediaCacheProvider)!;
    expect((await cache.readAvatar())?.bytes, png);
    expect((avatar.read() as MemoryImage).bytes, png);

    gateway.failure = const OfflineFailure();
    container.invalidate(accountMenuDataProvider);
    await expectLater(
      container.read(accountMenuDataProvider.future),
      throwsA(isA<OfflineFailure>()),
    );
    await container.read(accountCachedProfileAvatarProvider.future);
    await container.pump();
    expect((avatar.read() as MemoryImage).bytes, png);

    final managed = container.read(accountManagedCacheProvider)!;
    final cleared = await managed.clear({ManagedCacheCategory.images});
    expect(cleared.deletedFiles, 1);
    await container.read(accountCachedProfileAvatarProvider.future);
    await container.pump();
    expect(avatar.read(), isNull);

    gateway.failure = null;
    container.invalidate(accountMenuDataProvider);
    await container.read(accountMenuDataProvider.future);
    expect((await cache.readAvatar())?.bytes, png);
    scope.advance('second');
    gateway.failure = const UnauthorizedFailure();
    await expectLater(
      container.read(accountMenuDataProvider.future),
      throwsA(isA<UnauthorizedFailure>()),
    );
    expect(avatar.read(), isNull);
    expect(await cache.readAvatar(), isNull);
    expect(
      await container.read(accountProfileMediaCacheProvider)!.readAvatar(),
      isNull,
    );
  });

  test('Images measures exact file bytes and clears only the selected account photo', () async {
    final disk = await _disk();
    final first = AccountJsonStore(disk, 'first');
    final other = AccountJsonStore(disk, 'other');
    final cache = AccountProfileMediaCache(first, current: () => true);
    await cache.recordAvatar(
      photo,
      revision: cache.revision,
      stillCurrent: () => true,
    );
    final key = AccountProfileMediaCache.avatarKey;
    await other.write(key, 'other-account');
    await first.write('game/en/demo', 'details');
    await first.write('profile/private', 'protected');
    final managed = AccountManagedJsonCache(
      first,
      current: () => true,
      media: cache,
    );
    final bytes = (await first.read(key))!.length;
    final result = await managed.clear({ManagedCacheCategory.images});
    expect(
      result.before.categories
          .singleWhere((entry) => entry.category == ManagedCacheCategory.images)
          .bytes,
      bytes,
    );
    expect(result.deletedBytes, bytes);
    expect(await first.read(key), isNull);
    expect(await first.read('game/en/demo'), 'details');
    expect(await first.read('profile/private'), 'protected');
    expect(await other.read(key), 'other-account');
  });

  test('late photo responses and a server-confirmed removal cannot revive a cleared photo', () async {
    final disk = await _disk();
    final cache = AccountProfileMediaCache(disk, current: () => true);
    final old = cache.revision;
    await cache.recordAvatar(photo, revision: old, stillCurrent: () => true);
    await cache.clear();
    await cache.recordAvatar(photo, revision: old, stillCurrent: () => true);
    expect(await cache.readAvatar(), isNull);
    await cache.recordAvatar(
      photo,
      revision: cache.revision,
      stillCurrent: () => true,
    );
    expect((await cache.readAvatar())?.bytes, png);
    await cache.recordAvatar(
      null,
      revision: cache.revision,
      stillCurrent: () => true,
    );
    expect(await cache.readAvatar(), isNull);
  });

  test(
    'cached invite rotates as one record; Images frees both owned files',
    () async {
      final disk = await _disk();
      final account = AccountJsonStore(disk, 'first');
      final other = AccountJsonStore(disk, 'other');
      final cache = AccountProfileMediaCache(account, current: () => true);
      final qr = image.encodePng(image.Image(width: 64, height: 64));
      final invite = {
        'inviteSections': ['invite'],
        'inviteCode': 'FIRST',
        'inviteLink': 'https://example.test/invite/FIRST',
        'inviteQrPng': base64Encode(qr),
      };
      Future<void> record(Map<String, Object?> data) => cache.recordInvite(
        data,
        revision: cache.revision,
        stillCurrent: () => true,
      );
      await record(invite);
      expect((await cache.readInvite())!.png, qr);
      await record({
        ...invite,
        'inviteLink': 'https://example.test/invite/NEW',
        'inviteQrPng': null,
      });
      expect(await cache.readInvite(), isNull);
      await record({
        ...invite,
        'inviteCode': 'NEW',
        'inviteLink': 'https://example.test/invite/NEW',
      });
      final newInvite = await cache.readInvite();
      expect(newInvite!.code, 'NEW');
      expect(newInvite.link.path, '/invite/NEW');
      await cache.recordAvatar(
        photo,
        revision: cache.revision,
        stillCurrent: () => true,
      );
      await other.write(AccountProfileMediaCache.inviteKey, 'other invite');
      final managed = AccountManagedJsonCache(
        account,
        current: () => true,
        media: cache,
      );
      final expected =
          (await account.read(AccountProfileMediaCache.inviteKey))!.length +
          (await account.read(AccountProfileMediaCache.avatarKey))!.length;
      final revision = cache.revision;
      final result = await managed.clear({ManagedCacheCategory.images});
      expect(result.deletedFiles, 2);
      expect(result.deletedBytes, expected);
      await cache.recordInvite(
        invite,
        revision: revision,
        stillCurrent: () => true,
      );
      expect(await cache.readInvite(), isNull);
      expect(await cache.readAvatar(), isNull);
      expect(
        await other.read(AccountProfileMediaCache.inviteKey),
        'other invite',
      );
    },
  );
}
