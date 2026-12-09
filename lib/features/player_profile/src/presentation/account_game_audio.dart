import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/preferences/device_audio_preferences.dart';
import '../../../../shared/preferences/device_game_audio.dart';
import '../../../../shared/session/session.dart';
import 'widgets/settings_group.dart';
import 'widgets/settings_volume_row.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';

typedef AudioGameChoice = ({String id, String name});

/// Root projects current server catalog; this feature invents no game roster.
final accountAudioGamesProvider = FutureProvider.autoDispose
    .family<List<AudioGameChoice>?, String>((ref, language) async => null);

/// D-284 provisional AppSheet reuse; Figma supplies the entry row, no editor.
class AccountGameAudioSheet extends ConsumerStatefulWidget {
  const AccountGameAudioSheet({super.key});
  @override
  ConsumerState<AccountGameAudioSheet> createState() =>
      _AccountGameAudioSheetState();
}

class _AccountGameAudioSheetState extends ConsumerState<AccountGameAudioSheet> {
  String? _selected;
  GameAudioMultipliers _draft = const GameAudioMultipliers();
  bool _busy = false, _failed = false, _retired = false, _retryReset = false;
  late final SessionScope _scope;
  @override
  void initState() {
    super.initState();
    _scope = ref.read(sessionScopeProvider);
    ref.listenManual(sessionScopeProvider, (_, scope) {
      if (scope != _scope && mounted) {
        setState(() {
          _retired = true;
          _selected = null;
        });
      }
    });
    ref.listenManual(sessionControllerProvider, (_, status) {
      if (status != SessionStatus.signedIn && mounted) {
        setState(() {
          _retired = true;
          _selected = null;
        });
      }
    });
  }

  Future<void> _save({bool reset = false}) async {
    if (_busy ||
        _retired ||
        _selected == null ||
        ref.read(sessionScopeProvider) != _scope) {
      return;
    }
    setState(() {
      _busy = true;
      _failed = false;
      _retryReset = reset;
    });
    try {
      await ref
          .read(deviceGameAudioOverridesProvider.notifier)
          .set(_selected!, reset ? null : _draft);
      if (mounted && !_retired) setState(() => _selected = null);
    } on Object {
      if (mounted && !_retired) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final catalog = ref.watch(accountAudioGamesProvider(locale));
    final prefs = ref.watch(deviceGameAudioOverridesProvider);
    final games = catalog.isLoading || catalog.hasError ? null : catalog.value;
    final selected = games?.where((g) => g.id == _selected).firstOrNull;
    final valid =
        !_retired &&
        games != null &&
        prefs.value != null &&
        !prefs.isLoading &&
        !prefs.hasError;
    final percent = NumberFormat.percentPattern(locale);
    return PopScope(
      canPop: !_busy,
      child: SettingsGroupsLayout(
        children: [
          SettingsGroupNote(selected?.name ?? s.accountAudioOverrides),
          if (_retired)
            SettingsGroupNote(s.accountDetailError)
          else if (catalog.hasError || prefs.hasError) ...[
            SettingsGroupNote(s.accountDetailError),
            AppButton(
              elementId: 'account.sound.games.retry',
              label: s.accountDetailRetry,
              onPressed: () {
                ref.invalidate(accountAudioGamesProvider(locale));
                ref.invalidate(deviceGameAudioOverridesProvider);
              },
            ),
          ] else if (catalog.isLoading || prefs.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (games == null)
            SettingsGroupNote(s.accountAudioGamesUnavailable)
          else if (!valid)
            const Center(child: CircularProgressIndicator())
          else if (selected == null) ...[
            if (games.isEmpty) SettingsGroupNote(s.accountAudioGamesEmpty),
            SettingsGroup(
              elementId: 'account.sound.games.list',
              sourceNode: '23168:227896',
              rows: [
                for (final (index, game) in games.indexed)
                  SettingsRow(
                    elementId: 'account.sound.games.game-$index',
                    sourceNode: '23168:227896',
                    label: game.name,
                    value: prefs.value!.containsKey(game.id)
                        ? s.accountAudioCustom
                        : s.accountAudioGlobal,
                    onPressed: () => setState(() {
                      _selected = game.id;
                      _draft =
                          prefs.value![game.id] ?? const GameAudioMultipliers();
                      _failed = false;
                    }),
                  ),
              ],
            ),
          ] else ...[
            SettingsGroupNote(s.accountAudioMultiplierNote),
            SettingsGroup(
              elementId: 'account.sound.games.editor',
              sourceNode: '23168:227896',
              rows: [
                for (final channel in GameAudioMultipliers.channels)
                  SettingsVolumeRow(
                    elementId: 'account.sound.games.volume.${channel.name}',
                    sourceNode: '23168:227896',
                    label: switch (channel) {
                      AudioVolume.master => s.accountAudioMaster,
                      AudioVolume.music => s.accountAudioMusic,
                      AudioVolume.effects => s.accountAudioEffects,
                      AudioVolume.voice => s.accountAudioVoice,
                      AudioVolume.menu => s.accountAudioMenu,
                    },
                    level: _draft[channel],
                    artwork: switch (channel) {
                      AudioVolume.master => SettingsAccountArtwork.soundMaster,
                      AudioVolume.music => SettingsAccountArtwork.soundMusic,
                      AudioVolume.effects =>
                        SettingsAccountArtwork.soundEffects,
                      AudioVolume.voice => SettingsAccountArtwork.soundVoice,
                      AudioVolume.menu => SettingsAccountArtwork.soundMenu,
                    },
                    enabled: !_busy,
                    formatLevel: (v) => percent.format(v / 100),
                    commit: (v) async {
                      if (!_busy && !_retired) {
                        setState(() => _draft = _draft.withLevel(channel, v));
                      }
                    },
                  ),
              ],
            ),
            if (_failed) SettingsGroupNote(s.accountDetailError),
            AppButton(
              elementId: 'account.sound.games.save',
              label: _failed ? s.accountDetailRetry : s.accountDetailSave,
              backgroundColor: SettingsAccountInstanceColors.primary,
              foregroundColor: SettingsAccountInstanceColors.onPrimary,
              onPressed: _busy
                  ? null
                  : () => _save(reset: _failed && _retryReset),
              loading: _busy,
              loadingSemanticsLabel: s.shopLoading,
            ),
            AppButton(
              elementId: 'account.sound.games.global',
              label: s.accountAudioUseGlobal,
              onPressed: _busy ? null : () => _save(reset: true),
              type: AppButtonType.text,
            ),
            AppButton(
              elementId: 'account.sound.games.cancel',
              label: s.shopCancel,
              onPressed: _busy
                  ? null
                  : () => setState(() {
                      _selected = null;
                      _failed = false;
                    }),
              type: AppButtonType.text,
            ),
          ],
          if (selected == null)
            AppButton(
              elementId: 'account.sound.games.close',
              label: s.shopCancel,
              onPressed: _busy ? null : () => Navigator.of(context).pop(),
              type: AppButtonType.text,
            ),
        ],
      ),
    );
  }
}
