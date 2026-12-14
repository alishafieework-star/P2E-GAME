import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../identity/element_identity.dart';
import '../../identity/generated/design_source.g.dart';
import '../../interaction/press_action.dart';
import '../../tokens/button_motion.dart';
import '../../theme/bundled_typography.dart';
import '../../theme/skin_theme.dart';
import '../../tokens/generated/collection_tokens.g.dart';

/// [master] follows Master Section Header `21031:373` (title note, context and
/// a 14px accent text action, no chevron); opt-in until call sites migrate in
/// separate Before/After PRs (P4/FAM-16).
enum AppSectionHeaderPresentation { standard, shop, master }

/// Provisional section title with an optional trailing text action.
/// Source: detached frame 18533:4266, and the two-tone Game Details headers
/// (D-101, D-121, E-114).
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.elementId,
    this.presentation = AppSectionHeaderPresentation.standard,
    this.title = '',
    this.lead,
    this.subject,
    this.showMark = false,
    this.badge,
    this.actionLabel,
    this.onAction,
    this.actionChevron = true,
    this.runtimeLocator,
    this.titleNote,
    this.context,
  }) : assert(
         (titleNote == null && context == null) ||
             presentation == AppSectionHeaderPresentation.master,
         'Title note and context belong to the master presentation.',
       ),
       assert(
         presentation != AppSectionHeaderPresentation.shop ||
             (subject == null &&
                 !showMark &&
                 !actionChevron &&
                 actionLabel != null),
         'Shop has only a one-tone title and a non-chevron action.',
       ),
       assert(title != '' || (subject != null && subject != '')),
       assert(title == '' || (lead == null && subject == null)),
       assert(!showMark || (subject != null && subject != '')),
       assert(
         badge == null ||
             (presentation == AppSectionHeaderPresentation.standard &&
                 subject == null),
         'Only the standard one-tone title supports a badge.',
       ),
       assert(actionLabel == null || actionLabel != '');

  final String elementId;
  final AppSectionHeaderPresentation presentation;

  /// One-tone title used by Home. Empty when [subject] carries the title.
  final String title;

  /// Muted prefix of a two-tone title, such as "About" or "More by".
  final String? lead;

  /// Emphasized subject of a two-tone title. Replaces [title].
  final String? subject;
  final bool showMark;
  final Widget? badge;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Home actions include the trailing chevron. Game Details actions do not
  /// (E-114).
  final bool actionChevron;
  final UiRuntimeLocator? runtimeLocator;

  /// Master title note, shown after the title behind a "·" divider.
  final String? titleNote;

  /// Master context (for example a game name) shown after the title.
  final String? context;

  static const _mark = '®';

  Widget _buildMaster(BuildContext context) {
    final colors = SkinTheme.of(context)
        .valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final family = BundledTypography.family(persian: persian);
    final titleStyle = TextStyle(
      fontFamily: family,
      fontFamilyFallback: BundledTypography.fallbackFor(persian: persian),
      fontSize: 18,
      fontWeight: FontWeight.w600,
      height: 24 / 18,
      letterSpacing: persian ? 0 : -0.72,
      color: colors.color('On Surface/Emphasis'),
    );
    final actionColor = colors.color('Action/Accent');
    final actionStyle = TextStyle(
      fontFamily: family,
      fontFamilyFallback: BundledTypography.fallbackFor(persian: persian),
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 18 / 14,
      letterSpacing: persian ? 0 : -0.56,
      color: onAction == null
          ? actionColor.withValues(alpha: 0.38)
          : actionColor,
    );
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'collection.section-header',
      structureRef: 'collection.section-header',
      fileKey: DesignSource.masterFileKey,
      variantId: persian ? '21031:358' : '19854:34985',
      componentSetId: '21031:373',
      rawSetName: 'Section Header',
      rawVariantName: 'Language=${persian ? 'FA' : 'EN'}',
      variants: {
        'presentation': presentation.name,
        'action': actionLabel == null ? 'hidden' : 'visible',
      },
      resolved: const {'status': 'final'},
      declared: const {},
      status: 'final',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 34),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: title),
                      if (titleNote != null && titleNote!.isNotEmpty)
                        TextSpan(text: ' · $titleNote'),
                      if (this.context != null && this.context!.isNotEmpty)
                        TextSpan(text: '  ${this.context}'),
                    ],
                  ),
                  style: titleStyle,
                ),
              ),
            ),
            if (actionLabel != null)
              PressAction(
                onPressed: onAction,
                pressedScale: ButtonMotion.viewMorePressedScale,
                style: TextButton.styleFrom(
                  foregroundColor: actionColor,
                  padding: const EdgeInsetsDirectional.all(8),
                  minimumSize: const Size(0, 34),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadiusDirectional.all(
                      Radius.circular(10),
                    ),
                  ),
                  splashFactory: NoSplash.splashFactory,
                ),
                child: Text(actionLabel!, style: actionStyle),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (presentation == AppSectionHeaderPresentation.master) {
      return _buildMaster(context);
    }
    final split = subject != null;
    final shop = presentation == AppSectionHeaderPresentation.shop;
    final hasBadge = badge != null;
    final source = hasBadge
        ? '19218:25168'
        : shop
        ? '106:25201'
        : split
        ? '18526:12060'
        : '18533:4266';
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'collection.section-header',
      structureRef: 'collection.section-header',
      fileKey: hasBadge
          ? DesignSource.legacyGamesFileKey
          : shop
          ? DesignSource.legacyIconsFileKey
          : DesignSource.legacyDevelopmentFileKey,
      variantId: source,
      componentSetId: null,
      rawSetName: 'Section Header',
      rawVariantName: hasBadge
          ? 'Section Header'
          : shop
          ? 'shop'
          : split
          ? 'two-tone'
          : 'detached',
      variants: {
        'presentation': presentation.name,
        'action': actionLabel == null ? 'hidden' : 'visible',
        'title': split ? 'twoTone' : 'single',
        if (hasBadge) 'badge': 'visible',
        'chevron': actionLabel == null
            ? 'hidden'
            : actionChevron
            ? 'visible'
            : 'hidden',
      },
      resolved: {
        'source': hasBadge ? source : (shop ? '106:25201' : '18533:4266'),
        'actionPadding': shop
            ? CollectionTokens.sectionShopActionPadding
            : CollectionTokens.sectionActionPadding,
      },
      declared: const {},
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: CollectionTokens.sectionHeaderHeight,
        ),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: CollectionTokens.sectionTitleInsetStart,
                  end: CollectionTokens.sectionTitleInsetEnd,
                ),
                child: split
                    ? _SplitTitle(
                        lead: lead,
                        subject: subject!,
                        showMark: showMark,
                      )
                    : _buildTitle(context),
              ),
            ),
            if (actionLabel != null) ...[
              const SizedBox(width: CollectionTokens.sectionGap),
              _SectionAction(
                presentation: presentation,
                label: actionLabel!,
                onPressed: onAction,
                showChevron: actionChevron,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    final label = Text(
      title,
      textAlign: TextAlign.start,
      style: CollectionText.sectionTitle.copyWith(
        color: CollectionRoles.sectionTitle.resolve(context),
      ),
    );
    if (badge == null) return label;
    return Wrap(
      spacing: CollectionTokens.sectionBadgeGap,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [label, badge!],
    );
  }
}

