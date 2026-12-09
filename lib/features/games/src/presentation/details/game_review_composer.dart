import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/formatting/numbers.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import '../game_details_providers.dart';
import '../games_catalog_providers.dart';
import '../widgets/games_component_identity.dart';
import '../widgets/games_item_parts.dart';
import 'widgets/game_surface.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

class GameReviewAction extends ConsumerWidget {
  const GameReviewAction({super.key, required this.gameId, required this.name});

  final String gameId, name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final epoch = ref.watch(gamesAccountEpochProvider);
    final enabled = ref.watch(gameReviewAvailableProvider);
    void open({int rating = 0}) => AppSheet.show<void>(
      context: context,
      elementId: 'game.reviews.composer',
      barrierDismissible: false,
      child: _ReviewComposer(
        gameId: gameId,
        name: name,
        epoch: epoch,
        initialRating: rating,
      ),
    );
    return GameSurface(
      padding: const EdgeInsetsDirectional.all(GameDetailsTokens.cardPadding),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.gameReviewRateThisGame,
                  style: GameDetailsText.labelMedium,
                ),
                _ReviewStars(
                  scope: 'game.reviews.inline',
                  rating: 0,
                  compact: true,
                  onSelect: enabled ? (value) => open(rating: value) : null,
                ),
              ],
            ),
          ),
          const SizedBox(width: GameDetailsTokens.cardGap),
          AppButton(
            elementId: 'game.reviews.write',
            label: strings.gameWriteReview,
            family: AppButtonFamily.icon,
            type: AppButtonType.tonal,
            iconMode: ButtonIconMode.outline,
            icon: const AssetAppIcon(AppIconId.edit),
            onPressed: enabled ? () => open() : null,
          ),
        ],
      ),
    );
  }
}

class _ReviewComposer extends ConsumerStatefulWidget {
  const _ReviewComposer({
    required this.gameId,
    required this.name,
    required this.epoch,
    required this.initialRating,
  });

  final String gameId, name;
  final int epoch;
  final int initialRating;

  @override
  ConsumerState<_ReviewComposer> createState() => _ReviewComposerState();
}

class _ReviewComposerState extends ConsumerState<_ReviewComposer> {
  static const _limit = 500;
  final _text = TextEditingController();
  final _focus = FocusNode();
  late var _rating = widget.initialRating;
  var _busy = false;
  var _failed = false;

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  bool get _current =>
      ref.read(gamesAccountEpochProvider) == widget.epoch &&
      ref.read(sessionControllerProvider) == SessionStatus.signedIn;

