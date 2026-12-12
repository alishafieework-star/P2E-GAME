import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/notifications/notifications.dart';
import '../shared/navigation/app_locations.dart';
import '../shared/navigation/open_app_link.dart';
import '../shared/platform/notification_delivery.dart';
import '../shared/session/session.dart';
import 'router/app_router.dart';

/// Runs notification delivery for the signed-in player (D-459): starts the
/// coordinator, shows in-app banners above the navigator and routes a tapped
/// notification. The route is checked: only app paths are opened.
class NotificationDeliveryHost extends ConsumerStatefulWidget {
  const NotificationDeliveryHost({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<NotificationDeliveryHost> createState() =>
      _NotificationDeliveryHostState();
}

class _NotificationDeliveryHostState
    extends ConsumerState<NotificationDeliveryHost>
    with WidgetsBindingObserver {
  ({String? id, String path})? _waiting;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_takeTap());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_takeTap());
  }

  bool get _signedIn =>
      ref.read(sessionControllerProvider) == SessionStatus.signedIn;

  Future<void> _takeTap() async {
    String? payload;
    try {
      payload = await ref.read(notificationTapPortProvider).takeLaunchPayload();
    } on Object {
      return;
    }
    final tap = NotificationTapPayload.tryDecode(payload);
    if (tap != null) _route(tap.path, readId: tap.id);
  }

  void _route(String path, {String? readId}) {
    // Only in-app paths; a payload is never a URL or another scheme.
    if (!AppLocations.isInApp(path)) return;
    if (!_signedIn) {
      _waiting = (id: readId, path: path);
      return;
    }
    if (readId != null) unawaited(_markRead(readId));
    final router = ref.read(appRouterProvider);
    openAppLink(router, path);
  }

  /// Waits for the inbox so a tap that cold-started the app still reads it.
  Future<void> _markRead(String id) async {
    try {
      await ref.read(notificationInboxProvider.future);
      await ref.read(notificationInboxProvider.notifier).markRead(id);
    } on Object {
      // The item stays unread; the inbox is still correct.
    }
  }

  void _open(AppNotification item) {
    _route(item.deepLink ?? '/notifications', readId: item.id);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(sessionControllerProvider, (previous, status) {
      // P7: a tap kept for one account is never opened for the next one.
      if (previous == SessionStatus.signedIn &&
          status != SessionStatus.signedIn) {
        _waiting = null;
      }
      final waiting = _waiting;
      if (status == SessionStatus.signedIn && waiting != null) {
        _waiting = null;
        _route(waiting.path, readId: waiting.id);
      }
    });
    // Watching the status restarts delivery on login, logout and switching.
    final signedIn =
        ref.watch(sessionControllerProvider) == SessionStatus.signedIn;
    if (signedIn) ref.watch(notificationDeliveryCoordinatorProvider);
    return NotificationBannerHost(onOpen: _open, child: widget.child);
  }
}
