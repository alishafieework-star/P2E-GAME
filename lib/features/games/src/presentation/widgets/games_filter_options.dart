import 'package:flutter/widgets.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import '../games_navigation.dart';

Widget gamesFilterOptions({
  required String id,
  required List<String> labels,
  required int selected,
  required ValueChanged<int> onSelect,
  ValueChanged<int>? onDismiss,
  String? dismissLabel,
  bool dismissEnabled = true,
  List<String>? itemIds,
  AppFilterChipPresentation presentation = AppFilterChipPresentation.standard,
  AppIcon? leadingIcon,
  bool wrap = false,
  bool revealSelection = false,
}) {
  final chips = [
    for (final (index, label) in labels.indexed)
      _ChartChipSlot(
        reveal: revealSelection && index == selected,
        child: AppFilterChip(
          key: ValueKey(itemIds?[index] ?? label),
          elementId: gamesSlot(id, 'filter', itemIds?[index] ?? '$index'),
          label: label,
          presentation: presentation,
          leadingIcon: leadingIcon,
          selected: index == selected,
          onSelected: (_) => onSelect(index),
          onDismiss: onDismiss == null ? null : () => onDismiss(index),
          dismissLabel: dismissLabel,
          dismissEnabled: dismissEnabled,
          dismissPlacement: onDismiss == null
              ? AppFilterChipDismissPlacement.adjacent
              : AppFilterChipDismissPlacement.inline,
        ),
      ),
  ];
  return AppFilterBar(
    elementId: '$id.filters',
    wrap: wrap,
    chips: wrap && onDismiss == null
        ? [for (final chip in chips) IntrinsicWidth(child: chip)]
        : chips,
  );
}

class _ChartChipSlot extends StatefulWidget {
  const _ChartChipSlot({required this.reveal, required this.child});

  final bool reveal;
  final Widget child;

  @override
  State<_ChartChipSlot> createState() => _ChartChipSlotState();
}

class _ChartChipSlotState extends State<_ChartChipSlot> {
  @override
  void initState() {
    super.initState();
    _reveal();
  }

  @override
  void didUpdateWidget(covariant _ChartChipSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reveal && !oldWidget.reveal) _reveal();
  }

  void _reveal() {
    if (!widget.reveal) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final scrollable = Scrollable.maybeOf(context);
      final object = context.findRenderObject();
      if (scrollable == null || object is! RenderObject) return;
      final reduced = MediaQuery.disableAnimationsOf(context);
      scrollable.position.ensureVisible(
        object,
        alignment: 0.5,
        duration: reduced
            ? Duration.zero
            : Duration(milliseconds: GamesComponentMetrics.chartSwap.round()),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
