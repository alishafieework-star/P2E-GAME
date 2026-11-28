import 'package:file_selector/file_selector.dart';

import '../../core/errors/app_failure.dart';
import '../../shared/platform/image_selection.dart';

/// One JPEG/PNG selection contract on both native targets; no platform branches.
// PLATFORM(PE-007): the OS owns chooser chrome; both targets return the same image/cancel contract.
final class SystemImageSelection implements ImageSelectionPort {
  const SystemImageSelection({this.selectImage});
  final Future<XFile?> Function(List<XTypeGroup>)? selectImage;
  @override
  Future<Result<SelectedImage?>> choose({
    required int maxBytes,
    required String typeLabel,
  }) async {
    try {
      final groups = [
        XTypeGroup(
          label: typeLabel,
          extensions: const ['jpg', 'jpeg', 'png'],
          mimeTypes: const ['image/jpeg', 'image/png'],
          uniformTypeIdentifiers: const ['public.jpeg', 'public.png'],
        ),
      ];
      final file = selectImage == null
          ? await openFile(acceptedTypeGroups: groups)
          : await selectImage!(groups);
      if (file == null) return const Success(null);
      final size = await file.length();
      if (size <= 0 || size > maxBytes) {
        return Failure(ValidationFailure({'photo': 'size'}));
      }
      final bytes = await file.readAsBytes();
      if (bytes.length > maxBytes) {
        return Failure(ValidationFailure({'photo': 'size'}));
      }
      return Success(SelectedImage(name: file.name, bytes: bytes));
    } on Object {
      return const Failure(UnknownFailure());
    }
  }
}
