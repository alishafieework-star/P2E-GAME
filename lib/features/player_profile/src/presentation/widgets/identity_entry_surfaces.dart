import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'account_instance_identity.dart';
import 'account_source_artwork.dart';
import 'profile_back_bar.dart';
import 'settings_group.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _T = SettingsProfileInstanceText;

enum IdentityDocumentVisual { nationalCard, birthCertificate, drivingLicence }

enum IdentityEntryStage {
  intro,
  document,
  frontTips,
  frontReview,
  selfieTips,
  name,
  details,
  checking,
  verified,
  inReview,
  rejected;

  String get id => switch (this) {
    intro => 'intro',
    document => 'document',
    frontTips => 'front-tips',
    frontReview => 'front-review',
    selfieTips => 'selfie-tips',
    name => 'name',
    details => 'details',
    checking => 'checking',
    verified => 'verified',
    inReview => 'in-review',
    rejected => 'rejected',
  };
  String get barSource => switch (this) {
    intro => '23168:227004',
    document => '23168:227057',
    frontTips => '23168:227087',
    frontReview => '23168:227135',
    selfieTips => '23168:227185',
    name => '23168:227246',
    details => '23168:227263',
    checking => '23168:227479',
    verified => '23168:227528',
    inReview => '23168:227579',
    rejected => '23168:227628',
  };
  String get titleSource => switch (this) {
    intro => '23168:227012',
    document => '23168:227061',
    frontTips => '23168:227093',
    frontReview => '23168:227142',
    selfieTips => '23168:227205',
    name => '23168:227250',
    details => '23168:227267',
    checking => '23168:227488',
    verified => '23168:227537',
    inReview => '23168:227588',
    rejected => '23168:227637',
  };
  String get checklistSource => switch (this) {
    intro => '23168:227017',
    frontTips => '23168:227098',
    frontReview => '23168:227147',
    selfieTips => '23168:227210',
    checking => '23168:227494',
    verified => '23168:227543',
    inReview => '23168:227594',
    rejected => '23168:227643',
    document || name || details => throw StateError(
      'Document choices have no instruction checklist',
    ),
  };
  double get wizardHeight => switch (this) {
    intro || checking || verified || inReview || rejected => 0,
    selfieTips => _M.kycSelfieStepHeaderHeight,
    _ => _M.kycStepHeaderHeight,
  };
  SettingsAccountArtwork? get wizard => switch (this) {
    intro || checking || verified || inReview || rejected => null,
    document => SettingsAccountArtwork.kycDocumentSteps,
    frontTips || frontReview => SettingsAccountArtwork.kycFrontSteps,
    selfieTips => SettingsAccountArtwork.kycSelfieSteps,
    name || details => SettingsAccountArtwork.kycFormWizard,
  };
}

typedef IdentityDocumentChoiceData = ({
  IdentityDocumentVisual kind,
  String label,
  String detail,
  bool recommended,
});

String _documentIdentity(IdentityDocumentVisual kind) => switch (kind) {
  IdentityDocumentVisual.nationalCard => 'national-card',
  IdentityDocumentVisual.birthCertificate => 'birth-certificate',
  IdentityDocumentVisual.drivingLicence => 'driving-licence',
};

