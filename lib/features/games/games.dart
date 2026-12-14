/// Games public API: read models, providers, Home sections and game cards.
library;

export 'src/domain/android_game_installer.dart';
export 'src/domain/android_install.dart';
export 'src/domain/game_details.dart';
export 'src/domain/game_details_repository.dart';
export 'src/domain/game_leaderboard.dart';
export 'src/domain/game_play_progress.dart';
export 'src/domain/games_catalog.dart';
export 'src/domain/models.dart';
export 'src/domain/repositories.dart';
export 'src/presentation/android_install_controller.dart';
export 'src/presentation/details/game_details_screen.dart';
export 'src/presentation/details/game_placeholders.dart';

export 'package:mygame_p2e/shared/widgets/event_offer_card.dart';

export 'src/presentation/details/widgets/game_primary_data.dart';
export 'src/presentation/featured_game_hero.dart';
export 'src/presentation/game_details_providers.dart';
export 'src/presentation/game_shelf_section.dart';
export 'src/presentation/games_catalog_providers.dart';
export 'src/presentation/games_catalog_screen.dart';
export 'src/presentation/games_destinations.dart';
export 'src/presentation/games_reel_screen.dart';
export 'src/presentation/game_leaderboard_screen.dart';
export 'src/presentation/providers.dart';

// ADR-DS-02 / D-404: the compact card is L2; games keeps re-exporting it.
export 'package:mygame_p2e/shared/widgets/game_compact_card.dart';

export 'src/presentation/widgets/game_expand_card.dart';
export 'src/presentation/widgets/home_hero_banner.dart';
export 'src/presentation/widgets/game_action_row.dart';

export 'src/stage/html5_game_registry.dart';
export 'src/stage/html5_game_stage.dart';
export 'src/stage/active_game_sessions.dart';
export 'src/stage/game_audio_host.dart' show gameAudioDocumentStartProvider;
