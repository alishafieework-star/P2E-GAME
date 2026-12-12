import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import '../notification_tokens.dart';

/// One inbox tab (Master Chip `19862:42707`, selected by fill).
class NotificationTab {
  const NotificationTab({
    required this.id,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onSelected,
    this.count,
  });

  final String id, label;
  final AppIcon icon;
  final bool selected;
  final VoidCallback onSelected;
  final int? count;
}

/// Category tabs row (Master `20433:181644`): scrolls when it does not fit.
class NotificationTabs extends StatelessWidget {
  const NotificationTabs({super.key, required this.tabs});
  final List<NotificationTab> tabs;

  @override
  Widget build(BuildContext context) => AppFilterBar(
    elementId: 'notifications.inbox.tabs',
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: NotificationInboxTokens.pageInset,
      vertical: NotificationInboxTokens.tabsBlock,
    ),
    gap: NotificationInboxTokens.tabsGap,
    chips: [
      for (final tab in tabs)
        AppFilterChip(
          elementId: 'notifications.inbox.tab.${tab.id}',
          label: tab.label,
          selected: tab.selected,
          presentation: AppFilterChipPresentation.master,
          leadingIcon: tab.icon,
          count: tab.count,
          onSelected: (_) => tab.onSelected(),
        ),
    ],
  );
}
