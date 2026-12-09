import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _T = SettingsProfileInstanceText;

class DailyLimitStepButton extends StatelessWidget {
  const DailyLimitStepButton({
    super.key,
    required this.id,
    required this.description,
    required this.symbol,
    required this.onPressed,
  });

  final String id;
  final String description;
  final String symbol;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return Semantics(
      label: description,
      excludeSemantics: true,
      button: true,
      enabled: onPressed != null,
      onTap: onPressed,
      child: Material(
        color: roles.surfaceContainerHighest,
        shape: const CircleBorder(),
        child: InkWell(
          key: ValueKey('account.responsible-play.daily-limit.$id'),
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox.square(
            dimension: _M.passwordOptionIconTile,
            child: Center(
              child: Text(
                symbol,
                style: _T
                    .pageTitle(
                      persian: Directionality.of(context) == TextDirection.rtl,
                    )
                    .copyWith(
                      color: onPressed == null
                          ? roles.onSurfaceMuted
                          : roles.onSurfaceBase,
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DailyLimitQuickPick extends StatelessWidget {
  const DailyLimitQuickPick({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelect,
  });

  final String label;
  final bool selected;
  final VoidCallback? onSelect;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final border = BorderRadiusDirectional.circular(_M.responsibleChipRadius);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected
            ? SettingsAccountInstanceColors.primaryContainer
            : roles.surfaceContainerHigh,
        borderRadius: border,
        child: InkWell(
          borderRadius: border.resolve(Directionality.of(context)),
          onTap: onSelect,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: _M.invitePageInline,
              vertical: _M.storageChartGap,
            ),
            child: Text(
              label,
              style: _T
                  .responsibleChip(
                    persian: Directionality.of(context) == TextDirection.rtl,
                  )
                  .copyWith(
                    color: selected
                        ? SettingsAccountInstanceColors.primary
                        : roles.onSurfaceBase,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
