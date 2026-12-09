import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../../shared/widgets/page_entrance_aware.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

enum ProfilePlayRing {
  action(
    SettingsAccountArtwork.playTrackAction,
    SettingsAccountArtwork.playArcAction,
    SettingsAccountInstanceColors.primary,
    .85,
  ),
  puzzle(
    SettingsAccountArtwork.playTrackPuzzle,
    SettingsAccountArtwork.playArcPuzzle,
    SettingsProfileInstanceColors.playPuzzle,
    .536842,
  ),
  sports(
    SettingsAccountArtwork.playTrackSports,
    SettingsAccountArtwork.playArcSports,
    SettingsProfileInstanceColors.playSports,
    .447368,
  ),
  casual(
    SettingsAccountArtwork.playTrackCasual,
    SettingsAccountArtwork.playArcCasual,
    SettingsProfileInstanceColors.playCasual,
    .402631,
  );

  const ProfilePlayRing(
    this.track,
    this.arc,
    this.color,
    this.referenceFraction,
  );
  final SettingsAccountArtwork track, arc;
  final Color color;
  // Measured clockwise sweep of the respective original Figma arc.
  final double referenceFraction;
}

/// D-248. Tracks and reference arcs retain their original Figma exports.
class ProfilePlayRings extends StatefulWidget {
  const ProfilePlayRings({super.key, required this.fractions});
  final Map<ProfilePlayRing, double> fractions;

  @override
  State<ProfilePlayRings> createState() => _ProfilePlayRingsState();
}

class _ProfilePlayRingsState extends State<ProfilePlayRings>
    with SingleTickerProviderStateMixin, PageEntranceAware {
  late final _motion = AnimationController(
    vsync: this,
    duration: AccountMenuTokens.pagePush,
  );
  Map<ProfilePlayRing, double> _from = const {};
  bool? _reduced;
  bool _pending = false;
  @override
  void onPageEntered() => _play();
  void _play() {
    if (_reduced == true) {
      _pending = false;
      _motion.value = 1;
    } else if (_pending && pageIsVisible) {
      _pending = false;
      _motion.forward(from: 0);
    }
  }

  double _at(ProfilePlayRing ring, Map<ProfilePlayRing, double> target) =>
      lerpDouble(
        _from[ring] ?? 0,
        target[ring] ?? 0,
        AccountMenuTokens.enterCurve.transform(_motion.value),
      )!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    final first = _reduced == null;
    _reduced = reduced;
    if (reduced) {
      _motion.value = 1;
    } else if (first && widget.fractions.isNotEmpty) {
      _pending = true;
      _play();
    }
  }

  @override
  void didUpdateWidget(ProfilePlayRings oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (mapEquals(widget.fractions, oldWidget.fractions)) return;
    _from = {
      for (final ring in ProfilePlayRing.values)
        ring: _at(ring, oldWidget.fractions),
    };
    if (_reduced == true) {
      _motion.value = 1;
    } else {
      _motion.stop();
      _motion.value = 0;
      _pending = true;
      _play();
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: AnimatedBuilder(
      animation: _motion,
      builder: (context, _) => Stack(
        alignment: Alignment.center,
        children: [
          for (final ring in ProfilePlayRing.values)
            if (widget.fractions.containsKey(ring) ||
                (_motion.isAnimating && (_from[ring] ?? 0) > 0))
              _Ring(ring: ring, fraction: _at(ring, widget.fractions)),
        ],
      ),
    ),
  );
}

class _Ring extends StatelessWidget {
  const _Ring({required this.ring, required this.fraction});
  final ProfilePlayRing ring;
  final double fraction;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: ring.track.width,
    child: Stack(
      alignment:
          Alignment.topRight, // PHYSICAL: the source arc starts at 12 o'clock.
      children: [
        AccountSourceArtwork(ring.track),
        if (fraction == ring.referenceFraction)
          AccountSourceArtwork(ring.arc)
        else if (fraction > 0)
          ClipPath(
            clipper: _ClockwiseClip(fraction),
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(ring.color, BlendMode.srcIn),
              child: AccountSourceArtwork(ring.track),
            ),
          ),
      ],
    ),
  );
}

class _ClockwiseClip extends CustomClipper<Path> {
  const _ClockwiseClip(this.fraction);
  final double fraction;

  @override
  Path getClip(Size size) {
    if (fraction == 1) return Path()..addRect(Offset.zero & size);
    final center = size.center(Offset.zero);
    return Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(
        Rect.fromCircle(center: center, radius: size.longestSide),
        -math.pi / 2,
        math.pi * 2 * fraction,
        false,
      )
      ..close();
  }

  @override
  bool shouldReclip(_ClockwiseClip oldClipper) =>
      oldClipper.fraction != fraction;
}
