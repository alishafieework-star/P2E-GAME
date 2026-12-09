import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';

import 'profile_play_rings.dart';
import 'profile_stats_card.dart' show ProfileStatDisplay;

import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _T = SettingsProfileInstanceText;

enum ProfilePlayFilterKind {
  thisWeek('week', '23168:224398'),
  thisMonth('month', '23168:224401'),
  allTime('all-time', '23168:224404');

  const ProfilePlayFilterKind(this.id, this.sourceNode);
  final String id, sourceNode;
}

enum ProfilePlaySwatch {
  action,
  puzzle,
  sports,
  casual;

  ProfilePlayRing get ring => ProfilePlayRing.values.byName(name);
  Color get color => ring.color;
}

typedef ProfilePlayFilter = ({
  ProfilePlayFilterKind kind,
  String label,
  bool selected,
  VoidCallback onPressed,
});
typedef ProfilePlayLegend = ({
  ProfilePlaySwatch swatch,
  String label,
  String value,
  double? ringFraction,
});

class ProfilePlayStats extends StatelessWidget {
  const ProfilePlayStats({
    super.key,
    required this.title,
    required this.totalLabel,
    required this.emptyLabel,
    required this.total,
    required this.filters,
    required this.legend,
    required this.highlights,
  });

  final String title, totalLabel, emptyLabel;
  final String? total;
  final List<ProfilePlayFilter> filters;
  final List<ProfilePlayLegend> legend;
  final List<ProfileStatDisplay> highlights;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Brightness.dark);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: 'profile.play-stats',
      componentId: 'account.profile-play-stats',
      sourceNode: '23168:224394',
      rawName: 'Play stats',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _M.bioGap,
        children: [
          Text(
            title,
            style: _T
                .playTitle(persian: rtl)
                .copyWith(color: roles.onSurfaceEmphasis),
          ),
          if (filters.isNotEmpty)
            Wrap(
              spacing: _M.inviteStatsGap,
              runSpacing: _M.inviteStatsGap,
              children: [for (final item in filters) _Filter(item: item)],
            ),
          if (total != null || legend.isNotEmpty)
            _TimeByCategory(
              totalLabel: totalLabel,
              total: total,
              legend: legend,
            ),
          if (highlights.isNotEmpty) _Highlights(items: highlights),
          if (total == null && legend.isEmpty && highlights.isEmpty)
            Text(emptyLabel),
        ],
      ),
    );
  }
}

