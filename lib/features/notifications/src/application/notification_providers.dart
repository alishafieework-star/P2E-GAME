import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/platform/notification_permission.dart';
import '../../../../shared/session/session.dart';
import '../domain/notification_preferences.dart';
import '../domain/repositories.dart';

/// Bound by `lib/app`. Null while no backend is configured (production
/// remote wiring is out of scope, OD-6); screens then show their error state.
final notificationRepositoryProvider = Provider<NotificationRepository?>(
  (_) => null,
);

/// Account-scoped notification preferences (D-184). The scope watch drops the
/// previous account's values on logout or account switch.
final accountNotificationPreferencesProvider =
    AsyncNotifierProvider<
      AccountNotificationPreferencesController,
      AccountNotificationPreferences
    >(AccountNotificationPreferencesController.new);

class AccountNotificationPreferencesController
    extends AsyncNotifier<AccountNotificationPreferences> {
  Future<void> _writes = Future.value();

  @override
  Future<AccountNotificationPreferences> build() async {
    ref.watch(sessionScopeProvider);
    final repository = ref.watch(notificationRepositoryProvider);
    if (repository == null) throw StateError('notifications_unavailable');
    return repository.loadPreferences();
  }

  /// Applies [change] to the current values: the screen updates at once and
  /// rolls back when the server refuses (the server owns the outcome).
  Future<void> apply(
    AccountNotificationPreferences Function(AccountNotificationPreferences)
    change,
  ) {
    final operation = _writes.then((_) async {
      if (!ref.mounted) return;
      final before = await future;
      if (!ref.mounted) return;
      final repository = ref.read(notificationRepositoryProvider);
      if (repository == null) throw StateError('notifications_unavailable');
      final next = change(before);
      state = AsyncData(next);
      try {
        final saved = await repository.savePreferences(next);
        if (ref.mounted) state = AsyncData(saved);
      } on Object {
        if (ref.mounted) state = AsyncData(before);
        rethrow;
      }
    });
    _writes = operation.then<void>((_) {}, onError: (Object _) {});
    return operation;
  }
}

/// What the OS currently allows. Refresh with `ref.invalidate` after the
/// player returns from system settings.
final notificationOsStatusProvider =
    FutureProvider.autoDispose<NotificationPermissionStatus>(
      (ref) => ref.watch(notificationPermissionPortProvider).status(),
    );
