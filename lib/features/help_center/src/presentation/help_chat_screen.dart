import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/formatting/numbers.dart';
import '../../../../shared/widgets/confirmation_toast.dart';
import '../../../../shared/widgets/list_row.dart';
import '../../../../shared/widgets/page_back_app_bar.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

import '../application/help_attachments.dart';
import '../application/help_chat.dart';
import '../application/help_content.dart';
import '../application/help_providers.dart';
import '../domain/help_cache.dart';
import '../domain/help_models.dart';
import 'help_attachments_row.dart';
import 'help_center_screen.dart' show helpDepartmentLabel;
import 'help_tokens.dart';
import 'widgets/help_parts.dart';

typedef _K = HelpTokens;
typedef _T = SettingsProfileInstanceText;

/// Chat with support (Figma `20567:197386`): bubbles, delivery states,
/// Retry/Delete on a failed send, a saved draft and Add Department.
/// Messages and replies come from the server; the page only shows them.
class HelpChatScreen extends ConsumerStatefulWidget {
  const HelpChatScreen({super.key, required this.ticketId});
  final String ticketId;

  @override
  ConsumerState<HelpChatScreen> createState() => _HelpChatScreenState();
}

class _HelpChatScreenState extends ConsumerState<HelpChatScreen> {
  final _composer = TextEditingController();
  late final HelpCache? _cache = ref.read(helpCacheProvider);
  Timer? _draftTimer;
  bool _draftLoaded = false;
  final _picked = <HelpPickedImage>[];
  bool _picking = false;

  @override
  void initState() {
    super.initState();
    _composer.addListener(_onChanged);
    _loadDraft();
  }

  Future<void> _loadDraft() async {
    final draft = await _cache?.readDraft(widget.ticketId);
    if (!mounted) return;
    if (draft != null && _composer.text.isEmpty) _composer.text = draft;
    _draftLoaded = true;
  }

  void _onChanged() {
    setState(() {});
    if (!_draftLoaded) return;
    _draftTimer?.cancel();
    final text = _composer.text;
    _draftTimer = Timer(
      const Duration(milliseconds: 500),
      () => _cache?.writeDraft(widget.ticketId, text),
    );
  }

  @override
  void dispose() {
    _draftTimer?.cancel();
    if (_draftLoaded) _cache?.writeDraft(widget.ticketId, _composer.text);
    _composer.dispose();
    super.dispose();
  }

