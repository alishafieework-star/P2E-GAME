import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/widgets/list_row.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

import 'notification_sheet_parts.dart';

typedef _M = SettingsProfileInstanceMetrics;

class NotificationOption<T> {
  const NotificationOption(this.value, this.label, {this.caption});
  final T value;
  final String label;
  final String? caption;
}

/// Single-choice sheet shared by Sound and Vibration (Figma `20689:198372`,
/// `20689:198558`). Choosing a row only previews; [Navigator.pop] returns the
/// value on Save and null on Cancel, so nothing changes until Save.
class NotificationOptionSheet<T> extends StatefulWidget {
  const NotificationOptionSheet({
    super.key,
    required this.idPrefix,
    required this.title,
    required this.options,
    required this.initial,
    required this.save,
    required this.cancel,
    this.onPreview,
  });

  final String idPrefix, title, save, cancel;
  final List<NotificationOption<T>> options;
  final T initial;
  final ValueChanged<T>? onPreview;

  @override
  State<NotificationOptionSheet<T>> createState() =>
      _NotificationOptionSheetState<T>();
}

class _NotificationOptionSheetState<T>
    extends State<NotificationOptionSheet<T>> {
  late T _selected = widget.initial;

  void _choose(T value) {
    if (value == _selected) {
      widget.onPreview?.call(value);
      return;
    }
    setState(() => _selected = value);
    widget.onPreview?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _M.bioGap,
      children: [
        NotificationSheetTitle(widget.title),
        Flexible(
          child: SingleChildScrollView(
            child: Material(
              color: roles.surfaceContainerBase,
              borderRadius: BorderRadiusDirectional.circular(
                _M.inviteGroupRadius,
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final (index, option) in widget.options.indexed) ...[
                    if (index > 0)
                      Divider(
                        height: SettingsAccountInstanceMetrics.dividerExtent,
                        thickness: SettingsAccountInstanceMetrics.dividerExtent,
                        color: roles.color('Outline/Variant'),
                      ),
                    ListRow(
                      elementId: '${widget.idPrefix}.option-$index',
                      label: option.label,
                      detail: option.caption,
                      trailing: ListRowTrailing.radio,
                      selected: option.value == _selected,
                      onPressed: () => _choose(option.value),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        NotificationSheetActions(
          idPrefix: widget.idPrefix,
          save: widget.save,
          cancel: widget.cancel,
          onSave: () => Navigator.of(context).pop(_selected),
          onCancel: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