  Future<void> _submit() async {
    final request = ref.read(gameReviewSubmitProvider);
    final text = _text.text.trim();
    if (_busy ||
        !_current ||
        request == null ||
        _rating == 0 ||
        _text.text.runes.length > _limit) {
      return;
    }
    final route = ModalRoute.of(context);
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await request(gameId: widget.gameId, rating: _rating, text: text);
      if (!mounted || !_current) return;
      ref.invalidate(gameDetailsProvider);
      if (route?.isCurrent ?? false) Navigator.of(context).pop();
    } catch (_) {
      if (mounted && _current) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final epoch = ref.watch(gamesAccountEpochProvider);
    final signedIn =
        ref.watch(sessionControllerProvider) == SessionStatus.signedIn;
    if (epoch != widget.epoch || !signedIn) {
      return AppButton(
        elementId: 'game.reviews.composer.close',
        label: strings.shopCancel,
        onPressed: () => Navigator.of(context).pop(),
      );
    }
    final count = _text.text.runes.length;
    final tooLong = count > _limit;
    String number(int value) => formatCount(value, languageCode: language);
    return PopScope(
      canPop: !_busy,
      child: gamesComponentIdentity(
        context,
        elementId: 'game.reviews.composer.content',
        componentId: 'games.review-composer',
        sourceNode: '23115:75122',
        sourceName: 'Write a Review content',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: GameDetailsTokens.cardGap,
          children: [
            AppSectionHeader(
              elementId: 'game.reviews.composer.title',
              title: strings.gameReviewRate(widget.name),
            ),
            Text(strings.gameReviewPrompt, style: GameDetailsText.body),
            _ReviewStars(
              scope: 'game.reviews.composer',
              rating: _rating,
              onSelect: _busy
                  ? null
                  : (value) => setState(() => _rating = value),
            ),
            _ReviewEditor(
              label: strings.gameReviewText,
              hint: strings.gameReviewTextHint,
              optionalLabel: strings.gameReviewTextOptional,
              controller: _text,
              focus: _focus,
              readOnly: _busy,
              onChanged: () => setState(() {}),
            ),
            Text(
              strings.gameReviewCount(number(count), number(_limit)),
              style: GameDetailsText.mutedLabel,
            ),
            if (tooLong || _failed)
              Semantics(
                liveRegion: true,
                child: Text(
                  tooLong
                      ? strings.gameReviewTooLong(
                          formatCount(_limit, languageCode: language),
                        )
                      : strings.gameReviewFailure,
                  style: GamesComponentText.introBody.copyWith(
                    color: GameDetailsRoles.body.resolve(context),
                  ),
                ),
              ),
            Row(
              spacing: GameDetailsTokens.cardGap,
              children: [
                Flexible(
                  child: AppButton(
                    elementId: 'game.reviews.composer.cancel',
                    label: strings.shopCancel,
                    type: AppButtonType.tonal,
                    onPressed: _busy ? null : () => Navigator.of(context).pop(),
                  ),
                ),
                Expanded(
                  child: AppButton(
                    elementId: 'game.reviews.composer.submit',
                    label: strings.gameReviewSubmit,
                    family: AppButtonFamily.fill,
                    tone: AppButtonTone.accent,
                    loading: _busy,
                    loadingSemanticsLabel: strings.gameReviewSubmitting,
                    onPressed: _busy || tooLong || _rating == 0
                        ? null
                        : _submit,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewStars extends StatelessWidget {
  const _ReviewStars({
    required this.scope,
    required this.rating,
    required this.onSelect,
    this.compact = false,
  });

  final int rating;
  final String scope;
  final bool compact;
  final ValueChanged<int>? onSelect;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return Wrap(
      alignment: compact ? WrapAlignment.start : WrapAlignment.center,
      children: [
        for (var value = 1; value <= 5; value++)
          Semantics(
            button: true,
            selected: value == rating,
            label: strings.homeRating(
              formatCount(value, languageCode: language),
            ),
            child: GamesItemAction(
              key: ValueKey('$scope.star:$value'),
              onPressed: onSelect == null ? null : () => onSelect!(value),
              child: SizedBox.square(
                dimension: compact
                    ? GameDetailsTokens.playIcon
                    : GameDetailsTokens.studioLogo,
                child: Center(
                  child: AssetAppIcon(
                    AppIconId.star,
                    size: compact
                        ? GameDetailsTokens.star
                        : GamesComponentMetrics.searchRecentChipHeight,
                    style: AppIconStyle.fill,
                    color: value <= rating
                        ? GameDetailsPaints.star.resolve(context)
                        : GameDetailsRoles.variant.resolve(context),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ReviewEditor extends StatelessWidget {
  const _ReviewEditor({
    required this.label,
    required this.hint,
    required this.optionalLabel,
    required this.controller,
    required this.focus,
    required this.readOnly,
    required this.onChanged,
  });

  final String label, hint, optionalLabel;
  final TextEditingController controller;
  final FocusNode focus;
  final bool readOnly;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final ink = GameDetailsRoles.emphasis.resolve(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: GameDetailsTokens.eventBodyGap,
      children: [
        Wrap(
          spacing: GameDetailsTokens.eventBodyGap,
          children: [
            Text(label, style: GameDetailsText.labelSmall),
            Text(optionalLabel, style: GameDetailsText.mutedLabel),
          ],
        ),
        GameSurface(
          padding: const EdgeInsetsDirectional.all(
            GameDetailsTokens.cardPadding,
          ),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: readOnly ? null : focus.requestFocus,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AccountMenuTokens.editBioHeight,
              ),
              child: Stack(
                children: [
                  if (controller.text.isEmpty)
                    IgnorePointer(
                      child: ExcludeSemantics(
                        child: Text(
                          hint,
                          style: GameDetailsText.body.copyWith(
                            color: GameDetailsRoles.variant.resolve(context),
                          ),
                        ),
                      ),
                    ),
                  Semantics(
                    label: label,
                    child: EditableText(
                      key: const ValueKey('game.reviews.composer.editor'),
                      controller: controller,
                      focusNode: focus,
                      style: GameDetailsText.body.copyWith(color: ink),
                      cursorColor: ink,
                      backgroundCursorColor: ShopRoles.outlineVariant.resolve(
                        context,
                      ),
                      selectionControls: materialTextSelectionHandleControls,
                      contextMenuBuilder: (context, state) =>
                          AdaptiveTextSelectionToolbar.editableText(
                            editableTextState: state,
                          ),
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                      minLines: 4,
                      maxLines: 6,
                      readOnly: readOnly,
                      onChanged: (_) => onChanged(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
