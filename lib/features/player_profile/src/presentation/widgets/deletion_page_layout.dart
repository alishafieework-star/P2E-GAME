import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/widgets/page_back_app_bar.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

/// Same source page/chrome and keyboard-resized viewport for contact/code steps.
class DeletionPageLayout extends StatelessWidget {
  const DeletionPageLayout({
    super.key,
    required this.elementId,
    required this.backLabel,
    required this.notificationsLabel,
    required this.hasUnread,
    required this.onBack,
    required this.top,
    required this.footer,
    this.showNotifications = true,
  });
  final String elementId, backLabel, notificationsLabel;
  final bool hasUnread;
  final VoidCallback? onBack;
  final Widget top, footer;
  final bool showNotifications;
  @override
  Widget build(BuildContext context) => PageScaffold(
    elementId: '$elementId.page',
    layout: PageScaffoldLayout.viewport,
    appBar: showNotifications
        ? PageBackAppBar.notifications(
            elementId: '$elementId.app-bar',
            backLabel: backLabel,
            notificationsLabel: notificationsLabel,
            onBack: onBack,
            hasUnread: hasUnread,
          )
        : PageBackAppBar(
            elementId: '$elementId.app-bar',
            configuration: BackAppBar.backOnly(
              back: AppBarAction(label: backLabel, onPressed: onBack),
            ),
          ),
    child: SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, bounds) => Align(
          alignment: AlignmentDirectional.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AdaptiveTokens.contentMaxWidth,
            ),
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: bounds.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    top,
                    Padding(
                      padding: const EdgeInsetsDirectional.all(
                        SettingsProfileInstanceMetrics.pageHeadingPaddingBlock,
                      ),
                      child: footer,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
