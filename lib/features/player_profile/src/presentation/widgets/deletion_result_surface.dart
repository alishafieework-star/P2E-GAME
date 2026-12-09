import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'settings_group.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;

class DeletionResultSurface extends StatelessWidget {
  const DeletionResultSurface({
    super.key,
    required this.title,
    required this.note,
    required this.backLabel,
    required this.onBack,
    required this.loadingLabel,
    this.error,
    this.retryLabel,
    this.onRetry,
    this.busy = false,
  });
  final String title, note, backLabel, loadingLabel;
  final String? error, retryLabel;
  final VoidCallback? onBack, onRetry;
  final bool busy;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: 'account.deletion.result.surface',
      componentId: 'account.deletion-result',
      sourceNode: '23168:229325',
      rawName: 'Settings · Delete account · Deleted',
      child: ColoredBox(
        color: roles.color('Surface/Bright'),
        child: SafeArea(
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
                        Padding(
                          padding: const EdgeInsetsDirectional.all(
                            _M.pageHeadingPaddingBlock,
                          ),
                          child: Column(
                            spacing: _M.deletionHeaderGap,
                            children: [
                              const AccountSourceArtwork(
                                SettingsAccountArtwork.deletionSuccess,
                              ),
                              Column(
                                children: [
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      minHeight:
                                          _M.deletionResultTitleMinimumHeight,
                                    ),
                                    child: Text(
                                      title,
                                      textAlign: TextAlign.center,
                                      style:
                                          SettingsProfileInstanceText.inviteSheetTitle(
                                            persian: persian,
                                          ).copyWith(
                                            color: roles.onSurfaceEmphasis,
                                          ),
                                    ),
                                  ),
                                  Text(
                                    note,
                                    textAlign: TextAlign.center,
                                    style:
                                        SettingsProfileInstanceText.passwordFloatingLabel(
                                          persian: persian,
                                        ).copyWith(color: roles.onSurfaceBase),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsetsDirectional.all(
                            _M.pageHeadingPaddingBlock,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: _M.bioGap,
                            children: [
                              if (error != null) SettingsGroupNote(error!),
                              if (retryLabel != null)
                                AppButton(
                                  elementId: 'account.deletion.result.retry',
                                  label: retryLabel!,
                                  onPressed: onRetry,
                                  loading: busy,
                                  loadingSemanticsLabel: loadingLabel,
                                ),
                              AppButton(
                                elementId: 'account.deletion.result.start',
                                label: backLabel,
                                family: AppButtonFamily.fill,
                                onPressed: onBack,
                                backgroundColor: onBack == null
                                    ? null
                                    : SettingsAccountInstanceColors.primary,
                                foregroundColor: onBack == null
                                    ? null
                                    : SettingsAccountInstanceColors.onPrimary,
                              ),
                            ],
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
      ),
    );
  }
}
