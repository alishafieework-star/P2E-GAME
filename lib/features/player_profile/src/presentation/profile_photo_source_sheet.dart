import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/platform/profile_photo.dart';
import 'widgets/profile_photo_source_options.dart';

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

// D-247/D-327: the approved AppSheet retains the two native source choices.
class _PhotoSources extends StatelessWidget {
  const _PhotoSources();

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final route = ModalRoute.of(context)!;
    void select(ProfilePhotoSource source) {
      if (!route.isCurrent) return;
      Navigator.of(context).pop((source: source, dismissed: route.completed));
    }

    return ProfilePhotoSourceOptions(
      title: s.accountEditPhotoTitle,
      libraryLabel: s.accountEditChoosePhoto,
      cameraLabel: s.accountEditTakePhoto,
      onChoose: () => select(ProfilePhotoSource.library),
      onCapture: () => select(ProfilePhotoSource.camera),
    );
  }
}
