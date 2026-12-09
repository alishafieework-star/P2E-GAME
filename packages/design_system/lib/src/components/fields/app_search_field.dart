import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../identity/element_identity.dart';
import '../../identity/generated/design_source.g.dart';
import '../../interaction/press_action.dart';
import '../../tokens/generated/components/search_results_tokens.g.dart';
import '../../tokens/generated/components/control_tokens.g.dart';

/// A controlled query input. The caller owns the controller and any focus node.
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    super.key,
    required this.elementId,
    required this.controller,
    required this.hint,
    required this.clearLabel,
    this.leadingIcon,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.runtimeLocator,
  });

  final String elementId, hint, clearLabel;
  final TextEditingController controller;
  final AppIcon? leadingIcon;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged, onSubmitted;
  final bool enabled;
  final UiRuntimeLocator? runtimeLocator;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  final _ownedFocus = FocusNode();
  FocusNode get _focus => widget.focusNode ?? _ownedFocus;

  @override
  void dispose() {
    _ownedFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppSearchField(
      :elementId,
      :runtimeLocator,
      :controller,
      :hint,
      :clearLabel,
      :leadingIcon,
      :onChanged,
      :onSubmitted,
      :enabled,
    ) = widget;
    final locator = UiIdentityScope.resolve(context, override: runtimeLocator);
    final border = OutlineInputBorder(
      borderRadius: const BorderRadiusDirectional.all(
        Radius.circular(SearchResultsTokens.cardRadius),
      ).resolve(Directionality.of(context)),
      borderSide: BorderSide(
        color: SearchResultsTokens.divider.resolve(context),
        width: SearchFieldTokens.border,
      ),
    );
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final filled = value.text.isNotEmpty;
        return ElementIdentity(
          elementId: elementId,
          runtimeLocator: locator,
          componentId: 'field.search',
          structureRef: 'field.search',
          fileKey: DesignSource.legacyGamesFileKey,
          variantId: filled ? '19265:24551' : '19265:24546',
          componentSetId: null,
          rawSetName: 'Search Box',
          rawVariantName: filled ? 'filled' : 'empty',
          variants: {
            'filled': filled.toString(),
            'enabled': enabled.toString(),
          },
          declared: const {},
          resolved: const {},
          child: Semantics(
            label: hint,
            child: TextField(
              controller: controller,
              focusNode: _focus,
              enabled: enabled,
              textInputAction: TextInputAction.search,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              style: SearchFieldTokens.query.copyWith(
                color: SearchResultsTokens.emphasis.resolve(context),
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: SearchFieldTokens.query.copyWith(
                  color: SearchResultsTokens.variant.resolve(context),
                ),
                filled: true,
                fillColor: SearchResultsTokens.card.resolve(context),
                border: border,
                enabledBorder: border,
                focusedBorder: border.copyWith(
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.primary,
                    width: SearchFieldTokens.border,
                  ),
                ),
                constraints: const BoxConstraints(
                  minHeight: SearchFieldTokens.height,
                ),
                contentPadding: EdgeInsetsDirectional.fromSTEB(
                  SearchFieldTokens.inset,
                  SearchResultsTokens.mediaPadVertical,
                  filled
                      ? SearchFieldTokens.clearInset
                      : SearchFieldTokens.inset,
                  SearchResultsTokens.mediaPadVertical,
                ),
                prefixIcon: leadingIcon == null
                    ? null
                    : Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: SearchFieldTokens.inset,
                          end: SearchFieldTokens.gap,
                        ),
                        child: Center(
                          widthFactor: 1,
                          child: ExcludeSemantics(
                            child: SizedBox.square(
                              dimension: SearchFieldTokens.icon,
                              child: leadingIcon,
                            ),
                          ),
                        ),
                      ),
                suffixIcon: filled
                    ? TextFieldTapRegion(
                        child: ElementIdentity(
                          elementId: '$elementId.clear',
                          runtimeLocator: locator?.slot('clear'),
                          componentId: 'field.search',
                          structureRef: 'field.search',
                          fileKey: DesignSource.legacyGamesFileKey,
                          variantId: '19265:24556',
                          componentSetId: null,
                          rawSetName: 'Search Box',
                          rawVariantName: 'Clear',
                          variants: {'slot': 'clear', 'enabled': '$enabled'},
                          declared: const {},
                          resolved: const {},
                          child: PressAction(
                            key: ValueKey('$elementId.clear.hit'),
                            style: TextButton.styleFrom(
                              padding: EdgeInsetsDirectional.zero,
                              minimumSize: const Size.square(
                                kMinInteractiveDimension,
                              ),
                            ),
                            onPressed: enabled
                                ? () {
                                    controller.clear();
                                    onChanged?.call('');
                                    if (mounted) _focus.requestFocus();
                                  }
                                : null,
                            child: Semantics(
                              label: clearLabel,
                              child: SizedBox.square(
                                key: ValueKey('$elementId.clear.visual'),
                                dimension: SearchFieldTokens.clear,
                                child: Center(
                                  child: AssetAppIcon(
                                    AppIconId.close,
                                    style: AppIconStyle.fill,
                                    size: SearchFieldTokens.icon,
                                    color: enabled
                                        ? SearchResultsTokens.emphasis.resolve(
                                            context,
                                          )
                                        : SearchResultsTokens.variant.resolve(
                                            context,
                                          ),
                                    decorative: true,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                    : null,
              ),
            ),
          ),
        );
      },
    );
  }
}
