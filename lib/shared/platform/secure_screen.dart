import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Keeps a screen that shows a password or a one-time code out of screenshots,
/// screen recordings and the recent-apps preview (D-487). Calls are counted:
/// protection stays while any holder remains.
abstract interface class SecureScreenPort {
  void acquire();
  void release();
}

final class _NoSecureScreen implements SecureScreenPort {
  const _NoSecureScreen();
  @override
  void acquire() {}
  @override
  void release() {}
}

final secureScreenPortProvider = Provider<SecureScreenPort>(
  (_) => const _NoSecureScreen(),
);

/// Protects the window for as long as [child] is mounted.
class SecureScreen extends ConsumerStatefulWidget {
  const SecureScreen({required this.child, super.key});
  final Widget child;

  @override
  ConsumerState<SecureScreen> createState() => _SecureScreenState();
}

class _SecureScreenState extends ConsumerState<SecureScreen> {
  late final SecureScreenPort _port;

  @override
  void initState() {
    super.initState();
    _port = ref.read(secureScreenPortProvider)..acquire();
  }

  @override
  void dispose() {
    _port.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
