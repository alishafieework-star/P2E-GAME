import '../../theme/app_locale_profile.dart';
import '../../identity/generated/design_source.g.dart';
import '../../theme/skin_theme.dart';
import '../../theme/themed_role.dart';

import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../identity/element_identity.dart';
import '../../interaction/press_action.dart';
import '../../tokens/app_bar_spec.dart';
import '../../tokens/button_motion.dart';
import '../../tokens/generated/components/control_tokens.g.dart';

import '../../tokens/generated/readiness_tokens.g.dart';
import 'app_bar_configuration.dart';
import 'app_bar_layout.dart';

/// Transparent 64-high content, with no system inset or product side effects.
/// Public anchor for the Home wallet. The bar does not know about the tour.
final class AppBarAnchors {
  static final profile = GlobalKey(debugLabel: 'appBar.profile');
  static final wallet = GlobalKey(debugLabel: 'appBar.wallet');
  static final help = GlobalKey(debugLabel: 'appBar.help');
}

class AppBarContent extends StatelessWidget {
  const AppBarContent({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required this.configuration,
  });
  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final AppBarConfiguration configuration;

  @override
  Widget build(BuildContext context) {
    final games = configuration is GamesAppBar;
    final mission = configuration is MissionAppBar;
    // The detached Games variant borrows the verified wallet and action
    // envelope until its scoped source can be extracted.
    final spec = AppBarSpec.lookup(
      games || mission ? AppBarCategory.home : configuration.category,
      Theme.of(context).brightness,
    )?.withSkin(SkinTheme.of(context));
    if (spec == null) {
      throw UnsupportedError(
        'Back Light has no source variant; check AppBarSpec.lookup before rendering.',
      );
    }
    final scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: chromeTextScaleCap);
    final persian = AppLocaleProfile.of(context).usesArabicScript;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: chromeTextScaleCap,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (!constraints.hasBoundedWidth) {
            throw FlutterError('AppBarContent requires bounded width');
          }
          final layout = AppBarLayout.resolve(
            spec: spec,
            configuration: configuration,
            width: constraints.maxWidth,
            scaler: scaler,
            persian: persian,
          );
          final presenter = _AppBarPresentation(
            spec: spec,
            configuration: configuration,
            layout: layout,
            elementId: elementId,
            runtimeLocator: UiIdentityScope.resolve(
              context,
              override: runtimeLocator,
            ),
            persian: persian,
          );
          // Master App Bar Container 18422:12447 (Dark): EN ids equal the
          // legacy ids; FA variants have their own ids (P4/FAM-14).
          final master = spec.brightness == Brightness.dark
              ? _masterPages[spec.id]
              : null;
          final content = SizedBox(
            key: ValueKey('$elementId.content'),
            height: spec.contentHeight,
            child: layout.scrolls
                ? _OverflowCanvas(width: layout.canvasWidth, child: presenter)
                : presenter,
          );
          return ElementIdentity(
            elementId: elementId,
            runtimeLocator: UiIdentityScope.resolve(
              context,
              override: runtimeLocator,
            ),
            componentId: 'app-bar.container',
            structureRef:
                'app-bar.${configuration.category.name == 'downloadableGame' ? 'downloadable-game' : configuration.category.name}',
            fileKey: games || mission
                ? DesignSource.legacyGamesFileKey
                : master != null
                ? DesignSource.masterFileKey
                : spec.fileKey,
            variantId: mission
                ? '23115:58752'
                : games
                ? '19191:20303'
                : master != null
                ? (persian ? master.faId : spec.id)
                : spec.id,
            componentSetId: games || mission ? null : spec.setId,
            rawSetName: spec.setName,
            rawVariantName: mission
                ? 'Page=Store'
                : games
                ? 'Games'
                : master != null
                ? 'Page=${master.page}, Language=${persian ? 'FA' : 'EN'}'
                : spec.rawName,
            variants: {
              'category': configuration.category.name,
              'theme': spec.brightness.name,
            },
            declared: {
              'actions': {
                for (final e in configuration.actions.entries)
                  e.key: {
                    'available': e.value.onPressed != null,
                    'label': e.value.label,
                  },
              },
              'notification':
                  configuration is DownloadableGameAppBar &&
                  (configuration as DownloadableGameAppBar).showNotification,
            },
            resolved: {
              'appBar': {
                'value': {
                  ...spec.resolved(persian: persian),
                  'layout': layout.toJson(),
                },
                'origin': 'runtime-resolver',
              },
            },
            child: content,
          );
        },
      ),
    );
  }
}

