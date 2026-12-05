import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/widgets/settings_back_bar.dart';
import 'package:mygame_p2e/shared/widgets/settings_page_heading.dart';
import 'package:p2e_design_system/design_system.dart';

import 'legal_copy.dart';
import 'widgets/source_legal_document.dart';
import 'widgets/source_legal_tabs.dart';

/// Layer3: the shared pre-authentication/account reader; no session mutation.
/// D-273: source EN/Dark, D-231 leaves the existing Light reader intact.
class SourceLegalReader extends StatefulWidget {
  const SourceLegalReader({
    super.key,
    required this.doc,
    required this.hasUnread,
  });
  final String doc;
  final bool hasUnread;

  @override
  State<SourceLegalReader> createState() => _SourceLegalReaderState();
}

class _SourceLegalReaderState extends State<SourceLegalReader> {
  late bool terms = widget.doc != 'privacy';
  final scroll = ScrollController();

  @override
  void didUpdateWidget(SourceLegalReader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.doc != widget.doc) show(widget.doc != 'privacy');
  }

  void show(bool next) {
    if (terms == next) return;
    setState(() => terms = next);
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return PageScaffold(
      elementId: 'legal.reader',
      layout: PageScaffoldLayout.viewport,
      child: Column(
        children: [
          ProfileBackBar(
            elementId: 'legal.back-bar',
            sourceNode: terms ? '23168:226602' : '23168:226873',
            backLabel: strings.authBack,
            notificationsLabel: strings.accountDetailNotifications,
            // D-245: no invented Bell destination or permission request.
            hasUnread: widget.hasUnread,
            onNotifications: null,
            onBack: (GoRouter.maybeOf(context)?.canPop() ?? false)
                ? () => context.pop()
                : null,
          ),
          Expanded(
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
                    key: const ValueKey('legal.scroll'),
                    controller: scroll,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ProfilePageHeading(
                          elementId: 'legal.heading',
                          kind: ProfilePageHeadingKind.legal,
                          title: strings.legalTitle,
                        ),
                        SourceLegalTabs(
                          terms: terms,
                          termsLabel: strings.legalTerms,
                          privacyLabel: strings.legalPrivacy,
                          onChanged: show,
                        ),
                        AnimatedSwitcher(
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : HtmlJourneyTokens.legalIndicator,
                          child: SourceLegalDocument(
                            key: ValueKey(terms),
                            docId: terms ? 'terms' : 'privacy',
                            copy: legalCopy(strings, terms),
                            shortVersion: strings.legalSummary,
                            contents: strings.legalContentsHeading,
                            footer: strings.legalDocumentFooter(
                              strings.legalUpdated,
                              terms
                                  ? strings.legalReadTerms
                                  : strings.legalReadPrivacy,
                            ),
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
    );
  }
}
