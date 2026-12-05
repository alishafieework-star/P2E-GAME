import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

typedef _Metrics = SettingsProfileInstanceMetrics;

class SettingsChoiceMark extends StatelessWidget {
  const SettingsChoiceMark({super.key, required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return Container(
      width: _Metrics.settingsChoiceExtent,
      height: _Metrics.settingsChoiceExtent,
      padding: const EdgeInsetsDirectional.all(
        _Metrics.settingsChoiceInset - _Metrics.settingsChoiceBorder,
      ),
      decoration: BoxDecoration(
        color: selected ? roles.surfaceContainerHigh : null,
        border: Border.all(
          color: roles.color('Outline/Base'),
          width: _Metrics.settingsChoiceBorder,
        ),
        borderRadius: BorderRadiusDirectional.circular(
          _Metrics.settingsChoiceRadius,
        ),
      ),
      // Container adds the border thickness to its own padding.
      child: selected
          ? DecoratedBox(
              decoration: BoxDecoration(
                color: roles.onSurfaceEmphasis,
                borderRadius: BorderRadiusDirectional.circular(
                  _Metrics.settingsChoiceRadius - _Metrics.settingsChoiceInset,
                ),
              ),
            )
          : null,
    );
  }
}
