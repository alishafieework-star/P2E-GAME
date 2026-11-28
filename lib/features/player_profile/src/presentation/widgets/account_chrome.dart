import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:p2e_design_system/design_system.dart';

typedef _T = AccountMenuTokens;

/// Glyphs without a matching local Figma export, scoped to D-203.
class AccountGlyph extends StatelessWidget {
  const AccountGlyph(
    this.name, {
    super.key,
    this.color,
    this.size = _T.rowIcon,
  });

  final String name;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/images/account_menu/$name.svg',
    width: size,
    height: size,
    excludeFromSemantics: true,
    colorFilter: ColorFilter.mode(
      color ?? Theme.of(context).colorScheme.onSurface,
      BlendMode.srcIn,
    ),
  );
}

class AccountSubpageBar extends StatelessWidget {
  const AccountSubpageBar({
    super.key,
    required this.backLabel,
    required this.helpLabel,
    required this.onBack,
    required this.onHelp,
  });

  final VoidCallback onBack;
  final VoidCallback? onHelp;
  final String backLabel, helpLabel;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    const style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size.square(_T.closeTarget)),
      padding: WidgetStatePropertyAll(EdgeInsets.zero),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Tooltip(
          message: backLabel,
          child: PressAction(
            style: style,
            onPressed: onBack,
            child: Container(
              width: _T.switchPlate,
              height: _T.switchPlate,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: roles.surfaceContainerBase,
                borderRadius: BorderRadiusDirectional.circular(_T.badgeRadius),
              ),
              child: const AssetAppIcon(
                AppIconId.arrowLeft,
                style: AppIconStyle.outline,
                size: _T.rowIcon,
                decorative: true,
              ),
            ),
          ),
        ),
        Tooltip(
          message: helpLabel,
          child: PressAction(
            style: style,
            onPressed: onHelp,
            child: const AssetAppIcon(
              AppIconId.help,
              style: AppIconStyle.outline,
              size: _T.detailGlyph,
              decorative: true,
            ),
          ),
        ),
      ],
    );
  }
}

/// Inspect a source-specific control without assigning it a Figma component.
class AccountControlIdentity extends StatelessWidget {
  const AccountControlIdentity({
    super.key,
    required this.elementId,
    required this.kind,
    required this.child,
  });

  final String elementId, kind;
  final Widget child;

  @override
  Widget build(BuildContext context) => ElementIdentity(
    elementId: elementId,
    runtimeLocator: UiIdentityScope.resolve(context),
    componentId: 'account.$kind',
    structureRef: 'account.$kind',
    fileKey: '',
    variantId: null,
    componentSetId: null,
    rawSetName: 'Account',
    rawVariantName: kind,
    variants: const {},
    declared: const {'source': 'html-prototype'},
    resolved: const {},
    child: child,
  );
}

class AccountAction extends StatelessWidget {
  const AccountAction({
    super.key,
    required this.elementId,
    required this.label,
    required this.style,
    required this.onPressed,
    this.icon,
    this.paint,
    this.gradient,
  });

  final String elementId, label;
  final TextStyle style;
  final VoidCallback? onPressed;
  final Widget? icon;
  final Color? paint;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) => AccountControlIdentity(
    elementId: elementId,
    kind: 'action',
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: paint,
        gradient: gradient,
        borderRadius: BorderRadiusDirectional.circular(_T.methodRadius),
      ),
      child: PressAction(
        onPressed: onPressed,
        style: const ButtonStyle(
          minimumSize: WidgetStatePropertyAll(
            Size(double.infinity, _T.compactActionHeight),
          ),
          padding: WidgetStatePropertyAll(
            EdgeInsetsDirectional.symmetric(
              horizontal: _T.sectionGap,
              vertical: _T.statGap,
            ),
          ),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: _T.sectionGap,
          children: [
            ?icon,
            Text(label, style: style, textAlign: TextAlign.center),
          ],
        ),
      ),
    ),
  );
}
