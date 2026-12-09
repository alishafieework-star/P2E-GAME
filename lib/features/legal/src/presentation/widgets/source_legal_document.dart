import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/formatting/numbers.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';
import 'package:p2e_design_system/design_system.dart';

import '../legal_document_copy.dart';

import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;

/// Layer2 document composition. Inputs are localized, no routing/auth effects.
class SourceLegalDocument extends StatefulWidget {
  const SourceLegalDocument({
    super.key,
    required this.docId,
    required this.copy,
    required this.shortVersion,
    required this.contents,
    required this.footer,
  });
  final String docId, shortVersion, contents, footer;
  final LegalCopy copy;
  @override
  State<SourceLegalDocument> createState() => _SourceLegalDocumentState();
}

class _SourceLegalDocumentState extends State<SourceLegalDocument> {
  late final keys = List.generate(
    widget.copy.sections.length,
    (_) => GlobalKey(),
  );

  void jump(int index) {
    final target = keys[index].currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : HtmlJourneyTokens.legalEnter,
      curve: HtmlJourneyTokens.ease,
    );
  }

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Brightness.dark);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final language = Localizations.localeOf(context).languageCode;
    final medium = SettingsProfileInstanceText.bioOptional(persian: persian)
        .copyWith(color: roles.onSurfaceBase);
    final sectionTitle = SettingsProfileInstanceText.gameTitle(persian: persian)
        .copyWith(color: roles.onSurfaceEmphasis);
    final source = widget.docId == 'terms' ? '23168:226607' : '23168:226878';
    return accountInstanceIdentity(
      context,
      elementId: 'legal.document.${widget.docId}',
      componentId: 'legal.source-document',
      sourceNode: source,
      rawName: 'Legal document',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.all(_M.sectionPadding),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: roles.surfaceContainerBase,
                borderRadius: BorderRadiusDirectional.circular(
                  _M.legalCardRadius,
                ),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.all(_M.sectionPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _M.legalSummaryGap,
                  children: [
                    Text(widget.shortVersion, style: sectionTitle),
                    for (final point in widget.copy.points)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: _M.legalPointGap,
                        children: [
                          const AccountSourceArtwork(
                            SettingsAccountArtwork.legalCheck,
                          ),
                          Expanded(child: Text(point, style: medium)),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.all(_M.sectionPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _M.legalContentsGap,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: _M.legalPointGap,
                  ),
                  child: Text(
                    widget.contents,
                    style: SettingsProfileInstanceText.gameStatus(
                      persian: persian,
                    ).copyWith(color: roles.onSurfaceVariant),
                  ),
                ),
                ClipRRect(
                  borderRadius: BorderRadiusDirectional.circular(
                    _M.legalCardRadius,
                  ),
                  child: ColoredBox(
                    color: roles.surfaceContainerBase,
                    child: Column(
                      children: [
                        for (
                          var i = 0;
                          i < widget.copy.sections.length;
                          i++
                        ) ...[
                          if (i > 0)
                            SizedBox(
                              height: _M.legalDivider,
                              width: double.infinity,
                              child: ColoredBox(
                                color: roles.color('Surface/Base'),
                              ),
                            ),
                          PressAction(
                            key: ValueKey('legal.toc.${widget.docId}.$i'),
                            onPressed: () => jump(i),
                            style: const ButtonStyle(
                              minimumSize: WidgetStatePropertyAll(Size.zero),
                              padding: WidgetStatePropertyAll(EdgeInsets.zero),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Padding(
                              padding: const EdgeInsetsDirectional.symmetric(
                                horizontal: _M.legalRowInline,
                                vertical: _M.legalRowBlock,
                              ),
                              child: Row(
                                spacing: _M.legalRowGap,
                                children: [
                                  Text(
                                    formatCount(i + 1, languageCode: language),
                                    style:
                                        SettingsProfileInstanceText.bioLabel(
                                          persian: persian,
                                        ).copyWith(
                                          color: SettingsAccountInstanceColors
                                              .primary,
                                        ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      widget.copy.sections[i].$1,
                                      style:
                                          SettingsProfileInstanceText.inviteSection(
                                            persian: persian,
                                          ).copyWith(
                                            color: roles.onSurfaceEmphasis,
                                          ),
                                    ),
                                  ),
                                  const AccountSourceArtwork(
                                    SettingsAccountArtwork.legalChevron,
                                  ),
                                ],
                              ),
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
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: _M.pageHeadingPaddingInline,
              vertical: _M.sectionPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _M.legalSectionGap,
              children: [
                for (var i = 0; i < widget.copy.sections.length; i++)
                  Column(
                    key: keys[i],
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: _M.legalParagraphGap,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text:
                                  '${formatCount(i + 1, languageCode: language)}.',
                              style: sectionTitle.copyWith(
                                color: SettingsAccountInstanceColors.primary,
                              ),
                            ),
                            TextSpan(text: ' ${widget.copy.sections[i].$1}'),
                          ],
                        ),
                        style: sectionTitle,
                      ),
                      Text(
                        widget.copy.sections[i].$2,
                        key: ValueKey('legal.section.${widget.docId}.$i'),
                        style: SettingsProfileInstanceText.editHint(
                          persian: persian,
                        ).copyWith(color: roles.onSurfaceBase),
                      ),
                    ],
                  ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: roles.outlineVariant,
                        width: _M.legalFooterStroke,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      top: _M.legalFooterTop + _M.legalFooterStroke,
                      bottom: _M.sectionPadding,
                    ),
                    child: Text(
                      '${widget.footer}\n${widget.copy.ending}',
                      key: ValueKey('legal.footer.${widget.docId}'),
                      style: SettingsProfileInstanceText.inviteSection(
                        persian: persian,
                      ).copyWith(color: roles.onSurfaceVariant),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
