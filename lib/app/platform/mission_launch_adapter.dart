import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/shared/navigation/responsible_game_launch.dart';

import 'app_navigator.dart';
import 'partner_web_app_page.dart';

/// The backend resolves the actual target; UI hints never select another game.
final class Html5MissionLaunch implements MissionLaunchPort {
  const Html5MissionLaunch({
    required this.resolver,
    required this.accountEpoch,
    required this.isSignedIn,
  });
  final MissionLaunchResolver resolver;
  final int Function() accountEpoch;
  final bool Function() isSignedIn;
  @override
  Future<void> launch({required String targetId, required String kind}) async {
    final context = AppNavigator.current;
    if (context == null) throw const BusinessFailure('launch_unavailable');
    if (!isSignedIn()) throw const UnauthorizedFailure();
    final epoch = accountEpoch();
    final resolved = await resolver.resolve(targetId);
    if (!context.mounted || !isSignedIn() || accountEpoch() != epoch) return;
    if (resolved case Failure(:final error)) throw error;
    final target = (resolved as Success<MissionLaunchTarget>).value;
    if (target.kind == MissionLaunchKind.web) {
      await PartnerWebAppPage.open(context, target.url!);
      return;
    }
    if (target.kind == MissionLaunchKind.html5) {
      await Html5GameStage.open(
        context,
        gameId: target.id,
        url: target.url!,
        gameName: target.name,
      );
      return;
    }
    final installer = ProviderScope.containerOf(context)
        .read(androidGameInstallerProvider);
    if (!await installer.isAvailable()) {
      throw const BusinessFailure('launch_unavailable');
    }
    final installed = await installer.installed(target.packageName!);
    if (!context.mounted || !isSignedIn() || accountEpoch() != epoch) return;
    if (installed == null) throw const BusinessFailure('app_not_installed');
    if (!await allowResponsibleGameLaunch(context) || !context.mounted) return;
    if (!isSignedIn() || accountEpoch() != epoch) return;
    await installer.launch(target.packageName!);
  }
}
