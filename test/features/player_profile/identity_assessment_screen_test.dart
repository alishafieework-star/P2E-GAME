import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/identity_assessment_screen.dart';
import 'package:mygame_p2e/shared/session/session.dart';

import 'identity_form_screens_test.dart' as form;
import 'identity_verification_contract_test.dart' as fixture;

void main() {
  setUp(DevOtpApi.debugReset);

  testWidgets(
    'assessment pauses in background, stops on network error, and follows a later server result',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      tester.view.physicalSize = const Size(402, 874);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final token = fixture.login();
      final server = await fixture.host(token);
      final container = ProviderContainer(
        overrides: [
          identityVerificationGatewayProvider.overrideWithValue(server.gateway),
        ],
      );
      addTearDown(container.dispose);
      container
          .read(sessionScopeProvider.notifier)
          .advance(DevOtpApi.identityForSession(token)!['id']);
      container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedIn);
      final commands = container.read(
        identityVerificationControllerProvider.notifier,
      );
      expect(await commands.start(), isTrue);
      expect(
        await commands.send(IdentityVerificationAction.document, {
          'country': 'IR',
          'document': 'nationalCard',
        }),
        isTrue,
      );
      expect(
        await commands.send(IdentityVerificationAction.continueStep),
        isTrue,
      );
      expect(
        await commands.send(
          IdentityVerificationAction.captureFront,
          fixture.image,
        ),
        isTrue,
      );
      expect(
        await commands.send(IdentityVerificationAction.continueStep),
        isTrue,
      );
      expect(
        await commands.send(
          IdentityVerificationAction.captureBack,
          fixture.image,
        ),
        isTrue,
      );
      expect(
        await commands.send(IdentityVerificationAction.continueStep),
        isTrue,
      );
      for (var index = 0; index < 12; index++) {
        expect(
          await commands.send(IdentityVerificationAction.frame, fixture.image),
          isTrue,
        );
      }
      expect(
        await commands.send(IdentityVerificationAction.faceClip, fixture.clip),
        isTrue,
      );
      expect(
        await commands.send(IdentityVerificationAction.name, {
          'firstName': 'Server',
          'lastName': 'Fixture',
        }),
        isTrue,
      );
      expect(
        await commands.send(IdentityVerificationAction.details, {
          'documentNumber': '1234567890',
          'birthDate': '2000-01-01',
        }),
        isTrue,
      );
      var polls = 0;
      var offline = true;
      server.backend.beforeResponse = (_, uri) async {
        if (!uri.path.endsWith('/identity/status')) return;
        polls++;
        if (offline) throw const SocketException('mock status offline');
      };
      final returned = <IdentityVerificationSnapshot>[];
      await tester.pumpWidget(
        form.host(
          UncontrolledProviderScope(
            container: container,
            child: IdentityAssessmentScreen(
              initial: 'S',
              hasUnread: false,
              onBack: () {},
              onReturn: returned.add,
            ),
          ),
        ),
      );
      expect(find.text('Checking your details'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 500));
      expect(polls, 0);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump(const Duration(seconds: 5));
      expect(polls, 0);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));
      await tester.pumpAndSettle();
      expect(polls, 1);
      expect(find.text('Checking your details'), findsOneWidget);
      expect(find.text("You're verified"), findsNothing);
      await tester.pump(const Duration(seconds: 3));
      expect(polls, 1);
      offline = false;
      await tester.tap(find.text('Try again').last);
      await tester.pumpAndSettle();
      expect(polls, 2);
      expect(find.text('Checking your details'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 750));
      await tester.pumpAndSettle();
      expect(polls, 3);
      expect(find.text("You're verified"), findsOneWidget);
      expect(
        find.text('Thanks, Server. Your identity is confirmed.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Done'));
      expect(returned.single.step, IdentityVerificationStep.verified);
      await tester.pump(const Duration(seconds: 3));
      expect(polls, 3);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
