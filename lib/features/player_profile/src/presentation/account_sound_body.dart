import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/preferences/device_audio_preferences.dart';
import '../../../../shared/preferences/device_audio_processing.dart';
import '../../../../shared/preferences/device_audio_playback.dart';
import '../../../../shared/preferences/device_game_audio.dart';
import 'account_game_audio.dart';
import '../../../../shared/platform/game_audio_policy.dart';
import '../../../../shared/preferences/device_haptic_preferences.dart';
import '../../../../shared/platform/app_haptics.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'widgets/settings_group.dart';
import 'widgets/settings_volume_row.dart';
import 'widgets/haptic_strength_choices.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';

class AccountSoundBody extends ConsumerStatefulWidget {
  const AccountSoundBody({super.key});

  @override
  ConsumerState<AccountSoundBody> createState() => _AccountSoundBodyState();
}

class _AccountSoundBodyState extends ConsumerState<AccountSoundBody> {
  bool _saveFailed = false;
  bool _hapticBusy = false;
  bool _processingBusy = false;
  bool _playbackBusy = false;

  Future<void> _changePlayback(Future<void> Function() action) async {
    if (_playbackBusy || _hapticBusy) return;
    setState(() => _playbackBusy = true);
    try {
      await _save(action);
    } finally {
      if (mounted) setState(() => _playbackBusy = false);
    }
  }

  Future<void> _changeProcessing(Future<void> Function() action) async {
    if (_processingBusy || _hapticBusy) return;
    setState(() => _processingBusy = true);
    try {
      await _save(action);
    } finally {
      if (mounted) setState(() => _processingBusy = false);
    }
  }

  Future<void> _changeHaptics(Future<void> Function() change) async {
    if (_hapticBusy) return;
    setState(() => _hapticBusy = true);
    try {
      await _save(change);
    } finally {
      if (mounted) setState(() => _hapticBusy = false);
    }
  }

  Future<void> _chooseStrength(HapticStrength current) async {
    if (_hapticBusy) return;
    final s = AppLocalizations.of(context);
    final selected = await AppSheet.show<HapticStrength>(
      context: context,
      elementId: 'account.sound.haptic-strength',
      child: HapticStrengthChoices<HapticStrength>(
        title: s.accountAudioStrength,
        selected: current,
        choices: {
          HapticStrength.low: s.accountAudioLow,
          HapticStrength.medium: s.accountAudioMedium,
          HapticStrength.high: s.accountAudioHigh,
        },
      ),
    );
    if (!mounted || selected == null) return;
    await _changeHaptics(
      () => ref
          .read(deviceHapticSettingsProvider.notifier)
          .setSettings(strength: selected),
    );
    if (mounted && !_saveFailed) {
      await ref.read(appHapticsProvider).emit(HapticEvent.activation);
    }
  }

