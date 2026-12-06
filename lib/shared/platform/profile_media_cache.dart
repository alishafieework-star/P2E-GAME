import '../backend/profile_avatar_media.dart';
import '../backend/invite_media.dart';

/// Stores only approved, server-confirmed media for the active account.
abstract interface class ProfileMediaCache {
  int get revision;

  Future<ProfileAvatarMedia?> readAvatar();
  Future<InviteMedia?> readInvite();

  Future<void> recordAvatar(
    Object? avatar, {
    required int revision,
    required bool Function() stillCurrent,
  });

  Future<void> recordInvite(
    Map<String, Object?> account, {
    required int revision,
    required bool Function() stillCurrent,
  });
}
