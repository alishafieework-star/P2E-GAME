import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;

/// Callers provide localized choice labels; this surface owns no request state.
class AddressKindChoices<T> extends StatelessWidget {
  const AddressKindChoices({
    super.key,
    required this.choices,
    required this.selected,
    this.onChanged,
  });
  final List<({T value, String label, SettingsAccountArtwork artwork})> choices;
  final T selected;
  final ValueChanged<T>? onChanged;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return Wrap(
      spacing: _M.bioLabelPadding,
      runSpacing: _M.bioLabelPadding,
      children: [
        for (final (index, choice) in choices.indexed)
          accountInstanceIdentity(
            context,
            elementId: 'account.address.kind.option-$index',
            componentId: 'account.address-kind-chip',
            sourceNode: '23168:${227399 + index}',
            rawName: 'Chip',
            variants: {'selected': (selected == choice.value).toString()},
            child: Semantics(
              selected: selected == choice.value,
              child: PressAction(
                onPressed: onChanged == null
                    ? null
                    : () => onChanged!(choice.value),
                style: ButtonStyle(
                  minimumSize: const WidgetStatePropertyAll(
                    Size(0, _M.favouriteChipHeight),
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const WidgetStatePropertyAll(
                    EdgeInsetsDirectional.only(
                      start: _M.gamePadding,
                      end: _M.bioInputPadding,
                      top: _M.bioLabelPadding,
                      bottom: _M.bioLabelPadding,
                    ),
                  ),
                  shape: const WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadiusDirectional.all(
                        Radius.circular(_M.favouriteChipRadius),
                      ),
                    ),
                  ),
                  backgroundColor: WidgetStatePropertyAll(
                    selected == choice.value
                        ? SettingsProfileInstanceColors.favouriteSelected
                        : roles.surfaceContainerHigh,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: _M.bioLabelGap,
                  children: [
                    AccountSourceArtwork(choice.artwork),
                    Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: _M.statGap,
                      ),
                      child: Text(
                        choice.label,
                        style:
                            SettingsProfileInstanceText.bioCounter(
                              persian: persian,
                            ).copyWith(
                              color: selected == choice.value
                                  ? SettingsProfileInstanceColors
                                        .favouriteSelectedInk
                                  : roles.onSurfaceBase,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