class _SplitTitle extends StatelessWidget {
  const _SplitTitle({
    required this.lead,
    required this.subject,
    required this.showMark,
  });

  final String? lead;
  final String subject;
  final bool showMark;

  @override
  Widget build(BuildContext context) {
    final subjectStyle = CollectionText.sectionTitle.copyWith(
      color: CollectionRoles.sectionTitle.resolve(context),
    );
    return Row(
      children: [
        if (lead != null && lead!.isNotEmpty) ...[
          Text(
            lead!,
            style: CollectionText.sectionTitle.copyWith(
              color: CollectionRoles.sectionLead.resolve(context),
            ),
          ),
          const SizedBox(width: CollectionTokens.sectionTitlePartGap),
        ],
        Flexible(
          child: Text(
            subject,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: subjectStyle,
          ),
        ),
        if (showMark) ...[
          const SizedBox(width: CollectionTokens.sectionMarkGap),
          Text(AppSectionHeader._mark, style: subjectStyle),
        ],
      ],
    );
  }
}

class _SectionAction extends StatelessWidget {
  const _SectionAction({
    required this.presentation,
    required this.label,
    required this.onPressed,
    required this.showChevron,
  });

  final String label;
  final AppSectionHeaderPresentation presentation;
  final VoidCallback? onPressed;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final color = CollectionRoles.sectionAction.resolve(context);
    final ink = enabled ? color : color.withValues(alpha: 0.38);
    return PressAction(
      onPressed: onPressed,
      pressedScale: ButtonMotion.viewMorePressedScale,
      style:
          TextButton.styleFrom(
            foregroundColor: ink,
            backgroundColor: color.withValues(alpha: 0),
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: presentation == AppSectionHeaderPresentation.shop
                  ? CollectionTokens.sectionShopActionPadding
                  : CollectionTokens.sectionActionPadding,
              vertical: CollectionTokens.sectionActionPadding,
            ),
            minimumSize: const Size(0, CollectionTokens.sectionHeaderHeight),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadiusDirectional.all(
                Radius.circular(CollectionTokens.sectionActionRadius),
              ),
            ),
            splashFactory: NoSplash.splashFactory,
          ).copyWith(
            backgroundColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.hovered)
                  ? color.withValues(alpha: ButtonMotion.viewMoreHoverAlpha)
                  : color.withValues(alpha: 0),
            ),
            animationDuration: ButtonMotion.hoverDuration,
          ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: CollectionText.sectionAction.copyWith(color: ink)),
          if (showChevron) ...[
            const SizedBox(width: CollectionTokens.sectionActionGap),
            AssetAppIcon(
              AppIconId.chevronRight,
              style: AppIconStyle.fill,
              size: CollectionTokens.sectionActionIcon,
              color: ink,
            ),
          ],
        ],
      ),
    );
  }
}
