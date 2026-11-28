import 'package:flutter/widgets.dart';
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
}) => AppFilterBar(
  elementId: '$id.filters',
  wrap: wrap,
  chips: [
    for (final (index, label) in labels.indexed)
      AppFilterChip(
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
  ],
);
