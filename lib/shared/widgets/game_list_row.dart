import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/game_list_row_tokens.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:p2e_design_system/design_system.dart';

export 'package:mygame_p2e/shared/tokens/game_list_row_tokens.dart'
    show GameListRowState;

/// Master Game List Row (`19914:397`): icon, name, studio line and one action
/// group per state (Downloading, Waiting, Update, Installed, Bookmarked).
///
/// Presentational (L2): every string arrives display-ready (D-049). Children
/// are canonical L1 widgets (`AppButton`, `AppIconButton`, `AppProgressBar`,
/// `AppBadge`). Additive: `DownloadGameRow`, `ProfileGameRow`,
/// `PlayerHubInstalledGame` and the Apps row migrate separately.
class GameListRow extends StatelessWidget {
  const GameListRow({
    super.key,
    required this.elementId,
    required this.state,
    required this.image,
    required this.name,
    required this.studio,
    this.genre,
    this.rating,
    this.size,
    this.showMark = true,
    this.progress,
    this.progressLabel,
    this.actionLabel,
    this.onAction,
    this.queuedLabel,
    this.toggleLabel,
    this.paused = false,
    this.onToggle,
    this.cancelLabel,
    this.onCancel,
    this.removeLabel,
    this.onRemove,
    this.runtimeLocator,
  }) : assert(name != '' && studio != ''),
       assert(
         state != GameListRowState.downloading ||
             (progress != null && toggleLabel != null && cancelLabel != null),
         'Downloading needs progress, pause/resume and cancel',
       ),
       assert(
         state != GameListRowState.waiting ||
             (queuedLabel != null && cancelLabel != null),
         'Waiting needs the queued label and cancel',
       ),
       assert(
         (state != GameListRowState.update &&
                 state != GameListRowState.installed) ||
             actionLabel != null,
         'Update and Installed need their action label',
       ),
       assert(
         state != GameListRowState.bookmarked || removeLabel != null,
         'Bookmarked needs the remove label',
       );

  final String elementId, name, studio;
  final GameListRowState state;
  final ImageProvider image;
  final String? genre, rating, size;
  final bool showMark;

  /// Downloading: fraction 0..1 and its spoken label.
  final double? progress;
  final String? progressLabel;

  /// Update / Installed action (for example "Update", "Open").
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Waiting badge text (for example "Queued").
  final String? queuedLabel;

  /// Downloading pause/resume and Downloading/Waiting cancel.
  final String? toggleLabel, cancelLabel, removeLabel;
  final bool paused;
  final VoidCallback? onToggle, onCancel, onRemove;
  final UiRuntimeLocator? runtimeLocator;

  static const _ids = {
    GameListRowState.downloading: ('19914:274', '21059:2'),
    GameListRowState.waiting: ('19914:300', '21059:38'),
    GameListRowState.update: ('19914:325', '21059:73'),
    GameListRowState.installed: ('19914:351', '21059:107'),
    GameListRowState.bookmarked: ('19914:375', '21059:141'),
  };

  @override
  Widget build(BuildContext context) {
    final persian = AppLocaleProfile.of(context).usesArabicScript;
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final family = BundledTypography.family(persian: persian);
    final downloading = state == GameListRowState.downloading;
    TextStyle text(double size, double line, Color color, double tracking) =>
        BundledTypography.resolve(
          TextStyle(
            fontFamily: family,
            fontFamilyFallback: BundledTypography.fallbackFor(persian: persian),
            fontSize: size,
            fontWeight: FontWeight.w600,
            height: line / size,
            letterSpacing: tracking,
            color: color,
            decoration: TextDecoration.none,
          ),
        );
    final nameStyle = text(
      GameListRowTokens.nameSize,
      GameListRowTokens.nameLine,
      roles.color('On Surface/Emphasis'),
      GameListRowTokens.nameTracking(persian: persian),
    );
    final metaStyle = text(
      GameListRowTokens.metaSize,
      (persian && (genre != null || rating != null || size != null))
          ? GameListRowTokens.faDividerLine
          : GameListRowTokens.metaLine,
      roles.color('On Surface/Base'),
      GameListRowTokens.metaTracking(persian: persian),
    );

    // D-449: each meta item is a bidi isolate, so the items follow the
    // paragraph direction (Master FA `21059:107` reads Studio, details,
    // Rating, Size from the start edge) even when the server text is Latin.
    String iso(String text) => '\u2068$text\u2069';
    final meta = <InlineSpan>[
      TextSpan(text: iso(studio)),
      if (genre case final g?) TextSpan(text: ' · ${iso(g)}'),
      if (rating case final r?) ...[
        TextSpan(text: ' · ${iso(r)} '),
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          // D-449: Master Star `20253:167271` is filled Yellow/400, the same
          // paint as the Game Details rating star.
          child: AssetAppIcon(
            AppIconId.star,
            style: AppIconStyle.fill,
            size: GameListRowTokens.star,
            color: GameDetailsPaints.star.resolve(context),
            decorative: true,
          ),
        ),
      ],
      if (size case final s?) TextSpan(text: ' · ${iso(s)}'),
      if (showMark) const TextSpan(text: ' ®'),
    ];

