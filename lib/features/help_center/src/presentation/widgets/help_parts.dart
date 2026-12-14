import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tour/tour_target.dart';
import 'package:p2e_design_system/design_system.dart';

import '../help_tokens.dart';

typedef _K = HelpTokens;

/// One of the two Home quick cards (Figma `20448:179114`, `:179132`).
class HelpQuickCard extends StatelessWidget {
  const HelpQuickCard({
    super.key,
    required this.color,
    required this.glyph,
    required this.title,
    required this.meta,
    required this.titleStyle,
    required this.metaStyle,
    required this.onPressed,
    this.badge,
  });

  final Color color;
  final AppIcon glyph;
  final String title, meta;
  final TextStyle titleStyle, metaStyle;
  final Widget? badge;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$title, $meta',
    excludeSemantics: true,
    child: Material(
      color: color,
      borderRadius: BorderRadiusDirectional.circular(_K.quickRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _K.quickHeight),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(_K.quickPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: _K.quickFrame,
                      height: _K.quickFrame,
                      decoration: BoxDecoration(
                        color: _K.overlayWhite90,
                        borderRadius: BorderRadiusDirectional.circular(
                          _K.quickFrameRadius,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: SizedBox.square(
                        dimension: _K.iconSize,
                        child: glyph,
                      ),
                    ),
                    Container(
                      width: _K.quickArrow,
                      height: _K.quickArrow,
                      decoration: BoxDecoration(
                        color: _K.overlayBlack35,
                        borderRadius: BorderRadiusDirectional.circular(
                          _K.quickArrowRadius,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: const AssetAppIcon(
                        AppIconId.arrowRight,
                        decorative: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: _K.quickGap),
                Text(title, style: titleStyle),
                Row(
                  spacing: 8,
                  children: [
                    Flexible(child: Text(meta, style: metaStyle)),
                    ?badge,
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// A trending question chip.
class HelpTopicPill extends StatelessWidget {
  const HelpTopicPill({
    super.key,
    required this.label,
    required this.background,
    required this.style,
    required this.onPressed,
  });
  final String label;
  final Color background;
  final TextStyle style;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Material(
    color: background,
    borderRadius: BorderRadiusDirectional.circular(_K.chipRadius),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onPressed,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _K.chipHeight),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: _K.chipPadding,
            vertical: 6,
          ),
          child: Center(widthFactor: 1, child: Text(label, style: style)),
        ),
      ),
    ),
  );
}

/// FAQ row (Figma `FAQ · …` instance): eyebrow, question, snippet, chevron.
class HelpFaqRow extends StatelessWidget {
  const HelpFaqRow({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.eyebrowStyle,
    required this.titleStyle,
    required this.onPressed,
    this.excerpt,
    this.excerptStyle,
  });
  final String eyebrow, title;
  final String? excerpt;
  final TextStyle eyebrowStyle, titleStyle;
  final TextStyle? excerptStyle;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onPressed,
    child: Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: _K.rowPaddingH,
        vertical: _K.rowPaddingV,
      ),
      child: Row(
        spacing: _K.rowGap,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(eyebrow, style: eyebrowStyle),
                Text(title, style: titleStyle),
                if (excerpt != null) Text(excerpt!, style: excerptStyle),
              ],
            ),
          ),
          const AssetAppIcon(AppIconId.chevronRight, decorative: true),
        ],
      ),
    ),
  );
}

/// One Help Island tab.
class HelpIslandTab {
  const HelpIslandTab({
    required this.id,
    required this.label,
    required this.icon,
    this.badge,
  });
  final String id, label;
  final AppIcon icon;
  final int? badge;
}

/// Floating Help Island (Figma `20448:179349`): tabs plus a search button.
class HelpIsland extends StatelessWidget {
  const HelpIsland({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onSelected,
    required this.searchLabel,
    required this.searchIcon,
    required this.onSearch,
    required this.surface,
    required this.selectedSurface,
    required this.searchSurface,
    required this.labelStyle,
  });

  final List<HelpIslandTab> tabs;
  final int selected;
  final ValueChanged<int> onSelected;
  final String searchLabel;
  final AppIcon searchIcon;
  final VoidCallback onSearch;
  final Color surface, selectedSurface, searchSurface;
  final TextStyle labelStyle;

