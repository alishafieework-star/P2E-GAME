import '../../core/errors/app_failure.dart';
import 'image_selection.dart';

enum ProfilePhotoSource { library, camera }

abstract interface class ProfilePhotoPort {
  Future<Result<SelectedImage?>> select(ProfilePhotoSource source);
}
