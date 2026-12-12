import 'package:flutter/material.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/tour/tour_replay.dart';

import 'guided_page_tour.dart';
import 'page_tour_plan.dart';

/// The three Help Center tabs that have a tour (Figma Help Center section:
/// Home 4 steps, FAQ 3, Tickets 3). Copy is fixed interface text.
enum HelpTourPage {
  home(ReplayTourPage.helpHome),
  faq(ReplayTourPage.helpFaq),
  tickets(ReplayTourPage.helpTickets);

  const HelpTourPage(this.replayPage);
  final ReplayTourPage replayPage;
}

List<PageTourStop> helpTourStops(HelpTourPage page, AppLocalizations s) =>
    switch (page) {
      HelpTourPage.home => [
        ('help.home.search', s.helpTour1Step1Title, s.helpTour1Step1Body),
        ('help.home.quick', s.helpTour1Step2Title, s.helpTour1Step2Body),
        ('help.home.trending', s.helpTour1Step3Title, s.helpTour1Step3Body),
        ('help.island', s.helpTour1Step4Title, s.helpTour1Step4Body),
      ],
      HelpTourPage.faq => [
        ('help.faq.search', s.helpTour2Step1Title, s.helpTour2Step1Body),
        ('help.faq.chips', s.helpTour2Step2Title, s.helpTour2Step2Body),
        ('help.faq.list', s.helpTour2Step3Title, s.helpTour2Step3Body),
      ],
      HelpTourPage.tickets => [
        ('help.tickets.new', s.helpTour3Step1Title, s.helpTour3Step1Body),
        ('help.tickets.filter', s.helpTour3Step2Title, s.helpTour3Step2Body),
        ('help.tickets.list', s.helpTour3Step3Title, s.helpTour3Step3Body),
      ],
    };

/// Wraps one Help tab with its tour. First visit and replay follow the same
/// per-account preference rules as the other page tours (D-225, D-257).
class HelpTour extends StatelessWidget {
  const HelpTour({
    super.key,
    required this.page,
    required this.child,
    this.contentReady = true,
  });

  final HelpTourPage page;
  final Widget child;
  final bool contentReady;

  @override
  Widget build(BuildContext context) => GuidedPageTour(
    plan: PageTourPlan(
      id: page.name,
      preferenceNamespace: 'helpTour',
      elementPrefix: 'tour.help',
      replayPage: page.replayPage,
      stops: (strings) => helpTourStops(page, strings),
    ),
    contentReady: contentReady,
    child: child,
  );
}
