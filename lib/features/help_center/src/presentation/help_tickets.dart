import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/shared/tour/tour_target.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/formatting/dates.dart';
import '../../../../shared/navigation/app_locations.dart';
import '../../../../shared/widgets/confirmation_toast.dart';
import '../../../../shared/widgets/list_row.dart';
import '../../../../shared/widgets/page_back_app_bar.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

import '../application/help_attachments.dart';
import '../application/help_content.dart';
import '../application/help_providers.dart';
import '../domain/help_models.dart';
import 'help_attachments_row.dart';
import 'help_center_screen.dart' show helpDepartmentLabel;
import 'help_tokens.dart';
import 'widgets/help_parts.dart';

typedef _K = HelpTokens;
typedef _T = SettingsProfileInstanceText;

String _statusLabel(AppLocalizations s, HelpTicketStatus status) =>
    switch (status) {
      HelpTicketStatus.newReply => s.helpStatusNew,
      HelpTicketStatus.waiting => s.helpStatusWaiting,
      HelpTicketStatus.solved => s.helpStatusSolved,
    };

Color _statusColor(SkinRoleValues roles, HelpTicketStatus status) =>
    switch (status) {
      HelpTicketStatus.newReply => roles.color('Palette/Primary'),
      HelpTicketStatus.waiting => roles.onSurfaceVariant,
      HelpTicketStatus.solved => roles.color('Status/Success'),
    };

/// Tickets tab body (Figma Tickets frame): the list plus "New ticket".
class HelpTicketsBody extends ConsumerStatefulWidget {
  const HelpTicketsBody({super.key});

  @override
  ConsumerState<HelpTicketsBody> createState() => _HelpTicketsBodyState();
}

