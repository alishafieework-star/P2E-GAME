import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

/// Supported source usages, not inferred master variant axes.
enum AccountMenuItemKind {
  profile('23168:224146', 'Item · Your profile'),
  verification('23168:224148', 'Item · Identity verification'),
  addresses('23168:224150', 'Item · Addresses'),
  wallet('23168:224152', 'Item · Wallet'),
  inventory('23168:224154', 'Item · Inventory'),
  games('23168:224156', 'Item · My games'),
  invite('23168:224158', 'Item · Invite friends'),
  settings('23168:224160', 'Item · Settings'),
  help('23168:224162', 'Item · Help & FAQ'),
  signOut('23168:224164', 'Item · Sign out');

  const AccountMenuItemKind(this.sourceNode, this.rawName);
  final String sourceNode, rawName;
}

/// The standard v2 Account row; see settings_menu_item_instance.md.
///
/// This single-owner composition is intentionally kept in the feature. The
/// caller supplies prepared content/actions and remains responsible for the
/// trailing component's own contract and the exact original icon artwork.
class AccountMenuItem extends StatelessWidget {
  const AccountMenuItem({
    super.key,
    required this.elementId,
    required this.label,
    required this.leadingIcon,
    required this.onPressed,
    this.trailing,
    this.kind = AccountMenuItemKind.profile,
  });

  final String elementId;
  final String label;
  final AppIcon leadingIcon;
  final VoidCallback? onPressed;
  final Widget? trailing;
  final AccountMenuItemKind kind;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    assert(
      brightness == Brightness.dark,
      'New Settings Light awaits its source design (D-231).',
    );
    assert(
      trailing == null ||
          const {
            AccountMenuItemKind.verification,
            AccountMenuItemKind.addresses,
            AccountMenuItemKind.wallet,
            AccountMenuItemKind.inventory,
          }.contains(kind),
      'The selected source Menu Item has no trailing badge.',
    );
    final signOut = kind == AccountMenuItemKind.signOut;
    final roles = SkinTheme.of(context).valuesFor(brightness);
    final ink = signOut ? roles.rose500 : roles.onSurfaceEmphasis;
    final persian = Directionality.of(context) == TextDirection.rtl;

    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(context),
      componentId: 'account.menu-item',
      structureRef: 'account.menu-item',
      fileKey: 'fIJ70UuEUkL93YMFsNeket',
      variantId: kind.sourceNode,
      componentSetId: null,
      rawSetName: 'Menu Item',
      rawVariantName: kind.rawName,
      variants: {
        'kind': kind.name,
        'hasTrailing': (trailing != null).toString(),
        'enabled': (onPressed != null).toString(),
      },
      declared: const {},
      resolved: {
        'sourceScope': signOut
            ? 'Dark Sign out instance; master axes unverified'
            : 'standard Dark instance; master axes unverified',
      },
      child: PressAction(
        onPressed: onPressed,
        pressedScale: ButtonMotion.rowPressedScale,
        style: ButtonStyle(
          padding: const WidgetStatePropertyAll(EdgeInsets.zero),
          minimumSize: const WidgetStatePropertyAll(Size.zero),
          foregroundColor: WidgetStatePropertyAll(ink),
          alignment: AlignmentDirectional.centerStart,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: SettingsMenuItemMetrics.minimumHeight,
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: SettingsMenuItemMetrics.paddingInline,
              vertical: SettingsMenuItemMetrics.paddingBlock,
            ),
            child: Row(
              spacing: SettingsMenuItemMetrics.gap,
              children: [
                ExcludeSemantics(
                  child: SizedBox.square(
                    dimension: SettingsMenuItemMetrics.iconExtent,
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: SettingsMenuItemMetrics.iconExtent,
                        color: ink,
                      ),
                      child: leadingIcon.forControl(AppIconStyle.outline),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.start,
                    style: SettingsMenuItemText.label(persian: persian)
                        .copyWith(color: ink),
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
