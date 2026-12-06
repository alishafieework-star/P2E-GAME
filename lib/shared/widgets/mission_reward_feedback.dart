import 'package:flutter/material.dart';

import 'confirmation_toast.dart';
import 'mission_confetti.dart';

/// Plays the Mission burst and the bottom confirmation for one fresh reward.
void showMissionReward(BuildContext context, {required String message}) {
  ConfirmationToast.show(context, message: message, onDismiss: () {});
  showMissionConfetti(context);
}

/// The shared HTML paper burst. Home claim and Mission rewards both use it.
void showMissionConfetti(BuildContext context) {
  if (MediaQuery.disableAnimationsOf(context)) return;
  final overlay = Overlay.maybeOf(context);
  if (overlay == null) return;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => _MissionRewardBurst(
      onDone: () {
        entry.remove();
      },
    ),
  );
  overlay.insert(entry);
}

class _MissionRewardBurst extends StatelessWidget {
  const _MissionRewardBurst({required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return IgnorePointer(
      child: MissionConfetti(
        width: size.width,
        height: size.height,
        onDone: onDone,
      ),
    );
  }
}