class _HelpTicketsBodyState extends ConsumerState<HelpTicketsBody> {
  /// 0 all, 1 open (new reply or waiting), 2 solved.
  int _filter = 0;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final locale = Localizations.localeOf(context).languageCode;
    final tickets = ref.watch(helpTicketsProvider);
    return tickets.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: _K.sectionGap,
          children: [
            Text(s.helpFailed),
            AppButton(
              elementId: 'help.tickets.retry',
              label: s.helpRetry,
              onPressed: () => ref.invalidate(helpTicketsProvider),
            ),
          ],
        ),
      ),
      data: (list) {
        final shown = [
          for (final t in list.items)
            if (_filter == 0 ||
                (_filter == 1) == (t.status != HelpTicketStatus.solved))
              t,
        ];
        return SingleChildScrollView(
          padding: const EdgeInsetsDirectional.only(
            start: _K.pageInset,
            end: _K.pageInset,
            bottom: _K.bodyBottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _K.sectionGap,
            children: [
              Semantics(
                header: true,
                child: Text(
                  s.helpTicketsTitle,
                  style: _T
                      .pageTitle(persian: persian)
                      .copyWith(color: roles.onSurfaceEmphasis),
                ),
              ),
              Text(
                s.helpTicketsSubtitle(list.items.length),
                style: _T
                    .inviteNote(persian: persian)
                    .copyWith(color: roles.onSurfaceVariant),
              ),
              TourTarget(
                key: const ValueKey('help.tickets.new'),
                id: 'help.tickets.new',
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AppButton(
                    elementId: 'help.tickets.new',
                    label: s.helpNewTicket,
                    size: AppButtonSize.small,
                    onPressed: () async {
                      await context.push(AppLocations.helpNewTicket);
                      ref.invalidate(helpTicketsProvider);
                    },
                  ),
                ),
              ),
              TourTarget(
                key: const ValueKey('help.tickets.filter'),
                id: 'help.tickets.filter',
                child: Wrap(
                  spacing: _K.chipGap,
                  runSpacing: _K.chipGap,
                  children: [
                    for (final (i, label) in [
                      s.helpTicketsFilterAll,
                      s.helpTicketsFilterOpen,
                      s.helpTicketsFilterSolved,
                    ].indexed)
                      HelpCategoryTab(
                        scope: 'tickets',
                        id: 'f$i',
                        label: label,
                        selected: _filter == i,
                        onSelected: () => setState(() => _filter = i),
                      ),
                  ],
                ),
              ),
              if (shown.isEmpty)
                Text(
                  s.helpTicketsEmpty,
                  style: _T
                      .inviteNote(persian: persian)
                      .copyWith(color: roles.onSurfaceVariant),
                )
              else
                TourTarget(
                  key: const ValueKey('help.tickets.list'),
                  id: 'help.tickets.list',
                  child: Material(
                    color: roles.surfaceContainerBase,
                    borderRadius: BorderRadiusDirectional.circular(
                      _K.listRadius,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (final t in shown)
                          HelpTicketRow(
                            title: t.title,
                            meta:
                                '${t.code} · ${helpDepartmentLabel(s, t.department)}',
                            time: formatMediumDate(
                              t.lastAt,
                              languageCode: locale,
                            ),
                            preview: t.preview,
                            status: _statusLabel(s, t.status),
                            unread: t.unread,
                            unreadLabel: s.helpUnread,
                            dotColor: roles.color('Palette/Primary'),
                            titleStyle: _T
                                .bioLabel(persian: persian)
                                .copyWith(color: roles.onSurfaceEmphasis),
                            metaStyle: _T
                                .inviteNote(persian: persian)
                                .copyWith(color: roles.onSurfaceVariant),
                            statusStyle: _T
                                .inviteNote(persian: persian)
                                .copyWith(color: _statusColor(roles, t.status)),
                            onPressed: () =>
                                context.push(AppLocations.helpChat(t.id)),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// New ticket (Figma New Ticket 1 to 3): department, topic, suggested
/// answers, then the message. The server creates the ticket (D-184).
class HelpNewTicketScreen extends ConsumerStatefulWidget {
  const HelpNewTicketScreen({super.key});

  @override
  ConsumerState<HelpNewTicketScreen> createState() =>
      _HelpNewTicketScreenState();
}

class _HelpNewTicketScreenState extends ConsumerState<HelpNewTicketScreen> {
  int _step = 0;
  HelpDepartment? _department;
  HelpTopic? _topic;
  String? _orderId;
  bool _sending = false;
  final _message = TextEditingController();
  final _picked = <HelpPickedImage>[];
  bool _picking = false;

  @override
  void initState() {
    super.initState();
    _message.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  void _back() {
    if (_step == 0) {
      context.pop();
    } else {
      setState(() => _step = _step == 3 ? 2 : _step - 1);
    }
  }

  void _note(String message, {bool ok = false}) => ConfirmationToast.show(
    context,
    message: message,
    showCheck: ok,
    closeLabel: AppLocalizations.of(context).helpSearchClear,
    onDismiss: () {},
  );

  Future<void> _addPicture() async {
    if (_picking) return;
    final s = AppLocalizations.of(context);
    setState(() => _picking = true);
    final result = await pickHelpImage(
      ref,
      alreadyPicked: _picked.length,
      typeLabel: s.helpAttachTypes,
    );
    if (!mounted) return;
    setState(() {
      _picking = false;
      if (result.image case final image?) _picked.add(image);
    });
    switch (result.outcome) {
      case HelpPickOutcome.full:
        _note(s.helpAttachFull);
      case HelpPickOutcome.failed:
        _note(s.helpAttachFailed);
      case HelpPickOutcome.picked || HelpPickOutcome.cancelled:
        break;
    }
  }

  Future<void> _send() async {
    final s = AppLocalizations.of(context);
    final repo = ref.read(helpRepositoryProvider);
    final department = _department;
    if (repo == null || department == null || _sending) return;
    setState(() => _sending = true);
    try {
      final ticket = await repo.createTicket(
        NewTicketRequest(
          department: department,
          topicId: _topic?.id,
          orderId: _orderId,
          message: _message.text.trim(),
          attachments: [for (final p in _picked) p.attachment],
        ),
      );
      ref.read(helpAttachmentBytesProvider.notifier).put({
        for (final p in _picked) p.attachment.id: p.bytes,
      });
      if (!mounted) return;
      ref.invalidate(helpTicketsProvider);
      final router = GoRouter.of(context);
      ConfirmationToast.show(
        context,
        message: s.helpNewTicketSent(ticket.code),
        closeLabel: s.helpSearchClear,
        onDismiss: () {},
      );
      router.pop();
    } on Object {
      if (!mounted) return;
      setState(() => _sending = false);
      ConfirmationToast.show(
        context,
        message: s.helpNewTicketFailed,
        showCheck: false,
        closeLabel: s.helpSearchClear,
        onDismiss: () {},
      );
    }
  }

  Widget _group(SkinRoleValues roles, List<Widget> rows) => Material(
    color: roles.surfaceContainerBase,
    borderRadius: BorderRadiusDirectional.circular(_K.listRadius),
    clipBehavior: Clip.antiAlias,
    child: Column(children: rows),
  );

  Widget _loading() => const Center(
    child: Padding(
      padding: EdgeInsetsDirectional.all(_K.pageInset),
      child: CircularProgressIndicator(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    TextStyle title() =>
        _T.pageTitle(persian: persian).copyWith(color: roles.onSurfaceEmphasis);
    final List<Widget> content;
    switch (_step) {
      case 0:
        content = [
          Text(s.helpNewTicketDepartment, style: title()),
          _group(roles, [
            for (final d in HelpDepartment.values)
              ListRow(
                elementId: 'help.new.department.${d.name}',
                label: helpDepartmentLabel(s, d),
                onPressed: () => setState(() {
                  _department = d;
                  _topic = null;
                  _step = 1;
                }),
              ),
          ]),
        ];
      case 1:
        final topics = ref.watch(helpTopicsProvider(_department!));
        content = [
          Text(s.helpNewTicketTopic, style: title()),
          topics.when(
            loading: _loading,
            error: (_, _) => Text(s.helpFailed),
            data: (items) => _group(roles, [
              for (final (i, t) in items.indexed)
                ListRow(
                  elementId: 'help.new.topic.t$i',
                  label: t.title,
                  detail: t.subtitle,
                  onPressed: () => setState(() {
                    _topic = t;
                    _step = 2;
                  }),
                ),
            ]),
          ),
        ];
      case 2:
        final suggestions = ref.watch(helpSuggestionsProvider(_topic!.id));
        content = [
          Text(s.helpNewTicketSuggested, style: title()),
          suggestions.when(
            loading: _loading,
            error: (_, _) => const SizedBox.shrink(),
            data: (items) => items.isEmpty
                ? const SizedBox.shrink()
                : _group(roles, [
                    for (final a in items)
                      HelpFaqRow(
                        eyebrow: a.topic,
                        title: a.title,
                        eyebrowStyle: _T
                            .inviteNote(persian: persian)
                            .copyWith(color: roles.color('Palette/Primary')),
                        titleStyle: _T
                            .bioLabel(persian: persian)
                            .copyWith(color: roles.onSurfaceEmphasis),
                        onPressed: () =>
                            context.push(AppLocations.helpAnswer(a.id)),
                      ),
                  ]),
          ),
          AppButton(
            elementId: 'help.new.still-need',
            label: s.helpNewTicketStillNeed,
            onPressed: () => setState(() => _step = 3),
          ),
        ];
      default:
        final orders = ref.watch(helpOrdersProvider);
        content = [
          Text(s.helpNewTicketMessage, style: title()),
          AppTextField(
            elementId: 'help.new.message',
            label: s.helpNewTicketMessageLabel,
            options: FieldInputOptions(
              controller: _message,
              multiline: true,
              keyboardType: TextInputType.multiline,
            ),
          ),
          if (orders.value case final List<HelpOrderRef> list
              when list.isNotEmpty) ...[
            Text(
              s.helpNewTicketOrder,
              style: _T
                  .bioLabel(persian: persian)
                  .copyWith(color: roles.onSurfaceEmphasis),
            ),
            _group(roles, [
              for (final (i, o) in list.indexed)
                ListRow(
                  elementId: 'help.new.order.o$i',
                  label: o.label,
                  trailing: ListRowTrailing.radio,
                  selected: _orderId == o.id,
                  onPressed: () =>
                      setState(() => _orderId = _orderId == o.id ? null : o.id),
                ),
            ]),
          ],
          Text(
            s.helpAttachments,
            style: _T
                .bioLabel(persian: persian)
                .copyWith(color: roles.onSurfaceEmphasis),
          ),
          HelpAttachmentsRow(
            idPrefix: 'help.new.attach',
            picked: _picked,
            onAdd: _sending || _picking ? null : _addPicture,
            onRemove: (i) => setState(() => _picked.removeAt(i)),
          ),
          Text(
            s.helpAttachMeta,
            style: _T
                .inviteNote(persian: persian)
                .copyWith(color: roles.onSurfaceVariant),
          ),
          AppButton(
            elementId: 'help.new.send',
            label: s.helpNewTicketSend,
            onPressed: _message.text.trim().isEmpty || _sending ? null : _send,
          ),
        ];
    }
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Theme(
        data: Theme.of(context)
            .copyWith(scaffoldBackgroundColor: roles.color('Surface/Base')),
        child: PageScaffold(
          elementId: 'help.new.page',
          layout: PageScaffoldLayout.viewport,
          appBar: PageBackAppBar(
            elementId: 'help.new.app-bar',
            configuration: BackAppBar.backOnly(
              back: AppBarAction(label: s.shellBack, onPressed: _back),
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: _K.pageInset,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _K.sectionGap,
              children: [
                Text(
                  s.helpNewTicketStep(_step + 1, 4),
                  style: _T
                      .inviteNote(persian: persian)
                      .copyWith(color: roles.onSurfaceVariant),
                ),
                ...content,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Call Support sheet (Figma `20457:180297`). The number, hours and open state
/// are server content; dialing needs a platform port that is not approved yet
/// (D-473), so the sheet offers Copy.
Future<void> showHelpCallSheet(BuildContext context, WidgetRef ref) {
  final s = AppLocalizations.of(context);
  return AppSheet.show<void>(
    context: context,
    elementId: 'help.call.sheet',
    child: Consumer(
      builder: (context, ref, _) {
        final roles = SkinTheme.of(context)
            .valuesFor(Theme.of(context).brightness);
        final persian = Directionality.of(context) == TextDirection.rtl;
        final contact = ref.watch(helpSupportContactProvider);
        return Padding(
          padding: const EdgeInsetsDirectional.all(_K.pageInset),
          child: contact.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Text(s.helpFailed),
            data: (c) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _K.sectionGap,
              children: [
                Text(
                  s.helpCallTitle,
                  style: _T
                      .pageTitle(persian: persian)
                      .copyWith(color: roles.onSurfaceEmphasis),
                ),
                Text(
                  '${s.helpCallHours(c.hours)} · '
                  '${c.openNow ? s.helpCallOpenNow : s.helpCallClosed}',
                  style: _T
                      .inviteNote(persian: persian)
                      .copyWith(color: roles.onSurfaceVariant),
                ),
                AppButton(
                  elementId: 'help.call.copy',
                  label: s.helpCallCopy(c.phone),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: c.phone));
                    if (!context.mounted) return;
                    Navigator.of(context).pop();
                    ConfirmationToast.show(
                      context,
                      message: s.helpCallCopied,
                      closeLabel: s.helpSearchClear,
                      onDismiss: () {},
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
