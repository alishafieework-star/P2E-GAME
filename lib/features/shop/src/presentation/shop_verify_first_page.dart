import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/formatting/numbers.dart';
import '../../../../shared/widgets/section_error.dart';
import '../../../../shared/widgets/settings_back_bar.dart';
import '../../../../shared/widgets/settings_page_heading.dart';
import '../../../../shared/widgets/settings_source_artwork.dart';
import '../../../../shared/widgets/settings_source_identity.dart';

typedef _Metrics = SettingsProfileInstanceMetrics;
typedef _Text = SettingsProfileInstanceText;
typedef _Colors = SettingsProfileInstanceColors;

/// Source 23168:218167. The host only presents this while the prize readback
/// requires verification and the shared identity destination is available.
class ShopVerifyFirstPage extends StatelessWidget {
  const ShopVerifyFirstPage({
    super.key,
    required this.hasUnread,
    required this.busy,
    required this.onBack,
    required this.onStart,
    this.error,
    this.onRetry,
  });

  final bool hasUnread, busy;
  final String? error;
  final VoidCallback? onBack, onStart, onRetry;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final message = error;
    return PageScaffold(
      elementId: 'shop.verify-first.page',
      layout: PageScaffoldLayout.viewport,
      appBar: ProfileBackBar(
        elementId: 'shop.verify-first.app-bar',
        sourceNode: '23168:218171',
        backArtwork: const AccountSourceArtwork(
          SettingsAccountArtwork.shopGateBack,
        ),
        backLabel: s.shellBack,
        notificationsLabel: s.accountDetailNotifications,
        hasUnread: hasUnread,
        onBack: onBack,
        onNotifications: null,
      ),
      child: SafeArea(
        top: false,
        child: Align(
          alignment: AlignmentDirectional.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: SizeClass.of(context) == SizeClass.compact
                  ? double.infinity
                  : AdaptiveTokens.contentMaxWidth,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProfilePageHeading(
                    elementId: 'shop.verify-first.heading',
                    kind: ProfilePageHeadingKind.shopVerifyFirst,
                    title: s.shopVerifyFirstTitle,
                    subtitle: s.shopVerifyFirstSubtitle,
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.all(
                      _Metrics.sectionPadding,
                    ),
                    child: Column(
                      spacing: _Metrics.shopGateListGap,
                      children: [
                        _VerificationStatus(label: s.shopVerifyFirstUnverified),
                        _VerificationStep(
                          number: 1,
                          source: '23168:218176',
                          title: s.shopVerifyFirstDocument,
                          detail: s.shopVerifyFirstDocumentDetail,
                          current: true,
                        ),
                        _VerificationStep(
                          number: 2,
                          source: '23168:218177',
                          title: s.shopVerifyFirstPhoto,
                          detail: s.shopVerifyFirstPhotoDetail,
                        ),
                        _VerificationStep(
                          number: 3,
                          source: '23168:218178',
                          title: s.shopVerifyFirstFace,
                          detail: s.shopVerifyFirstFaceDetail,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: _Metrics.shopGateCtaGap),
                  Padding(
                    padding: const EdgeInsetsDirectional.all(
                      _Metrics.sectionPadding,
                    ),
                    child: message != null
                        ? SectionError(
                            elementId: 'shop.verify-first.error',
                            message: message,
                            retryLabel: s.shopRetry,
                            onRetry: onRetry,
                          )
                        : busy
                        ? AppButton(
                            elementId: 'shop.verify-first.loading',
                            family: AppButtonFamily.fill,
                            label: s.accountIdentityStart,
                            onPressed: null,
                            loading: true,
                            loadingSemanticsLabel: s.shopLoading,
                          )
                        : _VerificationAction(
                            label: s.accountIdentityStart,
                            onPressed: onStart,
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VerificationStatus extends StatelessWidget {
  const _VerificationStatus({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => accountInstanceIdentity(
    context,
    elementId: 'shop.verify-first.status',
    componentId: 'shop.verify-first.status',
    sourceNode: '23168:218175',
    rawName: 'Verify Status',
    child: DecoratedBox(
      key: const ValueKey('shop.verify-first.status'),
      decoration: BoxDecoration(
        color: _Colors.shopGateWarningContainer,
        borderRadius: BorderRadiusDirectional.circular(
          _Metrics.shopGateStatusRadius,
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: _Metrics.shopGateStatusInline,
          vertical: _Metrics.shopGateStatusBlock,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: _Metrics.shopGateStatusGap,
          children: [
            const AccountSourceArtwork(SettingsAccountArtwork.shopGateWarning),
            Flexible(
              child: Text(
                label,
                style: _Text.shopGateStatus(
                  persian: Directionality.of(context) == TextDirection.rtl,
                ).copyWith(color: _Colors.shopGateWarning),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _VerificationStep extends StatelessWidget {
  const _VerificationStep({
    required this.number,
    required this.source,
    required this.title,
    required this.detail,
    this.current = false,
  });
  final int number;
  final String source, title, detail;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: 'shop.verify-first.step-$number',
      componentId: 'shop.verify-first.step',
      sourceNode: source,
      rawName: 'Help Step',
      variants: {'state': current ? 'Current' : 'Upcoming'},
      child: Row(
        key: ValueKey('shop.verify-first.step.$number'),
        spacing: _Metrics.shopGateStepGap,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: current
                  ? SettingsAccountInstanceColors.primaryContainer
                  : roles.surfaceContainerHigh,
              borderRadius: BorderRadiusDirectional.circular(
                _Metrics.shopGateStepRadius,
              ),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: _Metrics.shopGateStepSize,
                minHeight: _Metrics.shopGateStepSize,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  formatCount(
                    number,
                    languageCode: Localizations.localeOf(context).languageCode,
                  ),
                  style: _Text.shopGateNumber(persian: persian).copyWith(
                    color: current
                        ? SettingsAccountInstanceColors.primary
                        : roles.onSurfaceBase,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: _Metrics.shopGateCopyGap,
              children: [
                Text(
                  title,
                  style: _Text.shopGateTitle(persian: persian).copyWith(
                    color: current
                        ? roles.onSurfaceEmphasis
                        : roles.onSurfaceBase,
                  ),
                ),
                Text(
                  detail,
                  style: _Text.shopGateDetail(persian: persian)
                      .copyWith(color: roles.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VerificationAction extends StatelessWidget {
  const _VerificationAction({required this.label, this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    const radius = BorderRadiusDirectional.all(
      Radius.circular(_Metrics.shopGateCtaRadius),
    );
    return accountInstanceIdentity(
      context,
      elementId: 'shop.verify-first.start',
      componentId: 'shop.verify-first.start',
      sourceNode: '23168:218180',
      sourcePath: 'I23168:218180;19856:37750',
      rawName: 'Medium Fill Button',
      child: PressAction(
        key: const ValueKey('shop.verify-first.start'),
        onPressed: onPressed,
        style: const ButtonStyle(
          padding: WidgetStatePropertyAll(EdgeInsetsDirectional.zero),
          minimumSize: WidgetStatePropertyAll(Size.zero),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: radius),
          ),
        ),
        child: Ink(
          decoration: BoxDecoration(
            gradient: onPressed == null
                ? null
                : SettingsProfileInstanceGradients.shopGateBrand,
            color: onPressed == null ? roles.surfaceContainerHigh : null,
            borderRadius: radius,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: _Metrics.shopGateCtaHeight,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: _Metrics.sectionPadding,
              ),
              child: Center(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style:
                      _Text.shopGateCta(
                        persian:
                            Directionality.of(context) == TextDirection.rtl,
                      ).copyWith(
                        color: onPressed == null
                            ? roles.onSurfaceMuted
                            : roles.color('Alpha/White'),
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
