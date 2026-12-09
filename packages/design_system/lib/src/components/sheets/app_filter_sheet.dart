import 'package:flutter/material.dart';

import '../../components/buttons/app_button.dart';
import '../../components/chips/app_filter_chip.dart';
import '../../icons/app_icon.dart';
import '../../theme/skin_theme.dart';
import '../../tokens/generated/components/dialog_tokens.g.dart';
import '../../tokens/generated/components/filter_sheet_tokens.g.dart';
import '../../tokens/generated/components/modal_field_tokens.g.dart';
import 'app_sheet.dart';

/// One selectable filter option. [id] is the server option id.
class AppFilterOption {
  const AppFilterOption({
    required this.id,
    required this.label,
    this.resetsGroup = false,
    this.icon,
  });

  final String id;
  final String label;

  /// Selecting this option clears the group. An empty group matches every item.
  final bool resetsGroup;
  final AppIcon? icon;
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
    this.clearIcon,
    this.applyIcon,
  });

  final String elementId;
  final String title;
  final List<AppFilterGroup> groups;
  final Map<String, List<String>> initialSelection;
  final String clearLabel;
  final String applyLabel;
  final AppIcon? clearIcon;
  final AppIcon? applyIcon;

  static Future<Map<String, List<String>>?> show({
    required BuildContext context,
    required String elementId,
    required String title,
    required List<AppFilterGroup> groups,
    required Map<String, List<String>> initialSelection,
    required String clearLabel,
    required String applyLabel,
    AppIcon? clearIcon,
    AppIcon? applyIcon,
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
        clearIcon: clearIcon,
        applyIcon: applyIcon,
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

  void _toggle(AppFilterGroup group, AppFilterOption option) {
    setState(() {
      final selected = _draft[group.id] ?? <String>{};
      if (option.resetsGroup) {
        selected.clear();
      } else {
        selected.removeWhere(
          (id) =>
              group.options.any((item) => item.id == id && item.resetsGroup),
        );
        if (group.multiple) {
          if (!selected.add(option.id)) selected.remove(option.id);
        } else if (selected.length == 1 && selected.contains(option.id)) {
          selected.clear();
        } else {
          selected
            ..clear()
            ..add(option.id);
        }
      }
      _draft[group.id] = selected;
    });
  }

  bool _selected(AppFilterGroup group, AppFilterOption option) {
    final selected = _draft[group.id] ?? const <String>{};
    if (option.resetsGroup) {
      return selected.isEmpty ||
          selected.every(
            (id) =>
                group.options.any((item) => item.id == id && item.resetsGroup),
          );
    }
    return selected.contains(option.id);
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
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final emphasis = roles.color('On Surface/Emphasis');
    final label = roles.color('On Surface/Base');
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.title,
          style: ModalSheetTokens.title.copyWith(color: emphasis),
        ),
        const SizedBox(height: FilterSheetTokens.pageInset),
        for (var index = 0; index < widget.groups.length; index++) ...[
          Text(
            widget.groups[index].title,
            style: FilterSheetTokens.description.copyWith(color: label),
          ),
          const SizedBox(height: FilterSheetTokens.gap),
          Wrap(
            spacing: FilterSheetTokens.innerGap,
            alignment: WrapAlignment.start,
            children: [
              for (var i = 0; i < widget.groups[index].options.length; i++)
                IntrinsicWidth(
                  child: AppFilterChip(
                    elementId:
                        'filter.sheet.option:${widget.groups[index].id}-$i',
                    label: widget.groups[index].options[i].label,
                    presentation: AppFilterChipPresentation.gamesChart,
                    leadingIcon: widget.groups[index].options[i].icon,
                    selected: _selected(
                      widget.groups[index],
                      widget.groups[index].options[i],
                    ),
                    onSelected: (_) => _toggle(
                      widget.groups[index],
                      widget.groups[index].options[i],
                    ),
                  ),
                ),
            ],
          ),
          if (index < widget.groups.length - 1)
            const SizedBox(height: DialogTokens.gap / 2),
        ],
        const SizedBox(height: FilterSheetTokens.pageInset),
        Row(
          children: [
            AppButton(
              elementId: 'filter.sheet.clear',
              label: widget.clearLabel,
              family: AppButtonFamily.hug,
              size: AppButtonSize.large,
              icon: widget.clearIcon,
              iconMode: widget.clearIcon == null
                  ? ButtonIconMode.none
                  : ButtonIconMode.fill,
              backgroundColor: roles.color('Rose/500'),
              foregroundColor: roles.color('Alpha/White'),
              onPressed: _clear,
            ),
            const SizedBox(width: FilterSheetTokens.gap),
            Expanded(
              child: AppButton(
                elementId: 'filter.sheet.apply',
                label: widget.applyLabel,
                family: AppButtonFamily.fill,
                size: AppButtonSize.large,
                tone: AppButtonTone.accent,
                icon: widget.applyIcon,
                iconMode: widget.applyIcon == null
                    ? ButtonIconMode.none
                    : ButtonIconMode.fill,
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
