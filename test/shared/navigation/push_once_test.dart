import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/shared/navigation/push_once.dart';

void main() {
  testWidgets(
    'a fresh Home can open Account Menu after the old stack is replaced',
    (tester) async {
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, _) => Center(
              child: GestureDetector(
                onTap: () {
                  pushOnce<void>(context, '/account');
                  pushOnce<void>(context, '/account');
                },
                child: const Text('Profile'),
              ),
            ),
          ),
          GoRoute(
            path: '/account',
            builder: (_, _) => const Center(child: Text('Account Menu')),
          ),
          GoRoute(
            path: '/entry',
            builder: (_, _) => const Center(child: Text('Sign in')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Account Menu'), findsOneWidget);

      router.go('/entry');
      await tester.pumpAndSettle();
      expect(find.text('Sign in'), findsOneWidget);
      router.go('/');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Account Menu'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('Profile'), findsOneWidget);
      expect(router.canPop(), isFalse);
    },
  );
}
