import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/platform/profile_photo.dart';

Future<ProfilePhotoSource?> showProfilePhotoSource(BuildContext context) async {
  final selection =
      await AppSheet.show<
        ({ProfilePhotoSource source, Future<void> dismissed})
      >(
        context: context,
        elementId: 'account.edit.photo-source',
        child: const _PhotoSources(),
      );
  if (selection == null) return null;
  await selection.dismissed;
  return selection.source;
}

// D-247: the approved AppSheet provides only the two source choices.
class _PhotoSources extends StatelessWidget {
  const _PhotoSources();

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final route = ModalRoute.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AccountMenuTokens.sectionGap,
      children: [
        for (final (source, label) in [
          (ProfilePhotoSource.library, s.accountEditChoosePhoto),
          (ProfilePhotoSource.camera, s.accountEditTakePhoto),
        ])
          AppButton(
            elementId: 'account.edit.photo-source.${source.name}',
            label: label,
            type: AppButtonType.tonal,
            onPressed: () {
              if (!route.isCurrent) return;
              Navigator.of(context)
                  .pop((source: source, dismissed: route.completed));
            },
          ),
      ],
    );
  }
}
