import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

class ProfileFavouriteGames extends StatelessWidget {
  const ProfileFavouriteGames({
    super.key,
    required this.elementId,
    required this.heading,
    required this.options,
    required this.selected,
    required this.onToggle,
  });

  final String elementId, heading;
  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String>? onToggle;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.profile-favourites',
      sourceNode: '23168:224781',
      rawName: 'Favourite games',
      variants: {'enabled': (onToggle != null).toString()},
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SettingsProfileInstanceMetrics.bioGap,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: SettingsProfileInstanceMetrics.bioLabelPadding,
            ),
            child: Text(
              heading,
              style: SettingsProfileInstanceText.bioLabel(persian: persian)
                  .copyWith(color: roles.onSurfaceEmphasis),
            ),
          ),
          Wrap(
            spacing: SettingsProfileInstanceMetrics.favouriteChipGap,
            runSpacing: SettingsProfileInstanceMetrics.favouriteChipRunGap,
            children: [
              for (final (index, option) in options.indexed)
                Semantics(
                  key: ValueKey('$elementId.option.$index'),
                  selected: selected.contains(option),
                  child: PressAction(
                    onPressed: onToggle == null
                        ? null
                        : () => onToggle!(option),
                    style: ButtonStyle(
                      minimumSize: const WidgetStatePropertyAll(
                        Size(
                          0,
                          SettingsProfileInstanceMetrics.favouriteChipHeight,
                        ),
                      ),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: const WidgetStatePropertyAll(
                        EdgeInsetsDirectional.only(
                          start: SettingsProfileInstanceMetrics
                              .favouriteChipPaddingStart,
                          end: SettingsProfileInstanceMetrics
                              .favouriteChipPaddingEnd,
                          top: SettingsProfileInstanceMetrics
                              .favouriteChipPaddingBlock,
                          bottom: SettingsProfileInstanceMetrics
                              .favouriteChipPaddingBlock,
                        ),
                      ),
                      shape: const WidgetStatePropertyAll(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadiusDirectional.all(
                            Radius.circular(
                              SettingsProfileInstanceMetrics
                                  .favouriteChipRadius,
                            ),
                          ),
                        ),
                      ),
                      backgroundColor: WidgetStatePropertyAll(
                        selected.contains(option)
                            ? SettingsProfileInstanceColors.favouriteSelected
                            : roles.surfaceContainerHigh,
                      ),
                    ),
                    child: Text(
                      option,
                      style:
                          SettingsProfileInstanceText.favouriteChip(
                            persian: persian,
                          ).copyWith(
                            color: selected.contains(option)
                                ? SettingsProfileInstanceColors
                                      .favouriteSelectedInk
                                : roles.onSurfaceBase,
                          ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
