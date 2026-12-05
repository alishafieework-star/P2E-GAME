import 'package:flutter/services.dart';

import '../../core/errors/app_failure.dart';
import '../../shared/platform/image_selection.dart';
import '../../shared/platform/profile_photo.dart';

// PLATFORM(PE-010): the system owns photo selection, camera and permission UI.
final class SystemProfilePhoto implements ProfilePhotoPort {
  const SystemProfilePhoto();

  static const channel = MethodChannel('ir.mci.mygame.p2e/profile_photo');

  @override
  Future<Result<SelectedImage?>> select(ProfilePhotoSource source) async {
    try {
      final bytes = await channel.invokeMethod<Uint8List>(
        'select',
        source.name,
      );
      if (bytes == null) return const Success(null);
      if (bytes.isEmpty) return const Failure(UnknownFailure());
      return Success(SelectedImage(name: 'profile-photo.jpg', bytes: bytes));
    } on PlatformException catch (error) {
      if (error.code == 'camera_denied') {
        return const Failure(ForbiddenFailure());
      }
      return const Failure(UnknownFailure());
    } on MissingPluginException {
      return const Failure(UnknownFailure());
    }
  }
}