  bool get _canSend => _composer.text.trim().isNotEmpty || _picked.isNotEmpty;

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
    final problem = switch (result.outcome) {
      HelpPickOutcome.full => s.helpAttachFull,
      HelpPickOutcome.failed => s.helpAttachFailed,
      _ => null,
    };
    if (problem != null) {
      ConfirmationToast.show(
        context,
        message: problem,
        showCheck: false,
        closeLabel: s.helpSearchClear,
        onDismiss: () {},
      );
    }
  }

  Future<void> _send() async {
    final text = _composer.text;
    if (!_canSend) return;
    final sent = List<HelpPickedImage>.of(_picked);
    _composer.clear();
    setState(_picked.clear);
    await ref
        .read(helpChatProvider(widget.ticketId).notifier)
        .send(
          text,
          attachments: [for (final p in sent) p.attachment],
          pictures: {for (final p in sent) p.attachment.id: p.bytes},
        );
  }

  String _clock(String locale, DateTime at) =>
      '${formatTwoDigits(at.hour, languageCode: locale)}:'
      '${formatTwoDigits(at.minute, languageCode: locale)}';

  String _stateLabel(AppLocalizations s, HelpMessageState state) =>
      switch (state) {
        HelpMessageState.sending => s.helpChatSending,
        HelpMessageState.sent => s.helpChatSent,
        HelpMessageState.delivered => s.helpChatDelivered,
        HelpMessageState.read => s.helpChatRead,
        HelpMessageState.failed => s.helpChatFailed,
      };

  Future<void> _addDepartment(HelpTicket ticket) async {
    final s = AppLocalizations.of(context);
    final taken = {ticket.department, ...ticket.branches};
    final options = [
      for (final d in HelpDepartment.values)
        if (!taken.contains(d)) d,
    ];
    final picked = await AppSheet.show<HelpDepartment>(
      context: context,
      elementId: 'help.chat.add-department',
      child: Builder(
        builder: (sheet) {
          final roles = SkinTheme.of(sheet)
              .valuesFor(Theme.of(sheet).brightness);
          final persian = Directionality.of(sheet) == TextDirection.rtl;
          return Padding(
            padding: const EdgeInsetsDirectional.all(_K.pageInset),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _K.sectionGap,
              children: [
                Text(
                  s.helpAddDepartmentTitle,
                  style: _T
                      .pageTitle(persian: persian)
                      .copyWith(color: roles.onSurfaceEmphasis),
                ),
                for (final d in options)
                  ListRow(
                    elementId: 'help.chat.add-department.${d.name}',
                    label: helpDepartmentLabel(s, d),
                    onPressed: () => Navigator.of(sheet).pop(d),
                  ),
              ],
            ),
          );
        },
      ),
    );
    if (picked == null || !mounted) return;
    try {
      await ref
          .read(helpChatProvider(widget.ticketId).notifier)
          .addDepartment(picked);
      if (!mounted) return;
      ConfirmationToast.show(
        context,
        message: s.helpAddDepartmentDone(helpDepartmentLabel(s, picked)),
        closeLabel: s.helpSearchClear,
        onDismiss: () {},
      );
    } on Object {
      if (!mounted) return;
      ConfirmationToast.show(
        context,
        message: s.helpFailed,
        showCheck: false,
        closeLabel: s.helpSearchClear,
        onDismiss: () {},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final locale = Localizations.localeOf(context).languageCode;
    final chat = ref.watch(helpChatProvider(widget.ticketId));
    final controller = ref.read(helpChatProvider(widget.ticketId).notifier);
    final home = ref.watch(helpHomeProvider).value;
    HelpTicket? ticket;
    for (final t in ref.watch(helpTicketsProvider).value?.items ?? const []) {
      if (t.id == widget.ticketId) ticket = t;
    }
    final pictures = ref.watch(helpAttachmentBytesProvider);
    final messages = chat.messages;
    final reversed = messages.reversed.toList();
    final last = messages.isEmpty ? null : messages.last;
    TextStyle note() =>
        _T.inviteNote(persian: persian).copyWith(color: roles.onSurfaceVariant);

    Widget bubble(HelpChatMessage m) {
      final mine = m.sender == HelpMessageSender.user;
      final failed = m.state == HelpMessageState.failed;
      return HelpBubble(
        images: [
          for (final a in m.attachments)
            HelpBubbleImage(
              bytes: pictures[a.id],
              name: a.name.isEmpty ? s.helpChatPicture : a.name,
              surface: roles.color('Surface Container/Highest'),
              nameStyle: note(),
            ),
        ],
        text: m.text,
        mine: mine,
        failed: failed,
        caption: mine
            ? '${_stateLabel(s, m.state)} · ${_clock(locale, m.sentAt)}'
            : _clock(locale, m.sentAt),
        surface: mine
            ? roles.color('Palette/Primary Container')
            : roles.color('Surface Container/High'),
        textStyle: _T
            .bioLabel(persian: persian)
            .copyWith(color: roles.onSurfaceEmphasis),
        captionStyle: failed
            ? note().copyWith(color: roles.color('Status/Error'))
            : note(),
        actions: failed
            ? [
                AppButton(
                  elementId: 'help.chat.${m.clientId}.retry',
                  label: s.helpChatRetry,
                  size: AppButtonSize.small,
                  onPressed: () => controller.retry(m.clientId),
                ),
                AppButton(
                  elementId: 'help.chat.${m.clientId}.delete',
                  label: s.helpChatDelete,
                  size: AppButtonSize.small,
                  type: AppButtonType.outlined,
                  onPressed: () => controller.discard(m.clientId),
                ),
              ]
            : const [],
      );
    }

    final Widget list;
    if (chat.loading && messages.isEmpty) {
      list = const Center(child: CircularProgressIndicator());
    } else if (chat.failed) {
      list = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: _K.sectionGap,
          children: [
            Text(s.helpFailed),
            AppButton(
              elementId: 'help.chat.retry-load',
              label: s.helpRetry,
              onPressed: controller.refresh,
            ),
          ],
        ),
      );
    } else if (messages.isEmpty) {
      list = Center(child: Text(s.helpChatEmpty, style: note()));
    } else {
      final quick = last != null && last.sender == HelpMessageSender.support
          ? last.quickReplies
          : const <String>[];
      list = ListView(
        reverse: true,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: _K.pageInset,
          vertical: _K.rowGap,
        ),
        children: [
          if (quick.isNotEmpty)
            Wrap(
              spacing: _K.chipGap,
              runSpacing: _K.chipGap,
              children: [
                for (final (i, q) in quick.indexed)
                  AppButton(
                    elementId: 'help.chat.quick.q$i',
                    label: q,
                    size: AppButtonSize.small,
                    type: AppButtonType.outlined,
                    onPressed: () => controller.send(q),
                  ),
              ],
            ),
          if (last != null &&
              last.sender == HelpMessageSender.user &&
              last.state != HelpMessageState.failed &&
              home != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 8),
              child: Text(s.helpChatWaiting(home.replyMinutes), style: note()),
            ),
          for (final m in reversed)
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 12),
              child: bubble(m),
            ),
          if (chat.olderCursor != null)
            Align(
              child: AppButton(
                elementId: 'help.chat.earlier',
                label: s.helpChatEarlier,
                size: AppButtonSize.small,
                type: AppButtonType.text,
                onPressed: chat.loadingOlder ? null : controller.loadOlder,
              ),
            ),
        ],
      );
    }

    return Theme(
      data: Theme.of(context)
          .copyWith(scaffoldBackgroundColor: roles.color('Surface/Base')),
      child: PageScaffold(
        elementId: 'help.chat.page',
        layout: PageScaffoldLayout.viewport,
        appBar: PageBackAppBar(
          elementId: 'help.chat.app-bar',
          configuration: BackAppBar.backOnly(
            back: AppBarAction(
              label: s.shellBack,
              onPressed: () => context.pop(),
            ),
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: _K.pageInset,
              ),
              child: Row(
                spacing: _K.rowGap,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            ticket?.title ?? s.helpTabTickets,
                            style: _T
                                .bioLabel(persian: persian)
                                .copyWith(color: roles.onSurfaceEmphasis),
                          ),
                        ),
                        if (ticket != null)
                          Text(
                            '${ticket.code} · '
                            '${helpDepartmentLabel(s, ticket.department)}',
                            style: note(),
                          ),
                      ],
                    ),
                  ),
                  if (ticket != null)
                    AppButton(
                      elementId: 'help.chat.add-department-button',
                      label: s.helpAddDepartment,
                      size: AppButtonSize.small,
                      type: AppButtonType.outlined,
                      onPressed: () => _addDepartment(ticket!),
                    ),
                ],
              ),
            ),
            if (chat.stale)
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: _K.pageInset,
                  vertical: 8,
                ),
                child: Semantics(
                  liveRegion: true,
                  child: Text(s.helpChatStale, style: note()),
                ),
              ),
            Expanded(child: list),
            if (_picked.isNotEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: _K.pageInset,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: HelpAttachmentsRow(
                    idPrefix: 'help.chat.attach',
                    picked: _picked,
                    onAdd: _picking ? null : _addPicture,
                    onRemove: (i) => setState(() => _picked.removeAt(i)),
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: _K.pageInset,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AppButton(
                    elementId: 'help.chat.add-picture',
                    label: s.helpChatAddPhoto,
                    size: AppButtonSize.small,
                    type: AppButtonType.outlined,
                    iconMode: ButtonIconMode.outline,
                    icon: const AssetAppIcon(
                      AppIconId.attachFile,
                      decorative: true,
                    ),
                    onPressed: _picking ? null : _addPicture,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsetsDirectional.all(_K.pageInset),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: _K.rowGap,
                children: [
                  Expanded(
                    child: AppTextField(
                      elementId: 'help.chat.composer',
                      label: s.helpChatInput,
                      options: FieldInputOptions(
                        controller: _composer,
                        multiline: true,
                        keyboardType: TextInputType.multiline,
                      ),
                    ),
                  ),
                  AppButton(
                    elementId: 'help.chat.send',
                    label: s.helpChatSend,
                    onPressed: _canSend ? _send : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
