import 'package:flutter/material.dart';

import '../../components/buttons/app_button.dart';
import '../../components/chips/app_filter_chip.dart';
import '../../tokens/generated/mission_motion.g.dart';
import '../../tokens/specs/button_spec.dart';
import 'app_sheet.dart';

/// One selectable filter option. [id] is the server option id.
class AppFilterOption {
  const AppFilterOption({required this.id, required this.label});

  final String id;
  final String label;
}

/// One filter group. [multiple] is false for a single-select group.
class AppFilterGroup {
  const AppFilterGroup({
    required this.id,
    required this.title,
    required this.options,
    this.multiple = true,
    this.defaultOptionIds = const [],
  });

  final String id;
  final String title;
  final List<AppFilterOption> options;
  final bool multiple;
  final List<String> defaultOptionIds;
}

/// Provisional filter sheet (D-194, R-114). Draft changes stay local until Apply.
class AppFilterSheet extends StatefulWidget {
  const AppFilterSheet({
    super.key,
    required this.elementId,
    required this.title,
    required this.groups,
    required this.initialSelection,
    required this.clearLabel,
    required this.applyLabel,
  });

  final String elementId;
  final String title;
  final List<AppFilterGroup> groups;
  final Map<String, List<String>> initialSelection;
  final String clearLabel;
  final String applyLabel;

  static Future<Map<String, List<String>>?> show({
    required BuildContext context,
    required String elementId,
    required String title,
    required List<AppFilterGroup> groups,
    required Map<String, List<String>> initialSelection,
    required String clearLabel,
    required String applyLabel,
  }) {
    return AppSheet.show<Map<String, List<String>>>(
      context: context,
      elementId: elementId,
      child: AppFilterSheet(
        elementId: elementId,
        title: title,
        groups: groups,
        initialSelection: initialSelection,
        clearLabel: clearLabel,
        applyLabel: applyLabel,
      ),
    );
  }

  @override
  State<AppFilterSheet> createState() => _AppFilterSheetState();
}

class _AppFilterSheetState extends State<AppFilterSheet> {
  late Map<String, Set<String>> _draft;

  @override
  void initState() {
    super.initState();
    _draft = _copy(widget.initialSelection);
  }

  Map<String, Set<String>> _copy(Map<String, List<String>> source) => {
    for (final group in widget.groups) group.id: {...?source[group.id]},
  };

  void _toggle(AppFilterGroup group, String optionId) {
    setState(() {
      final selected = _draft[group.id] ?? <String>{};
      if (group.multiple) {
        if (!selected.add(optionId)) selected.remove(optionId);
      } else if (selected.length == 1 && selected.contains(optionId)) {
        selected.clear();
      } else {
        selected
          ..clear()
          ..add(optionId);
      }
      _draft[group.id] = selected;
    });
  }

  void _clear() {
    setState(() {
      _draft = {
        for (final group in widget.groups)
          group.id: {...group.defaultOptionIds},
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.title),
        for (final group in widget.groups) ...[
          Text(group.title),
          const SizedBox(height: MissionMotion.dialogGap / 2),
          Wrap(
            children: [
              for (var i = 0; i < group.options.length; i++)
                AppFilterChip(
                  elementId: 'filter.sheet.option:${group.id}-$i',
                  label: group.options[i].label,
                  selected:
                      _draft[group.id]?.contains(group.options[i].id) ?? false,
                  onSelected: (_) => _toggle(group, group.options[i].id),
                ),
            ],
          ),
        ],
        Row(
          children: [
            Expanded(
              child: AppButton(
                elementId: 'filter.sheet.clear',
                label: widget.clearLabel,
                type: AppButtonType.tonal,
                onPressed: _clear,
              ),
            ),
            Expanded(
              child: AppButton(
                elementId: 'filter.sheet.apply',
                label: widget.applyLabel,
                onPressed: () => Navigator.of(context).pop({
                  for (final entry in _draft.entries)
                    entry.key: entry.value.toList(growable: false),
                }),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
