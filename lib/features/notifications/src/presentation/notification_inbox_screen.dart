import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/navigation/app_locations.dart';
import '../../../../shared/navigation/open_app_link.dart';
import '../../../../shared/widgets/confirmation_toast.dart';
import '../../../../shared/widgets/list_row.dart';
import '../../../../shared/widgets/page_back_app_bar.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

import '../application/notification_inbox.dart';
import '../application/notification_inbox_providers.dart';
import '../domain/notification_models.dart';
import 'notification_glyph.dart';
import 'notification_tokens.dart';
import 'widgets/notification_artwork.dart';
import 'widgets/notification_row.dart';
import 'widgets/notification_tabs.dart';

typedef _K = NotificationInboxTokens;
typedef _T = SettingsProfileInstanceText;

/// Notifications inbox (Figma Master `20433:181634`, `:181451`, `:181817`).
/// Items, order and outcomes come from the backend; this screen shows them,
/// sends the player's choices and keeps every change optimistic (D-184).
class NotificationInboxScreen extends ConsumerStatefulWidget {
  const NotificationInboxScreen({super.key});

  @override
  ConsumerState<NotificationInboxScreen> createState() =>
      _NotificationInboxScreenState();
}

class _NotificationInboxScreenState
    extends ConsumerState<NotificationInboxScreen> {
  NotificationCategory? _tab;
  final Set<String> _busy = {};

  /// A refused or failed action says so in a toast, close to where the player
  /// acted, instead of a note at the top of a long list.
  void _fail() {
    if (!mounted) return;
    final s = AppLocalizations.of(context);
    ConfirmationToast.show(
      context,
      message: s.notifActionFailed,
      showCheck: false,
      closeLabel: s.notifDismissToast,
      onDismiss: () {},
    );
  }

  Future<void> _guard(Future<void> Function() work) async {
    try {
      await work();
    } on Object {
      _fail();
    }
  }

  Future<void> _act(AppNotification item, NotificationAction action) async {
    if (!_busy.add(item.id)) return;
    await _guard(
      () => ref.read(notificationInboxProvider.notifier).act(item.id, action),
    );
    _busy.remove(item.id);
  }

  void _open(AppNotification item) {
    final controller = ref.read(notificationInboxProvider.notifier);
    controller.markRead(item.id);
    final link = item.deepLink;
    if (link != null) openAppLink(GoRouter.of(context), link);
  }

  Future<void> _remove(AppNotification item) async {
    final s = AppLocalizations.of(context);
    final controller = ref.read(notificationInboxProvider.notifier);
    try {
      final removal = await controller.remove(item.id);
      if (!mounted) return;
      ConfirmationToast.show(
        context,
        message: s.notifRemoved,
        showCheck: false,
        actionLabel: s.notifUndo,
        closeLabel: s.notifDismissToast,
        onAction: () => _guard(() => controller.undoRemove(removal)),
        onDismiss: () {},
      );
    } on Object {
      _fail();
    }
  }

  List<Widget> _actions(AppLocalizations s, AppNotification item) {
    final busy = _busy.contains(item.id);
    return [
      for (final action in item.actions)
        switch (action) {
          NotificationAction.claim => AppButton(
            elementId: 'notifications.inbox.${item.id}.claim',
            label: s.notifActionClaim,
            size: AppButtonSize.small,
            tone: AppButtonTone.gradient,
            icon: const NotificationArtwork(
              NotificationArtworkId.inboxGiftWhite,
            ),
            iconMode: ButtonIconMode.fill,
            onPressed: busy ? null : () => _act(item, action),
          ),
          NotificationAction.accept => AppButton(
            elementId: 'notifications.inbox.${item.id}.accept',
            label: s.notifActionAccept,
            size: AppButtonSize.small,
            icon: const NotificationArtwork(
              NotificationArtworkId.inboxPersonAddWhite,
            ),
            iconMode: ButtonIconMode.fill,
            onPressed: busy ? null : () => _act(item, action),
          ),
          NotificationAction.decline => AppButton(
            elementId: 'notifications.inbox.${item.id}.decline',
            label: s.notifActionDecline,
            size: AppButtonSize.small,
            type: AppButtonType.outlined,
            onPressed: busy ? null : () => _act(item, action),
          ),
        },
    ];
  }

  Widget _tabs(AppLocalizations s, int unread) {
    NotificationTab tab(
      String id,
      String label,
      NotificationCategory? category,
      AppIcon icon, {
      int? count,
    }) => NotificationTab(
      id: id,
      label: label,
      icon: icon,
      selected: _tab == category,
      count: count,
      onSelected: () => setState(() => _tab = category),
    );
    return NotificationTabs(
      tabs: [
        tab(
          'all',
          s.notifTabAll,
          null,
          const AssetAppIcon(AppIconId.notifications, decorative: true),
          count: unread == 0 ? null : unread,
        ),
        tab(
          'rewards',
          s.notifTabRewards,
          NotificationCategory.rewards,
          const NotificationArtwork(NotificationArtworkId.inboxGift),
        ),
        tab(
          'social',
          s.notifTabSocial,
          NotificationCategory.social,
          const AssetAppIcon(AppIconId.person, decorative: true),
        ),
        tab(
          'games',
          s.notifTabGames,
          NotificationCategory.games,
          const AssetAppIcon(AppIconId.sportsEsports, decorative: true),
        ),
        tab(
          'account',
          s.notifTabAccount,
          NotificationCategory.account,
          const AssetAppIcon(AppIconId.idCard, decorative: true),
        ),
      ],
    );
  }

  Widget _section(
    AppLocalizations s,
    String title,
    List<AppNotification> items,
    SkinRoleValues roles,
    bool persian,
  ) {
    return Padding(
      padding: const EdgeInsetsDirectional.all(_K.pageInset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _K.sectionGap,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: _K.sectionLabelInset,
            ),
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: _T
                    .bioLabel(persian: persian)
                    .copyWith(color: roles.onSurfaceEmphasis),
              ),
            ),
          ),
          Material(
            color: roles.surfaceContainerBase,
            borderRadius: BorderRadiusDirectional.circular(_K.groupRadius),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [for (final item in items) _row(s, item, roles)],
            ),
          ),
        ],
      ),
    );
  }

  Widget _swipeBackground(SkinRoleValues roles, AlignmentDirectional side) =>
      ColoredBox(
        color: roles.color('Surface Container/High'),
        child: Align(
          alignment: side,
          child: const Padding(
            padding: EdgeInsetsDirectional.symmetric(horizontal: _K.pageInset),
            child: AssetAppIcon(AppIconId.close, decorative: true),
          ),
        ),
      );

  Widget _row(AppLocalizations s, AppNotification item, SkinRoleValues roles) {
    final (artwork, tone) = notificationGlyph(item);
    final lines = [?item.subtitle, ...item.meta];
    return Dismissible(
      key: ValueKey('notification-${item.id}'),
      onDismissed: (_) => _remove(item),
      background: _swipeBackground(roles, AlignmentDirectional.centerStart),
      secondaryBackground: _swipeBackground(
        roles,
        AlignmentDirectional.centerEnd,
      ),
      child: NotificationRow(
        elementId: 'notifications.inbox.${item.id}',
        title: item.title,
        time: notificationTimeLabel(context, item.createdAt),
        glyph: NotificationArtwork(artwork),
        tone: tone,
        unread: item.unread,
        unreadLabel: s.notifUnread,
        meta: lines.isEmpty ? null : lines.join(' · '),
        actions: _actions(s, item),
        onPressed: () => _open(item),
      ),
    );
  }

  Widget _message(String title, String? detail, {Widget? action}) => Padding(
    padding: const EdgeInsetsDirectional.all(_K.pageInset * 2),
    child: Column(
      spacing: _K.sectionGap,
      children: [
        Text(title, textAlign: TextAlign.center),
        if (detail != null) Text(detail, textAlign: TextAlign.center),
        ?action,
      ],
    ),
  );

  Widget _body(AppLocalizations s, InboxState inbox) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final now = DateTime.now();
    final visible = inbox.visible(_tab);
    final today = [
      for (final item in visible)
        if (inboxDayOf(item.createdAt, now) == InboxDay.today) item,
    ];
    final earlier = [
      for (final item in visible)
        if (inboxDayOf(item.createdAt, now) == InboxDay.earlier) item,
    ];
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.extentAfter < 200) {
          ref.read(notificationInboxProvider.notifier).loadMore();
        }
        return false;
      },
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: _K.pageInset,
                vertical: _K.headerBlock,
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: _K.headerTitleInset,
                    ),
                    child: Semantics(
                      header: true,
                      child: Text(
                        s.notifInboxTitle,
                        style: _T
                            .pageTitle(persian: persian)
                            .copyWith(color: roles.onSurfaceEmphasis),
                      ),
                    ),
                  ),
                  AppButton(
                    elementId: 'notifications.inbox.mark-all-read',
                    label: s.notifMarkAllRead,
                    size: AppButtonSize.small,
                    type: AppButtonType.text,
                    onPressed: inbox.unreadCount == 0
                        ? null
                        : () => _guard(
                            ref
                                .read(notificationInboxProvider.notifier)
                                .markAllRead,
                          ),
                  ),
                ],
              ),
            ),
            _tabs(s, inbox.unreadCount),
            if (inbox.stale)
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: _K.pageInset,
                  vertical: _K.sectionGap,
                ),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    s.notifInboxStale,
                    style: _T
                        .inviteNote(persian: persian)
                        .copyWith(color: roles.onSurfaceVariant),
                  ),
                ),
              ),
            if (visible.isEmpty)
              _message(
                s.notifInboxEmptyTitle,
                inbox.items.isEmpty
                    ? s.notifInboxEmptyDetail
                    : s.notifInboxEmptyTabDetail,
              )
            else ...[
              if (today.isNotEmpty)
                _section(s, s.notifDayToday, today, roles, persian),
              if (earlier.isNotEmpty)
                _section(s, s.notifDayEarlier, earlier, roles, persian),
            ],
            Padding(
              padding: const EdgeInsetsDirectional.all(_K.pageInset),
              child: Material(
                color: roles.surfaceContainerBase,
                borderRadius: BorderRadiusDirectional.circular(_K.groupRadius),
                clipBehavior: Clip.antiAlias,
                child: ListRow(
                  elementId: 'notifications.inbox.settings-link',
                  label: s.notifSettingsLink,
                  icon: AppIconId.notifications,
                  onPressed: () =>
                      context.push(AppLocations.notificationSettings),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final inbox = ref.watch(notificationInboxProvider);
    final Widget body;
    if (inbox.value case final InboxState value) {
      body = _body(s, value);
    } else if (inbox.hasError) {
      body = _message(
        s.notifInboxFailed,
        null,
        action: AppButton(
          elementId: 'notifications.inbox.retry',
          label: s.notifRetry,
          onPressed: () => ref.invalidate(notificationInboxProvider),
        ),
      );
    } else {
      body = const Center(child: CircularProgressIndicator());
    }
    return Theme(
      data: Theme.of(context)
          .copyWith(scaffoldBackgroundColor: roles.color('Surface/Base')),
      child: PageScaffold(
        elementId: 'notifications.inbox.page',
        appBar: PageBackAppBar(
          elementId: 'notifications.inbox.app-bar',
          configuration: BackAppBar.backOnly(
            back: AppBarAction(
              label: s.shellBack,
              onPressed: () => context.pop(),
            ),
          ),
        ),
        child: body,
      ),
    );
  }
}
