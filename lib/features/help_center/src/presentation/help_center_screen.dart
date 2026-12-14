import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tour/tour_target.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/navigation/app_locations.dart';
import '../../../../shared/widgets/page_back_app_bar.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

import '../application/help_content.dart';
import '../domain/help_models.dart';
import 'help_tickets.dart';
import 'help_tokens.dart';
import 'widgets/help_artwork.dart';
import 'widgets/help_parts.dart';

typedef _K = HelpTokens;
typedef _T = SettingsProfileInstanceText;

String helpDepartmentLabel(AppLocalizations s, HelpDepartment d) => switch (d) {
  HelpDepartment.store => s.helpDeptStore,
  HelpDepartment.payments => s.helpDeptPayments,
  HelpDepartment.missions => s.helpDeptMissions,
  HelpDepartment.games => s.helpDeptGames,
  HelpDepartment.account => s.helpDeptAccount,
  HelpDepartment.other => s.helpDeptOther,
};

/// Help Center shell: Home, FAQ and Tickets behind one floating island
/// (Figma `20448:179061`, `20453:179106`). Tickets arrives in H3.
class HelpCenterScreen extends ConsumerStatefulWidget {
  const HelpCenterScreen({
    super.key,
    this.initialTab = 0,
    this.initialDepartment,
    this.tourBuilder,
  });
  final int initialTab;

  /// FAQ filter to start on, as a [HelpDepartment] name; unknown values are ignored.
  final String? initialDepartment;

  /// Wraps the page with the tour of the current tab. Supplied by `lib/app`,
  /// because features never import each other.
  final Widget Function(int tab, bool ready, Widget page)? tourBuilder;

