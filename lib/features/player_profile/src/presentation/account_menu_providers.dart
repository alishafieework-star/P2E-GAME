import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/session/session.dart';
import '../../../../shared/platform/invite_gallery.dart';
import '../../../../shared/platform/profile_photo.dart';
import '../../../../shared/platform/profile_media_cache.dart';
import '../../../../shared/backend/profile_avatar_media.dart';
import '../../../../shared/backend/invite_media.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/retry_policy.dart';
import '../data/account_menu_content_provider.dart';
import '../domain/account_menu_content.dart';
import '../domain/account_menu_data.dart';
import '../domain/account_password.dart';
import '../domain/account_invite_data.dart';
import '../domain/account_destination_models.dart';

final accountMenuGatewayProvider = Provider<AccountMenuGateway?>((_) => null);
final accountPasswordGatewayProvider = Provider<AccountPasswordGateway?>(
  (_) => null,
);
final accountAvatarMediaProvider = Provider<ProfilePhotoPort?>((_) => null);
final profileMediaCacheProvider = Provider<ProfileMediaCache?>((_) => null);

final accountOperationsProvider = Provider<AccountOperations?>((_) => null);
final addAccountSessionProvider = Provider.autoDispose<AddAccountSession?>(
  (_) => null,
);
final accountAdditionAvailableProvider = Provider<bool>((_) => false);
final accountInstalledPackageProvider = FutureProvider.autoDispose
    .family<bool, String>((ref, package) => false);
final accountBookmarksProvider = Provider.autoDispose
    .family<List<LibraryGame>?, String>((ref, languageCode) => null);
final accountGameLaunchProvider =
    Provider<Future<void> Function(String, String)?>((_) => null);
final accountInviteShareProvider = Provider<Future<void> Function(Uri, Rect?)?>(
  (_) => null,
);
final accountInviteShareImageProvider =
    Provider<Future<void> Function(Uint8List, Rect?)?>((_) => null);
final accountInviteGalleryProvider = Provider<InviteGalleryPort?>((_) => null);
final accountMenuLogoutProvider = Provider<Future<void> Function()?>(
  (_) => null,
);

/// Confirmed server logout with local cleanup outstanding (D-241).
class AccountLogoutCleanup extends Notifier<bool> {
  @override
  bool build() => false;
  void update(bool required) => state = required;
}

final accountLogoutCleanupProvider =
    NotifierProvider<AccountLogoutCleanup, bool>(AccountLogoutCleanup.new);
final accountLogoutPreflightProvider = Provider<Future<bool> Function()?>(
  (_) => null,
);
final accountLogoutPendingProvider = FutureProvider.autoDispose<bool>(
  retry: (_, _) => null,
  (ref) async {
    ref.watch(sessionScopeProvider);
    return await ref.watch(accountLogoutPreflightProvider)?.call() ?? false;
  },
);

final accountMenuDataProvider = FutureProvider.autoDispose<AccountMenuData?>(
  retry: retryTransient,
  (ref) async {
    final scope = ref.watch(sessionScopeProvider);
    if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
      return null;
    }
    final gateway = ref.watch(accountMenuGatewayProvider);
    final cache = ref.watch(profileMediaCacheProvider);
    final revision = cache?.revision;
    final data = await gateway?.load();
    bool current() =>
        ref.mounted &&
        ref.read(sessionScopeProvider) == scope &&
        ref.read(sessionControllerProvider) == SessionStatus.signedIn;
    if (data != null && cache != null && revision != null && current()) {
      unawaited(
        cache.recordAvatar(
          data['avatarPhoto'],
          revision: revision,
          stillCurrent: current,
        ),
      );
      unawaited(
        cache.recordInvite(data, revision: revision, stillCurrent: current),
      );
    }
    return data;
  },
);

final accountCachedProfileAvatarProvider =
    FutureProvider.autoDispose<ProfileAvatarMedia?>((ref) async {
      ref.watch(sessionScopeProvider);
      if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
        return null;
      }
      return ref.watch(profileMediaCacheProvider)?.readAvatar();
    });

final accountCachedInviteMediaProvider =
    FutureProvider.autoDispose<InviteMedia?>((ref) async {
      ref.watch(sessionScopeProvider);
      if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
        return null;
      }
      return ref.watch(profileMediaCacheProvider)?.readInvite();
    });

/// Share the confirmed media between Profile and Edit for the current session.
/// A transient connection failure may use the verified account's disk cache.
final accountProfileAvatarImageProvider =
    Provider.autoDispose<ImageProvider<Object>?>((ref) {
      ref.watch(sessionScopeProvider);
      if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
        return null;
      }
      final state = ref.watch(accountMenuDataProvider);
      if (state.isLoading) return null;
      try {
        final raw = state.value?['avatarPhoto'];
        final photo = switch (state.error) {
          OfflineFailure() || NetworkFailure() || TimeoutFailure() =>
            ref.watch(accountCachedProfileAvatarProvider).asData?.value,
          null when raw != null => ProfileAvatarMedia.fromJson(raw),
          _ => null,
        };
        if (photo == null) return null;
        final image = MemoryImage(photo.bytes);
        ref.onDispose(() => unawaited(image.evict()));
        return image;
      } on FormatException {
        return null;
      }
    });

/// Reuse the active account response and a single decoded PNG across the page
/// and its Sheet. Drop held bytes and evict the image on scope/invalidation.
final accountInviteDataProvider =
    Provider.autoDispose<AsyncValue<AccountInviteData?>>((ref) {
      ref.watch(sessionScopeProvider);
      if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
        return const AsyncData(null);
      }
      final data = ref.watch(accountMenuDataProvider);
      if (data.isLoading) return const AsyncLoading();
      if (data.error case final error?) {
        if (error is OfflineFailure ||
            error is NetworkFailure ||
            error is TimeoutFailure) {
          final saved = ref.watch(accountCachedInviteMediaProvider);
          if (saved.isLoading) return const AsyncLoading();
          if (saved.asData?.value case final media?) {
            ref.onDispose(() => unawaited(MemoryImage(media.png).evict()));
            return AsyncData(
              AccountInviteData.from(
                {
                  'inviteSections': const ['invite'],
                  'inviteLink': media.link.toString(),
                  'inviteCode': media.code,
                },
                qrPng: media.png,
                isCached: true,
              ),
            );
          }
        }
        return AsyncError(error, data.stackTrace!);
      }
      final decode = ref.watch(accountInviteDecoderProvider);
      return data.whenData((value) {
        if (value == null) return null;
        final invite = decode(value);
        final png = invite.qrPng;
        if (png != null) {
          ref.onDispose(() {
            unawaited(MemoryImage(png).evict());
          });
        }
        return invite;
      });
    });

/// Typed v2 projection of the shared request, retaining its lifecycle/errors.
/// No second request, sample defaults or authentication inference is introduced.
final accountMenuContentProvider =
    Provider.autoDispose<AsyncValue<AccountMenuContent?>>((ref) {
      final state = ref.watch(accountMenuDataProvider);
      final decode = ref.watch(accountMenuContentDecoderProvider);
      // AsyncValue can retain old data during reload. Do not project an
      // earlier account's identity into replacement loading/error states.
      if (state.isLoading) return const AsyncLoading();
      if (state.hasError) return AsyncError(state.error!, state.stackTrace!);
      return state.whenData((data) => data == null ? null : decode(data));
    });
