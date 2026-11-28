import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/widgets/player_avatar.dart';
import 'package:p2e_design_system/design_system.dart';

/// Remembered-account row on Auth Entry.
///
/// [label] is the account string already stored for this device. It is shown
/// unchanged (D-058). The invisible bidi marks keep that string's digit order
/// in RTL; they do not add, remove or regroup characters. Number-Large is the
/// text style whose letter-spacing is 0, so the digits do not collide.
class ContinueAsCard extends StatelessWidget {
  const ContinueAsCard({
    super.key,
    required this.label,
    required this.continueLabel,
    required this.notYouLabel,
    this.onContinue,
    this.onNotYou,
  });

  final String label;
  final String continueLabel;
  final String notYouLabel;
  final VoidCallback? onContinue;
  final VoidCallback? onNotYou;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final wrapLabel =
        Directionality.of(context) == TextDirection.rtl ||
        MediaQuery.textScalerOf(context).scale(1) > 1;
    return Material(
      color: roles.color('Surface Container/High'),
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(
          Radius.circular(AuthEntryTokens.pillRadius),
        ),
        side: BorderSide(
          color: roles.color('Outline/Variant'),
          width: AuthEntryTokens.bodyStroke,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            child: _ContinueTap(
              onTap: onContinue,
              label: continueLabel,
              value: label,
              child: Padding(
                padding: const EdgeInsetsDirectional.all(
                  AuthEntryTokens.bonusInset,
                ),
                child: Row(
                  children: [
                    PlayerAvatar(
                      letter: label,
                      theme: 0,
                      size: PlayerAvatarSize.medium,
                    ),
                    const SizedBox(width: AuthEntryTokens.socialGap),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            continueLabel,
                            maxLines: wrapLabel ? null : 1,
                            overflow: wrapLabel ? null : TextOverflow.ellipsis,
                            style: AuthTextTokens
                                .byName['English/Muted/Label-Small']!
                                .copyWith(
                                  color: roles.color('On Surface/Variant'),
                                ),
                          ),
                          Text(
                            key: const ValueKey('auth.continue-as.label'),
                            '\u2066$label\u2069',
                            maxLines: wrapLabel ? null : 1,
                            overflow: wrapLabel ? null : TextOverflow.ellipsis,
                            style: AuthTextTokens
                                .byName['English/Baseline/Number-Large']!
                                .copyWith(
                                  color: roles.color('On Surface/Emphasis'),
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          TextButton(
            key: const ValueKey('auth.not-you'),
            style: TextButton.styleFrom(
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              foregroundColor: roles.actionAccent,
              textStyle: AuthTextTokens.byName['English/Baseline/Label-Small'],
              padding: const EdgeInsetsDirectional.all(
                AuthEntryTokens.bonusInset,
              ),
            ),
            onPressed: onNotYou,
            child: Text(notYouLabel),
          ),
          const SizedBox(width: AuthEntryTokens.bonusInset),
        ],
      ),
    );
  }
}

class _ContinueTap extends StatefulWidget {
  const _ContinueTap({
    required this.onTap,
    required this.label,
    required this.value,
    required this.child,
  });

  final VoidCallback? onTap;
  final String label;
  final String value;
  final Widget child;

  @override
  State<_ContinueTap> createState() => _ContinueTapState();
}

class _ContinueTapState extends State<_ContinueTap> {
  bool down = false;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      enabled: widget.onTap != null,
      label: widget.label,
      value: widget.value,
      child: Listener(
        onPointerDown: widget.onTap == null
            ? null
            : (_) => setState(() => down = true),
        onPointerUp: (_) => setState(() => down = false),
        onPointerCancel: (_) => setState(() => down = false),
        child: AnimatedScale(
          scale: down && !reduced ? ButtonMotion.rowPressedScale : 1,
          duration: reduced ? Duration.zero : ButtonMotion.pressDuration,
          curve: ButtonMotion.curve,
          child: InkWell(
            excludeFromSemantics: true,
            onTap: widget.onTap,
            child: ExcludeSemantics(child: widget.child),
          ),
        ),
      ),
    );
  }
}
