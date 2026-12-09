import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';

import 'account_menu_avatar.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'identity_entry_surfaces.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _Metrics = SettingsProfileInstanceMetrics;
typedef _Text = SettingsProfileInstanceText;
typedef _Art = SettingsAccountArtwork;

/// Each row is supplied by the result owner. The visual role only selects art.
enum IdentityResultRowVisual {
  documentReceived,
  faceMatched,
  comparing,
  orderCard,
  claimPrize,
  savedAddresses,
  documentsAndSelfie,
  manualReview,
  notification,
  frontClear,
  backRetake,
  facePassed;

  SettingsAccountArtwork get artwork => switch (this) {
    documentReceived => _Art.kycResultCheckingRowFirst,
    faceMatched => _Art.kycResultCheckingRowSecond,
    comparing => _Art.kycResultCheckingRowThird,
    orderCard => _Art.kycResultVerifiedRowFirst,
    claimPrize => _Art.kycResultVerifiedRowSecond,
    savedAddresses => _Art.kycResultVerifiedRowThird,
    documentsAndSelfie => _Art.kycResultReviewRowFirst,
    manualReview => _Art.kycResultReviewRowSecond,
    notification => _Art.kycResultReviewRowThird,
    frontClear => _Art.kycResultRejectedRowFirst,
    backRetake => _Art.kycResultRejectedRowSecond,
    facePassed => _Art.kycResultRejectedRowThird,
  };
}

class IdentityResultHero extends StatelessWidget {
  const IdentityResultHero({
    super.key,
    required this.stage,
    required this.initial,
    required this.title,
    required this.note,
    this.image,
  });

  final IdentityEntryStage stage;
  final String initial, title, note;
  final ImageProvider<Object>? image;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final (art, paint) = switch (stage) {
      IdentityEntryStage.checking || IdentityEntryStage.inReview => (
        _Art.kycResultCheckingBadge,
        SettingsAccountInstanceColors.primary,
      ),
      IdentityEntryStage.verified => (
        _Art.kycResultVerifiedBadge,
        SettingsProfileInstanceColors.kycSuccess,
      ),
      IdentityEntryStage.rejected => (
        _Art.kycResultRejectedBadge,
        roles.rose500,
      ),
      _ => throw ArgumentError.value(stage, 'stage', 'Not a result stage'),
    };
    return accountInstanceIdentity(
      context,
      elementId: 'account.identity.${stage.id}.heading',
      componentId: 'account.identity-result-heading',
      sourceNode: stage.titleSource,
      rawName: 'Title Container',
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          _Metrics.pageHeadingPaddingInline,
          _Metrics.kycResultHeroTop,
          _Metrics.pageHeadingPaddingInline,
          _Metrics.pageHeadingPaddingInline,
        ),
        child: Column(
          spacing: _Metrics.pageHeadingPaddingInline,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AccountMenuAvatar(
                  elementId: 'account.identity.${stage.id}.avatar',
                  usage: AccountMenuAvatarUsage.identityResult,
                  initial: initial,
                  image: image,
                ),
                PositionedDirectional(
                  end: 0,
                  bottom: 0,
                  child: Container(
                    key: const ValueKey('identity.result.badge'),
                    width: _Metrics.kycResultBadgeSize,
                    height: _Metrics.kycResultBadgeSize,
                    alignment: AlignmentDirectional.center,
                    decoration: BoxDecoration(
                      color: paint,
                      borderRadius: BorderRadiusDirectional.circular(
                        _Metrics.kycResultBadgeRadius,
                      ),
                      border: Border.all(
                        color: roles.surfaceBase,
                        width: _Metrics.kycResultBadgeStroke,
                        strokeAlign: BorderSide.strokeAlignCenter,
                      ),
                    ),
                    child: AccountSourceArtwork(art),
                  ),
                ),
              ],
            ),
            Column(
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: _Text.kycResultTitle(persian: persian)
                      .copyWith(color: roles.onSurfaceEmphasis),
                ),
                Text(
                  note,
                  textAlign: TextAlign.center,
                  style: _Text.pageSubtitle(persian: persian)
                      .copyWith(color: roles.onSurfaceBase),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
