import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The composition root supplies the active account's confirmed image.
final profileAvatarImageProvider = Provider<ImageProvider<Object>?>(
  (_) => null,
);

/// Null keeps a host's own identity projection. An empty value means pending.
final profileAvatarInitialProvider = Provider<String?>((_) => null);
