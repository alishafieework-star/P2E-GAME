import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../features/player_profile/player_profile_data.dart';
import 'app_navigator.dart';

/// PLATFORM(PE-015): native Custom Tabs / Safari browser, not an app WebView.
/// No headers, shared app cookie store, script injection or message bridge.
final class NativeLinkedAccountBrowser implements AccountLinkBrowser {
  const NativeLinkedAccountBrowser();
  @override
  Future<AccountLinkBrowserSession> open(Uri url) async {
    if (!await ChromeSafariBrowser.isAvailable()) {
      throw StateError('Authorization browser unavailable');
    }
    final context = AppNavigator.current;
    final color = context == null || !context.mounted
        ? null
        : SkinTheme.of(context)
              .valuesFor(Theme.of(context).brightness)
              .surfaceContainerBase;
    final browser = _Browser();
    await browser.open(
      url: WebUri.uri(url),
      settings: ChromeSafariBrowserSettings(
        showTitle: true,
        toolbarBackgroundColor: color,
        preferredBarTintColor: color,
        noHistory: false,
      ),
    );
    final shown = await browser.shown.future.timeout(
      const Duration(seconds: 30),
      onTimeout: () => false,
    );
    if (!shown) {
      if (browser.isOpened()) await browser.close();
      throw const AccountLinkCancelled();
    }
    return _Session(browser);
  }
}

final class _Browser extends ChromeSafariBrowser {
  final ended = Completer<void>();
  final shown = Completer<bool>();
  @override
  void onOpened() {
    if (!shown.isCompleted) shown.complete(true);
  }

  @override
  void onClosed() {
    if (!shown.isCompleted) shown.complete(false);
    if (!ended.isCompleted) ended.complete();
  }
}

final class _Session implements AccountLinkBrowserSession {
  _Session(this.browser);
  final _Browser browser;
  bool closing = false;
  @override
  bool get isClosed => browser.ended.isCompleted;
  @override
  Future<void> get closed => browser.ended.future;
  @override
  Future<void> close() async {
    if (isClosed || closing) return;
    closing = true;
    try {
      if (browser.isOpened()) await browser.close();
    } finally {
      browser.onClosed();
    }
  }
}
