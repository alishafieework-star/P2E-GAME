import 'dart:convert';

import '../../core/storage/json_store.dart';
import 'profile.dart';

/// D-496: the server keeps a number 1-10 per player, with no art and no
/// colour. 1 is the initial letter (the server default), 2-10 are the first
/// nine characters. The exact choice (character and colour) is also saved on
/// this device and used while it still matches the server number.
const firstCharacterAvatarId = 2, lastAvatarId = 10;

int avatarIdFor(PlayerAvatarSelection selection) =>
    selection.mode == PlayerAvatarMode.initial
    ? 1
    : (selection.character + firstCharacterAvatarId).clamp(
        firstCharacterAvatarId,
        lastAvatarId,
      );

PlayerAvatarSelection selectionForAvatarId(int id) =>
    id >= firstCharacterAvatarId && id <= lastAvatarId
    ? PlayerAvatarSelection.character(id - firstCharacterAvatarId)
    : const PlayerAvatarSelection.initial();

/// The per-account copy of the chosen avatar.
final class SavedAvatar {
  const SavedAvatar(this.store);

  static const key = 'profile-avatar';
  final JsonStore store;

  Future<void> save(PlayerAvatarSelection selection) =>
      store.write(key, jsonEncode(selection.toJson()));

  Future<PlayerAvatarSelection> resolve(int serverId) async {
    try {
      final raw = await store.read(key);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, Object?>) {
          final local = PlayerAvatarSelection.fromJson(decoded);
          if (avatarIdFor(local) == serverId) return local;
        }
      }
    } on FormatException {
      // A damaged copy falls back to the server number.
    }
    return selectionForAvatarId(serverId);
  }
}
