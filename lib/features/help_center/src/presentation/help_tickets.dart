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
import 'help_center_screen.dart' show helpDepartmentLabel, helpReplyEta;
import 'help_tokens.dart';
import 'widgets/help_artwork.dart';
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
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(HelpTicket t, String q) =>
      q.isEmpty ||
      t.title.toLowerCase().contains(q) ||
      t.code.toLowerCase().contains(q) ||
      (t.preview ?? '').toLowerCase().contains(q);

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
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
        final q = _search.text.trim().toLowerCase();
        final shown = [
          for (final t in list.items)
            if ((_filter == 0 ||
                    (_filter == 1) == (t.status != HelpTicketStatus.solved)) &&
                _matches(t, q))
              t,
        ];
        final open = [
          for (final t in shown)
            if (t.status != HelpTicketStatus.solved) t,
        ];
        final solved = [
          for (final t in shown)
            if (t.status == HelpTicketStatus.solved) t,
        ];
        final newReplies = list.items.where((t) => t.unread).length;
        Widget header(String text) => Semantics(
          header: true,
          child: Text(
            text,
            style: _T
                .bioLabel(persian: persian)
                .copyWith(color: roles.onSurfaceEmphasis),
          ),
        );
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
                newReplies == 0
                    ? s.helpTicketsSubtitle(list.items.length)
                    : '${s.helpTicketsSubtitle(list.items.length)}'
                          ' · ${s.helpQuickTicketsMeta(newReplies)}',
                style: _T
                    .inviteNote(persian: persian)
                    .copyWith(color: roles.onSurfaceVariant),
              ),
              TourTarget(
                key: const ValueKey('help.tickets.search'),
                id: 'help.tickets.search',
                child: AppSearchField(
                  elementId: 'help.tickets.search',
                  controller: _search,
                  hint: s.helpTicketsSearchHint,
                  clearLabel: s.helpSearchClear,
                  leadingIcon: const HelpArtwork(HelpArtworkId.search),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              TourTarget(
                key: const ValueKey('help.tickets.filter'),
                id: 'help.tickets.filter',
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    spacing: _K.chipGap,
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
                          count: i == 0 ? list.items.length : null,
                          onSelected: () => setState(() => _filter = i),
                        ),
                    ],
                  ),
                ),
              ),
              TourTarget(
                key: const ValueKey('help.tickets.new'),
                id: 'help.tickets.new',
                child: HelpNewRequestRow(
                  icon: AssetAppIcon(
                    AppIconId.editSquare,
                    size: _K.requestIconGlyph,
                    color: roles.onSurfaceEmphasis,
                    decorative: true,
                  ),
                  chevron: AssetAppIcon(
                    AppIconId.chevronRight,
                    size: _K.requestChevron,
                    color: roles.onSurfaceVariant,
                    decorative: true,
                  ),
                  title: s.helpNewTicketRow,
                  meta: s.helpNewTicketRowMeta,
                  titleStyle: _T
                      .bioLabel(persian: persian)
                      .copyWith(color: roles.onSurfaceEmphasis),
                  metaStyle: _T
                      .inviteNote(persian: persian)
                      .copyWith(color: roles.onSurfaceVariant),
                  background: roles.surfaceContainerBase,
                  tileColor: roles.color('Surface Container/Highest'),
                  onPressed: () async {
                    await context.push(AppLocations.helpNewTicket);
                    ref.invalidate(helpTicketsProvider);
                  },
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: _K.sectionGap,
                    children: [
                      if (open.isNotEmpty) ...[
                        if (_filter == 0) header(s.helpTicketsFilterOpen),
                        HelpTicketRows(tickets: open),
                      ],
                      if (solved.isNotEmpty) ...[
                        if (_filter == 0) header(s.helpTicketsFilterSolved),
                        HelpTicketRows(tickets: solved),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// New ticket (Figma New Ticket 1 to 3): department, topic and suggested
/// answers, then the message. The server creates the ticket (D-184).
///
/// It can also open on the message step with the problem already known: a
/// prize order sends [department], [topicId] and [orderId] (Figma
/// `20739:205669`); a Call sheet "Send a ticket instead" sends [answerId].
class HelpNewTicketScreen extends ConsumerStatefulWidget {
  const HelpNewTicketScreen({
    super.key,
    this.department,
    this.topicId,
    this.orderId,
    this.answerId,
  });

  final String? department, topicId, orderId, answerId;

  @override
  ConsumerState<HelpNewTicketScreen> createState() =>
      _HelpNewTicketScreenState();
}

class _HelpNewTicketScreenState extends ConsumerState<HelpNewTicketScreen> {
  int _step = 0;
  HelpDepartment? _department;
  HelpTopic? _topic;
  String? _topicId;
  String? _orderId;
  bool _showOrders = false;
  bool _sending = false;
  bool _direct = false;
  final _message = TextEditingController();
  final _picked = <HelpPickedImage>[];
  bool _picking = false;

  @override
  void initState() {
    super.initState();
    _message.addListener(() => setState(() {}));
    final name = widget.department;
    for (final d in HelpDepartment.values) {
      if (d.name == name) _department = d;
    }
    _topicId = widget.topicId;
    _orderId = widget.orderId;
    if (_department != null) {
      _direct = _orderId != null && _topicId != null;
      _step = _direct ? 3 : 1;
    }
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  void _back() {
    if (_step == 0 || (_direct && _step == 3)) {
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
          topicId: _topic?.id ?? _topicId,
          orderId: _orderId,
          message: _message.text.trim(),
          attachments: [for (final p in _picked) p.attachment],
          openedAnswerIds: [?widget.answerId],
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
    TextStyle label() =>
        _T.bioLabel(persian: persian).copyWith(color: roles.onSurfaceEmphasis);
    TextStyle note() =>
        _T.inviteNote(persian: persian).copyWith(color: roles.onSurfaceVariant);
    Widget department() => HelpSectionHeader(
      title: helpDepartmentLabel(s, _department!),
      titleStyle: label(),
      actionLabel: s.helpNewTicketChange,
      actionStyle: _T
          .inviteNote(persian: persian)
          .copyWith(color: roles.color('Palette/Primary')),
      onAction: () => setState(() {
        _topic = null;
        _step = 0;
      }),
    );
    final (int number, String stepName) = switch (_step) {
      0 => (1, s.helpNewTicketStepDepartment),
      1 => (2, s.helpNewTicketStepTopic),
      2 => (2, s.helpNewTicketStepTry),
      _ => (3, s.helpNewTicketStepMessage),
    };
    final List<Widget> content;
    switch (_step) {
      case 0:
        content = [
          Text(s.helpNewTicketDepartment, style: label()),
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
          Text(s.helpNewTicketRouteHint, style: note()),
        ];
      case 1:
        final topics = ref.watch(helpTopicsProvider(_department!));
        content = [
          department(),
          Text(s.helpNewTicketTopic, style: label()),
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
          department(),
          Text(s.helpNewTicketSuggestedFor(_topic!.title), style: label()),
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
                        titleStyle: label(),
                        onPressed: () =>
                            context.push(AppLocations.helpAnswer(a.id)),
                      ),
                  ]),
          ),
          HelpLadderCard(
            color: roles.color('Surface Container/High'),
            title: s.helpNewTicketStuckTitle,
            intro: s.helpNewTicketStuckBody,
            titleStyle: label(),
            introStyle: note(),
            steps: [
              AppButton(
                elementId: 'help.new.still-need',
                label: s.helpNewTicketContinue,
                onPressed: () => setState(() => _step = 3),
              ),
            ],
          ),
        ];
      default:
        final orders = ref.watch(helpOrdersProvider);
        final contact = ref.watch(helpSupportContactProvider).asData?.value;
        final topics = _topic == null && _topicId != null
            ? ref.watch(helpTopicsProvider(_department!)).asData?.value
            : null;
        final topicTitle =
            (_topic ??
                    topics
                        ?.where((t) => t.id == _topicId)
                        .cast<HelpTopic?>()
                        .firstOrNull)
                ?.title;
        final pill = roles.color('Surface Container/High');
        final pillStyle = _T
            .inviteNote(persian: persian)
            .copyWith(color: roles.onSurfaceEmphasis);
        final list = orders.asData?.value ?? const <HelpOrderRef>[];
        HelpOrderRef? chosen;
        for (final o in list) {
          if (o.id == _orderId) chosen = o;
        }
        content = [
          Wrap(
            spacing: _K.progressGap,
            runSpacing: _K.progressGap,
            children: [
              HelpSummaryPill(
                label: helpDepartmentLabel(s, _department!),
                background: pill,
                style: pillStyle,
              ),
              if (topicTitle != null)
                HelpSummaryPill(
                  label: topicTitle,
                  background: pill,
                  style: pillStyle,
                ),
            ],
          ),
          if (list.isNotEmpty) ...[
            HelpValueCard(
              label: s.helpNewTicketOrder,
              value: chosen?.label ?? s.helpNewTicketOrderNone,
              background: roles.surfaceContainerBase,
              labelStyle: note(),
              valueStyle: label(),
              trailing: AssetAppIcon(
                _showOrders ? AppIconId.chevronUp : AppIconId.chevronDown,
                size: _K.requestChevron,
                color: roles.onSurfaceVariant,
                decorative: true,
              ),
              onPressed: () => setState(() => _showOrders = !_showOrders),
            ),
            if (_showOrders)
              _group(roles, [
                for (final (i, o) in list.indexed)
                  ListRow(
                    elementId: 'help.new.order.o$i',
                    label: o.label,
                    trailing: ListRowTrailing.radio,
                    selected: _orderId == o.id,
                    onPressed: () => setState(
                      () => _orderId = _orderId == o.id ? null : o.id,
                    ),
                  ),
              ]),
          ],
          AppTextField(
            elementId: 'help.new.message',
            label: s.helpNewTicketMessageLabel,
            options: FieldInputOptions(
              controller: _message,
              multiline: true,
              keyboardType: TextInputType.multiline,
            ),
          ),
          Text(s.helpAttachments, style: label()),
          HelpAttachmentsRow(
            idPrefix: 'help.new.attach',
            picked: _picked,
            onAdd: _sending || _picking ? null : _addPicture,
            onRemove: (i) => setState(() => _picked.removeAt(i)),
          ),
          Text(s.helpAttachMeta, style: note()),
          if (contact?.replyPhoneMask case final mask?)
            Text(s.helpNewTicketSmsNote(mask), style: note()),
          AppButton(
            elementId: 'help.new.send',
            label: s.helpNewTicketSend,
            onPressed: _message.text.trim().isEmpty || _sending ? null : _send,
          ),
        ];
    }
    return PopScope(
      canPop: _step == 0 || (_direct && _step == 3),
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
                HelpStepHeader(
                  title: s.helpNewTicketTitle,
                  meta: '${s.helpNewTicketStep(number, 3)} · $stepName',
                  step: number,
                  steps: 3,
                  titleStyle: title(),
                  metaStyle: note(),
                  activeColor: roles.color('Palette/Primary'),
                  idleColor: roles.color('Surface Container/Highest'),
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

/// Call Support sheet (Figma `20457:180297`). The number, hours, wait and the
/// receipt reference are server content (D-184). Dialing needs a platform
/// port that is not approved yet (D-473), so calling copies the number.
/// [answerId] travels with the ticket opened from "Send a ticket instead".
Future<void> showHelpCallSheet(
  BuildContext context,
  WidgetRef ref, {
  String? answerId,
}) {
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
        final title = _T
            .bioLabel(persian: persian)
            .copyWith(color: roles.onSurfaceEmphasis);
        final meta = _T
            .inviteNote(persian: persian)
            .copyWith(color: roles.onSurfaceVariant);
        return Padding(
          padding: const EdgeInsetsDirectional.all(_K.pageInset),
          child: contact.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Text(s.helpFailed),
            data: (c) {
              Future<void> copy() async {
                await Clipboard.setData(ClipboardData(text: c.phone));
                if (!context.mounted) return;
                Navigator.of(context).pop();
                ConfirmationToast.show(
                  context,
                  message: s.helpCallCopied,
                  closeLabel: s.helpSearchClear,
                  onDismiss: () {},
                );
              }

              final wait = c.waitMinutes;
              final eta = c.replyMinutes == null
                  ? null
                  : helpReplyEta(s, c.replyMinutes!);
              return Column(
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
                  Text(s.helpCallSubtitle, style: meta),
                  if (c.receiptReference case final ref?)
                    HelpValueCard(
                      label: s.helpCallReceipt,
                      value: ref,
                      background: roles.surfaceContainerBase,
                      labelStyle: meta,
                      valueStyle: title,
                    ),
                  _GroupedRows(
                    color: roles.surfaceContainerBase,
                    children: [
                      HelpContactRow(
                        title: s.helpCallRowTitle(c.phone),
                        meta: wait == null
                            ? s.helpCallHours(c.hours)
                            : s.helpCallRowMeta(c.hours, wait),
                        tag: c.openNow ? s.helpCallOpenNow : s.helpCallClosed,
                        titleStyle: title,
                        metaStyle: meta,
                        tagStyle: _T
                            .inviteNote(persian: persian)
                            .copyWith(
                              color: c.openNow
                                  ? roles.color('Status/Success')
                                  : roles.onSurfaceVariant,
                            ),
                        onPressed: copy,
                      ),
                      HelpContactRow(
                        title: s.helpCallTicketTitle,
                        meta: eta == null
                            ? s.helpCallTicketMetaPlain
                            : s.helpCallTicketMeta(eta),
                        titleStyle: title,
                        metaStyle: meta,
                        onPressed: () {
                          final router = GoRouter.of(context);
                          Navigator.of(context).pop();
                          router.push(
                            AppLocations.helpNewTicketFor(answerId: answerId),
                          );
                        },
                      ),
                    ],
                  ),
                  AppButton(
                    elementId: 'help.call.copy',
                    label: s.helpCallCopy(c.phone),
                    onPressed: copy,
                  ),
                ],
              );
            },
          ),
        );
      },
    ),
  );
}

class _GroupedRows extends StatelessWidget {
  const _GroupedRows({required this.color, required this.children});
  final Color color;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    borderRadius: BorderRadiusDirectional.circular(_K.listRadius),
    clipBehavior: Clip.antiAlias,
    child: Column(children: children),
  );
}

/// The grouped ticket rows shared by Tickets and the Home "Messages" block.
class HelpTicketRows extends StatelessWidget {
  const HelpTicketRows({super.key, required this.tickets});
  final List<HelpTicket> tickets;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final locale = Localizations.localeOf(context).languageCode;
    return Material(
      color: roles.surfaceContainerBase,
      borderRadius: BorderRadiusDirectional.circular(_K.listRadius),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final t in tickets)
            HelpTicketRow(
              title: t.title,
              meta: '${t.code} · ${helpDepartmentLabel(s, t.department)}',
              time: formatMediumDate(t.lastAt, languageCode: locale),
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
              onPressed: () => context.push(AppLocations.helpChat(t.id)),
            ),
        ],
      ),
    );
  }
}
