import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

enum MissionHeadingSpacing { content, tabs }

/// Mission page heading on the Master Page Header (D-392). The optional action
/// sits after the header block; `spacing` only keeps the existing gap below.
class MissionHeading extends StatelessWidget {
  const MissionHeading({
    super.key,
    required this.title,
    this.subtitle = '',
    this.action,
    this.spacing = MissionHeadingSpacing.content,
  });
  final String title, subtitle;
  final Widget? action;
  final MissionHeadingSpacing spacing;
  @override
  Widget build(BuildContext context) {
    if (title.isEmpty) {
      return action == null
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 24),
              child: action,
            );
    }
    final header = AppPageHeader(
      elementId: 'mission.heading',
      title: title,
      subtitle: subtitle.isEmpty ? null : subtitle,
    );
    if (action == null) return header;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: header),
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 24),
          child: action!,
        ),
      ],
    );
  }
}
