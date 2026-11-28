import 'dart:convert';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/formatting/numbers.dart';
import 'package:p2e_design_system/design_system.dart';

import '../domain/games_catalog.dart';
import 'game_labels.dart';
import 'games_catalog_providers.dart';
import 'games_catalog_screen.dart';
import 'games_destinations.dart';
import 'widgets/reel_action_rail.dart';
import 'widgets/reel_chrome.dart';
import 'widgets/reel_game_overlay.dart';

class GamesReelScreen extends ConsumerWidget {
  const GamesReelScreen({super.key, required this.id, this.moduleId});

  final String id;
  final String? moduleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = Localizations.localeOf(context).languageCode;
    final catalog = ref.watch(gamesCatalogProvider(language)).value;
    final module = catalog?.modules
        .where(
          (module) =>
              module.kind == GamesModuleKind.reels &&
              (moduleId == null || module.id == moduleId) &&
              module.items.contains(id),
        )
        .firstOrNull;
    if (catalog == null || module == null) {
      return _ReelPage(id: id, active: true);
    }

    final ids = module.items
        .where((id) {
          final reel = catalog.reels[id];
          return reel != null && catalog.games.containsKey(reel.gameId);
        })
        .toSet()
        .toList();
    final initialPage = ids.indexOf(id);
    if (initialPage < 0) {
      return _ReelPage(id: id, title: module.title, active: true);
    }
    return _ReelPager(
      key: ValueKey((id, module.id)),
      ids: ids,
      title: module.title,
      initialPage: initialPage,
    );
  }
}

// D-216: follow the server-provided order of the opened Reel module.
class _ReelPager extends StatefulWidget {
  const _ReelPager({
    super.key,
    required this.ids,
    required this.initialPage,
    required this.title,
  });

  final List<String> ids;
  final int initialPage;
  final String title;

  @override
  State<_ReelPager> createState() => _ReelPagerState();
}

class _ReelPagerState extends State<_ReelPager> {
  late int _activePage = widget.initialPage;
  late final PageController _controller = PageController(
    initialPage: _activePage,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final behavior = ScrollConfiguration.of(context);
    return PageView.builder(
      controller: _controller,
      scrollDirection: Axis.vertical,
      scrollBehavior: behavior.copyWith(
        scrollbars: false,
        dragDevices: {...behavior.dragDevices, PointerDeviceKind.mouse},
      ),
      itemCount: widget.ids.length,
      onPageChanged: (page) => setState(() => _activePage = page),
      itemBuilder: (context, page) => _ReelPage(
        key: ValueKey(widget.ids[page]),
        id: widget.ids[page],
        title: widget.title,
        active: page == _activePage,
      ),
    );
  }
}

class _ReelPage extends ConsumerStatefulWidget {
  const _ReelPage({
    super.key,
    required this.id,
    required this.active,
    this.title,
  });

  final String id;
  final bool active;
  final String? title;

  @override
  ConsumerState<_ReelPage> createState() => _ReelPageState();
}

