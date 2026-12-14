import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/signed_in_account_tokens.dart';
import 'package:p2e_design_system/design_system.dart';

/// Master Signed-in Account (`21056:1607`): the account being signed in to,
/// with a Change action.
///
/// Presentational (L2): label, phone number (or email) and initial arrive
/// display-ready (D-049). Additive: `PasswordAccountCard`, `ContinueAsCard`
/// and `AccountSwitcherRow` migrate separately.
class SignedInAccountCard extends StatelessWidget {
  const SignedInAccountCard({
    super.key,
    required this.elementId,
    required this.initial,
    required this.label,
    required this.identifier,
    required this.changeLabel,
    this.onChange,
    this.onTap,
    this.tapLabel,
    this.identifierKey,
    this.changeKey,
    this.runtimeLocator,
  }) : assert(initial != '' && label != '' && identifier != '');

  final String elementId, initial, label, identifier, changeLabel;
  final VoidCallback? onChange;

  /// Optional press on the avatar and text area (for example Continue as).
  /// [tapLabel] is its spoken label; the press scale follows the shared row
  /// motion and respects reduced motion.
  final VoidCallback? onTap;
  final String? tapLabel;
  final Key? identifierKey, changeKey;
  final UiRuntimeLocator? runtimeLocator;

  @override
  Widget build(BuildContext context) {
    final persian = AppLocaleProfile.of(context).usesArabicScript;
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final family = BundledTypography.family(persian: persian);
    TextStyle text(
      double size,
      FontWeight weight,
      double line,
      double tracking,
      Color color,
    ) => BundledTypography.resolve(
      TextStyle(
        fontFamily: family,
        fontFamilyFallback: BundledTypography.fallbackFor(persian: persian),
        fontSize: size,
        fontWeight: weight,
        height: line / size,
        letterSpacing: tracking,
        color: color,
        decoration: TextDecoration.none,
      ),
    );
    final wrap =
        Directionality.of(context) == TextDirection.rtl ||
        MediaQuery.textScalerOf(context).scale(1) > 1;
    final avatar = SizedBox.square(
      dimension: SignedInAccountTokens.avatarCell,
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: roles.color('Countainer/Purple'),
            borderRadius: const BorderRadius.all(
              Radius.circular(SignedInAccountTokens.avatarRadius),
            ),
          ),
          child: SizedBox.square(
            dimension: SignedInAccountTokens.avatar,
            child: Center(
              child: Text(
                initial,
                style: text(
                  20,
                  FontWeight.w600,
                  26,
                  SignedInAccountTokens.avatarTracking(persian: persian),
                  roles.color('Primary/Purple'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final info = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: SignedInAccountTokens.infoGap(persian: persian),
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: SignedInAccountTokens.labelHeight,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              label,
              key: const ValueKey('signed-in-label'),
              maxLines: wrap ? null : 1,
              overflow: wrap ? null : TextOverflow.ellipsis,
              style: text(
                14,
                FontWeight.w500,
                18,
                SignedInAccountTokens.tracking14(persian: persian),
                roles.color('On Surface/Variant'),
              ),
            ),
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: SignedInAccountTokens.phoneHeight,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              // Bidi isolate keeps the stored string's digit order (D-058).
              '\u2066$identifier\u2069',
              key: identifierKey ?? const ValueKey('signed-in-identifier'),
              maxLines: wrap ? null : 1,
              overflow: wrap ? null : TextOverflow.ellipsis,
              style: text(
                SignedInAccountTokens.phoneSize(persian: persian),
                FontWeight.w600,
                20,
                0,
                roles.color('On Surface/Emphasis'),
              ),
            ),
          ),
        ),
      ],
    );
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'signed-in.account',
      structureRef: 'signed-in.account',
      fileKey: DesignSource.masterFileKey,
      variantId: persian ? '21056:1577' : '19866:52143',
      componentSetId: '21056:1607',
      rawSetName: 'Signed-in Account',
      rawVariantName: 'Language=${persian ? 'FA' : 'EN'}',
      variants: const {},
      resolved: const {},
      declared: const {},
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: roles.color('Surface Container/Base'),
          borderRadius: const BorderRadius.all(
            Radius.circular(SignedInAccountTokens.radius),
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(
            SignedInAccountTokens.padding,
          ),
          child: Row(
            spacing: SignedInAccountTokens.gap,
            children: [
              Expanded(
                child: _Press(
                  onTap: onTap,
                  label: tapLabel,
                  value: identifier,
                  child: Row(
                    spacing: SignedInAccountTokens.gap,
                    children: [
                      ExcludeSemantics(child: avatar),
                      Expanded(child: MergeSemantics(child: info)),
                    ],
                  ),
                ),
              ),
              AppButton(
                key: changeKey,
                elementId: '$elementId.change',
                label: changeLabel,
                size: AppButtonSize.small,
                type: AppButtonType.text,
                tone: AppButtonTone.accent,
                onPressed: onChange,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Press extends StatefulWidget {
  const _Press({
    required this.onTap,
    required this.label,
    required this.value,
    required this.child,
  });

  final VoidCallback? onTap;
  final String? label;
  final String value;
  final Widget child;

  @override
  State<_Press> createState() => _PressState();
}

class _PressState extends State<_Press> {
  bool down = false;

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap;
    if (onTap == null) return widget.child;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      label: widget.label,
      value: widget.value,
      child: Listener(
        onPointerDown: (_) => setState(() => down = true),
        onPointerUp: (_) => setState(() => down = false),
        onPointerCancel: (_) => setState(() => down = false),
        child: AnimatedScale(
          scale: down && !reduced ? ButtonMotion.rowPressedScale : 1,
          duration: reduced ? Duration.zero : ButtonMotion.pressDuration,
          curve: ButtonMotion.curve,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: ExcludeSemantics(child: widget.child),
          ),
        ),
      ),
    );
  }
}
