import '../../shared/platform/identity_camera.dart';

/// SDK capture/start/finish futures own their native results even when the UI
/// has left. Retire immediately, then await that ownership before disposal.
final class IdentityCameraOperations {
  Future<Object?>? _pending;
  bool _retired = false;

  Future<T> run<T>(Future<T> Function() operation) {
    if (_retired) {
      return Future.error(const IdentityCameraFailure('camera_closed'));
    }
    if (_pending != null) {
      return Future.error(const IdentityCameraFailure('camera_busy'));
    }
    final work = Future<T>.sync(operation);
    _pending = work;
    return work.whenComplete(() {
      if (identical(_pending, work)) _pending = null;
    });
  }

  Future<void> retireAndDrain() async {
    _retired = true;
    final work = _pending;
    if (work != null) {
      try {
        await work;
      } on Object {
        /* Result failure does not skip native disposal. */
      }
    }
  }
}
