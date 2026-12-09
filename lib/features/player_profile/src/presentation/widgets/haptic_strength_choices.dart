import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

/// D-260 provisional choice surface inside the existing AppSheet.
class HapticStrengthChoices<T> extends StatefulWidget {
  const HapticStrengthChoices({
    super.key,
    required this.title,
    required this.selected,
    required this.choices,
  });
  final String title;
  final T selected;
  final Map<T, String> choices;

  @override
  State<HapticStrengthChoices<T>> createState() =>
      _HapticStrengthChoicesState<T>();
}

class _HapticStrengthChoicesState<T> extends State<HapticStrengthChoices<T>> {
  bool _closing = false;

  void _select(T? strength) {
    if (_closing || strength == null) return;
    setState(() => _closing = true);
    Navigator.of(context).pop(strength);
  }

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SettingsProfileInstanceMetrics.bioGap,
      children: [
        Semantics(
          header: true,
          child: Text(
            widget.title,
            style: SettingsProfileInstanceText.volumeTitle(
              persian: Directionality.of(context) == TextDirection.rtl,
            ).copyWith(color: roles.onSurfaceEmphasis),
          ),
        ),
        AppRadioGroup<T>(
          value: widget.selected,
          onChanged: _select,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final entry in widget.choices.entries.indexed)
                AppRadio<T>(
                  elementId: 'account.sound.haptic-strength.option-${entry.$1}',
                  value: entry.$2.key,
                  label: entry.$2.value,
                  enabled: !_closing,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