/// Master pages keyed by the EN variant id (identical to the legacy id).
const _masterPages = <String, ({String page, String faId})>{
  '18422:12446': (page: 'Home', faId: '21035:44'),
  '19007:32776': (page: 'Mission', faId: '21035:64'),
  '18517:6274': (page: 'Game', faId: '21035:86'),
  '19004:19011': (page: 'Store', faId: '21035:100'),
  '18983:16526': (page: 'Store Sub Page', faId: '21035:121'),
  '18618:13169': (page: 'Back', faId: '21035:142'),
  '19393:88': (page: 'Games', faId: '21035:150'),
};

class _OverflowCanvas extends StatefulWidget {
  const _OverflowCanvas({required this.width, required this.child});
  final double width;
  final Widget child;
  @override
  State<_OverflowCanvas> createState() => _OverflowCanvasState();
}

class _OverflowCanvasState extends State<_OverflowCanvas> {
  final controller = ScrollController();
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scrollbar(
    controller: controller,
    thumbVisibility: true,
    child: SingleChildScrollView(
      controller: controller,
      scrollDirection: Axis.horizontal,
      child: SizedBox(width: widget.width, child: widget.child),
    ),
  );
}

class _AppBarPresentation extends StatelessWidget {
  const _AppBarPresentation({
    required this.spec,
    required this.configuration,
    required this.layout,
    required this.elementId,
    this.runtimeLocator,
    required this.persian,
  });
  final AppBarSpec spec;
  final AppBarConfiguration configuration;
  final AppBarLayout layout;
  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final bool persian;

