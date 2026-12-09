import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;

/// Layer2 source-instance tabs; callback owns document/scroll state.
class SourceLegalTabs extends StatelessWidget {
  const SourceLegalTabs({
    super.key,
    required this.terms,
    required this.termsLabel,
    required this.privacyLabel,
    required this.onChanged,
  });
  final bool terms;
  final String termsLabel, privacyLabel;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Brightness.dark);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: 'legal.tabs',
      componentId: 'legal.source-tabs',
      sourceNode: '23168:226606',
      rawName: 'Tabs',
      variants: {'selected': terms ? 'Terms' : 'Privacy'},
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: _M.sectionPadding,
          vertical: _M.legalTabPaddingBlock,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: roles.surfaceContainerBase,
            borderRadius: BorderRadiusDirectional.circular(_M.legalTabRadius),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(_M.legalTabPadding),
            child: LayoutBuilder(
              builder: (context, constraints) => Stack(
                children: [
                  Positioned.fill(
                    child: AnimatedAlign(
                      key: const ValueKey('legal.indicator'),
                      alignment: terms
                          ? AlignmentDirectional.centerStart
                          : AlignmentDirectional.centerEnd,
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : HtmlJourneyTokens.legalIndicator,
                      curve: HtmlJourneyTokens.spring,
                      child: SizedBox(
                        width: (constraints.maxWidth - _M.legalTabGap) / 2,
                        height: double.infinity,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: roles.surfaceContainerHighest,
                            borderRadius: BorderRadiusDirectional.circular(
                              _M.legalTabItemRadius,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  IntrinsicHeight(
                    child: Row(
                      spacing: _M.legalTabGap,
                      children: [
                        for (final isTerms in [true, false])
                          Expanded(
                            child: Semantics(
                              selected: terms == isTerms,
                              child: PressAction(
                                key: ValueKey(
                                  isTerms ? 'legal.terms' : 'legal.privacy',
                                ),
                                onPressed: () => onChanged(isTerms),
                                style: const ButtonStyle(
                                  minimumSize: WidgetStatePropertyAll(
                                    Size.zero,
                                  ),
                                  padding: WidgetStatePropertyAll(
                                    EdgeInsets.zero,
                                  ),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minHeight: _M.legalTabMinimum,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsetsDirectional.all(
                                      _M.legalTabPadding,
                                    ),
                                    child: Center(
                                      child: Text(
                                        isTerms ? termsLabel : privacyLabel,
                                        textAlign: TextAlign.center,
                                        style:
                                            (terms == isTerms
                                                    ? SettingsProfileInstanceText.gameStatus(
                                                        persian: persian,
                                                      )
                                                    : SettingsProfileInstanceText.legalInactiveTab(
                                                        persian: persian,
                                                      ))
                                                .copyWith(
                                                  color: terms == isTerms
                                                      ? roles.onSurfaceEmphasis
                                                      : roles.onSurfaceVariant,
                                                ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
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
      ),
    );
  }
}
