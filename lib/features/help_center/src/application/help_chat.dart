import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/help_models.dart';
import 'help_attachments.dart';
import 'help_content.dart';
import 'help_providers.dart';

/// One chat as the screen sees it (Master chat frame `20567:197386`).
final class HelpChatState {
  const HelpChatState({
    this.messages = const [],
    this.loading = true,
    this.stale = false,
    this.failed = false,
    this.olderCursor,
    this.loadingOlder = false,
  });

  /// Oldest first. Messages still pending or failed stay at their send time.
  final List<HelpChatMessage> messages;
  final bool loading;

  /// Showing the saved copy because the server could not be reached.
  final bool stale;

  /// Nothing to show: no saved copy and the server failed.
  final bool failed;
  final String? olderCursor;
  final bool loadingOlder;

  HelpChatState copyWith({
    List<HelpChatMessage>? messages,
    bool? loading,
    bool? stale,
    bool? failed,
    String? olderCursor,
    bool clearCursor = false,
    bool? loadingOlder,
  }) => HelpChatState(
    messages: messages ?? this.messages,
    loading: loading ?? this.loading,
    stale: stale ?? this.stale,
    failed: failed ?? this.failed,
    olderCursor: clearCursor ? null : (olderCursor ?? this.olderCursor),
    loadingOlder: loadingOlder ?? this.loadingOlder,
  );
}

/// Sends, retries and refreshes one ticket's chat. The server is the
/// authority; the on-device copy only makes the page open at once and keeps
/// unsent text (D-472). A message appears as `sending` immediately and a
/// retry reuses its client id, so the server stores it once.
class HelpChatController extends Notifier<HelpChatState> {
  HelpChatController(this.ticketId);
  final String ticketId;
  Timer? _poll;
  int _counter = 0;

  static const pollInterval = Duration(seconds: 20);

  @override
  HelpChatState build() {
    ref.onDispose(() => _poll?.cancel());
    Future.microtask(_open);
    return const HelpChatState();
  }

  Future<void> _open() async {
    final cached = await ref.read(helpCacheProvider)?.readChat(ticketId);
    if (cached != null) {
      state = state.copyWith(messages: cached.value, loading: false);
    }
    await refresh();
    _poll = Timer.periodic(pollInterval, (_) => refresh());
  }

  /// Server list plus anything still waiting on this device.
  List<HelpChatMessage> _merge(List<HelpChatMessage> server) {
    final known = {for (final m in server) m.clientId};
    final local = [
      for (final m in state.messages)
        if (m.pending && !known.contains(m.clientId)) m,
    ];
    return [...server, ...local]..sort((a, b) => a.sentAt.compareTo(b.sentAt));
  }

  Future<void> _save() =>
      ref.read(helpCacheProvider)?.writeChat(ticketId, state.messages) ??
      Future.value();

  Future<void> refresh() async {
    final repo = ref.read(helpRepositoryProvider);
    if (repo == null) {
      state = state.copyWith(loading: false, failed: state.messages.isEmpty);
      return;
    }
    try {
      final page = await repo.chat(ticketId);
      state = state.copyWith(
        messages: _merge(page.messages),
        loading: false,
        stale: false,
        failed: false,
        olderCursor: page.olderCursor,
        clearCursor: page.olderCursor == null,
      );
      await _save();
    } on Object {
      state = state.copyWith(
        loading: false,
        stale: state.messages.isNotEmpty,
        failed: state.messages.isEmpty,
      );
    }
  }

  Future<void> loadOlder() async {
    final cursor = state.olderCursor;
    final repo = ref.read(helpRepositoryProvider);
    if (cursor == null || repo == null || state.loadingOlder) return;
    state = state.copyWith(loadingOlder: true);
    try {
      final page = await repo.chat(ticketId, olderThan: cursor);
      final known = {for (final m in state.messages) m.clientId};
      state = state.copyWith(
        messages: [
          for (final m in page.messages)
            if (!known.contains(m.clientId)) m,
          ...state.messages,
        ],
        olderCursor: page.olderCursor,
        clearCursor: page.olderCursor == null,
        loadingOlder: false,
      );
    } on Object {
      state = state.copyWith(loadingOlder: false);
    }
  }

  HelpChatMessage? _find(String clientId) {
    for (final m in state.messages) {
      if (m.clientId == clientId) return m;
    }
    return null;
  }

  void _replace(HelpChatMessage message) => state = state.copyWith(
    messages: [
      for (final m in state.messages)
        if (m.clientId == message.clientId) message else m,
    ],
  );

  /// Sends [text] and/or pictures. A message needs at least one of them.
  /// [pictures] are the bytes of [attachments], kept so the bubble can show
  /// what was sent (never an authority; the server copy is the record).
  Future<void> send(
    String text, {
    List<HelpAttachment> attachments = const [],
    Map<String, Uint8List> pictures = const {},
  }) async {
    final body = text.trim();
    if (body.isEmpty && attachments.isEmpty) return;
    ref.read(helpAttachmentBytesProvider.notifier).put(pictures);
    final clientId = 'c-${DateTime.now().microsecondsSinceEpoch}-${_counter++}';
    final pending = HelpChatMessage(
      id: clientId,
      clientId: clientId,
      ticketId: ticketId,
      sender: HelpMessageSender.user,
      sentAt: DateTime.now(),
      text: body,
      state: HelpMessageState.sending,
      attachments: attachments,
    );
    state = state.copyWith(messages: [...state.messages, pending]);
    await _deliver(pending);
  }

  Future<void> retry(String clientId) async {
    final message = _find(clientId);
    if (message == null || message.state != HelpMessageState.failed) return;
    final again = message.copyWith(state: HelpMessageState.sending);
    _replace(again);
    await _deliver(again);
  }

  void discard(String clientId) {
    final message = _find(clientId);
    if (message == null || message.state != HelpMessageState.failed) return;
    state = state.copyWith(
      messages: [
        for (final m in state.messages)
          if (m.clientId != clientId) m,
      ],
    );
    unawaited(_save());
  }

  Future<void> _deliver(HelpChatMessage message) async {
    final repo = ref.read(helpRepositoryProvider);
    try {
      if (repo == null) throw const HelpUnavailable();
      final saved = await repo.sendMessage(
        ticketId,
        clientId: message.clientId,
        text: message.text,
        attachments: message.attachments,
      );
      _replace(saved);
      ref.invalidate(helpTicketsProvider);
    } on Object {
      _replace(message.copyWith(state: HelpMessageState.failed));
    }
    await _save();
  }

  /// Adds a department to this ticket (Master Add Department sheet).
  Future<HelpTicket> addDepartment(HelpDepartment department) async {
    final repo = ref.read(helpRepositoryProvider);
    if (repo == null) throw const HelpUnavailable();
    final ticket = await repo.addBranch(ticketId, department);
    ref.invalidate(helpTicketsProvider);
    return ticket;
  }
}

final helpChatProvider = NotifierProvider.autoDispose
    .family<HelpChatController, HelpChatState, String>(HelpChatController.new);

/// A saved draft for [key] (a ticket id), read once when the page opens.
final helpDraftProvider = FutureProvider.autoDispose.family<String?, String>(
  (ref, key) async => ref.watch(helpCacheProvider)?.readDraft(key),
);