    Widget iconButton(
      String id,
      String label,
      AppIconId icon,
      VoidCallback? onPressed, {
      AppButtonType type = AppButtonType.tonal,
    }) => AppIconButton(
      elementId: '$elementId.$id',
      semanticLabel: label,
      icon: AssetAppIcon(icon),
      iconMode: ButtonIconMode.outline,
      size: AppButtonSize.small,
      type: type,
      onPressed: onPressed,
    );

    final cta = switch (state) {
      GameListRowState.downloading => [
        iconButton(
          'pause-resume',
          toggleLabel!,
          paused ? AppIconId.playCircle : AppIconId.pauseCircle,
          onToggle,
        ),
        iconButton(
          'cancel',
          cancelLabel!,
          AppIconId.close,
          onCancel,
          type: AppButtonType.text,
        ),
      ],
      GameListRowState.waiting => [
        AppBadge(
          elementId: '$elementId.queued',
          label: queuedLabel!,
          size: BadgeSize.small,
          appearance: BadgeAppearance.tonal,
          iconMode: BadgeIconMode.fill,
          icon: const AssetAppIcon(AppIconId.timer),
        ),
        iconButton(
          'cancel',
          cancelLabel!,
          AppIconId.close,
          onCancel,
          type: AppButtonType.text,
        ),
      ],
      GameListRowState.update || GameListRowState.installed => [
        AppButton(
          elementId: '$elementId.action',
          label: actionLabel!,
          size: AppButtonSize.small,
          type: AppButtonType.tonal,
          onPressed: onAction,
        ),
      ],
      GameListRowState.bookmarked => [
        iconButton(
          'remove',
          removeLabel!,
          AppIconId.bookmark,
          onRemove,
          type: AppButtonType.text,
        ),
        const AssetAppIcon(
          AppIconId.chevronRight,
          style: AppIconStyle.outline,
          size: 20,
          useThemeColor: true,
          decorative: true,
        ),
      ],
    };

    final info = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: GameListRowTokens.infoGap(
        downloading: downloading,
        persian: persian,
      ),
      children: [
        Text(
          name,
          key: const ValueKey('game-list-name'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: nameStyle,
        ),
        Text.rich(
          TextSpan(children: meta),
          key: const ValueKey('game-list-meta'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: metaStyle,
        ),
        if (downloading)
          Semantics(
            value: progressLabel,
            child: AppProgressBar(
              elementId: '$elementId.progress',
              value: progress,
              height: AppProgressHeight.sm,
              tone: AppProgressTone.brand,
              animated: false,
            ),
          ),
      ],
    );

    final (enId, faId) = _ids[state]!;
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'game.list-row',
      structureRef: 'game.list-row',
      fileKey: DesignSource.masterFileKey,
      variantId: persian ? faId : enId,
      componentSetId: '19914:397',
      rawSetName: 'Game List Row',
      rawVariantName:
          'State=${_rawState(state)}, Language=${persian ? 'FA' : 'EN'}',
      variants: {'state': state.name},
      resolved: const {},
      declared: const {},
      child: Semantics(
        container: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: roles.color('Surface Container/Base'),
            borderRadius: const BorderRadius.all(
              Radius.circular(GameListRowTokens.radius),
            ),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(GameListRowTokens.padding),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: GameListRowTokens.contentMinHeight,
              ),
              child: Row(
                spacing: GameListRowTokens.gap,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.all(
                      Radius.circular(GameListRowTokens.iconRadius),
                    ),
                    child: Image(
                      image: image,
                      width: GameListRowTokens.icon,
                      height: GameListRowTokens.icon,
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                      errorBuilder: (_, _, _) => const SizedBox.square(
                        dimension: GameListRowTokens.icon,
                      ),
                    ),
                  ),
                  Expanded(child: info),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: GameListRowTokens.ctaGap,
                    children: cta,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _rawState(GameListRowState s) => switch (s) {
    GameListRowState.downloading => 'Downloading',
    GameListRowState.waiting => 'Waiting',
    GameListRowState.update => 'Update',
    GameListRowState.installed => 'Installed',
    GameListRowState.bookmarked => 'Bookmarked',
  };
}