  Future<void> _save(Future<void> Function() action) async {
    if (_saveFailed) setState(() => _saveFailed = false);
    try {
      await action();
    } on Object {
      if (mounted) setState(() => _saveFailed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final state = ref.watch(deviceAudioLevelsProvider);
    final levels = state.value;
    final hapticState = ref.watch(deviceHapticSettingsProvider);
    final haptics = hapticState.value;
    final processingState = ref.watch(deviceAudioProcessingProvider);
    final processing = processingState.value;
    final playbackState = ref.watch(deviceAudioPlaybackProvider);
    final playback = playbackState.value;
    final gameOverrides = ref.watch(deviceGameAudioOverridesProvider);
    final backgroundSupported = ref
        .watch(gameAudioPolicyPortProvider)
        .supportsBackground;
    if (levels == null) {
      return SettingsGroupsLayout(
        children: [
          if (state.hasError) ...[
            SettingsGroupNote(s.accountDetailError),
            AppButton(
              elementId: 'account.sound.retry',
              label: s.accountDetailRetry,
              onPressed: () => ref.invalidate(deviceAudioLevelsProvider),
            ),
          ] else
            const Center(child: CircularProgressIndicator()),
        ],
      );
    }
    final percent = NumberFormat.percentPattern(
      Localizations.localeOf(context).languageCode,
    );
    final volumes = [
      (
        AudioVolume.master,
        227814,
        s.accountAudioMaster,
        SettingsAccountArtwork.soundMaster,
      ),
      (
        AudioVolume.music,
        227824,
        s.accountAudioMusic,
        SettingsAccountArtwork.soundMusic,
      ),
      (
        AudioVolume.effects,
        227834,
        s.accountAudioEffects,
        SettingsAccountArtwork.soundEffects,
      ),
      (
        AudioVolume.voice,
        227844,
        s.accountAudioVoice,
        SettingsAccountArtwork.soundVoice,
      ),
      (
        AudioVolume.menu,
        227854,
        s.accountAudioMenu,
        SettingsAccountArtwork.soundMenu,
      ),
    ];

    SettingsRow capability(
      String id,
      int node,
      String label,
      SettingsAccountArtwork icon, {
      String? detail,
      String? value,
      bool? sourceSwitch,
      bool switchRow = false,
      ValueChanged<bool>? onChange,
      VoidCallback? onOpen,
    }) => SettingsRow(
      elementId: 'account.sound.$id',
      sourceNode: '23168:$node',
      label: label,
      detail: detail,
      value: value,
      icon: AccountSourceArtwork(icon),
      hasSwitch: switchRow || sourceSwitch != null,
      onPressed: onOpen,
      onChanged: onChange == null
          ? null
          : (next) => onChange(next == AppSwitchState.on),
      switchState: switch (sourceSwitch) {
        true => AppSwitchState.on,
        false => AppSwitchState.off,
        null => null,
      },
    );

    return SettingsGroupsLayout(
      children: [
        SettingsGroup(
          elementId: 'account.sound.volume',
          sourceNode: '23168:227813',
          title: s.accountAudioVolume,
          rows: [
            for (final (channel, node, label, icon) in volumes)
              SettingsVolumeRow(
                elementId: 'account.sound.volume.${channel.name}',
                sourceNode: '23168:$node',
                label: label,
                level: levels[channel],
                artwork: icon,
                formatLevel: (value) => percent.format(value / 100),
                commit: (value) => _save(
                  () => ref
                      .read(deviceAudioLevelsProvider.notifier)
                      .setLevel(channel, value),
                ),
              ),
          ],
        ),
        SettingsGroup(
          elementId: 'account.sound.playback',
          sourceNode: '23168:227865',
          title: s.accountAudioSound,
          rows: [
            capability(
              'background',
              227866,
              s.accountAudioBackground,
              SettingsAccountArtwork.soundBackground,
              detail: s.accountAudioBackgroundHint,
              sourceSwitch: playback?.background,
              switchRow: true,
              onChange:
                  playback == null ||
                      _playbackBusy ||
                      _hapticBusy ||
                      !backgroundSupported
                  ? null
                  : (value) => _changePlayback(
                      () => ref
                          .read(deviceAudioPlaybackProvider.notifier)
                          .setSettings(background: value),
                    ),
            ),
            capability(
              'silent',
              227868,
              s.accountAudioSilent,
              SettingsAccountArtwork.soundSilent,
              sourceSwitch: playback?.muteWhenSilent,
              switchRow: true,
              onChange: playback == null || _playbackBusy || _hapticBusy
                  ? null
                  : (value) => _changePlayback(
                      () => ref
                          .read(deviceAudioPlaybackProvider.notifier)
                          .setSettings(muteWhenSilent: value),
                    ),
            ),
            capability(
              'spatial',
              227870,
              s.accountAudioSpatial,
              SettingsAccountArtwork.soundSpatial,
              detail: s.accountAudioSpatialHint,
              sourceSwitch: processing?.spatial,
              switchRow: true,
              onChange: processing == null || _processingBusy || _hapticBusy
                  ? null
                  : (value) => _changeProcessing(
                      () => ref
                          .read(deviceAudioProcessingProvider.notifier)
                          .setSpatial(value),
                    ),
            ),
            capability(
              'mono',
              227872,
              s.accountAudioMono,
              SettingsAccountArtwork.soundMono,
              detail: s.accountAudioMonoHint,
              sourceSwitch: processing?.mono,
              switchRow: true,
              onChange: processing == null || _processingBusy || _hapticBusy
                  ? null
                  : (value) => _changeProcessing(
                      () => ref
                          .read(deviceAudioProcessingProvider.notifier)
                          .setMono(value),
                    ),
            ),
            capability(
              'output',
              227874,
              s.accountAudioOutput,
              SettingsAccountArtwork.soundOutput,
              value: s.accountAudioAutomatic,
            ),
          ],
        ),
        SettingsGroup(
          elementId: 'account.sound.voice',
          sourceNode: '23168:227877',
          title: s.accountAudioVoice,
          rows: [
            capability(
              'voice.enabled',
              227878,
              s.accountAudioVoice,
              SettingsAccountArtwork.soundOutput,
              detail: s.accountAudioVoiceHint,
              sourceSwitch: true,
            ),
            capability(
              'voice.push-to-talk',
              227880,
              s.accountAudioPushTalk,
              SettingsAccountArtwork.soundPushTalk,
              detail: s.accountAudioPushTalkHint,
              sourceSwitch: true,
            ),
            capability(
              'voice.noise',
              227882,
              s.accountAudioNoise,
              SettingsAccountArtwork.soundNoise,
              sourceSwitch: true,
            ),
          ],
        ),
        SettingsGroup(
          elementId: 'account.sound.haptics',
          sourceNode: '23168:227885',
          title: s.accountAudioHaptics,
          rows: [
            capability(
              'vibration',
              227886,
              s.accountAudioVibration,
              SettingsAccountArtwork.soundVibration,
              sourceSwitch: haptics?.vibration,
              switchRow: true,
              onChange: haptics == null || _hapticBusy
                  ? null
                  : (value) => _changeHaptics(
                      () => ref
                          .read(deviceHapticSettingsProvider.notifier)
                          .setSettings(vibration: value),
                    ),
            ),
            capability(
              'strength',
              227888,
              s.accountAudioStrength,
              SettingsAccountArtwork.soundNoise,
              value: switch (haptics?.strength) {
                HapticStrength.low => s.accountAudioLow,
                HapticStrength.high => s.accountAudioHigh,
                HapticStrength.medium => s.accountAudioMedium,
                null => null,
              },
              onOpen: haptics == null || _hapticBusy
                  ? null
                  : () => _chooseStrength(haptics.strength),
            ),
            capability(
              'game-haptics',
              227890,
              s.accountAudioGameHaptics,
              SettingsAccountArtwork.soundGame,
              detail: s.accountAudioGameHapticsHint,
              sourceSwitch: haptics?.game,
              switchRow: true,
              onChange: haptics == null || _hapticBusy
                  ? null
                  : (value) => _changeHaptics(
                      () => ref
                          .read(deviceHapticSettingsProvider.notifier)
                          .setSettings(game: value),
                    ),
            ),
            capability(
              'keyboard',
              227892,
              s.accountAudioKeyboard,
              SettingsAccountArtwork.soundKeyboard,
              sourceSwitch: haptics?.keyboard,
              switchRow: true,
              onChange: haptics == null || _hapticBusy
                  ? null
                  : (value) => _changeHaptics(
                      () => ref
                          .read(deviceHapticSettingsProvider.notifier)
                          .setSettings(keyboard: value),
                    ),
            ),
          ],
        ),
        SettingsGroup(
          elementId: 'account.sound.per-game',
          sourceNode: '23168:227895',
          title: s.accountAudioPerGame,
          rows: [
            capability(
              'overrides',
              227896,
              s.accountAudioOverrides,
              SettingsAccountArtwork.soundGame,
              detail: s.accountAudioOverridesHint,
              value:
                  gameOverrides.hasError ||
                      gameOverrides.isLoading ||
                      gameOverrides.value == null
                  ? null
                  : s.accountAudioGameCount(
                      NumberFormat.decimalPattern(
                        Localizations.localeOf(context).languageCode,
                      ).format(gameOverrides.value!.length),
                    ),
              onOpen: () => AppSheet.show<void>(
                context: context,
                elementId: 'account.sound.games',
                child: const AccountGameAudioSheet(),
              ),
            ),
          ],
        ),
        if (_saveFailed)
          Semantics(
            liveRegion: true,
            child: SettingsGroupNote(s.accountDetailError),
          ),
        if (processingState.hasError)
          AppButton(
            elementId: 'account.sound.processing.retry',
            label: s.accountDetailRetry,
            onPressed: () => ref.invalidate(deviceAudioProcessingProvider),
          ),
        if (playbackState.hasError)
          AppButton(
            elementId: 'account.sound.playback.retry',
            label: s.accountDetailRetry,
            onPressed: () => ref.invalidate(deviceAudioPlaybackProvider),
          ),
        if (hapticState.hasError)
          AppButton(
            elementId: 'account.sound.haptics.retry',
            label: s.accountDetailRetry,
            onPressed: () => ref.invalidate(deviceHapticSettingsProvider),
          ),
        Align(
          child: AppButton(
            elementId: 'account.sound.reset',
            label: s.accountAudioReset,
            type: AppButtonType.text,
            foregroundColor: SettingsAccountInstanceColors.primary,
            onPressed: _hapticBusy || _processingBusy || _playbackBusy
                ? null
                : () => _changeHaptics(() async {
                    await ref.read(deviceAudioLevelsProvider.notifier).reset();
                    await ref
                        .read(deviceHapticSettingsProvider.notifier)
                        .reset();
                    await ref
                        .read(deviceAudioProcessingProvider.notifier)
                        .reset();
                    await ref
                        .read(deviceAudioPlaybackProvider.notifier)
                        .reset();
                    await ref
                        .read(deviceGameAudioOverridesProvider.notifier)
                        .reset();
                  }),
          ),
        ),
      ],
    );
  }
}
