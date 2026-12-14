import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/account_json_store.dart';
import '../../features/games/games.dart';
import '../../features/help_center/help_center_data.dart';
import '../../features/notifications/notifications_data.dart';
import '../../shared/profile/api_profile_repository.dart';
import '../../shared/profile/avatar_ids.dart';
import '../../shared/profile/profile.dart';
import '../../shared/platform/identity_camera.dart';
import '../../shared/session/session.dart';
import '../config/app_config.dart';
import '../platform/api_client_provider.dart';
import '../platform/game_details_store.dart';
import '../platform/transports.dart';
import '../platform/users_api_provider.dart';
import '../platform/webview_data_cleanup.dart';

/// Account scope for the real backend (audit 3, S6/S7).
///
/// Signed in: the player id from `Me` advances [sessionScopeProvider], which
/// namespaces every account cache. Signed out or expired, by either a logout or
/// a `SESSION_INVALID`: games stop, web data is wiped, the leaving account's
/// saved inbox and Help Center copy are removed and the scope advances to no
/// one, so nothing of that account can render for the next.
class RemoteSessionLifecycle extends ConsumerStatefulWidget {
  const RemoteSessionLifecycle({
    required this.config,
    required this.child,
    super.key,
  });

  final AppConfig config;
  final Widget child;

  @override
  ConsumerState<RemoteSessionLifecycle> createState() =>
      _RemoteSessionLifecycleState();
}

class _RemoteSessionLifecycleState
    extends ConsumerState<RemoteSessionLifecycle> {
  ProviderSubscription<SessionStatus>? _status;
  Future<void> _work = Future.value();

  bool get _remote =>
      widget.config.backendMode == BackendMode.remote &&
      widget.config.remoteApiBase.isNotEmpty;

  @override
  void initState() {
    super.initState();
    if (!_remote) return;
    _status = ref.listenManual(sessionControllerProvider, (_, next) {
      _work = _work.then((_) => _apply(next)).catchError((Object _) {});
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _status?.close();
    super.dispose();
  }

  Future<void> _apply(SessionStatus status) async {
    if (!mounted) return;
    if (status == SessionStatus.signedIn) {
      await _enter();
    } else {
      await _leave();
    }
  }

  bool get _signedIn =>
      mounted && ref.read(sessionControllerProvider) == SessionStatus.signedIn;

  Future<void> _enter() async {
    if (ref.read(sessionScopeProvider).userId != null) return;
    final transport = ref.read(jsonHttpTransportProvider);
    final client = ref.read(
      usersApiClientProvider(
        UsersApiBind(
          widget.config.remoteApiBase,
          widget.config.remoteApiOrigin,
        ),
      ),
    );
    // Read before the scope changes: the selection resets with the account.
    final chosen = ref.read(profileSelectionProvider);
    for (var attempt = 0; attempt < 4 && _signedIn; attempt++) {
      final revision = transport.sessionRevision;
      String? id;
      try {
        id = await client.verifiedPlayerId();
      } catch (_) {
        id = null;
      }
      if (!_signedIn || revision != transport.sessionRevision) return;
      if (id != null) {
        ref.read(sessionScopeProvider.notifier).advance(id);
        await _sendAvatar(chosen, id);
        return;
      }
      await Future<void>.delayed(Duration(seconds: 2 << attempt));
    }
  }

  /// The avatar picked during setup is saved on the server and this device.
  Future<void> _sendAvatar(Profile? chosen, String account) async {
    final api = ref.read(apiClientProvider);
    // Welcome Back applies a placeholder "initial" selection: only a picked
    // character is a choice. The initial letter is the server default.
    if (api == null || chosen?.avatar.mode != PlayerAvatarMode.character) {
      return;
    }
    await ApiProfileRepository(
      api,
      saved: SavedAvatar(
        AccountJsonStore(ref.read(gameDetailsCacheStoreProvider), account),
      ),
    ).selectAvatar(chosen!.avatar);
    if (mounted) ref.invalidate(profileProvider);
  }

  Future<void> _leave() async {
    final scope = ref.read(sessionScopeProvider);
    final userId = scope.userId;
    if (userId == null) return;
    // Publish "no account" first: every account provider drops its data at once.
    ref.read(sessionScopeProvider.notifier).advance(null);
    await _quietly(() async {
      await ref.read(identityCameraPortProvider)?.stopAll();
    });
    await _quietly(() => ref.read(activeGameSessionsProvider).endAll());
    await _quietly(() => ref.read(webViewDataCleanupProvider).clear());
    if (!mounted) return;
    final store = AccountJsonStore(
      ref.read(gameDetailsCacheStoreProvider),
      userId,
    );
    await _quietly(() => JsonNotificationInboxCache(store).clear());
    await _quietly(() => JsonHelpCache(store).clear());
  }

  Future<void> _quietly(Future<void> Function() step) async {
    try {
      await step();
    } catch (_) {
      // A platform cleanup that fails must not keep the old account visible.
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