  @override
  Widget build(BuildContext context) => TourTarget(
    key: const ValueKey('help.island'),
    id: 'help.island',
    child: Row(
      spacing: _K.islandGap,
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsetsDirectional.all(_K.islandPadding),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadiusDirectional.circular(_K.islandRadius),
              border: Border.all(color: _K.overlayWhite6),
              boxShadow: const [
                BoxShadow(
                  color: _K.islandShadow,
                  offset: Offset(0, 8),
                  blurRadius: 16,
                ),
              ],
            ),
            child: Row(
              children: [
                for (var i = 0; i < tabs.length; i++)
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: i == selected,
                      label: tabs[i].label,
                      excludeSemantics: true,
                      child: Material(
                        color: i == selected
                            ? selectedSurface
                            : selectedSurface.withValues(alpha: 0),
                        borderRadius: BorderRadiusDirectional.circular(
                          _K.islandTabRadius,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => onSelected(i),
                          child: Padding(
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: _K.islandTabPaddingH,
                              vertical: _K.islandTabPaddingV,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox.square(
                                  dimension: _K.iconSize,
                                  child: tabs[i].icon,
                                ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(tabs[i].label, style: labelStyle),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Semantics(
          button: true,
          label: searchLabel,
          excludeSemantics: true,
          child: Material(
            color: searchSurface,
            borderRadius: BorderRadiusDirectional.circular(
              _K.islandSearchRadius,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onSearch,
              child: SizedBox.square(
                dimension: _K.islandSearch,
                child: Center(
                  child: SizedBox.square(
                    dimension: _K.iconSize,
                    child: searchIcon,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// FAQ category chip: the shared master filter chip with this feature's ids.
class HelpCategoryTab extends StatelessWidget {
  const HelpCategoryTab({
    super.key,
    required this.id,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.count,
    this.scope = 'faq',
  });
  final String id, label;
  final bool selected;
  final int? count;
  final VoidCallback onSelected;

  /// Part of the element id, so the FAQ and Tickets chips never collide.
  final String scope;

  @override
  Widget build(BuildContext context) => AppFilterChip(
    elementId: 'help.$scope.chip.$id',
    label: label,
    selected: selected,
    count: count,
    onSelected: (_) => onSelected(),
  );
}

/// One ticket in the Tickets tab and on Home (Figma Help Message Row).
class HelpTicketRow extends StatelessWidget {
  const HelpTicketRow({
    super.key,
    required this.title,
    required this.meta,
    required this.time,
    required this.status,
    required this.titleStyle,
    required this.metaStyle,
    required this.statusStyle,
    required this.dotColor,
    required this.onPressed,
    this.preview,
    this.unread = false,
    this.unreadLabel,
  });

  final String title, meta, time, status;
  final String? preview, unreadLabel;
  final bool unread;
  final TextStyle titleStyle, metaStyle, statusStyle;
  final Color dotColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onPressed,
    child: Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: _K.rowPaddingH,
        vertical: _K.rowPaddingV,
      ),
      child: Row(
        spacing: _K.rowGap,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    Expanded(child: Text(title, style: titleStyle)),
                    Text(time, style: metaStyle),
                  ],
                ),
                Text(meta, style: metaStyle),
                if (preview != null)
                  Text(
                    preview!,
                    style: metaStyle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                Text(status, style: statusStyle),
              ],
            ),
          ),
          if (unread)
            Semantics(
              label: unreadLabel,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// One chat message bubble. Mine sit at the end edge, support at the start.
class HelpBubble extends StatelessWidget {
  const HelpBubble({
    super.key,
    required this.text,
    required this.mine,
    required this.caption,
    required this.surface,
    required this.textStyle,
    required this.captionStyle,
    this.failed = false,
    this.actions = const [],
    this.images = const [],
  });

  final String text, caption;

  /// Pictures above the text (see [HelpBubbleImage]).
  final List<Widget> images;
  final bool mine, failed;
  final Color surface;
  final TextStyle textStyle, captionStyle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Align(
    alignment: mine
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.8,
      ),
      child: Column(
        crossAxisAlignment: mine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: _K.cardPadding,
              vertical: _K.rowPaddingV,
            ),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadiusDirectional.circular(_K.cardRadius),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: _K.attachGap,
              children: [
                ...images,
                if (text.isNotEmpty) Text(text, style: textStyle),
              ],
            ),
          ),
          Semantics(
            liveRegion: failed,
            child: Text(caption, style: captionStyle),
          ),
          if (actions.isNotEmpty) Wrap(spacing: 8, children: actions),
        ],
      ),
    ),
  );
}

/// "Add" tile of the Attachments row (Figma `20862:203181`).
class HelpAttachmentAdd extends StatelessWidget {
  const HelpAttachmentAdd({
    super.key,
    required this.label,
    required this.glyph,
    required this.surface,
    required this.labelStyle,
    required this.onPressed,
  });

  final String label;
  final AppIcon glyph;
  final Color surface;
  final TextStyle labelStyle;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onPressed != null,
    label: label,
    excludeSemantics: true,
    child: Opacity(
      opacity: onPressed == null ? 0.4 : 1,
      child: Material(
        color: surface,
        borderRadius: BorderRadiusDirectional.circular(_K.attachRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox.square(
            dimension: _K.attachTile,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 2,
              children: [
                glyph,
                Text(label, style: labelStyle, maxLines: 1),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// A picked picture with its remove button (Figma `20862:203181`).
class HelpAttachmentTile extends StatelessWidget {
  const HelpAttachmentTile({
    super.key,
    required this.bytes,
    required this.name,
    required this.removeLabel,
    required this.removeGlyph,
    required this.surface,
    required this.onRemove,
  });

  final Uint8List? bytes;
  final String name, removeLabel;
  final AppIcon removeGlyph;
  final Color surface;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: _K.attachTile,
    child: Stack(
      children: [
        Positioned.fill(
          child: Semantics(
            image: true,
            label: name,
            child: ClipRRect(
              borderRadius: BorderRadiusDirectional.circular(_K.attachRadius),
              child: ColoredBox(
                color: surface,
                child: bytes == null
                    ? null
                    : Image.memory(
                        bytes!,
                        fit: BoxFit.cover,
                        cacheWidth: _K.attachTile.round() * 2,
                        gaplessPlayback: true,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
              ),
            ),
          ),
        ),
        if (onRemove != null)
          PositionedDirectional(
            top: _K.attachRemoveInset,
            end: _K.attachRemoveInset,
            child: Semantics(
              button: true,
              label: removeLabel,
              excludeSemantics: true,
              child: Material(
                color: _K.overlayBlack35,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onRemove,
                  child: SizedBox.square(
                    dimension: _K.attachRemove,
                    child: Center(child: removeGlyph),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// Pictures inside a chat bubble. A picture without bytes on this device
/// (sent from another one) shows its file name instead.
class HelpBubbleImage extends StatelessWidget {
  const HelpBubbleImage({
    super.key,
    required this.bytes,
    required this.name,
    required this.surface,
    required this.nameStyle,
  });

  final Uint8List? bytes;
  final String name;
  final Color surface;
  final TextStyle nameStyle;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: name,
    child: ClipRRect(
      borderRadius: BorderRadiusDirectional.circular(_K.attachRadius),
      child: SizedBox(
        width: _K.bubbleImage,
        height: _K.bubbleImage,
        child: ColoredBox(
          color: surface,
          child: bytes == null
              ? Padding(
                  padding: const EdgeInsetsDirectional.all(_K.attachGap),
                  child: Center(
                    child: Text(
                      name,
                      style: nameStyle,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
              : Image.memory(
                  bytes!,
                  fit: BoxFit.cover,
                  cacheWidth: _K.bubbleImage.round() * 2,
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
        ),
      ),
    ),
  );
}

/// Section title with a text action at the end (Figma Section Header).
class HelpSectionHeader extends StatelessWidget {
  const HelpSectionHeader({
    super.key,
    required this.title,
    required this.titleStyle,
    required this.actionLabel,
    required this.actionStyle,
    required this.onAction,
  });
  final String title, actionLabel;
  final TextStyle titleStyle, actionStyle;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Row(
    spacing: _K.rowGap,
    children: [
      Expanded(
        child: Semantics(header: true, child: Text(title, style: titleStyle)),
      ),
      InkWell(
        onTap: onAction,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: _K.rowGap,
            vertical: 8,
          ),
          child: Text(actionLabel, style: actionStyle),
        ),
      ),
    ],
  );
}

/// One rung of "Still need help?": a number or icon tile, two lines of text
/// and an optional action (Figma Help Step).
class HelpLadderStep extends StatelessWidget {
  const HelpLadderStep({
    super.key,
    required this.tile,
    required this.title,
    required this.meta,
    required this.titleStyle,
    required this.metaStyle,
    required this.tileColor,
    this.trailing,
    this.onPressed,
  });
  final Widget tile;
  final String title, meta;
  final TextStyle titleStyle, metaStyle;
  final Color tileColor;
  final Widget? trailing;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onPressed,
    child: Row(
      spacing: _K.stepGap,
      children: [
        Container(
          width: _K.stepTile,
          height: _K.stepTile,
          alignment: AlignmentDirectional.center,
          decoration: BoxDecoration(
            color: tileColor,
            borderRadius: BorderRadiusDirectional.circular(_K.stepRadius),
          ),
          child: tile,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(title, style: titleStyle),
              Text(meta, style: metaStyle),
            ],
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// The card that holds the "Still need help?" steps.
class HelpLadderCard extends StatelessWidget {
  const HelpLadderCard({
    super.key,
    required this.color,
    required this.title,
    required this.intro,
    required this.titleStyle,
    required this.introStyle,
    required this.steps,
  });
  final Color color;
  final String title, intro;
  final TextStyle titleStyle, introStyle;
  final List<Widget> steps;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    borderRadius: BorderRadiusDirectional.circular(_K.ladderRadius),
    child: Padding(
      padding: const EdgeInsetsDirectional.all(_K.ladderPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _K.ladderGap,
        children: [
          Semantics(header: true, child: Text(title, style: titleStyle)),
          Text(intro, style: introStyle),
          ...steps,
        ],
      ),
    ),
  );
}

/// "New request" row at the top of Tickets (Figma `20461:180447`): icon,
/// title, one line of help and a chevron.
class HelpNewRequestRow extends StatelessWidget {
  const HelpNewRequestRow({
    super.key,
    required this.icon,
    required this.chevron,
    required this.title,
    required this.meta,
    required this.titleStyle,
    required this.metaStyle,
    required this.background,
    required this.tileColor,
    required this.onPressed,
  });
  final Widget icon, chevron;
  final String title, meta;
  final TextStyle titleStyle, metaStyle;
  final Color background, tileColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Material(
    color: background,
    borderRadius: BorderRadiusDirectional.circular(_K.listRadius),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: _K.rowPaddingH,
          vertical: _K.requestPaddingV,
        ),
        child: Row(
          spacing: _K.rowGap,
          children: [
            Container(
              width: _K.requestIcon,
              height: _K.requestIcon,
              alignment: AlignmentDirectional.center,
              decoration: BoxDecoration(
                color: tileColor,
                borderRadius: BorderRadiusDirectional.circular(
                  _K.requestIconRadius,
                ),
              ),
              child: icon,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(title, style: titleStyle),
                  Text(meta, style: metaStyle),
                ],
              ),
            ),
            chevron,
          ],
        ),
      ),
    ),
  );
}

/// The one-line hint at the end of the Answers pages (Figma Hint).
class HelpHintRow extends StatelessWidget {
  const HelpHintRow({super.key, required this.text, required this.style});
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
    child: Text(text, style: style),
  );
}

/// New Ticket header: title, "Step N of M · name" and the progress segments.
class HelpStepHeader extends StatelessWidget {
  const HelpStepHeader({
    super.key,
    required this.title,
    required this.meta,
    required this.step,
    required this.steps,
    required this.titleStyle,
    required this.metaStyle,
    required this.activeColor,
    required this.idleColor,
  });
  final String title, meta;
  final int step, steps;
  final TextStyle titleStyle, metaStyle;
  final Color activeColor, idleColor;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: _K.progressGap,
    children: [
      Semantics(header: true, child: Text(title, style: titleStyle)),
      Text(meta, style: metaStyle),
      Row(
        spacing: _K.progressGap,
        children: [
          for (var i = 1; i <= steps; i++)
            Expanded(
              child: Container(
                height: _K.progressHeight,
                decoration: BoxDecoration(
                  color: i <= step ? activeColor : idleColor,
                  borderRadius: BorderRadiusDirectional.circular(
                    _K.progressRadius,
                  ),
                ),
              ),
            ),
        ],
      ),
    ],
  );
}

/// A small read-only chip such as "Store" in the New Ticket summary.
class HelpSummaryPill extends StatelessWidget {
  const HelpSummaryPill({
    super.key,
    required this.label,
    required this.background,
    required this.style,
  });
  final String label;
  final Color background;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadiusDirectional.circular(_K.pillRadius),
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: _K.pillPadH,
        vertical: _K.pillPadV,
      ),
      child: Text(label, style: style),
    ),
  );
}

/// "Related order (optional)" card: a small label over the value, a chevron.
class HelpValueCard extends StatelessWidget {
  const HelpValueCard({
    super.key,
    required this.label,
    required this.value,
    required this.background,
    required this.labelStyle,
    required this.valueStyle,
    this.trailing,
    this.onPressed,
  });
  final String label, value;
  final Color background;
  final TextStyle labelStyle, valueStyle;
  final Widget? trailing;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Material(
    color: background,
    borderRadius: BorderRadiusDirectional.circular(_K.orderRadius),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(_K.orderPad),
        child: Row(
          spacing: _K.rowGap,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: labelStyle),
                  Text(value, style: valueStyle),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    ),
  );
}

/// One way to reach support in the Call sheet: a title, a line of detail and
/// an optional status tag (Figma "Contact · Call" and "Contact · Ticket").
class HelpContactRow extends StatelessWidget {
  const HelpContactRow({
    super.key,
    required this.title,
    required this.meta,
    required this.titleStyle,
    required this.metaStyle,
    required this.onPressed,
    this.tag,
    this.tagStyle,
  });
  final String title, meta;
  final String? tag;
  final TextStyle titleStyle, metaStyle;
  final TextStyle? tagStyle;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onPressed,
    child: Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: _K.rowPaddingH,
        vertical: _K.rowPaddingV,
      ),
      child: Row(
        spacing: _K.rowGap,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(title, style: titleStyle),
                Text(meta, style: metaStyle),
              ],
            ),
          ),
          if (tag != null) Text(tag!, style: tagStyle ?? metaStyle),
        ],
      ),
    ),
  );
}