  @override
  ConsumerState<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends ConsumerState<HelpCenterScreen> {
  late int _tab = widget.initialTab;
  late HelpDepartment? _department = HelpDepartment.values
      .where((d) => d.name == widget.initialDepartment && d.hasAnswers)
      .firstOrNull;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final home = ref.watch(helpHomeProvider);
    final newReplies = home.value?.newReplies ?? 0;
    final locale = Localizations.localeOf(context).languageCode;
    final ready = switch (_tab) {
      0 => home.hasValue,
      1 => ref.watch(helpFaqProvider(locale)).hasValue,
      _ => ref.watch(helpTicketsProvider).hasValue,
    };
    final page = Theme(
      data: Theme.of(context)
          .copyWith(scaffoldBackgroundColor: roles.color('Surface/Base')),
      child: PageScaffold(
        elementId: 'help.center.page',
        layout: PageScaffoldLayout.viewport,
        appBar: PageBackAppBar(
          elementId: 'help.center.app-bar',
          configuration: BackAppBar.backOnly(
            back: AppBarAction(
              label: s.shellBack,
              onPressed: () => context.pop(),
            ),
          ),
        ),
        child: Stack(
          children: [
            IndexedStack(
              index: _tab,
              children: [
                _HelpHomeBody(onTab: (i) => setState(() => _tab = i)),
                _HelpFaqBody(
                  department: _department,
                  onDepartment: (d) => setState(() => _department = d),
                ),
                const HelpTicketsBody(),
              ],
            ),
            PositionedDirectional(
              start: 0,
              end: 0,
              bottom: _K.islandBottom,
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: _K.pageInset,
                ),
                child: HelpIsland(
                  tabs: [
                    HelpIslandTab(
                      id: 'home',
                      label: s.helpTabHome,
                      icon: const AssetAppIcon(
                        AppIconId.home,
                        decorative: true,
                      ),
                    ),
                    HelpIslandTab(
                      id: 'faq',
                      label: s.helpTabFaq,
                      icon: const HelpArtwork(HelpArtworkId.quiz),
                    ),
                    HelpIslandTab(
                      id: 'tickets',
                      label: s.helpTabTickets,
                      icon: const HelpArtwork(HelpArtworkId.forum),
                      badge: newReplies == 0 ? null : newReplies,
                    ),
                  ],
                  selected: _tab,
                  onSelected: (i) => setState(() => _tab = i),
                  searchLabel: s.helpSearchAction,
                  searchIcon: const HelpArtwork(HelpArtworkId.search),
                  onSearch: () => context.push(AppLocations.helpSearch),
                  surface: roles.color('Surface Container/High'),
                  selectedSurface: roles.color('Surface Container/Highest'),
                  searchSurface: roles.color('Palette/Primary'),
                  labelStyle: _T
                      .inviteNote(persian: persian)
                      .copyWith(color: roles.onSurfaceEmphasis),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    final wrap = widget.tourBuilder;
    if (wrap == null) return page;
    return KeyedSubtree(key: ValueKey(_tab), child: wrap(_tab, ready, page));
  }
}

class _Failed extends StatelessWidget {
  const _Failed({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(_K.pageInset * 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: _K.sectionGap,
          children: [
            Text(s.helpFailed, textAlign: TextAlign.center),
            AppButton(
              elementId: 'help.retry',
              label: s.helpRetry,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

AppSearchField _searchField(
  AppLocalizations s,
  TextEditingController controller,
  void Function(String) onSubmitted, {
  String? hint,
}) => AppSearchField(
  elementId: 'help.search',
  controller: controller,
  hint: hint ?? s.helpSearchHint,
  clearLabel: s.helpSearchClear,
  leadingIcon: const HelpArtwork(HelpArtworkId.search),
  submitIcon: const HelpArtwork(HelpArtworkId.search),
  submitLabel: s.helpSearchAction,
  onSubmitPressed: () => onSubmitted(controller.text),
  onSubmitted: onSubmitted,
);

class _HelpHomeBody extends ConsumerStatefulWidget {
  const _HelpHomeBody({required this.onTab});
  final ValueChanged<int> onTab;
  @override
  ConsumerState<_HelpHomeBody> createState() => _HelpHomeBodyState();
}

class _HelpHomeBodyState extends ConsumerState<_HelpHomeBody> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _go(String query) {
    final q = query.trim();
    if (q.isEmpty) return;
    context.push('${AppLocations.helpSearch}?q=${Uri.encodeQueryComponent(q)}');
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final home = ref.watch(helpHomeProvider);
    return home.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => _Failed(onRetry: () => ref.invalidate(helpHomeProvider)),
      data: (data) => SingleChildScrollView(
        padding: const EdgeInsetsDirectional.only(
          start: _K.pageInset,
          end: _K.pageInset,
          bottom: _K.bodyBottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _K.sectionGap,
          children: [
            Semantics(
              header: true,
              child: Text(
                s.helpGreeting,
                style: _T
                    .pageTitle(persian: persian)
                    .copyWith(color: roles.onSurfaceEmphasis),
              ),
            ),
            Text(
              '${data.supportOnline ? s.helpSupportOnline : s.helpSupportOffline}'
              ' · ${helpReplyEta(s, data.replyMinutes)}',
              style: _T
                  .inviteNote(persian: persian)
                  .copyWith(color: roles.onSurfaceVariant),
            ),
            TourTarget(
              key: const ValueKey('help.home.search'),
              id: 'help.home.search',
              child: _searchField(s, _search, _go),
            ),
            TourTarget(
              key: const ValueKey('help.home.quick'),
              id: 'help.home.quick',
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: _K.quickGap,
                children: [
                  Expanded(
                    child: HelpQuickCard(
                      color: roles.color('Container/Cyan'),
                      glyph: const HelpArtwork(HelpArtworkId.quiz),
                      title: s.helpQuickAnswers,
                      meta: s.helpQuickAnswersMeta(data.answerCount),
                      titleStyle: _T
                          .pageTitle(persian: persian)
                          .copyWith(color: roles.color('On Container/Cyan')),
                      metaStyle: _T
                          .inviteNote(persian: persian)
                          .copyWith(color: roles.color('On Container/Cyan')),
                      onPressed: () => widget.onTab(1),
                    ),
                  ),
                  Expanded(
                    child: HelpQuickCard(
                      color: HelpTokens.containerPurple,
                      glyph: const HelpArtwork(HelpArtworkId.forum),
                      title: s.helpQuickTickets,
                      meta: s.helpQuickTicketsMeta(data.newReplies),
                      titleStyle: _T
                          .pageTitle(persian: persian)
                          .copyWith(color: roles.color('On Container/Purple')),
                      metaStyle: _T
                          .inviteNote(persian: persian)
                          .copyWith(color: roles.color('On Container/Purple')),
                      onPressed: () => widget.onTab(2),
                    ),
                  ),
                ],
              ),
            ),
            if (data.trending.isNotEmpty) ...[
              HelpSectionHeader(
                title: s.helpTrending,
                titleStyle: _T
                    .bioLabel(persian: persian)
                    .copyWith(color: roles.onSurfaceEmphasis),
                actionLabel: s.helpAllAnswers,
                actionStyle: _T
                    .inviteNote(persian: persian)
                    .copyWith(color: roles.color('Palette/Primary')),
                onAction: () => widget.onTab(1),
              ),
              TourTarget(
                key: const ValueKey('help.home.trending'),
                id: 'help.home.trending',
                child: Wrap(
                  spacing: _K.chipGap,
                  runSpacing: _K.chipGap,
                  children: [
                    for (final t in data.trending)
                      HelpTopicPill(
                        label: t.label,
                        background: roles.color('Surface Container/High'),
                        style: _T
                            .inviteNote(persian: persian)
                            .copyWith(color: roles.onSurfaceEmphasis),
                        onPressed: () => _go(t.query),
                      ),
                  ],
                ),
              ),
            ],
            if (data.recentTickets.isNotEmpty) ...[
              HelpSectionHeader(
                title: s.helpMessages,
                titleStyle: _T
                    .bioLabel(persian: persian)
                    .copyWith(color: roles.onSurfaceEmphasis),
                actionLabel: s.helpViewAll,
                actionStyle: _T
                    .inviteNote(persian: persian)
                    .copyWith(color: roles.color('Palette/Primary')),
                onAction: () => widget.onTab(2),
              ),
              HelpTicketRows(tickets: data.recentTickets),
            ],
            _ladder(s, roles, persian, data),
          ],
        ),
      ),
    );
  }

  Widget _ladder(
    AppLocalizations s,
    SkinRoleValues roles,
    bool persian,
    HelpHome data,
  ) {
    final contact = ref.watch(helpSupportContactProvider).asData?.value;
    final title = _T
        .bioLabel(persian: persian)
        .copyWith(color: roles.onSurfaceEmphasis);
    final meta = _T
        .inviteNote(persian: persian)
        .copyWith(color: roles.onSurfaceVariant);
    final tile = roles.color('Surface Container/Highest');
    Widget number(String n) => Text(n, style: title);
    return HelpLadderCard(
      color: roles.color('Surface Container/High'),
      title: s.helpLadderTitle,
      intro: s.helpLadderIntro,
      titleStyle: title,
      introStyle: meta,
      steps: [
        HelpLadderStep(
          tile: const HelpArtwork(HelpArtworkId.search),
          tileColor: tile,
          title: s.helpLadderSearch,
          meta: s.helpLadderSearchMeta,
          titleStyle: title,
          metaStyle: meta,
          onPressed: () => widget.onTab(1),
        ),
        HelpLadderStep(
          tile: number('2'),
          tileColor: tile,
          title: s.helpLadderTicket,
          meta: s.helpLadderTicketMeta(helpReplyEta(s, data.replyMinutes)),
          titleStyle: title,
          metaStyle: meta,
          trailing: AppButton(
            elementId: 'help.home.ladder.ticket',
            label: s.helpNewTicket,
            size: AppButtonSize.small,
            onPressed: () => context.push(AppLocations.helpNewTicket),
          ),
        ),
        if (contact != null)
          HelpLadderStep(
            tile: number('3'),
            tileColor: tile,
            title: s.helpLadderCall(contact.phone),
            meta: s.helpLadderCallMeta(contact.hours),
            titleStyle: title,
            metaStyle: meta,
            trailing: AppButton(
              elementId: 'help.home.ladder.call',
              label: s.helpLadderCallAction,
              size: AppButtonSize.small,
              onPressed: () => showHelpCallSheet(context, ref),
            ),
          ),
      ],
    );
  }
}

/// "about 2 h" when the reply time is a whole number of hours, else minutes.
String helpReplyEta(AppLocalizations s, int minutes) =>
    minutes >= 60 && minutes % 60 == 0
    ? s.helpReplyEtaHours(minutes ~/ 60)
    : s.helpReplyEtaMinutes(minutes);

class _HelpFaqBody extends ConsumerStatefulWidget {
  const _HelpFaqBody({required this.department, required this.onDepartment});
  final HelpDepartment? department;
  final ValueChanged<HelpDepartment?> onDepartment;
  @override
  ConsumerState<_HelpFaqBody> createState() => _HelpFaqBodyState();
}

class _HelpFaqBodyState extends ConsumerState<_HelpFaqBody> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _go(String query) {
    final q = query.trim();
    if (q.isEmpty) return;
    context.push('${AppLocations.helpSearch}?q=${Uri.encodeQueryComponent(q)}');
  }

  Widget _list(
    AppLocalizations s,
    SkinRoleValues roles,
    bool persian,
    List<HelpArticleSummary> items,
  ) => Material(
    color: roles.surfaceContainerBase,
    borderRadius: BorderRadiusDirectional.circular(_K.listRadius),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (final a in items)
          HelpFaqRow(
            eyebrow: a.topic,
            title: a.title,
            excerpt: a.excerpt,
            eyebrowStyle: _T
                .inviteNote(persian: persian)
                .copyWith(color: roles.color('Palette/Primary')),
            titleStyle: _T
                .bioLabel(persian: persian)
                .copyWith(color: roles.onSurfaceEmphasis),
            excerptStyle: _T
                .inviteNote(persian: persian)
                .copyWith(color: roles.onSurfaceVariant),
            onPressed: () => context.push(AppLocations.helpAnswer(a.id)),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final locale = Localizations.localeOf(context).languageCode;
    final faq = ref.watch(helpFaqProvider(locale));
    final dept = widget.department;
    final filtered = dept == null
        ? null
        : ref.watch(helpAnswersProvider((department: dept, query: null)));
    return faq.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) =>
          _Failed(onRetry: () => ref.invalidate(helpFaqProvider(locale))),
      data: (overview) => SingleChildScrollView(
        padding: const EdgeInsetsDirectional.only(
          start: _K.pageInset,
          end: _K.pageInset,
          bottom: _K.bodyBottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _K.sectionGap,
          children: [
            Semantics(
              header: true,
              child: Text(
                s.helpAnswersTitle,
                style: _T
                    .pageTitle(persian: persian)
                    .copyWith(color: roles.onSurfaceEmphasis),
              ),
            ),
            Text(
              s.helpAnswersIntro,
              style: _T
                  .inviteNote(persian: persian)
                  .copyWith(color: roles.onSurfaceVariant),
            ),
            TourTarget(
              key: const ValueKey('help.faq.search'),
              id: 'help.faq.search',
              child: _searchField(
                s,
                _search,
                _go,
                hint: s.helpSearchHintCount(overview.totalAnswers),
              ),
            ),
            TourTarget(
              key: const ValueKey('help.faq.chips'),
              id: 'help.faq.chips',
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  spacing: _K.chipGap,
                  children: [
                    HelpCategoryTab(
                      id: 'all',
                      label: s.helpCategoryAll,
                      selected: dept == null,
                      count: overview.totalAnswers,
                      onSelected: () => widget.onDepartment(null),
                    ),
                    for (final d in HelpDepartment.values)
                      if (d.hasAnswers)
                        HelpCategoryTab(
                          id: d.name,
                          label: helpDepartmentLabel(s, d),
                          selected: dept == d,
                          onSelected: () => widget.onDepartment(d),
                        ),
                  ],
                ),
              ),
            ),
            if (dept == null) ...[
              if (overview.mostAsked.isNotEmpty) ...[
                Text(
                  s.helpMostAsked,
                  style: _T
                      .bioLabel(persian: persian)
                      .copyWith(color: roles.onSurfaceEmphasis),
                ),
                TourTarget(
                  key: const ValueKey('help.faq.list'),
                  id: 'help.faq.list',
                  child: _list(s, roles, persian, overview.mostAsked),
                ),
              ],
              for (final section in overview.sections) ...[
                HelpSectionHeader(
                  title: helpDepartmentLabel(s, section.department),
                  titleStyle: _T
                      .bioLabel(persian: persian)
                      .copyWith(color: roles.onSurfaceEmphasis),
                  actionLabel: s.helpSeeAll(section.total),
                  actionStyle: _T
                      .inviteNote(persian: persian)
                      .copyWith(color: roles.color('Palette/Primary')),
                  onAction: () => widget.onDepartment(section.department),
                ),
                _list(s, roles, persian, section.items),
              ],
            ] else
              filtered!.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsetsDirectional.all(_K.pageInset),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (_, _) =>
                    _Failed(onRetry: () => ref.invalidate(helpAnswersProvider)),
                data: (page) => _list(s, roles, persian, page.items),
              ),
            HelpHintRow(
              text: s.helpFaqHint,
              style: _T
                  .inviteNote(persian: persian)
                  .copyWith(color: roles.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// Search results (Figma Search Results): `N answers for “query”`.
class HelpSearchScreen extends ConsumerStatefulWidget {
  const HelpSearchScreen({super.key, this.query = ''});
  final String query;
  @override
  ConsumerState<HelpSearchScreen> createState() => _HelpSearchScreenState();
}

class _HelpSearchScreenState extends ConsumerState<HelpSearchScreen> {
  late final _controller = TextEditingController(text: widget.query);
  late String _query = widget.query.trim();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final results = _query.isEmpty
        ? null
        : ref.watch(helpAnswersProvider((department: null, query: _query)));
    return Theme(
      data: Theme.of(context)
          .copyWith(scaffoldBackgroundColor: roles.color('Surface/Base')),
      child: PageScaffold(
        elementId: 'help.search.page',
        layout: PageScaffoldLayout.viewport,
        appBar: PageBackAppBar(
          elementId: 'help.search.app-bar',
          configuration: BackAppBar.backOnly(
            back: AppBarAction(
              label: s.shellBack,
              onPressed: () => context.pop(),
            ),
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: _K.pageInset,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _K.sectionGap,
            children: [
              _searchField(
                s,
                _controller,
                (v) => setState(() => _query = v.trim()),
              ),
              if (results != null)
                results.when(
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsetsDirectional.all(_K.pageInset),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  error: (_, _) => _Failed(
                    onRetry: () => ref.invalidate(helpAnswersProvider),
                  ),
                  data: (page) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: _K.sectionGap,
                    children: [
                      Semantics(
                        header: true,
                        liveRegion: true,
                        child: Text(
                          s.helpResultsTitle(page.total, _query),
                          style: _T
                              .bioLabel(persian: persian)
                              .copyWith(color: roles.onSurfaceEmphasis),
                        ),
                      ),
                      if (page.items.isEmpty)
                        Text(
                          s.helpNoResults,
                          style: _T
                              .inviteNote(persian: persian)
                              .copyWith(color: roles.onSurfaceVariant),
                        )
                      else
                        Material(
                          color: roles.surfaceContainerBase,
                          borderRadius: BorderRadiusDirectional.circular(
                            _K.listRadius,
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              for (final a in page.items)
                                HelpFaqRow(
                                  eyebrow: a.topic,
                                  title: a.title,
                                  excerpt: a.excerpt,
                                  eyebrowStyle: _T
                                      .inviteNote(persian: persian)
                                      .copyWith(
                                        color: roles.color('Palette/Primary'),
                                      ),
                                  titleStyle: _T
                                      .bioLabel(persian: persian)
                                      .copyWith(color: roles.onSurfaceEmphasis),
                                  excerptStyle: _T
                                      .inviteNote(persian: persian)
                                      .copyWith(color: roles.onSurfaceVariant),
                                  onPressed: () => context.push(
                                    AppLocations.helpAnswer(a.id),
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
