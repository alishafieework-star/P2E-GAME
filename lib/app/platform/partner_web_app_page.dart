import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_motion.g.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../l10n/generated/app_localizations.dart';
import '../router/auth_transition.dart';
import 'app_navigator.dart';

/// A partner document has its own scrolling/forms and no game score bridge.
class PartnerWebAppPage extends StatefulWidget {
  const PartnerWebAppPage({super.key, required this.url});
  final Uri url;
  static Future<void> open(BuildContext context, Uri url) {
    late final PageRouteBuilder<void> route;
    final reduced = MediaQuery.disableAnimationsOf(context);
    route = PageRouteBuilder<void>(
      transitionDuration: reduced ? Duration.zero : MissionMotion.pageSlide,
      reverseTransitionDuration: reduced
          ? Duration.zero
          : MissionMotion.pageSlide,
      pageBuilder: (_, _, _) => UiIdentityScope(
        routeName: 'mission.partner-app',
        child: PartnerWebAppPage(url: url),
      ),
      transitionsBuilder: (context, animation, secondary, child) => reduced
          ? child
          : sharedAuthPageTransitions.buildTransitions(
              route,
              context,
              animation,
              secondary,
              child,
            ),
    );
    return AppNavigator.root!.currentState!.push(route);
  }

  @override
  State<PartnerWebAppPage> createState() => _PartnerWebAppPageState();
}

class _PartnerWebAppPageState extends State<PartnerWebAppPage> {
  InAppWebViewController? _controller;
  bool _loading = true;
  bool _error = false;
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return Material(
      color: roles.color('Surface/Base'),
      child: SafeArea(
        child: Column(
          children: [
            AppBarContent(
              elementId: 'missions.partner.app-bar',
              configuration: BackAppBar(
                back: AppBarAction(
                  label: strings.shellBack,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                help: AppBarAction(label: strings.missionHelp, onPressed: null),
              ),
            ),
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  InAppWebView(
                    initialUrlRequest: URLRequest(url: WebUri.uri(widget.url)),
                    initialSettings: InAppWebViewSettings(
                      javaScriptEnabled: true,
                      domStorageEnabled: true,
                      useShouldOverrideUrlLoading: true,
                      javaScriptCanOpenWindowsAutomatically: false,
                    ),
                    shouldOverrideUrlLoading: (_, action) async {
                      final scheme = action.request.url?.scheme;
                      return scheme == 'https' ||
                              scheme == 'http' ||
                              scheme == 'about'
                          ? NavigationActionPolicy.ALLOW
                          : NavigationActionPolicy.CANCEL;
                    },
                    onWebViewCreated: (controller) => _controller = controller,
                    onLoadStart: (_, _) {
                      if (mounted) {
                        setState(() {
                          _loading = true;
                          _error = false;
                        });
                      }
                    },
                    onLoadStop: (_, _) {
                      if (mounted) setState(() => _loading = false);
                    },
                    onReceivedError: (_, request, _) {
                      if (mounted && (request.isForMainFrame ?? false)) {
                        setState(() {
                          _loading = false;
                          _error = true;
                        });
                      }
                    },
                    onReceivedHttpError: (_, request, _) {
                      if (mounted && (request.isForMainFrame ?? false)) {
                        setState(() {
                          _loading = false;
                          _error = true;
                        });
                      }
                    },
                  ),
                  IgnorePointer(
                    ignoring: !_loading,
                    child: AnimatedOpacity(
                      opacity: _loading ? 1 : 0,
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : MissionMotion.gamesTabCrossfade,
                      child: ColoredBox(
                        color: roles.color('Surface/Base'),
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                    ),
                  ),
                  if (_error)
                    ColoredBox(
                      color: roles.color('Surface/Base'),
                      child: Center(
                        child: AppButton(
                          elementId: 'missions.partner.retry',
                          label: strings.shopRetry,
                          onPressed: () {
                            setState(() {
                              _error = false;
                              _loading = true;
                            });
                            _controller?.reload();
                          },
                        ),
                      ),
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