class _Filter extends StatelessWidget {
  const _Filter({required this.item});
  final ProfilePlayFilter item;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Brightness.dark);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: 'profile.play-stats.range.${item.kind.id}',
      componentId: 'account.profile-play-range',
      sourceNode: item.kind.sourceNode,
      rawName: 'Range Chip',
      variants: {'selected': item.selected.toString()},
      child: Semantics(
        button: true,
        selected: item.selected,
        label: item.label,
        onTap: item.onPressed,
        child: ExcludeSemantics(
          child: PressAction(
            onPressed: item.onPressed,
            style: const ButtonStyle(
              padding: WidgetStatePropertyAll(EdgeInsets.zero),
              minimumSize: WidgetStatePropertyAll(Size.zero),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            pressedScale: ButtonMotion.rowPressedScale,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: item.selected
                    ? SettingsProfileInstanceColors.inviteStepContainer
                    : roles.surfaceContainerHigh,
                borderRadius: BorderRadiusDirectional.circular(
                  _M.playChipRadius,
                ),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: _M.playChipInline,
                  vertical: _M.playChipBlock,
                ),
                child: Text(
                  item.label,
                  style: _T
                      .inviteLink(persian: rtl)
                      .copyWith(
                        color: item.selected
                            ? SettingsAccountInstanceColors.primary
                            : roles.onSurfaceBase,
                      ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TimeByCategory extends StatelessWidget {
  const _TimeByCategory({
    required this.totalLabel,
    required this.total,
    required this.legend,
  });
  final String totalLabel;
  final String? total;
  final List<ProfilePlayLegend> legend;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Brightness.dark);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final labelStyle = _T
        .inviteLink(persian: rtl)
        .copyWith(color: roles.onSurfaceBase);
    final valueStyle = _T
        .playCategoryTime(persian: rtl)
        .copyWith(color: roles.onSurfaceMuted);
    final chart = SizedBox.square(
      key: const ValueKey('profile.play-stats.rings-slot'),
      dimension: _M.playChartExtent,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ProfilePlayRings(
            fractions: {
              for (final entry in legend)
                entry.swatch.ring: ?entry.ringFraction,
            },
          ),
          Center(
            child: total == null
                ? null
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        total!,
                        textAlign: TextAlign.center,
                        style: _T
                            .inviteRewardMedium(persian: rtl)
                            .copyWith(color: roles.onSurfaceEmphasis),
                      ),
                      Text(
                        totalLabel,
                        textAlign: TextAlign.center,
                        style: _T
                            .playTotal(persian: rtl)
                            .copyWith(color: roles.onSurfaceMuted),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
    final rows = Column(
      spacing: _M.playLegendGap,
      children: [
        for (final row in legend)
          LayoutBuilder(
            builder: (context, constraints) {
              final width = _width(context, row.value, valueStyle);
              final stacked =
                  width +
                      _width(context, row.label, labelStyle) +
                      _M.playSwatchWidth +
                      2 * _M.inviteStatsGap >
                  constraints.maxWidth;
              final swatch = SizedBox(
                width: _M.playSwatchWidth,
                height: _M.playSwatchHeight,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: row.swatch.color,
                    borderRadius: BorderRadiusDirectional.circular(
                      _M.playSwatchRadius,
                    ),
                  ),
                ),
              );
              final label = Text(row.label, style: labelStyle);
              final value = Text(
                row.value,
                style: valueStyle,
                textAlign: TextAlign.end,
              );
              final line = Row(
                spacing: _M.inviteStatsGap,
                children: [
                  swatch,
                  Expanded(child: label),
                  if (!stacked) value,
                ],
              );
              return stacked
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: _M.statGap,
                      children: [line, value],
                    )
                  : line;
            },
          ),
      ],
    );
    return accountInstanceIdentity(
      context,
      elementId: 'profile.play-stats.category-time',
      componentId: 'account.profile-play-time',
      sourceNode: '23168:224407',
      rawName: 'Time by category',
      variants: const {'originalRingArtwork': 'incomplete'},
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: roles.surfaceContainerBase,
          borderRadius: BorderRadiusDirectional.circular(_M.statRadius),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(_M.sectionPadding),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final available =
                  constraints.maxWidth - _M.playChartExtent - _M.sectionPadding;
              final needsVertical = legend.any(
                (row) =>
                    _width(context, row.label, labelStyle) +
                        _width(context, row.value, valueStyle) +
                        _M.playSwatchWidth +
                        2 * _M.inviteStatsGap >
                    available,
              );
              if (needsVertical || legend.isEmpty) {
                return Column(
                  spacing: _M.sectionPadding,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(child: chart),
                    if (legend.isNotEmpty) rows,
                  ],
                );
              }
              return Row(
                spacing: _M.sectionPadding,
                children: [
                  chart,
                  Expanded(child: rows),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Highlights extends StatelessWidget {
  const _Highlights({required this.items});
  final List<ProfileStatDisplay> items;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Brightness.dark);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final valueStyle = _T
        .playTitle(persian: rtl)
        .copyWith(color: roles.onSurfaceEmphasis);
    final labelStyle = _T
        .inviteDetail(persian: rtl)
        .copyWith(color: roles.onSurfaceMuted);
    final cells = [
      for (final item in items)
        DecoratedBox(
          decoration: BoxDecoration(
            color: roles.surfaceContainerBase,
            borderRadius: BorderRadiusDirectional.circular(_M.preferenceRadius),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: _M.playHighlightHeight,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(_M.inviteStatsPad),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: _M.statGap,
                children: [
                  Text(
                    item.value,
                    style: valueStyle,
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    item.label,
                    style: labelStyle,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
    ];
    return accountInstanceIdentity(
      context,
      elementId: 'profile.play-stats.highlights',
      componentId: 'account.profile-play-highlights',
      sourceNode: '23168:224437',
      rawName: 'Highlights',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final each =
              (constraints.maxWidth - (items.length - 1) * _M.inviteStatsGap) /
                  items.length -
              2 * _M.inviteStatsPad;
          if (items.any(
            (cell) =>
                _width(context, cell.label, labelStyle) > each ||
                _width(context, cell.value, valueStyle) > each,
          )) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _M.inviteStatsGap,
              children: cells,
            );
          }
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _M.inviteStatsGap,
              children: [for (final cell in cells) Expanded(child: cell)],
            ),
          );
        },
      ),
    );
  }
}

double _width(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}
