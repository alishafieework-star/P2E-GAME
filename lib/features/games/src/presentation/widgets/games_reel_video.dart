import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../../../../../shared/platform/reel_media_cache.dart';

class GamesReelVideo extends StatefulWidget {
  const GamesReelVideo({
    super.key,
    required this.uri,
    required this.poster,
    required this.caption,
    required this.playLabel,
    required this.onError,
    required this.onProgress,
    this.cache,
  });

  final Uri uri;
  final Uri poster;
  final String caption;
  final String playLabel;
  final VoidCallback onError;
  final ValueChanged<double> onProgress;
  final ReelMediaCache? cache;

  @override
  State<GamesReelVideo> createState() => _GamesReelVideoState();
}

class _GamesReelVideoState extends State<GamesReelVideo> {
  static const _chunkSize = 64 * 1024;
  String? _prepared;
  ReelMediaCache? _owner;

  Future<int?> _prepare() async {
    final cache = widget.cache;
    bool active() => mounted && identical(cache, widget.cache);
    final data = await cache?.prepare(widget.uri, active: active);
    if (!active() || data == null || data.isEmpty) return null;
    _owner = cache;
    _prepared = data;
    return (data.length + _chunkSize - 1) ~/ _chunkSize;
  }

  String? _chunk(List<dynamic> arguments) {
    if (!mounted || !identical(_owner, widget.cache)) return null;
    final data = _prepared;
    final index = arguments.firstOrNull;
    if (data == null ||
        index is! int ||
        index < 0 ||
        index > data.length ~/ _chunkSize) {
      return null;
    }
    final start = index * _chunkSize;
    if (start >= data.length) return null;
    final end = (start + _chunkSize).clamp(0, data.length);
    if (end == data.length) _prepared = null;
    return data.substring(start, end);
  }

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
          handlerName: 'reelMediaPrepare',
          callback: (_) => _prepare(),
        );
        controller.addJavaScriptHandler(
          handlerName: 'reelMediaChunk',
          callback: _chunk,
        );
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
        // Play is initiated by the button below. Its asynchronous preparation
        // can complete after the WebView's native gesture window has closed.
        mediaPlaybackRequiresUserGesture: false,
        cacheEnabled: false,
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
let cachedUrl;
let starting = false;
function failed() {
  const report = () => window.flutter_inappwebview.callHandler('reelMediaError');
  if (window.flutter_inappwebview?.callHandler) report();
  else addEventListener('flutterInAppWebViewPlatformReady', report, {once: true});
}
video.addEventListener('error', () => { if (!starting) failed(); });
function progress() {
  const bridge = window.flutter_inappwebview;
  if (bridge?.callHandler && Number.isFinite(video.duration) && video.duration > 0) {
    bridge.callHandler('reelMediaProgress', video.currentTime / video.duration);
  }
}
video.addEventListener('loadedmetadata', progress);
video.addEventListener('timeupdate', progress);
video.addEventListener('ended', progress);
async function playbackSource() {
  const bridge = window.flutter_inappwebview;
  if (!bridge?.callHandler) return video.dataset.source;
  try {
    const count = await bridge.callHandler('reelMediaPrepare');
    if (!Number.isInteger(count) || count <= 0) return video.dataset.source;
    const parts = [];
    for (let index = 0; index < count; index++) {
      const chunk = await bridge.callHandler('reelMediaChunk', index);
      if (typeof chunk !== 'string') return video.dataset.source;
      parts.push(Uint8Array.from(atob(chunk), byte => byte.charCodeAt(0)));
    }
    cachedUrl = URL.createObjectURL(new Blob(parts, {type: 'video/mp4'}));
    return cachedUrl;
  } catch (_) {
    return video.dataset.source;
  }
}
async function start() {
  if (starting) return;
  starting = true;
  play.disabled = true;
  play.setAttribute('aria-busy', 'true');
  try {
    if (!video.getAttribute('src')) video.src = await playbackSource();
    try {
      await video.play();
    } catch (error) {
      if (!cachedUrl) throw error;
      URL.revokeObjectURL(cachedUrl);
      cachedUrl = undefined;
      video.src = video.dataset.source;
      await video.play();
    }
  } catch (_) {
    failed();
  } finally {
    starting = false;
    play.disabled = false;
    play.removeAttribute('aria-busy');
  }
}
play.addEventListener('click', start);
video.addEventListener('playing', () => play.hidden = true);
video.addEventListener('pause', () => play.hidden = false);
video.addEventListener('click', () => video.pause());
addEventListener('pagehide', () => { if (cachedUrl) URL.revokeObjectURL(cachedUrl); });
</script>
''',
      ),
    );
  }
}
