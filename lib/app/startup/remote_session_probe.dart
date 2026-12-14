import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/auth.dart';
import '../../features/auth/auth_data.dart';
import '../../shared/session/session.dart';
import '../config/app_config.dart';
import '../platform/transports.dart';
import '../platform/users_api_provider.dart';
import 'registration_resume.dart';

/// One cold-start `Me` probe per app run (P7). The startup gate waits for it,
/// so a restored session never flashes the Entry screen, and
/// [RemoteSessionRestore] reuses the same answer. A failure is signed out.
final remoteSessionProbeProvider = FutureProvider.family<bool, UsersApiBind>((
  ref,
  bind,
) async {
  await ref.read(jsonHttpTransportProvider).ready;
  final signedIn = await ref.read(usersApiClientProvider(bind)).restorePlayer();
  if (signedIn &&
      ref.mounted &&
      ref.read(sessionControllerProvider) == SessionStatus.signedOut) {
    ref.read(sessionControllerProvider.notifier).update(SessionStatus.signedIn);
  }
  return signedIn;
});

/// D-152: cold start asks `GET general/auth/Me`. A player (`userType` 4)
/// restores `signedIn`. Network failures stay signed out. A journey that
/// already signed in is left alone (D-139).
class RemoteSessionRestore extends ConsumerStatefulWidget {
  const RemoteSessionRestore({
    required this.config,
    required this.child,
    super.key,
  });

  final AppConfig config;
  final Widget child;

  @override
  ConsumerState<RemoteSessionRestore> createState() =>
      _RemoteSessionRestoreState();
}

class _RemoteSessionRestoreState extends ConsumerState<RemoteSessionRestore> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _restore();
    });
  }

  Future<void> _restore() async {
    final config = widget.config;
    if (config.backendMode != BackendMode.remote ||
        config.remoteApiBase.isEmpty) {
      return;
    }
    if (ref.read(sessionControllerProvider) != SessionStatus.signedOut) return;
    final bind = UsersApiBind(config.remoteApiBase, config.remoteApiOrigin);
    final client = ref.read(usersApiClientProvider(bind));
    final signedIn = await ref.read(remoteSessionProbeProvider(bind).future);

    if (!mounted) return;
    if (ref.read(sessionControllerProvider) != SessionStatus.signedOut) return;
    if (signedIn) {
      ref
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedIn);
      return;
    }
    final resume = await client.resumeRegistration();
    if (!mounted) return;
    if (ref.read(sessionControllerProvider) != SessionStatus.signedOut) return;
    final flow = resume == null ? null : resumeFlowFor(resume);
    if (flow == null) return;
    ref.read(authFlowProvider.notifier).accept(flow);
    ref.read(registrationResumeLockProvider.notifier).engage();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authFlowProvider, (_, next) {
      final config = widget.config;
      if (next != null ||
          config.backendMode != BackendMode.remote ||
          config.remoteApiBase.isEmpty) {
        return;
      }
      final bind = UsersApiBind(config.remoteApiBase, config.remoteApiOrigin);
      ref.read(usersApiClientProvider(bind)).discardRegistrationDraft();
    });
    return widget.child;
  }
}

/// The server's `step` is the last step the player COMPLETED: 1 code sent,
/// 2 code verified, 3 username saved, 4 account created (D-461, backend
/// `PlayerRegistrationStep`). The screen to open is the next one.
@visibleForTesting
AuthFlowResult? resumeFlowFor(RegistrationResume resume) {
  switch (resume.step) {
    case 1:
      final challenge = resume.challenge?.toDomain();
      if (challenge == null) return null;
      return AccountJourney(
        AuthStep.verify,
        phoneRaw: resume.maskedMobile,
        challenge: challenge,
      );
    case 2:
      return AccountJourney(AuthStep.username, phoneRaw: resume.maskedMobile);
    case 3:
      if (resume.userName.isEmpty) return null;
      return AccountJourney(
        AuthStep.createPassword,
        phoneRaw: resume.maskedMobile,
        username: resume.userName,
      );
    default:
      // The account exists but no session was opened: the player signs in
      // with the password from Entry. There is nothing to resume.
      return null;
  }
}
