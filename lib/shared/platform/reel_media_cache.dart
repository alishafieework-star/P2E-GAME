import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Supplies bounded MP4 bytes to the mounted player after an explicit Play.
/// Null leaves the existing network playback path available.
abstract interface class ReelMediaCache {
  Future<String?> prepare(Uri media, {required bool Function() active});
}

final reelMediaCacheProvider = Provider<ReelMediaCache?>((_) => null);
