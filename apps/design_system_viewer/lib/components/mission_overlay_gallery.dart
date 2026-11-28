import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

/// Provisional Gallery samples for the Mission dialog and filter sheet.
class MissionOverlayGallery extends StatelessWidget {
  const MissionOverlayGallery({super.key});

  @override
  Widget build(BuildContext context) {
    return UiIdentityScope(
      routeName: 'viewer.overlays',
      child: ListView(
        padding: const EdgeInsetsDirectional.all(16),
        children: [
          Builder(
            builder: (context) => AppButton(
              elementId: 'viewer.overlay.dialog',
              label: 'Open dialog',
              onPressed: () => AppDialog.show<void>(
                context: context,
                elementId: 'dialog.app',
                title: 'Couldn’t claim reward',
                body: 'Nothing was added. Your reward is still waiting.',
                actions: [
                  AppButton(
                    elementId: 'dialog.app.close',
                    label: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Builder(
            builder: (context) => AppButton(
              elementId: 'viewer.overlay.filter',
              label: 'Open filter',
              onPressed: () => AppFilterSheet.show(
                context: context,
                elementId: 'filter.sheet',
                title: 'Filter',
                clearLabel: 'Clear',
                applyLabel: 'Apply',
                initialSelection: const {},
                groups: const [
                  AppFilterGroup(
                    id: 'type',
                    title: 'Type',
                    options: [
                      AppFilterOption(id: 'quest', label: 'Quest'),
                      AppFilterOption(id: 'offer', label: 'Offer'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
