import '../../core/errors/app_failure.dart';
import '../backend/api_client.dart';
import '../backend/json_values.dart';
import 'avatar_ids.dart';
import 'profile.dart';

/// `GET persons/player/profile/Mine`.
final class ApiProfileRepository implements ProfileRepository {
  const ApiProfileRepository(this.client, {this.saved});

  static const path = '/api/persons/player/profile/Mine';
  static const selectAvatarPath = '/api/persons/player/profile/SelectAvatar';

  final ApiClient client;

  /// The device copy of this account's choice, when the account is known.
  final SavedAvatar? saved;

  @override
  Future<Result<Profile>> current() async {
    try {
      final data = jsonMap((await client.get(path)).data);
      if (data == null) return const Failure(ServerFailure());
      final username = jsonText(data['userName']) ?? '';
      final id = jsonInt(data['idAvatar']) ?? 1;
      return Success(
        Profile(
          displayName: jsonText(data['displayName']) ?? username,
          username: username,
          avatar: await saved?.resolve(id) ?? selectionForAvatarId(id),
        ),
      );
    } on AppFailure catch (failure) {
      return Failure(failure);
    }
  }

  /// Sends the choice made during account setup.
  Future<Result<void>> selectAvatar(PlayerAvatarSelection selection) async {
    try {
      await client.post(selectAvatarPath, body: {'id': avatarIdFor(selection)});
      await saved?.save(selection);
      return const Success(null);
    } on AppFailure catch (failure) {
      return Failure(failure);
    }
  }
}
