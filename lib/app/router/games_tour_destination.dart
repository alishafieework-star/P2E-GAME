import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/games/games.dart';
import '../../features/tour/tour.dart';

class GamesTourDestination extends ConsumerWidget {
  const GamesTourDestination({
    super.key,
    required this.page,
    required this.child,
    this.gameId,
  }) : assert(
         gameId != null ||
             (page != GamesTourPage.about && page != GamesTourPage.reviews),
       );

  final GamesTourPage page;
  final Widget child;
  final String? gameId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = Localizations.localeOf(context).languageCode;
    final ready = switch (page) {
      GamesTourPage.games || GamesTourPage.studio => _loaded(
        ref.watch(gamesCatalogProvider(language)),
      ),
      GamesTourPage.downloads => ref.watch(
        gamesDownloadsTourReadyProvider(language),
      ),
      GamesTourPage.about || GamesTourPage.reviews => _loaded(
        ref.watch(gameDetailsProvider(gameId!, language)),
      ),
      GamesTourPage.missions || GamesTourPage.campaign => true,
    };
    return GamesTour(page: page, contentReady: ready, child: child);
  }

  bool _loaded(AsyncValue<Object?> state) =>
      state.hasValue && !state.isLoading && !state.hasError;
}
