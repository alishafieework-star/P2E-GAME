import 'package:flutter/widgets.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';

import '../domain/models.dart';
import 'android_install_controller.dart';

extension GameAccessLabel on GameAccess {
  String label(AppLocalizations strings) => switch (this) {
    GameAccess.freeToPlay => strings.homeFreeToPlay,
    GameAccess.inAppPurchases => strings.homeInAppPurchases,
  };
}

/// Network artwork for a sample or remote image URL.
ImageProvider artwork(Uri uri) => NetworkImage(uri.toString());

String? androidTransferLabel(
  AppLocalizations strings,
  AndroidInstallView? view,
) {
  if (view?.isDownloadPaused == true) return strings.gameInstallPaused;
  return switch (view?.phase) {
    AndroidInstallPhase.queued => strings.gameInstallQueued,
    AndroidInstallPhase.downloading => strings.gameInstallDownloading,
    AndroidInstallPhase.installing => strings.gameInstallInstalling,
    _ => null,
  };
}
