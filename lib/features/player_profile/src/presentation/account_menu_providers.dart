import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/session/session.dart';
import '../../../../shared/platform/invite_gallery.dart';
import '../../../../shared/platform/profile_photo.dart';
import '../../../../shared/backend/profile_avatar_media.dart';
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
  (ref) {
    ref.watch(sessionScopeProvider);
    if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
      return null;
    }
    return ref.watch(accountMenuGatewayProvider)?.load();
  },
);

/// Share the confirmed media between Profile and Edit for the current session.
/// A failed/refreshing response cannot publish a previously retained photo.
final accountProfileAvatarImageProvider =
    Provider.autoDispose<ImageProvider<Object>?>((ref) {
      ref.watch(sessionScopeProvider);
      if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
        return null;
      }
      final state = ref.watch(accountMenuDataProvider);
      if (state.isLoading || state.hasError) return null;
      final raw = state.value?['avatarPhoto'];
      if (raw == null) return null;
      try {
        final image = MemoryImage(ProfileAvatarMedia.fromJson(raw).bytes);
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
      final data = ref.watch(accountMenuDataProvider);
      if (data.isLoading) return const AsyncLoading();
      if (data.hasError) return AsyncError(data.error!, data.stackTrace!);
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