class IdentityEntryLayout extends StatelessWidget {
  const IdentityEntryLayout({
    super.key,
    required this.stage,
    required this.backLabel,
    required this.notificationsLabel,
    required this.hasUnread,
    required this.onBack,
    required this.body,
    required this.footer,
  });
  final IdentityEntryStage stage;
  final bool hasUnread;
  final String backLabel, notificationsLabel;
  final VoidCallback? onBack;
  final Widget body, footer;
  @override
  Widget build(BuildContext context) => PageScaffold(
    elementId: 'account.identity.${stage.id}.page',
    layout: PageScaffoldLayout.viewport,
    appBar: PreferredSize(
      preferredSize: Size.fromHeight(_M.backBarHeight + stage.wizardHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ProfileBackBar(
            elementId: 'account.identity.${stage.id}.app-bar',
            sourceNode: stage.barSource,
            backLabel: backLabel,
            notificationsLabel: notificationsLabel,
            hasUnread: hasUnread,
            onBack: onBack,
            onNotifications: null,
          ),
          if (stage.wizard case final artwork?)
            SizedBox(
              width: double.infinity,
              height: stage.wizardHeight,
              child: FittedBox(
                fit: BoxFit.fitWidth,
                alignment: AlignmentDirectional.topCenter,
                child: AccountSourceArtwork(artwork),
              ),
            ),
        ],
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
                    body,
                    Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: _M.kycFooterInline,
                        vertical: _M.kycFooterBlock,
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

class IdentityIntroHero extends StatefulWidget {
  const IdentityIntroHero({super.key});

  @override
  State<IdentityIntroHero> createState() => _IdentityIntroHeroState();
}

class _IdentityIntroHeroState extends State<IdentityIntroHero>
    with SingleTickerProviderStateMixin {
  late final _entrance = AnimationController(
    vsync: this,
    duration: AccountMenuTokens.pagePush,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context)) {
      _entrance.value = 1;
    } else if (_entrance.isDismissed) {
      _entrance.forward();
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  Widget _reveal({
    required String part,
    required Interval interval,
    required double rise,
    required Widget child,
  }) => AnimatedBuilder(
    animation: _entrance,
    child: child,
    builder: (context, child) {
      final progress = interval.transform(_entrance.value);
      return Opacity(
        key: ValueKey('account.identity.intro.$part.opacity'),
        opacity: progress,
        child: Transform.translate(
          offset: Offset(0, (1 - progress) * rise),
          child: child,
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return accountInstanceIdentity(
      context,
      elementId: 'account.identity.intro.hero',
      componentId: 'account.identity-intro-hero',
      sourceNode: '23168:227006',
      rawName: 'Hero',
      child: SizedBox(
        height: _M.kycHeroHeight,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: _M.kycHeroWidth,
            height: _M.kycHeroHeight,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                PositionedDirectional(
                  start: _M.kycHeroCardX,
                  top: _M.kycHeroCardY,
                  child: _reveal(
                    part: 'card',
                    interval: const Interval(
                      0,
                      SettingsIdentityIntroMotion.cardEnd,
                      curve: AccountMenuTokens.enterCurve,
                    ),
                    rise: SettingsIdentityIntroMotion.cardRise,
                    child: const AccountSourceArtwork(
                      SettingsAccountArtwork.kycIntroCard,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: _reveal(
                    part: 'badges',
                    interval: const Interval(
                      SettingsIdentityIntroMotion.badgesStart,
                      1,
                      curve: AccountMenuTokens.enterCurve,
                    ),
                    rise: SettingsIdentityIntroMotion.badgeRise,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        PositionedDirectional(
                          start: _M.kycHeroFaceX,
                          top: _M.kycHeroFaceY,
                          child: Container(
                            width: _M.kycHeroFaceSize,
                            height: _M.kycHeroFaceSize,
                            alignment: AlignmentDirectional.center,
                            decoration: BoxDecoration(
                              color: roles.color('Surface Container/Highest'),
                              border: Border.all(
                                color: roles.color('Surface/Base'),
                                width: _M.kycHeroFaceStroke,
                                strokeAlign: BorderSide.strokeAlignOutside,
                              ),
                              borderRadius: BorderRadiusDirectional.circular(
                                _M.kycHeroFaceRadius,
                              ),
                            ),
                            child: const AccountSourceArtwork(
                              SettingsAccountArtwork.kycIntroFace,
                            ),
                          ),
                        ),
                        PositionedDirectional(
                          start: _M.kycHeroCheckX,
                          top: _M.kycHeroCheckY,
                          child: Container(
                            width: _M.kycHeroCheckSize,
                            height: _M.kycHeroCheckSize,
                            alignment: AlignmentDirectional.center,
                            decoration: BoxDecoration(
                              color: SettingsProfileInstanceColors.kycSuccess,
                              borderRadius: BorderRadiusDirectional.circular(
                                _M.kycHeroCheckRadius,
                              ),
                            ),
                            child: const AccountSourceArtwork(
                              SettingsAccountArtwork.kycIntroCheck,
                            ),
                          ),
                        ),
                      ],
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
}

class IdentityIntroTitle extends StatelessWidget {
  const IdentityIntroTitle({
    super.key,
    required this.title,
    required this.note,
    this.stage = IdentityEntryStage.intro,
  });
  final String title, note;
  final IdentityEntryStage stage;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: 'account.identity.${stage.id}.heading',
      componentId: 'account.identity-intro-title',
      sourceNode: stage.titleSource,
      rawName: 'Title Container',
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: _M.pageHeadingPaddingInline,
          vertical: _M.bioLabelPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _M.bioLabelPadding,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: _T
                  .pageTitle(persian: persian)
                  .copyWith(color: roles.onSurfaceEmphasis),
            ),
            Text(
              note,
              textAlign: TextAlign.center,
              style: _T
                  .pageSubtitle(persian: persian)
                  .copyWith(color: roles.onSurfaceBase),
            ),
          ],
        ),
      ),
    );
  }
}

class IdentityChecklist extends StatelessWidget {
  const IdentityChecklist({
    super.key,
    this.title,
    required this.document,
    required this.light,
    required this.face,
    this.stage = IdentityEntryStage.intro,
  });
  final String? title;
  final String document, light, face;
  final IdentityEntryStage stage;
  @override
  Widget build(BuildContext context) {
    final icons = switch (stage) {
      IdentityEntryStage.intro => [
        SettingsAccountArtwork.kycRequiredDocument,
        SettingsAccountArtwork.kycSun,
        SettingsAccountArtwork.kycRequiredFace,
      ],
      IdentityEntryStage.frontTips => [
        SettingsAccountArtwork.kycTipsDocument,
        SettingsAccountArtwork.kycSun,
        SettingsAccountArtwork.kycTipsCorners,
      ],
      IdentityEntryStage.frontReview => List.filled(
        3,
        SettingsAccountArtwork.kycPhotoCheck,
      ),
      IdentityEntryStage.selfieTips => [
        SettingsAccountArtwork.kycSun,
        SettingsAccountArtwork.kycRequiredFace,
        SettingsAccountArtwork.kycSelfieClock,
      ],
      IdentityEntryStage.document ||
      IdentityEntryStage.name ||
      IdentityEntryStage.details ||
      IdentityEntryStage.checking ||
      IdentityEntryStage.verified ||
      IdentityEntryStage.inReview ||
      IdentityEntryStage.rejected => throw StateError(
        'This stage supplies its own checklist rows',
      ),
    };
    return IdentityChecklistContent(
      stage: stage,
      title: title,
      rows: [(document, icons[0]), (light, icons[1]), (face, icons[2])],
    );
  }
}

class IdentityChecklistContent extends StatelessWidget {
  const IdentityChecklistContent({
    super.key,
    required this.stage,
    required this.rows,
    this.title,
  });
  final IdentityEntryStage stage;
  final List<(String, SettingsAccountArtwork)> rows;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: 'account.identity.${stage.id}.checklist',
      componentId: 'account.identity-checklist',
      sourceNode: stage.checklistSource,
      rawName: 'Checklist',
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          _M.pageHeadingPaddingInline,
          _M.sectionPadding,
          _M.pageHeadingPaddingInline,
          _M.bioLabelPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _M.bioGap,
          children: [
            if (title case final label?)
              Text(
                label,
                style: _T
                    .bioLabel(persian: persian)
                    .copyWith(color: roles.onSurfaceVariant),
              ),
            ClipRRect(
              borderRadius: BorderRadiusDirectional.circular(
                _M.inviteGroupRadius,
              ),
              child: ColoredBox(
                color: roles.surfaceContainerBase,
                child: Column(
                  children: [
                    for (final (index, row) in rows.indexed) ...[
                      if (index > 0)
                        Divider(
                          height: SettingsAccountInstanceMetrics.dividerExtent,
                          thickness:
                              SettingsAccountInstanceMetrics.dividerExtent,
                          color: roles.color('Outline/Variant'),
                        ),
                      Padding(
                        padding: const EdgeInsetsDirectional.all(
                          _M.sectionPadding,
                        ),
                        child: Row(
                          spacing: _M.kycIntroItemGap,
                          children: [
                            AccountSourceArtwork(row.$2),
                            Expanded(
                              child: Text(
                                row.$1,
                                style: _T
                                    .kycBodyMedium(persian: persian)
                                    .copyWith(color: roles.onSurfaceBase),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class IdentityTrustNote extends StatelessWidget {
  const IdentityTrustNote(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: _M.pageHeadingPaddingInline,
      vertical: _M.bioLabelPadding,
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: _M.kycTrustGap,
      children: [
        const AccountSourceArtwork(SettingsAccountArtwork.kycLock),
        Flexible(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: _T
                .kycBodySmall(
                  persian: Directionality.of(context) == TextDirection.rtl,
                )
                .copyWith(
                  color: SkinTheme.of(context)
                      .valuesFor(Theme.of(context).brightness)
                      .onSurfaceVariant,
                ),
          ),
        ),
      ],
    ),
  );
}

class IdentityDocumentChoices extends StatelessWidget {
  const IdentityDocumentChoices({
    super.key,
    required this.documents,
    required this.countryName,
    required this.document,
    required this.countryLabel,
    required this.recommended,
    required this.onCountry,
    required this.onDocument,
  });
  final List<IdentityDocumentChoiceData> documents;
  final String countryName, countryLabel, recommended;
  final IdentityDocumentVisual document;
  final VoidCallback? onCountry;
  final ValueChanged<IdentityDocumentVisual>? onDocument;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        _M.sectionPadding,
        _M.bioLabelPadding,
        _M.sectionPadding,
        _M.sectionPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _M.bioGap,
        children: [
          _IdentityChoice(
            elementId: 'country',
            sourceNode: '23168:227063',
            onPressed: onCountry,
            child: Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: _M.sectionPadding,
                vertical: _M.kycCountryPaddingBlock,
              ),
              decoration: BoxDecoration(
                color: roles.color('Surface Container/High'),
                borderRadius: BorderRadiusDirectional.circular(
                  _M.kycDocumentRadius,
                ),
              ),
              child: Row(
                spacing: _M.bioGap,
                children: [
                  const AccountSourceArtwork(
                    SettingsAccountArtwork.kycCountryMap,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: _M.kycDocumentTextGap,
                      children: [
                        Text(
                          countryLabel,
                          style: _T
                              .kycBodySmall(persian: persian)
                              .copyWith(color: roles.onSurfaceVariant),
                        ),
                        Text(
                          countryName,
                          style: _T
                              .gameTitle(persian: persian)
                              .copyWith(color: roles.onSurfaceEmphasis),
                        ),
                      ],
                    ),
                  ),
                  AssetAppIcon(
                    AppIconId.chevronRight,
                    style: AppIconStyle.outline,
                    size: _M.summaryChevron,
                    color: roles.onSurfaceVariant,
                    decorative: true,
                  ),
                ],
              ),
            ),
          ),
          for (final option in documents)
            _IdentityChoice(
              elementId: _documentIdentity(option.kind),
              sourceNode: switch (option.kind) {
                IdentityDocumentVisual.nationalCard => '23168:227071',
                IdentityDocumentVisual.birthCertificate => '23168:227072',
                IdentityDocumentVisual.drivingLicence => '23168:227073',
              },
              selected: document == option.kind,
              onPressed: onDocument == null
                  ? null
                  : () => onDocument!(option.kind),
              child: Container(
                padding: const EdgeInsetsDirectional.all(_M.sectionPadding),
                decoration: BoxDecoration(
                  color: roles.color('Surface Container/High'),
                  border: document == option.kind
                      ? Border.all(
                          color: SettingsAccountInstanceColors.primary,
                          width: _M.kycDocumentStroke,
                        )
                      : null,
                  borderRadius: BorderRadiusDirectional.circular(
                    _M.kycDocumentRadius,
                  ),
                ),
                child: Row(
                  spacing: _M.bioGap,
                  children: [
                    Container(
                      width: _M.kycDocumentTile,
                      height: _M.kycDocumentTile,
                      alignment: AlignmentDirectional.center,
                      decoration: BoxDecoration(
                        color: roles.color('Surface Container/Highest'),
                        borderRadius: BorderRadiusDirectional.circular(
                          _M.kycDocumentTileRadius,
                        ),
                      ),
                      child: AccountSourceArtwork(switch (option.kind) {
                        IdentityDocumentVisual.nationalCard =>
                          SettingsAccountArtwork.kycNationalCard,
                        IdentityDocumentVisual.birthCertificate =>
                          SettingsAccountArtwork.kycBirthCertificate,
                        IdentityDocumentVisual.drivingLicence =>
                          SettingsAccountArtwork.kycDrivingLicence,
                      }),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: _M.kycDocumentTextGap,
                        children: [
                          Wrap(
                            spacing: _M.kycTrustGap,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                option.label,
                                style: _T
                                    .gameTitle(persian: persian)
                                    .copyWith(color: roles.onSurfaceEmphasis),
                              ),
                              if (option.recommended)
                                AppBadge(
                                  elementId:
                                      'account.identity.document.recommended.${_documentIdentity(option.kind)}',
                                  label: recommended,
                                  size: BadgeSize.medium,
                                  appearance: BadgeAppearance.tonal,
                                ),
                            ],
                          ),
                          Text(
                            option.detail,
                            style: _T
                                .kycBodySmall(persian: persian)
                                .copyWith(color: roles.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    SettingsChoiceMark(selected: document == option.kind),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _IdentityChoice extends StatelessWidget {
  const _IdentityChoice({
    required this.elementId,
    required this.sourceNode,
    required this.child,
    this.onPressed,
    this.selected,
  });
  final String elementId, sourceNode;
  final Widget child;
  final VoidCallback? onPressed;
  final bool? selected;
  @override
  Widget build(BuildContext context) => accountInstanceIdentity(
    context,
    elementId: 'account.identity.document.$elementId',
    componentId: 'account.identity-choice',
    sourceNode: sourceNode,
    rawName: 'Document Choice',
    child: Semantics(
      button: selected == null ? true : null,
      checked: selected,
      inMutuallyExclusiveGroup: selected == null ? null : true,
      enabled: onPressed != null,
      child: PressAction(
        onPressed: onPressed,
        pressedScale: ButtonMotion.rowPressedScale,
        style: const ButtonStyle(
          padding: WidgetStatePropertyAll(EdgeInsetsDirectional.zero),
          minimumSize: WidgetStatePropertyAll(Size.zero),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: child,
      ),
    ),
  );
}
