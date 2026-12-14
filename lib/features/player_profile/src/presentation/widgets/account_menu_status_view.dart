import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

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
    this.logoutLabel,
    this.onLogout,
  });
  final Widget close;
  final String message, retryLabel;
  final VoidCallback? onRetry;
  final bool loading;

  /// Sign out must stay reachable when the account data cannot be loaded.
  final String? logoutLabel;
  final VoidCallback? onLogout;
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
                  : SingleChildScrollView(
                      padding: const EdgeInsetsDirectional.all(
                        SettingsProfileInstanceMetrics.sectionPadding,
                      ),
                      // D-488: message and actions sit in one card.
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: SkinTheme.of(context)
                              .valuesFor(Theme.of(context).brightness)
                              .surfaceContainerBase,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(
                              SettingsProfileInstanceMetrics.preferenceRadius,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.all(
                            SettingsProfileInstanceMetrics.sectionPadding,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            spacing:
                                SettingsProfileInstanceMetrics.sectionPadding,
                            children: [
                              Semantics(
                                liveRegion: true,
                                child: Text(
                                  message,
                                  textAlign: TextAlign.center,
                                  style:
                                      SettingsProfileInstanceText.inviteNote(
                                        persian:
                                            Directionality.of(context) ==
                                            TextDirection.rtl,
                                      ).copyWith(
                                        color: SkinTheme.of(context)
                                            .valuesFor(
                                              Theme.of(context).brightness,
                                            )
                                            .onSurfaceBase,
                                      ),
                                ),
                              ),
                              Center(
                                child: AppButton(
                                  elementId: 'account.menu.status.retry',
                                  label: retryLabel,
                                  onPressed: onRetry,
                                  family: AppButtonFamily.hug,
                                  type: AppButtonType.filled,
                                  // The box is Surface Container/Base, so the
                                  // button takes the next surface up.
                                  tone: AppButtonTone.quiet,
                                ),
                              ),
                              if (onLogout != null && logoutLabel != null)
                                Center(
                                  child: AppButton(
                                    elementId: 'account.menu.status.logout',
                                    label: logoutLabel!,
                                    onPressed: onLogout,
                                    family: AppButtonFamily.hug,
                                    type: AppButtonType.text,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    ),
  );
}
