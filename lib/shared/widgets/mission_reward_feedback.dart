import 'dart:async';

import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'confirmation_toast.dart';
import 'mission_confetti.dart';

/// Plays the Mission burst and the bottom confirmation for one fresh reward.
void showMissionReward(BuildContext context, {required String message}) {
  ConfirmationToast.show(context, message: message, onDismiss: () {});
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

class _MissionRewardBurst extends StatefulWidget {
  const _MissionRewardBurst({required this.onDone});

  final VoidCallback onDone;

  @override
  State<_MissionRewardBurst> createState() => _MissionRewardBurstState();
}

class _MissionRewardBurstState extends State<_MissionRewardBurst> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(MissionMotion.confettiDuration, widget.onDone);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return IgnorePointer(
      child: MissionConfetti(width: size.width, height: size.height),
    );
  }
}
