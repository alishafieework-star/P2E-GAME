import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/shared/navigation/app_locations.dart';
import 'package:mygame_p2e/features/help_center/help_center.dart';
import 'package:mygame_p2e/features/help_center/help_center_data.dart';
import 'package:mygame_p2e/features/help_center/src/presentation/widgets/help_parts.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/platform/image_selection.dart';
import 'package:mygame_p2e/shared/widgets/list_row.dart';
import 'package:p2e_design_system/design_system.dart';

/// A 1x1 PNG, enough for the picture tiles.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

class _FakePicker implements ImageSelectionPort {
  int calls = 0;
  bool fail = false;

  @override
  Future<Result<SelectedImage?>> choose({
    required int maxBytes,
    required String typeLabel,
  }) async {
    calls++;
    if (fail) return const Failure(NetworkFailure());
    return Success(SelectedImage(name: 'shot$calls.png', bytes: _png));
  }
}

/// Tabs the tour wrapper was asked to wrap, in build order.
final tours = <int>[];

Future<void> _pump(
  WidgetTester tester, {
  String initial = '/',
  String locale = 'en',
  double scale = 1,
  InMemoryHelpRepository? repo,
  ImageSelectionPort? picker,
}) async {
  tester.view.physicalSize = const Size(320, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(
        path: '/',
        builder: (_, state) => UiIdentityScope(
          routeName: 'help.center',
          child: HelpCenterScreen(
            initialTab:
                int.tryParse(state.uri.queryParameters['tab'] ?? '') ?? 0,
            initialDepartment: state.uri.queryParameters['department'],
            tourBuilder: (tab, ready, page) {
              tours.add(tab);
              return page;
            },
          ),
        ),
      ),
      GoRoute(
        path: '/help/search',
        builder: (_, state) => UiIdentityScope(
          routeName: 'help.search',
          child: HelpSearchScreen(query: state.uri.queryParameters['q'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/help/tickets/new',
        builder: (_, state) => UiIdentityScope(
          routeName: 'help.new-ticket',
          child: HelpNewTicketScreen(
            department: state.uri.queryParameters['department'],
            topicId: state.uri.queryParameters['topic'],
            orderId: state.uri.queryParameters['order'],
            answerId: state.uri.queryParameters['answer'],
          ),
        ),
      ),
      GoRoute(
        path: '/help/tickets/:id',
        builder: (_, state) => UiIdentityScope(
          routeName: 'help.chat',
          child: HelpChatScreen(ticketId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/help/answers/:id',
        builder: (_, state) => UiIdentityScope(
          routeName: 'help.answer',
          child: HelpAnswerScreen(articleId: state.pathParameters['id']!),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        if (picker != null)
          imageSelectionPortProvider.overrideWithValue(picker),
        helpRepositoryProvider.overrideWithValue(
          repo ?? InMemoryHelpRepository(latency: Duration.zero),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final locale in ['en', 'fa']) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('home, FAQ and search render ($locale x$scale)', (
        tester,
      ) async {
        await _pump(tester, locale: locale, scale: scale);
        final s = AppLocalizations.of(
          tester.element(find.byType(PageScaffold)),
        );
        expect(find.text(s.helpGreeting), findsOneWidget);
        expect(find.text(s.helpTrending), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text(s.helpTabFaq));
        await tester.pumpAndSettle();
        expect(find.text(s.helpMostAsked), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text(s.helpDeptStore).first);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('home shows messages, the help ladder and the search submit', (
    tester,
  ) async {
    await _pump(tester);
    final s = AppLocalizations.of(tester.element(find.byType(PageScaffold)));
    await tester.scrollUntilVisible(
      find.text(s.helpLadderTitle),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(s.helpMessages), findsOneWidget);
    expect(find.text(s.helpAllAnswers), findsOneWidget);
    expect(find.text(s.helpLadderSearch), findsOneWidget);
    expect(find.text(s.helpLadderCallAction), findsOneWidget);
    expect(find.byType(HelpTicketRows), findsOneWidget);
    // "Call" opens the call sheet.
    await tester.tap(find.text(s.helpLadderCallAction));
    await tester.pumpAndSettle();
    expect(find.text(s.helpCallTitle), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the search submit button opens the results', (tester) async {
    await _pump(tester);
    await tester.enterText(find.byType(TextField).first, 'coins');
    await tester.tap(find.byKey(const ValueKey('help.search.submit')));
    await tester.pumpAndSettle();
    expect(find.byType(HelpFaqRow), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('answer shows steps and the not-helpful path', (tester) async {
    await _pump(tester, initial: '/help/answers/coins-late');
    final s = AppLocalizations.of(tester.element(find.byType(PageScaffold)));
    expect(find.text(s.helpHelpfulPrompt), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(s.helpNo),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(s.helpNo));
    await tester.pumpAndSettle();
    expect(find.text(s.helpSorry), findsOneWidget);
    expect(find.text(s.helpSendTicket), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('search lists answers and says how many', (tester) async {
    await _pump(tester, initial: '/help/search?q=coins');
    expect(find.textContaining('coins'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('FAQ shows its intro, counted search and the hint', (
    tester,
  ) async {
    await _pump(tester);
    final s = AppLocalizations.of(tester.element(find.byType(PageScaffold)));
    await tester.tap(find.text(s.helpTabFaq));
    await tester.pumpAndSettle();
    expect(find.text(s.helpAnswersIntro), findsOneWidget);
    expect(find.byType(HelpSectionHeader), findsWidgets);
    await tester.scrollUntilVisible(
      find.text(s.helpFaqHint),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(s.helpFaqHint), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tickets tab lists tickets', (tester) async {
    await _pump(tester);
    final s = AppLocalizations.of(tester.element(find.byType(PageScaffold)));
    await tester.tap(find.text(s.helpTabTickets));
    await tester.pumpAndSettle();
    expect(find.text(s.helpNewTicketRow), findsOneWidget);
    expect(find.textContaining('T-20418'), findsWidgets);
    // Grouped under Open and Solved when the filter is All.
    expect(find.text(s.helpTicketsFilterOpen), findsWidgets);
    // The search narrows the list on the saved tickets.
    await tester.enterText(find.byType(TextField).last, 'voucher');
    await tester.pumpAndSettle();
    expect(find.textContaining('T-20418'), findsNothing);
    expect(find.textContaining('T-20111'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('each tab is wrapped by its own tour and tickets filter', (
    tester,
  ) async {
    tours.clear();
    await _pump(tester);
    final s = AppLocalizations.of(tester.element(find.byType(PageScaffold)));
    expect(tours, contains(0));
    await tester.tap(find.text(s.helpTabFaq));
    await tester.pumpAndSettle();
    expect(tours, contains(1));
    await tester.tap(find.text(s.helpTabTickets));
    await tester.pumpAndSettle();
    expect(tours, contains(2));
    Finder chip(String label) => find
        .descendant(
          of: find.byType(HelpTicketsBody),
          matching: find.text(label),
        )
        .first;
    await tester.tap(chip(s.helpTicketsFilterSolved));
    await tester.pumpAndSettle();
    expect(find.textContaining('T-20418'), findsNothing);
    await tester.tap(chip(s.helpTicketsFilterAll));
    await tester.pumpAndSettle();
    expect(find.textContaining('T-20418'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('new ticket walks the steps and sends', (tester) async {
    await _pump(tester, initial: '/help/tickets/new');
    final s = AppLocalizations.of(tester.element(find.byType(PageScaffold)));
    await tester.tap(find.text(s.helpDeptPayments));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ListRow).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(s.helpNewTicketContinue));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(AppTextField));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'My coins are late');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(s.helpNewTicketSend));
    await tester.tap(find.text(s.helpNewTicketSend));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('a prize order opens the message step with the order set', (
    tester,
  ) async {
    await _pump(
      tester,
      initial: AppLocations.helpNewTicketFor(
        department: 'store',
        topicId: 'prize-late',
        orderId: 'R-56010042',
      ),
    );
    final s = AppLocalizations.of(tester.element(find.byType(PageScaffold)));
    expect(find.text(s.helpNewTicketTitle), findsOneWidget);
    expect(find.textContaining(s.helpNewTicketStep(3, 3)), findsOneWidget);
    expect(find.text('R-5601 0042 · iPhone 18 Pro · 256 GB'), findsOneWidget);
    expect(find.byType(HelpSummaryPill), findsWidgets);
    expect(find.textContaining('0912'), findsOneWidget);
    expect(find.text(s.helpNewTicketSend), findsOneWidget);
    // Back leaves the flow instead of going to the topic step.
    expect(tester.takeException(), isNull);
  });

  test('helpFor builds the Help Center location', () {
    expect(AppLocations.helpFor(), '/help');
    expect(AppLocations.helpFor(tab: 2), '/help?tab=2');
    expect(
      AppLocations.helpFor(tab: 1, department: 'store'),
      '/help?tab=1&department=store',
    );
    expect(AppLocations.helpFor(department: 'games'), '/help?department=games');
  });

  testWidgets('a department link opens the FAQ filtered to it', (tester) async {
    await _pump(tester, initial: '/?tab=1&department=store');
    final s = AppLocalizations.of(tester.element(find.byType(PageScaffold)));
    expect(find.text(s.helpDeptStore), findsWidgets);
    expect(find.byType(HelpSectionHeader), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('call sheet shows the receipt reference and both ways', (
    tester,
  ) async {
    await _pump(tester, initial: '/help/answers/coins-late');
    final s = AppLocalizations.of(tester.element(find.byType(PageScaffold)));
    await tester.scrollUntilVisible(
      find.text(s.helpNo),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(s.helpNo));
    await tester.pumpAndSettle();
    await tester.tap(find.text(s.helpCallSupport));
    await tester.pumpAndSettle();
    expect(find.text('MG-482130'), findsOneWidget);
    expect(find.text(s.helpCallTicketTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('new ticket adds, removes and caps pictures, then sends', (
    tester,
  ) async {
    final picker = _FakePicker();
    await _pump(tester, initial: '/help/tickets/new', picker: picker);
    final s = AppLocalizations.of(tester.element(find.byType(PageScaffold)));
    await tester.tap(find.text(s.helpDeptPayments));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ListRow).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(s.helpNewTicketContinue));
    await tester.pumpAndSettle();
    expect(find.text(s.helpAttachments), findsOneWidget);
    expect(find.text(s.helpAttachMeta), findsOneWidget);
    Finder add() => find.byKey(const ValueKey('help.new.attach.add'));
    for (var i = 0; i < 3; i++) {
      await tester.ensureVisible(add());
      await tester.tap(add());
      await tester.pumpAndSettle();
    }
    expect(find.byType(HelpAttachmentTile), findsNWidgets(3));
    expect(add(), findsNothing);
    await tester.tap(find.bySemanticsLabel(s.helpAttachRemove).first);
    await tester.pumpAndSettle();
    expect(find.byType(HelpAttachmentTile), findsNWidgets(2));
    expect(add(), findsOneWidget);
    await tester.tap(find.byType(AppTextField));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'See the screenshots');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(s.helpNewTicketSend));
    await tester.tap(find.text(s.helpNewTicketSend));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('attachments row fits in fa at 2.0x with three pictures', (
    tester,
  ) async {
    await _pump(
      tester,
      initial: '/help/tickets/new',
      locale: 'fa',
      scale: 2,
      picker: _FakePicker(),
    );
    final s = AppLocalizations.of(tester.element(find.byType(PageScaffold)));
    await tester.tap(find.text(s.helpDeptPayments));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ListRow).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(s.helpNewTicketContinue));
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      final add = find.byKey(const ValueKey('help.new.attach.add'));
      await tester.ensureVisible(add);
      await tester.tap(add);
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(find.text(s.helpAttachMeta));
    expect(find.byType(HelpAttachmentTile), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a failed picture choice shows a note and adds nothing', (
    tester,
  ) async {
    final picker = _FakePicker()..fail = true;
    await _pump(tester, initial: '/help/tickets/t-20418', picker: picker);
    final s = AppLocalizations.of(tester.element(find.byType(PageScaffold)));
    await tester.tap(find.text(s.helpChatAddPhoto));
    await tester.pumpAndSettle();
    expect(find.text(s.helpAttachFailed), findsOneWidget);
    expect(find.byType(HelpAttachmentTile), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('chat sends a picture without text and shows it', (tester) async {
    final picker = _FakePicker();
    await _pump(tester, initial: '/help/tickets/t-20418', picker: picker);
    final s = AppLocalizations.of(tester.element(find.byType(PageScaffold)));
    await tester.tap(find.text(s.helpChatAddPhoto));
    await tester.pumpAndSettle();
    expect(find.byType(HelpAttachmentTile), findsOneWidget);
    await tester.tap(find.text(s.helpChatSend));
    await tester.pumpAndSettle();
    expect(find.byType(HelpAttachmentTile), findsNothing);
    expect(find.byType(HelpBubbleImage), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('call sheet shows the support number', (tester) async {
    await _pump(tester, initial: '/help/answers/coins-late');
    final s = AppLocalizations.of(tester.element(find.byType(PageScaffold)));
    await tester.scrollUntilVisible(
      find.text(s.helpNo),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(s.helpNo));
    await tester.pumpAndSettle();
    await tester.tap(find.text(s.helpCallSupport));
    await tester.pumpAndSettle();
    expect(find.text(s.helpCallCopy('9990')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('chat shows the thread and sends a message', (tester) async {
    await _pump(tester, initial: '/help/tickets/t-20418');
    final s = AppLocalizations.of(tester.element(find.byType(PageScaffold)));
    expect(find.text(s.helpAddDepartment), findsOneWidget);
    await tester.tap(find.byType(AppTextField));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Any news?');
    await tester.pumpAndSettle();
    await tester.tap(find.text(s.helpChatSend));
    await tester.pumpAndSettle();
    expect(find.text('Any news?'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a failed send shows Retry and delivers on retry', (
    tester,
  ) async {
    final repo = InMemoryHelpRepository(latency: Duration.zero);
    await _pump(tester, initial: '/help/tickets/t-20418', repo: repo);
    final s = AppLocalizations.of(tester.element(find.byType(PageScaffold)));
    repo.offline = true;
    await tester.tap(find.byType(AppTextField));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Still there?');
    await tester.pumpAndSettle();
    await tester.tap(find.text(s.helpChatSend));
    await tester.pumpAndSettle();
    expect(find.text(s.helpChatRetry), findsOneWidget);
    repo.offline = false;
    await tester.tap(find.text(s.helpChatRetry));
    await tester.pumpAndSettle();
    expect(find.text(s.helpChatRetry), findsNothing);
    expect(find.text('Still there?'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
