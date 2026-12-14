import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/core/storage/memory_json_store.dart';
import 'package:mygame_p2e/shared/balance/api_balance_repository.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/profile/api_profile_repository.dart';
import 'package:mygame_p2e/shared/profile/avatar_ids.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';

import '../../support/scripted_api.dart';

void main() {
  test('the captured wallet summary reads Points and Coins', () async {
    final api = scriptedApi({
      ApiBalanceRepository.path: fixtureReply('wallet-summary'),
    });
    final result = await ApiBalanceRepository(api).current();
    expect(
      result,
      isA<Success<Balance>>().having((r) => r.value.points, 'points', 0),
    );
  });

  test('a wallet without a currency row is a failure, never zero', () async {
    final api = scriptedApi({
      ApiBalanceRepository.path: (200, '{"status":200,"data":{"balances":[]}}'),
    });
    expect(await ApiBalanceRepository(api).current(), isA<Failure<Balance>>());
  });

  test('the captured profile keeps the server avatar number', () async {
    final api = scriptedApi({
      ApiProfileRepository.path: fixtureReply('profile-mine'),
    });
    final result = await ApiProfileRepository(api).current();
    final profile = (result as Success<Profile>).value;
    expect(profile.avatar.mode, PlayerAvatarMode.character);
    expect(profile.avatar.character, 3);
  });

  test('the exact local choice wins while the number matches', () async {
    final saved = SavedAvatar(MemoryJsonStore());
    await saved.save(const PlayerAvatarSelection.character(1, theme: 3));
    expect((await saved.resolve(3)).theme, 3);
    expect((await saved.resolve(7)).character, 5);
    expect((await saved.resolve(1)).mode, PlayerAvatarMode.initial);
  });

  test('the avatar choice is sent as 1-10 and saved', () async {
    String? sent;
    final api = scriptedApi({
      ApiProfileRepository.selectAvatarPath: (200, '{"status":200}'),
    }, onSend: (_, body) => sent = jsonEncode(body));
    final saved = SavedAvatar(MemoryJsonStore());
    await ApiProfileRepository(
      api,
      saved: saved,
    ).selectAvatar(const PlayerAvatarSelection.character(11, theme: 2));
    expect(sent, '{"id":$lastAvatarId}');
    expect((await saved.resolve(lastAvatarId)).character, 11);
  });
}
