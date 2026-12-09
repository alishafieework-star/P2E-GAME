import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/section_error.dart';

import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';

/// D-311/R-128: a provisional application-owned startup state composed only
/// from existing DS/shared pieces. It is not a new Figma screen or DS family.
class StartupSessionRecoverySurface extends StatelessWidget {
  const StartupSessionRecoverySurface({
    super.key,
    required this.failed,
    required this.onRetry,
  });
  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final reduced =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    final largeText = MediaQuery.textScalerOf(context).scale(1) > 1;
    final message = Text(
      s.sessionLogoutRecoveryError,
      textAlign: TextAlign.start,
      style: HomeText.creator.copyWith(
        color: HomeRoles.infoSupporting.resolve(context),
      ),
    );
    return UiIdentityScope(
      routeName: 'startup.logout-recovery',
      child: PageScaffold(
        elementId: 'startup.logout-recovery',
        layout: PageScaffoldLayout.viewport,
        child: Center(
          child: failed
              ? KeyedSubtree(
                  key: const ValueKey('startup.logout-recovery.failure'),
                  child: largeText
                      ? Padding(
                          padding: const EdgeInsetsDirectional.all(
                            CollectionTokens.sectionPadding,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: HomeTokens.infoActionGap,
                            children: [
                              message,
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: AppButton(
                                  elementId:
                                      'startup.logout-recovery.error.retry',
                                  label: s.accountDetailRetry,
                                  onPressed: onRetry,
                                  family: AppButtonFamily.hug,
                                  size: AppButtonSize.small,
                                  type: AppButtonType.tonal,
                                ),
                              ),
                            ],
                          ),
                        )
                      : SectionError(
                          elementId: 'startup.logout-recovery.error',
                          message: s.sessionLogoutRecoveryError,
                          retryLabel: s.accountDetailRetry,
                          onRetry: onRetry,
                        ),
                )
              : Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: CollectionTokens.sectionPadding,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: HomeTokens.infoActionGap,
                    children: [
                      Text(
                        s.sessionLogoutRecoveryLoading,
                        style: HomeText.creator.copyWith(
                          color: HomeRoles.infoSupporting.resolve(context),
                        ),
                      ),
                      // Indeterminate progress never invents a completion
                      // fraction. Reduced Motion freezes its existing ticker.
                      TickerMode(
                        enabled: !reduced,
                        child: const AppProgressBar(
                          elementId: 'startup.logout-recovery.pending',
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