  Widget surface(String role, Widget child) {
    final color = spec.color(role);
    return DecoratedBox(
      key: ValueKey('$elementId.$role.surface'),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadiusDirectional.all(
          Radius.circular(spec.metric(role, 'cornerRadius')),
        ),
      ),
      child: child,
    );
  }

  Widget icon(String role) => AssetAppIcon(
    spec.icon(role).id,
    key: ValueKey('$elementId.$role.artwork'),
    style: spec.iconStyle(role),
    size: spec.iconExtent(role),
    color: spec.iconColor(role),
  );
  Widget avatar(AppBarAvatar data) => surface(
    'avatar',
    SizedBox(
      width: spec.metric('avatar', 'width'),
      height: spec.metric('avatar', 'height'),
      child: ClipOval(
        clipBehavior: Clip.antiAlias,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child:
              data.content ??
              Text(
                data.text,
                style: spec.textStyle('avatarText', persian: persian),
              ),
        ),
      ),
    ),
  );

  Widget action(
    String role,
    AppBarAction data,
    Widget Function(bool pressed, bool hovered) artwork, {
    String? label,
    String? envelopeRole,
    String? sourceRole,
  }) {
    // sourceRole reuses a source part's tokens without the legacy envelope.
    final tokenRole = envelopeRole ?? sourceRole ?? role;
    final nodeRole = role == 'profile'
        ? 'avatarAction'
        : role == 'addCoins'
        ? 'addSurface'
        : '${tokenRole}Action';
    final foreground = role == 'profile'
        ? spec.color('avatarText')
        : spec.iconColor(tokenRole);
    final focusColor = foreground!;
    final style = ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(focusColor.withValues(alpha: 0)),
      surfaceTintColor: WidgetStatePropertyAll(focusColor.withValues(alpha: 0)),
      shadowColor: WidgetStatePropertyAll(focusColor.withValues(alpha: 0)),
      elevation: const WidgetStatePropertyAll(0),
      animationDuration: Duration.zero,
      padding: const WidgetStatePropertyAll(EdgeInsetsDirectional.zero),
      minimumSize: WidgetStatePropertyAll(Size.square(spec.actionExtent)),
      maximumSize: WidgetStatePropertyAll(Size.square(spec.actionExtent)),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.standard,
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadiusDirectional.all(
            Radius.circular(spec.metric(nodeRole, 'cornerRadius')),
          ),
        ),
      ),
      side: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.focused)
            ? BorderSide(
                color: focusColor,
                width: (AppBarSpec.engineering['focusWidth'] as num).toDouble(),
              )
            : BorderSide.none,
      ),
      overlayColor: WidgetStatePropertyAll(focusColor.withValues(alpha: 0)),
      splashFactory: NoSplash.splashFactory,
    );
    final text = label ?? data.label;
    if (text.trim().isEmpty) {
      throw ArgumentError('App Bar action needs a nonblank localized label');
    }
    return ElementIdentity(
      elementId: '$elementId.${role == 'addCoins' ? 'add-coins' : role}',
      runtimeLocator: envelopeRole == null
          ? runtimeLocator
          : runtimeLocator?.slot(role),
      componentId: 'app-bar.action',
      structureRef: 'app-bar.action.${role == 'addCoins' ? 'add-coins' : role}',
      fileKey: envelopeRole == null
          ? spec.fileKey
          : DesignSource.legacyGamesFileKey,
      variantId: envelopeRole == null ? spec.part(nodeRole)['id'] : null,
      componentSetId: envelopeRole == null ? spec.setId : null,
      rawSetName: spec.setName,
      rawVariantName: spec.part(nodeRole)['name'],
      variants: {'role': role, 'enabled': (data.onPressed != null).toString()},
      declared: {'available': data.onPressed != null, 'label': text},
      resolved: {
        'hitRegion': {
          'value': Size.square(spec.actionExtent).toString(),
          'origin': 'source-envelope / D-030 Add Coins extension',
        },
      },
      child: Tooltip(
        message: text,
        excludeFromSemantics: true,
        child: SizedBox(
          key: ValueKey('$elementId.$role.hit'),
          width: spec.actionExtent,
          height: spec.actionExtent,
          child: Semantics(
            label: text,
            button: true,
            enabled: data.onPressed != null,
            excludeSemantics: true,
            onTap: data.onPressed,
            child: PressAction(
              onPressed: data.onPressed,
              style: style,
              pressedScale: tokenRole == 'help' || role == 'profile'
                  ? ButtonMotion.quietPressedScale
                  : ButtonMotion.iconPressedScale,
              childBuilder: (_, pressed, hovered) => Opacity(
                opacity: (tokenRole == 'help' || role == 'profile') && pressed
                    ? ButtonMotion.quietPressedOpacity
                    : 1,
                child: IgnorePointer(
                  child: ExcludeSemantics(child: artwork(pressed, hovered)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget backArtwork(BuildContext context, bool hovered) {
    // Nested source surface = action's first child; resolved separately from hit region.
    final source = spec.part('backSurface');
    final hoveredFill = SkinTheme.of(context)
        .valuesFor(Theme.of(context).brightness)
        .color('Surface Container/High');
    return DecoratedBox(
      key: ValueKey('$elementId.back.surface'),
      decoration: BoxDecoration(
        color: hovered ? hoveredFill : spec.paint(source),
        borderRadius: BorderRadiusDirectional.all(
          Radius.circular((source['cornerRadius'] as num).toDouble()),
        ),
      ),
      child: Padding(padding: spec.padding('backSurface'), child: icon('back')),
    );
  }

  Widget _detachedBack(BuildContext context, AppIcon artwork, bool hovered) {
    final back = AppBarSpec.lookup(AppBarCategory.back, Brightness.dark)!;
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: hovered
            ? roles.surfaceContainerHigh
            : roles.surfaceContainerBase,
        borderRadius: BorderRadiusDirectional.all(
          Radius.circular(back.metric('backSurface', 'cornerRadius')),
        ),
      ),
      child: Padding(
        padding: back.padding('backSurface'),
        child: SizedBox.square(
          dimension: back.iconExtent('back'),
          child: artwork,
        ),
      ),
    );
  }

  Widget downloads(DownloadableGameAppBar game) => action(
    'downloads',
    game.downloads,
    (_, _) => SizedBox.expand(
      child: Stack(
        alignment: AlignmentDirectional.center,
        children: [
          icon('downloads'),
          if (game.showNotification)
            PositionedDirectional(
              start: spec.metric('overlay', 'x'),
              top: spec.metric('overlay', 'y'),
              width: spec.metric('overlay', 'width'),
              height: spec.metric('overlay', 'height'),
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: Center(
                    child: surface(
                      'dot',
                      SizedBox(
                        key: ValueKey('$elementId.notification'),
                        width: spec.metric('dot', 'width'),
                        height: spec.metric('dot', 'height'),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
    label: game.showNotification ? game.notificationLabel : null,
  );

  Widget value(
    String role,
    String text, {
    required double width,
    TextDirection? direction,
  }) => SizedBox(
    width: width,
    child: Text(
      text,
      style: spec.textStyle(role, persian: persian),
      softWrap: false,
      textDirection: direction,
      textAlign: TextAlign.start,
    ),
  );
  Widget wallet(BuildContext context, WalletAppBarConfiguration home) {
    final scaler = MediaQuery.textScalerOf(context);
    double textWidth(String role, String text) => AppBarLayout.textWidth(
      text,
      spec.textStyle(role, persian: persian),
      scaler,
    );
    Widget currency(String role, String artwork, {AppIcon? replacement}) =>
        surface(
          role,
          SizedBox(
            width: spec.metric(role, 'width'),
            height: spec.metric(role, 'height'),
            child: Center(
              child: replacement == null
                  ? icon(artwork)
                  : FittedBox(child: replacement),
            ),
          ),
        );
    final points = Semantics(
      label: home.wallet.pointsSemanticLabel,
      excludeSemantics: true,
      child: surface(
        'points',
        SizedBox(
          key: ValueKey('$elementId.points.pill'),
          width: layout.pointsWidth,
          height: layout.pillHeight,
          child: Padding(
            padding: spec.padding('points'),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                currency('pointsIcon', 'crown'),
                SizedBox(width: spec.metric('points', 'itemSpacing')),
                value(
                  'pointsValue',
                  layout.points,
                  width: textWidth('pointsValue', layout.points),
                  direction: TextDirection.ltr,
                ),
                if (layout.showUnit) ...[
                  SizedBox(width: spec.metric('pointsAmount', 'itemSpacing')),
                  value(
                    'pointsUnit',
                    home.wallet.unit,
                    width: textWidth('pointsUnit', home.wallet.unit),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    final coins = SizedBox(
      key: ValueKey('$elementId.coins.envelope'),
      width: layout.coinsWidth,
      height: spec.actionExtent,
      child: Stack(
        alignment: AlignmentDirectional.center,
        children: [
          Semantics(
            label: home.wallet.coinsSemanticLabel,
            excludeSemantics: true,
            child: surface(
              'coins',
              SizedBox(
                key: ValueKey('$elementId.coins.pill'),
                width: layout.coinsWidth,
                height: layout.pillHeight,
                child: Padding(
                  padding: spec.padding('coins'),
                  child: Row(
                    children: [
                      currency(
                        'coinsIcon',
                        'currency',
                        replacement: home is HomeAppBar
                            ? home.coinArtwork
                            : null,
                      ),
                      SizedBox(width: spec.metric('coins', 'itemSpacing')),
                      Expanded(
                        child: value(
                          'coinsValue',
                          layout.coins,
                          width: textWidth('coinsValue', layout.coins),
                          direction: TextDirection.ltr,
                        ),
                      ),
                      SizedBox(
                        width:
                            spec.metric('coins', 'itemSpacing') +
                            spec.metric('addSurface', 'width'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            end: 0,
            child: action(
              'addCoins',
              home.addCoins,
              (_, _) => Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    end: spec.metric('coins', 'paddingRight'),
                  ),
                  child: surface(
                    'addSurface',
                    SizedBox(
                      width: spec.metric('addSurface', 'width'),
                      height: spec.metric('addSurface', 'height'),
                      child: Center(child: icon('addCoins')),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    final walletBox = SizedBox(
      key: ValueKey('$elementId.wallet'),
      width: layout.walletWidth,
      height: spec.actionExtent,
      child: Row(
        children: [
          points,
          SizedBox(width: spec.metric('wallet', 'itemSpacing')),
          coins,
        ],
      ),
    );
    return elementId == 'home.app-bar'
        ? KeyedSubtree(key: AppBarAnchors.wallet, child: walletBox)
        : walletBox;
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: spec.padding('body'),
    child: Row(
      children: switch (configuration) {
        final MissionAppBar mission => [
          action('profile', mission.profile, (_, _) => avatar(mission.avatar)),
          const Spacer(),
          wallet(context, mission),
          action(
            'history',
            mission.history,
            (_, _) => SizedBox.square(
              dimension: spec.iconExtent('help'),
              child: mission.historyArtwork,
            ),
            envelopeRole: 'help',
          ),
          action(
            'notifications',
            mission.notifications,
            (_, _) => SizedBox.square(
              dimension: spec.actionExtent,
              child: IconTheme.merge(
                data: IconThemeData(
                  size: spec.iconExtent('help'),
                  color: spec.iconColor('help'),
                ),
                child: Center(
                  child: mission.notificationArtwork.forControl(
                    AppIconStyle.outline,
                  ),
                ),
              ),
            ),
            envelopeRole: 'help',
          ),
        ],
        final GamesAppBar games => [
          action('profile', games.profile, (_, _) => avatar(games.avatar)),
          const Spacer(),
          wallet(context, games),
          action(
            'bookmark',
            games.bookmark,
            (_, _) => SizedBox.square(
              dimension: spec.actionExtent,
              child: Stack(
                alignment: AlignmentDirectional.center,
                clipBehavior: Clip.none,
                children: [
                  AssetAppIcon(
                    AppIconId.bookmark,
                    style: AppIconStyle.outline,
                    size: SearchFieldTokens.icon,
                    color: spec.iconColor('help'),
                  ),
                  if (games.bookmarkCount case final String count)
                    PositionedDirectional(
                      start: BookmarkBadgeTokens.start,
                      top: BookmarkBadgeTokens.top,
                      end: 0,
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Container(
                          constraints: const BoxConstraints(
                            minWidth: BookmarkBadgeTokens.width,
                            minHeight: BookmarkBadgeTokens.height,
                          ),
                          decoration: BoxDecoration(
                            color: BookmarkBadgeTokens.fill.resolve(context),
                            borderRadius: const BorderRadiusDirectional.all(
                              Radius.circular(BookmarkBadgeTokens.radius),
                            ),
                          ),
                          child: Text(
                            count,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: BookmarkBadgeTokens.count.copyWith(
                              color: const ThemedRole(
                                dark: 'Alpha/White',
                                light: 'Alpha/White',
                              ).resolve(context),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            envelopeRole: 'help',
          ),
          if (games.searchArtwork != null)
            action(
              'search',
              games.search,
              (_, _) => games.searchArtwork!,
              envelopeRole: 'help',
            )
          else
            SizedBox.square(dimension: spec.actionExtent),
        ],
        final HomeAppBar home => [
          KeyedSubtree(
            key: elementId == 'home.app-bar' ? AppBarAnchors.profile : null,
            child: action(
              'profile',
              home.profile,
              (_, hovered) => home.leadingArtwork == null
                  ? avatar(home.avatar)
                  : _detachedBack(context, home.leadingArtwork!, hovered),
            ),
          ),
          const Spacer(),
          wallet(context, home),
          KeyedSubtree(
            key: elementId == 'home.app-bar' ? AppBarAnchors.help : null,
            child: action(
              'help',
              home.help,
              (_, _) => home.trailingArtwork == null
                  ? icon('help')
                  // Same slot as the Master notifications trailing icon: a full
                  // action box, so a 48px unread glyph is not squeezed to 24.
                  : SizedBox.square(
                      dimension: spec.actionExtent,
                      child: IconTheme.merge(
                        data: IconThemeData(
                          size: spec.iconExtent('help'),
                          color: spec.iconColor('help'),
                        ),
                        child: Center(
                          child: home.trailingArtwork!.forControl(
                            AppIconStyle.outline,
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ],
        final DownloadableGameAppBar game => [
          action(
            'back',
            game.back,
            (_, hovered) => backArtwork(context, hovered),
          ),
          const Spacer(),
          downloads(game),
          action('bookmark', game.bookmark, (_, _) => icon('bookmark')),
          action('profile', game.profile, (_, _) => avatar(game.avatar)),
        ],
        final BackAppBar bar => [
          action(
            'back',
            bar.back,
            (_, hovered) => backArtwork(context, hovered),
          ),
          const Spacer(),
          if (bar.help case final AppBarAction trailing)
            if (bar.trailing == BackAppBarTrailing.notifications)
              // Master "Trailing Icon · Notifications" 18618:13178 (D-409).
              action(
                'notifications',
                trailing,
                (_, _) => SizedBox.square(
                  key: ValueKey('$elementId.notifications.artwork'),
                  dimension: spec.actionExtent,
                  child: IconTheme.merge(
                    data: IconThemeData(
                      size: spec.iconExtent('help'),
                      color: spec.iconColor('help'),
                    ),
                    child: Center(
                      child: bar.trailingArtwork!.forControl(
                        AppIconStyle.outline,
                      ),
                    ),
                  ),
                ),
                sourceRole: 'help',
              )
            else
              action(
                'help',
                trailing,
                (_, _) => bar.trailingArtwork == null
                    ? icon('help')
                    : SizedBox.square(
                        dimension: spec.iconExtent('help'),
                        child: bar.trailingArtwork,
                      ),
              ),
        ],
      },
    ),
  );
}
