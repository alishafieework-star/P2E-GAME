import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../../shared/widgets/section_error.dart';

/// Existing provisional loading/error pattern (R-009), outside final source
/// success appearance. The screen supplies localized copy and retry behavior.
class AccountMenuStatusView extends StatelessWidget {
  const AccountMenuStatusView({
    super.key,
    required this.close,
    required this.message,
    required this.retryLabel,
    required this.onRetry,
    this.loading = false,
  });
  final Widget close;
  final String message, retryLabel;
  final VoidCallback? onRetry;
  final bool loading;
  @override
  Widget build(BuildContext context) => PageScaffold(
    elementId: 'account.menu.status',
    layout: PageScaffoldLayout.viewport,
    child: SafeArea(
      child: Column(
        children: [
          ButtonHitRegion(
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: SettingsAccountInstanceMetrics.topBarPaddingInline,
                vertical: SettingsAccountInstanceMetrics.topBarPaddingBlock,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: close,
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: loading
                  ? Semantics(
                      label: message,
                      liveRegion: true,
                      child: const CircularProgressIndicator(),
                    )
                  : SectionError(
                      elementId: 'account.menu.status',
                      message: message,
                      retryLabel: retryLabel,
                      onRetry: onRetry,
                    ),
            ),
          ),
        ],
      ),
    ),
  );
}
