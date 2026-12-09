import 'dart:typed_data';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'identity_entry_surfaces.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;

/// Source227092 is the same Front master180738 as227007, scaled uniformly.
/// Preserve that original illustration; never substitute it for camera media.
class IdentityFrontTipsHero extends StatelessWidget {
  const IdentityFrontTipsHero({super.key});
  @override
  Widget build(BuildContext context) => accountInstanceIdentity(
    context,
    elementId: 'account.identity.front-tips.hero',
    componentId: 'account.identity-capture-hero',
    sourceNode: '23168:227091',
    rawName: 'Hero',
    child: SizedBox(
      height: _M.kycFrontHeroHeight,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: _M.kycHeroWidth,
          height: _M.kycFrontHeroHeight,
          child: const Stack(
            children: [
              PositionedDirectional(
                start: _M.kycFrontCardPaintX,
                top: _M.kycFrontCardPaintY,
                width: _M.kycFrontCardPaintWidth,
                height: _M.kycFrontCardPaintHeight,
                child: FittedBox(
                  child: AccountSourceArtwork(
                    SettingsAccountArtwork.kycIntroCard,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class IdentitySelfieTipsHero extends StatelessWidget {
  const IdentitySelfieTipsHero({super.key});
  @override
  Widget build(BuildContext context) => accountInstanceIdentity(
    context,
    elementId: 'account.identity.selfie-tips.hero',
    componentId: 'account.identity-capture-hero',
    sourceNode: '23168:227189',
    rawName: 'Hero',
    child: const SizedBox(
      height: _M.kycSelfieHeroHeight,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: AccountSourceArtwork(SettingsAccountArtwork.kycSelfieGuide),
      ),
    ),
  );
}

/// Actual ephemeral capture/selection. The illustration shown by Figma is
/// demonstration media and is deliberately not a runtime fallback here.
class IdentityCapturedPhoto extends StatefulWidget {
  const IdentityCapturedPhoto({
    super.key,
    required this.jpeg,
    required this.label,
  });
  final Uint8List jpeg;
  final String label;
  @override
  State<IdentityCapturedPhoto> createState() => _IdentityCapturedPhotoState();
}

class _IdentityCapturedPhotoState extends State<IdentityCapturedPhoto> {
  late MemoryImage _image = MemoryImage(widget.jpeg);
  @override
  void didUpdateWidget(IdentityCapturedPhoto oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.jpeg, widget.jpeg)) {
      unawaited(_image.evict());
      _image = MemoryImage(widget.jpeg);
    }
  }

  @override
  void dispose() {
    // Identity media has no account-menu/global image-cache lifetime. Evict
    // precisely this provider, including its pending decode/live-cache entry.
    unawaited(_image.evict());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => accountInstanceIdentity(
    context,
    elementId: 'account.identity.front-review.photo',
    componentId: 'account.identity-captured-photo',
    sourceNode: '23168:227139',
    rawName: 'Photo',
    child: Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        _M.sectionPadding,
        _M.bioLabelPadding,
        _M.sectionPadding,
        0,
      ),
      child: SizedBox(
        height: _M.kycPhotoPreviewHeight,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(top: _M.kycPhotoImageTop),
          child: Align(
            alignment: AlignmentDirectional.topCenter,
            child: Image(
              image: _image,
              width: _M.kycPhotoImageWidth,
              height: _M.kycPhotoImageHeight,
              fit: BoxFit.contain,
              semanticLabel: widget.label,
            ),
          ),
        ),
      ),
    ),
  );
}

class IdentityActionFooter extends StatelessWidget {
  const IdentityActionFooter({
    super.key,
    required this.stage,
    required this.primaryLabel,
    required this.loadingLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.busy = false,
  });
  final IdentityEntryStage stage;
  final String primaryLabel, loadingLabel;
  final String? secondaryLabel;
  final VoidCallback? onPrimary, onSecondary;
  final bool busy;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _M.bioLabelPadding,
      children: [
        AppButton(
          elementId: 'account.identity.${stage.id}.primary',
          family: AppButtonFamily.fill,
          label: primaryLabel,
          loading: busy,
          loadingSemanticsLabel: loadingLabel,
          onPressed: busy ? null : onPrimary,
          backgroundColor: busy || onPrimary == null
              ? null
              : SettingsAccountInstanceColors.primary,
          foregroundColor: busy || onPrimary == null
              ? null
              : SettingsAccountInstanceColors.onPrimary,
        ),
        if (secondaryLabel case final label?)
          AppButton(
            elementId: 'account.identity.${stage.id}.secondary',
            family: AppButtonFamily.fill,
            type: AppButtonType.text,
            label: label,
            onPressed: busy ? null : onSecondary,
            foregroundColor: busy || onSecondary == null
                ? null
                : roles.onSurfaceEmphasis,
          ),
      ],
    );
  }
}
