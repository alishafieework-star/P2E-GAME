import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/shared/navigation/open_app_link.dart';
import 'package:mygame_p2e/shared/navigation/push_once.dart';

void main() {
  late GoRouter router;
  late BuildContext homeContext;

  Future<void> pump(WidgetTester tester) async {
    router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, _) {
            homeContext = context;
            return const Text('home');
          },
        ),
        GoRoute(path: '/shop', builder: (_, _) => const Text('shop')),
        GoRoute(path: '/notifications', builder: (_, _) => const Text('inbox')),
        GoRoute(
          path: '/shop/history',
          builder: (_, _) => const Text('history'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      WidgetsApp.router(routerConfig: router, color: const Color(0xFF000000)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a tab-root link from the inbox frees the bell again', (
    tester,
  ) async {
    await pump(tester);
    unawaited(pushOnce<void>(homeContext, '/notifications'));
    await tester.pumpAndSettle();
    expect(find.text('inbox'), findsOneWidget);

    openAppLink(router, '/shop');
    await tester.pumpAndSettle();
    expect(find.text('shop'), findsOneWidget);

    router.go('/home');
    await tester.pumpAndSettle();
    unawaited(pushOnce<void>(homeContext, '/notifications'));
    await tester.pumpAndSettle();
    expect(find.text('inbox'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a link to the page already on top is not pushed again', (
    tester,
  ) async {
    await pump(tester);
    unawaited(pushOnce<void>(homeContext, '/notifications'));
    await tester.pumpAndSettle();
    openAppLink(router, '/notifications');
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('other in-app links are pushed, outside paths ignored', (
    tester,
  ) async {
    await pump(tester);
    openAppLink(router, '/shop/history');
    await tester.pumpAndSettle();
    expect(find.text('history'), findsOneWidget);
    openAppLink(router, 'https://example.com');
    openAppLink(router, '//example.com');
    await tester.pumpAndSettle();
    expect(find.text('history'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });
}