class _ReelPageState extends ConsumerState<_ReelPage>
    with WidgetsBindingObserver {
  bool _foreground = true;
  bool _routeCurrent = true;
  bool _pending = false;
  bool _mediaFailed = false;
  int _mediaAttempt = 0;
  final _progress = ValueNotifier<({Uri uri, int attempt, double fraction})?>(
    null,
  );

  @override
  void initState() {
    super.initState();
    final binding = WidgetsBinding.instance;
    _foreground =
        (binding.lifecycleState ?? AppLifecycleState.resumed) ==
        AppLifecycleState.resumed;
    binding.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final current = ModalRoute.isCurrentOf(context) ?? true;
    if (_routeCurrent && !current) _mediaAttempt++;
    _routeCurrent = current;
  }

  @override
  void didUpdateWidget(covariant _ReelPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active && !widget.active) _mediaAttempt++;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _progress.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() {
      _foreground = state == AppLifecycleState.resumed;
      if (!_foreground) _mediaAttempt++;
    });
  }

  Future<void> _save(bool saved) async {
    if (_pending) return;
    setState(() => _pending = true);
    try {
      await ref.read(gamesAccountMutationProvider)(
        'saved-reels',
        widget.id,
        saved,
      );
    } catch (_) {
      if (mounted) showGamesError(context);
    } finally {
      if (mounted) setState(() => _pending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final strings = AppLocalizations.of(context);
    final feed = ref.watch(gamesCatalogProvider(language));
    final saved = ref.watch(gamesAccountIdsProvider('saved-reels'));
    final isSaved =
        !saved.isReloading && (saved.value?.contains(widget.id) ?? false);
    final catalog = feed.value;
    final reel = catalog?.reels[widget.id];
    final game = reel == null ? null : catalog?.games[reel.gameId];
    final current = widget.active && _foreground && _routeCurrent;
    final attempt = _mediaAttempt;
    final material = MaterialLocalizations.of(context);
    final title = widget.title ?? strings.navGames;
    final topInset =
        MediaQuery.paddingOf(context).top +
        GamesComponentMetrics.reelHeaderOffset +
        GamesComponentMetrics.reelHeaderHeight;
    return Material(
      color: const ThemedRole(
        dark: 'Alpha/Black',
        light: 'Alpha/Black',
      ).resolve(context),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (reel == null || game == null || catalog == null)
            Padding(
              padding: EdgeInsetsDirectional.only(top: topInset),
              child: Center(
                child: feed.isLoading
                    ? Text(strings.gameLoading)
                    : AppSectionHeader(
                        elementId: 'games.reel.error',
                        title: strings.homeSectionError,
                        actionLabel: strings.homeRetry,
                        onAction: () =>
                            ref.invalidate(gamesCatalogProvider(language)),
                      ),
              ),
            )
          else ...[
            Image(
              key: const ValueKey('games.reel.poster'),
              image: artwork(reel.poster),
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
            if (current &&
                !_mediaFailed &&
                const {'http', 'https'}.contains(reel.media.scheme))
              _ReelVideo(
                key: ValueKey((reel.media, attempt)),
                uri: reel.media,
                poster: reel.poster,
                caption: reel.description ?? reel.caption,
                playLabel: strings.homePlayNow,
                onProgress: (fraction) {
                  if (mounted && attempt == _mediaAttempt) {
                    _progress.value = (
                      uri: reel.media,
                      attempt: attempt,
                      fraction: fraction,
                    );
                  }
                },
                onError: () {
                  if (mounted && attempt == _mediaAttempt && !_mediaFailed) {
                    setState(() => _mediaFailed = true);
                  }
                },
              ),
            const ReelShades(),
            if (_mediaFailed)
              Center(
                child: AppButton(
                  elementId: 'games.reel.media.retry',
                  label: strings.homeRetry,
                  onPressed: () => setState(() {
                    _mediaFailed = false;
                    _mediaAttempt++;
                  }),
                ),
              ),
            Positioned.fill(
              top: topInset,
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.only(
                  bottom: GamesComponentMetrics.reelProgressBottom,
                ),
                child: Align(
                  alignment: AlignmentDirectional.bottomCenter,
                  child: LayoutBuilder(
                    builder: (context, constraints) => FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.bottomCenter,
                      child: SizedBox(
                        width: constraints.maxWidth,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  end: GameDetailsTokens.cardPadding,
                                ),
                                child: ReelActionRail(
                                  elementId: 'games.reel.actions',
                                  isSaved: isSaved,
                                  like: ReelRailAction(
                                    semanticLabel: strings.gamesReelLike,
                                    caption: reel.likes == null
                                        ? null
                                        : formatCompactCount(
                                            reel.likes!,
                                            languageCode: language,
                                          ),
                                    icon: const AssetAppIcon(AppIconId.thumbUp),
                                  ),
                                  comment: ReelRailAction(
                                    semanticLabel: strings.gamesReelComment,
                                    caption: reel.comments == null
                                        ? null
                                        : formatCompactCount(
                                            reel.comments!,
                                            languageCode: language,
                                          ),
                                    icon: const AssetAppIcon(AppIconId.mail),
                                  ),
                                  save: ReelRailAction(
                                    semanticLabel: strings.gamesReelSave,
                                    caption: material.saveButtonLabel,
                                    icon: const AssetAppIcon(
                                      AppIconId.bookmark,
                                    ),
                                    onPressed:
                                        _pending ||
                                            saved.isLoading ||
                                            saved.hasError
                                        ? null
                                        : () => _save(!isSaved),
                                  ),
                                  share: ReelRailAction(
                                    semanticLabel: strings.gamesReelShare,
                                    caption: strings.gamesReelShare,
                                    icon: const AssetAppIcon(AppIconId.share),
                                  ),
                                ),
                              ),
                            ),
                            ReelGameOverlay(
                              elementId: 'games.reel.overlay',
                              gameIcon: artwork(
                                game.game.icon ?? game.game.cover,
                              ),
                              gameName: game.game.name,
                              creator: game.game.creator,
                              caption: reel.description ?? reel.caption,
                              actionLabel:
                                  (reel.gameAction ?? game.action).label,
                              onGameAction: gamesAction(
                                context,
                                catalog,
                                reel.gameAction ?? game.action,
                              ),
                            ),
                            ValueListenableBuilder(
                              valueListenable: _progress,
                              builder: (context, progress, _) => Padding(
                                padding: const EdgeInsetsDirectional.symmetric(
                                  horizontal:
                                      GamesComponentMetrics.reelProgressInset,
                                ),
                                child: AppProgressBar(
                                  elementId: 'games.reel.progress',
                                  presentation: AppProgressPresentation.reel,
                                  animated: false,
                                  value:
                                      current &&
                                          !_mediaFailed &&
                                          progress?.uri == reel.media &&
                                          progress?.attempt == attempt
                                      ? progress!.fraction
                                      : 0,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          PositionedDirectional(
            top: 0,
            start: 0,
            end: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  top: GamesComponentMetrics.reelHeaderOffset,
                ),
                child: ReelHeader(
                  title: title,
                  backLabel: material.backButtonTooltip,
                  onBack: () => context.pop(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReelVideo extends StatefulWidget {
  const _ReelVideo({
    super.key,
    required this.uri,
    required this.poster,
    required this.caption,
    required this.playLabel,
    required this.onError,
    required this.onProgress,
  });

  final Uri uri;
  final Uri poster;
  final String caption;
  final String playLabel;
  final VoidCallback onError;
  final ValueChanged<double> onProgress;

  @override
  State<_ReelVideo> createState() => _ReelVideoState();
}

class _ReelVideoState extends State<_ReelVideo> {
  void _reportError() {
    if (mounted) widget.onError();
  }

  @override
  Widget build(BuildContext context) {
    const escape = HtmlEscape(HtmlEscapeMode.attribute);
    final source = escape.convert(widget.uri.toString());
    final poster = const {'http', 'https'}.contains(widget.poster.scheme)
        ? escape.convert(widget.poster.toString())
        : '';
    final label = escape.convert(widget.caption);
    final play = const HtmlEscape().convert(widget.playLabel);
    return InAppWebView(
      onWebViewCreated: (controller) {
        controller.addJavaScriptHandler(
          handlerName: 'reelMediaError',
          callback: (_) => _reportError(),
        );
        controller.addJavaScriptHandler(
          handlerName: 'reelMediaProgress',
          callback: (arguments) {
            final value = arguments.firstOrNull;
            if (mounted && value is num && value.isFinite) {
              widget.onProgress(value.toDouble().clamp(0.0, 1.0));
            }
          },
        );
      },
      onReceivedError: (_, request, _) {
        if (request.isForMainFrame == true) _reportError();
      },
      initialSettings: InAppWebViewSettings(
        transparentBackground: true,
        allowsInlineMediaPlayback: true,
        mediaPlaybackRequiresUserGesture: true,
        allowFileAccess: false,
        allowContentAccess: false,
        verticalScrollBarEnabled: false,
        horizontalScrollBarEnabled: false,
        disableVerticalScroll: true,
        disableHorizontalScroll: true,
      ),
      initialData: InAppWebViewInitialData(
        data:
            '''
<!doctype html>
<meta name="viewport" content="width=device-width,initial-scale=1">
<style>
html, body { margin: 0; height: 100%; overflow: hidden; background: transparent; }
video { width: 100%; height: 100%; object-fit: cover; }
main { position: absolute; inset: 0; display: grid; place-items: center; pointer-events: none; }
button { pointer-events: auto; }
</style>
<video playsinline preload="metadata" poster="$poster" aria-label="$label" data-source="$source"></video>
<main><button type="button">$play</button></main>
<script>
const video = document.querySelector('video');
const play = document.querySelector('button');
function failed() {
  const report = () => window.flutter_inappwebview.callHandler('reelMediaError');
  if (window.flutter_inappwebview?.callHandler) report();
  else addEventListener('flutterInAppWebViewPlatformReady', report, {once: true});
}
video.addEventListener('error', failed);
function progress() {
  const bridge = window.flutter_inappwebview;
  if (bridge?.callHandler && Number.isFinite(video.duration) && video.duration > 0) {
    bridge.callHandler('reelMediaProgress', video.currentTime / video.duration);
  }
}
video.addEventListener('loadedmetadata', progress);
video.addEventListener('timeupdate', progress);
video.addEventListener('ended', progress);
play.addEventListener('click', () => video.play().catch(failed));
video.addEventListener('playing', () => play.hidden = true);
video.addEventListener('pause', () => play.hidden = false);
video.addEventListener('click', () => video.pause());
video.src = video.dataset.source;
</script>
''',
      ),
    );
  }
}
