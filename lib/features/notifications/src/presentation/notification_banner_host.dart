import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../application/notification_delivery_coordinator.dart';
import '../domain/notification_models.dart';
import 'notification_glyph.dart';
import 'notification_tokens.dart';
import 'widgets/notification_artwork.dart';
import 'widgets/notification_row.dart';

typedef _K = NotificationInboxTokens;
typedef _B = NotificationBannerTokens;

/// Shows the first queued notification at the top of the app for a few
/// seconds (D-459). Tapping it calls [onOpen]; the owner routes and marks it
/// read. Sits above the navigator, so it works on every page.
class NotificationBannerHost extends ConsumerStatefulWidget {
  const NotificationBannerHost({
    super.key,
    required this.child,
    required this.onOpen,
  });

  final Widget child;
  final void Function(AppNotification item) onOpen;

  @override
  ConsumerState<NotificationBannerHost> createState() =>
      _NotificationBannerHostState();
}

class _NotificationBannerHostState
    extends ConsumerState<NotificationBannerHost> {
  Timer? _timer;
  String? _timed;

  void _schedule(AppNotification? current) {
    if (current?.id == _timed) return;
    _timer?.cancel();
    _timed = current?.id;
    if (current == null) return;
    _timer = Timer(_B.showFor, () {
      if (mounted) {
        ref.read(notificationBannerQueueProvider.notifier).dismiss(current.id);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final queue = ref.watch(notificationBannerQueueProvider);
    final current = queue.isEmpty ? null : queue.first;
    _schedule(current);
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Stack(
      children: [
        widget.child,
        PositionedDirectional(
          top: MediaQuery.paddingOf(context).top + _B.topGap,
          start: _K.pageInset,
          end: _K.pageInset,
          child: AnimatedSwitcher(
            duration: reduce ? Duration.zero : _B.motion,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, -0.4),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: current == null
                ? const SizedBox.shrink(key: ValueKey('none'))
                : Semantics(
                    key: ValueKey(current.id),
                    liveRegion: true,
                    // Swipe up to put it away early.
                    child: Dismissible(
                      key: ValueKey('swipe-${current.id}'),
                      direction: DismissDirection.up,
                      onDismissed: (_) => ref
                          .read(notificationBannerQueueProvider.notifier)
                          .dismiss(current.id),
                      child: Material(
                        color: roles.surfaceContainerBase,
                        elevation: _B.elevation,
                        borderRadius: BorderRadiusDirectional.circular(
                          _K.groupRadius,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: _row(context, current),
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, AppNotification item) {
    final (artwork, tone) = notificationGlyph(item);
    final lines = [if (item.subtitle != null) item.subtitle!, ...item.meta];
    return NotificationRow(
      elementId: 'notifications.banner.${item.id}',
      title: item.title,
      time: notificationTimeLabel(context, item.createdAt),
      glyph: NotificationArtwork(artwork),
      tone: tone,
      unread: false,
      unreadLabel: AppLocalizations.of(context).notifUnread,
      meta: lines.isEmpty ? null : lines.join(' · '),
      onPressed: () {
        ref.read(notificationBannerQueueProvider.notifier).dismiss(item.id);
        widget.onOpen(item);
      },
    );
  }
}
