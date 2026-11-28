import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:mygame_p2e/features/tour/tour.dart';

class GameMissionsDestination extends ConsumerWidget {
  const GameMissionsDestination({super.key, required this.gameId});

  final String gameId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = Localizations.localeOf(context).languageCode;
    final details = ref.watch(gameDetailsProvider(gameId, language));
    final quests = ref.watch(questBoardProvider);
    final progress = ref.watch(
      gamePlayProgressProvider((gameId: gameId, language: language)),
    );
    return GamesTour(
      page: GamesTourPage.missions,
      contentReady:
          details.hasValue &&
          !details.isLoading &&
          !details.hasError &&
          quests.hasValue &&
          !quests.isLoading &&
          !quests.hasError &&
          !progress.isLoading,
      child: GameFollowUpScreen(id: gameId, page: GameFollowUpPage.missions),
    );
  }
}
