import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/core/errors/retry_policy.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/mission_flow.dart';
import '../domain/models.dart';
import '../domain/repositories.dart';

part 'providers.g.dart';

@riverpod
QuestsRepository questsRepository(Ref ref) =>
    throw StateError('Missions composition missing');

@Riverpod(retry: retryTransient)
Future<QuestBoard> questBoard(Ref ref) async =>
    switch (await ref.watch(questsRepositoryProvider).board()) {
      Success(:final value) => value,
      Failure(:final error) => throw error,
    };

/// Quests whose [gameId] is this game, in board order (D-124).
@riverpod
List<Quest> gameQuests(Ref ref, String gameId) {
  final quests = ref.watch(questBoardProvider).value?.quests;
  if (quests == null || gameId.isEmpty) return const [];
  return [
    for (final quest in quests)
      if (quest.game.gameId == gameId) quest,
  ];
}

/// Mission tab badge; null while unknown or when nothing needs attention.
@riverpod
int? missionBadgeCount(Ref ref) {
  final count = ref.watch(questBoardProvider).value?.attentionCount ?? 0;
  return count > 0 ? count : null;
}

@riverpod
MissionsRepository missionsRepository(Ref ref) =>
    throw StateError('Missions composition missing');

/// Read model. Transient failures use the shared read policy. Mutations do not.
@Riverpod(retry: retryTransient)
Future<MissionPage> missionPage(Ref ref, String placement) async {
  final result = await ref
      .watch(missionsRepositoryProvider)
      .page(placement: placement);
  return switch (result) {
    Success(:final value) => () {
      if (ref.mounted) ref.invalidate(balanceProvider);
      return value;
    }(),
    Failure(:final error) => throw error,
  };
}

/// One confirmed claim refreshes the shared wallet and the Home quest board.
Future<Result<MissionOperation>> submitMissionClaim(
  Ref ref, {
  required String rewardId,
  required String requestId,
}) async {
  final result = await ref
      .read(missionsRepositoryProvider)
      .claim(rewardId: rewardId, requestId: requestId);
  if (result case Success(:final value) when value.succeeded && ref.mounted) {
    ref.invalidate(balanceProvider);
    ref.invalidate(questBoardProvider);
  }
  return result;
}
