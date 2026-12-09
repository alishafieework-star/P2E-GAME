import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _Metrics = SettingsProfileInstanceMetrics;

class SettingsVolumeRow extends StatefulWidget {
  const SettingsVolumeRow({
    super.key,
    required this.elementId,
    required this.sourceNode,
    required this.label,
    required this.level,
    required this.artwork,
    required this.formatLevel,
    required this.commit,
    this.enabled = true,
  });

  final String elementId, sourceNode, label;
  final int level;
  final SettingsAccountArtwork artwork;
  final String Function(int level) formatLevel;
  final Future<void> Function(int level) commit;
  final bool enabled;

  @override
  State<SettingsVolumeRow> createState() => _SettingsVolumeRowState();
}

class _SettingsVolumeRowState extends State<SettingsVolumeRow> {
  int? _draft;
  bool _saving = false;

  Future<void> _commit(double value) async {
    setState(() => _saving = true);
    try {
      await widget.commit(value.round());
    } finally {
      if (mounted) {
        setState(() {
          _draft = null;
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final level = _draft ?? widget.level;
    final levelLabel = widget.formatLevel(level);
    const primary = SettingsAccountInstanceColors.primary;
    return accountInstanceIdentity(
      context,
      elementId: widget.elementId,
      componentId: 'account.settings-volume-row',
      sourceNode: widget.sourceNode,
      rawName: 'Slider',
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: _Metrics.preferencePaddingInline,
              vertical: _Metrics.volumePaddingBlock,
            ),
            child: Column(
              spacing: _Metrics.bioGap,
              children: [
                Row(
                  spacing: _Metrics.preferenceGap,
                  children: [
                    AccountSourceArtwork(widget.artwork),
                    Expanded(
                      child: Text(
                        widget.label,
                        style: SettingsProfileInstanceText.volumeTitle(
                          persian: persian,
                        ).copyWith(color: roles.onSurfaceEmphasis),
                      ),
                    ),
                    Text(
                      levelLabel,
                      style: SettingsProfileInstanceText.volumeValue(
                        persian: persian,
                      ).copyWith(color: primary),
                    ),
                  ],
                ),
                const SizedBox(height: _Metrics.volumeTrackSlot),
              ],
            ),
          ),
          PositionedDirectional(
            start: _Metrics.preferencePaddingInline,
            end: _Metrics.preferencePaddingInline,
            bottom: 0,
            // The visual center is 24 px from the bottom in the source.
            height: _Metrics.volumePaddingBlock * 2 + _Metrics.volumeTrackSlot,
            child: Semantics(
              label: widget.label,
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  padding: EdgeInsetsDirectional.zero,
                  trackHeight: _Metrics.volumeTrackHeight,
                  trackShape: const _VolumeTrackShape(),
                  activeTrackColor: primary,
                  inactiveTrackColor: roles.color('Surface Container/Highest'),
                  disabledActiveTrackColor: primary,
                  disabledInactiveTrackColor: roles.color(
                    'Surface Container/Highest',
                  ),
                  thumbColor: roles.onSurfaceEmphasis,
                  disabledThumbColor: roles.onSurfaceEmphasis,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: _Metrics.volumeThumbRadius,
                    elevation: 0,
                    pressedElevation: 0,
                  ),
                  tickMarkShape: SliderTickMarkShape.noTickMark,
                  showValueIndicator: ShowValueIndicator.never,
                ),
                child: Slider(
                  key: ValueKey('${widget.elementId}.slider'),
                  value: level.toDouble(),
                  max: 100,
                  divisions: 100,
                  semanticFormatterCallback: (value) =>
                      widget.formatLevel(value.round()),
                  onChanged: _saving || !widget.enabled
                      ? null
                      : (value) => setState(() => _draft = value.round()),
                  onChangeEnd: widget.enabled ? _commit : null,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VolumeTrackShape extends RoundedRectSliderTrackShape {
  const _VolumeTrackShape();

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
    double additionalActiveTrackHeight = 0,
  }) => super.paint(
    context,
    offset,
    parentBox: parentBox,
    sliderTheme: sliderTheme,
    enableAnimation: enableAnimation,
    thumbCenter: thumbCenter,
    secondaryOffset: secondaryOffset,
    isEnabled: isEnabled,
    isDiscrete: isDiscrete,
    textDirection: textDirection,
    additionalActiveTrackHeight: 0,
  );
}
