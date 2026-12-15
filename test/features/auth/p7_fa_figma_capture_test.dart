import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/features/auth/auth.dart';

import '../../support/auth_harness.dart';
import '../../support/persian_auth_home_capture.dart';

// Review captures (en and fa) at the Figma frame size (402×874, Dark, DPR 1) for
// steps the other capture tests do not cover. Opt-in:
// `--dart-define=CAPTURE_PERSIAN_AUTH_HOME=true`; PNGs go to
// build/persian-auth-home/. Not a golden.
void main() {
  for (final (locale, step) in [
    for (final locale in ['en', 'fa'])
      for (final step in [
        AuthStep.avatar,
        AuthStep.notifications,
        AuthStep.allSet,
        AuthStep.welcomeBack,
        AuthStep.username,
        AuthStep.createPassword,
      ])
        (locale, step),
  ]) {
    testWidgets('$locale ${step.name} at the Figma size', (tester) async {
      addTearDown(tester.view.reset);
      await pumpAuth(tester, locale: locale);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AuthEntryScreen)),
      );
      container
          .read(authFlowProvider.notifier)
          .accept(AccountJourney(step, username: 'ardeshir_r'));
      container.read(appRouterProvider).go(authStepPath(step));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull);
      await capturePersianAuthHome(tester, 'step-${step.name}-$locale-402');
    });
  }
}
