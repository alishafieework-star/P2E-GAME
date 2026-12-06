import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/identity_form_controller.dart';
import 'package:mygame_p2e/shared/session/session.dart';

import '../../support/dev_session_http_client.dart';
import 'identity_verification_contract_test.dart' as api;

Future<
  ({
    ProviderContainer container,
    IdentityVerificationController commands,
    IdentityFormController form,
    DevSessionHttpBackend backend,
  })
>
nameStage() async {
  final token = api.login(), host = await api.host(token);
  final c = ProviderContainer(
    overrides: [
      identityVerificationGatewayProvider.overrideWithValue(host.gateway),
    ],
  );
  addTearDown(c.dispose);
  c
      .read(sessionScopeProvider.notifier)
      .advance(DevOtpApi.identityForSession(token)!['id']);
  c.read(sessionControllerProvider.notifier).update(SessionStatus.signedIn);
  final commands = c.read(identityVerificationControllerProvider.notifier);
  expect(await commands.start(), isTrue);
  final form = c.read(identityFormControllerProvider.notifier);
  Future<void> send(
    IdentityVerificationAction action, [
    Map<String, Object?> values = const {},
  ]) async {
    expect(await commands.send(action, values), isTrue);
  }

  await send(IdentityVerificationAction.document, {
    'country': 'IR',
    'document': 'nationalCard',
  });
  await send(IdentityVerificationAction.continueStep);
  await send(IdentityVerificationAction.captureFront, api.image);
  await send(IdentityVerificationAction.continueStep);
  await send(IdentityVerificationAction.captureBack, api.image);
  await send(IdentityVerificationAction.continueStep);
  for (var i = 0; i < 12; i++) {
    await send(IdentityVerificationAction.frame, api.image);
  }
  await send(IdentityVerificationAction.faceClip, api.clip);
  return (container: c, commands: commands, form: form, backend: host.backend);
}

void main() {
  setUp(DevOtpApi.debugReset);
  test(
    'server scan seeds separate names; dirty corrections survive refresh',
    () async {
      final h = await nameStage();
      expect(
        h.container.read(identityFormControllerProvider).firstName,
        'Ardeshir',
      );
      expect(
        h.container.read(identityFormControllerProvider).lastName,
        'Rashidi',
      );
      h.form.names('Corrected', 'Person');
      expect(await h.commands.refresh(), isTrue);
      expect(
        h.container.read(identityFormControllerProvider).firstName,
        'Corrected',
      );
      expect(await h.form.submitNames(), isTrue);
      final snapshot = h.container
          .read(identityVerificationControllerProvider)
          .snapshot!;
      expect(snapshot.firstName, 'Corrected');
      expect(snapshot.lastName, 'Person');
      expect(snapshot.step, IdentityVerificationStep.details);
      h.form.number('۰۰۱۲۳۴۵۶۷۸');
      expect(h.form.birth(DateTime.utc(1800)), isFalse);
      expect(h.form.birth(DateTime.utc(1995, 9, 12)), isTrue);
      expect(await h.form.submitDetails(), isTrue);
      final accepted = h.container
          .read(identityVerificationControllerProvider)
          .snapshot!;
      expect(accepted.step, IdentityVerificationStep.checking);
      expect(accepted.documentNumber, '0012345678');
      expect(accepted.birthDate, DateTime.utc(1995, 9, 12));
    },
  );
  test(
    'missing scan requires manual fields; combined name never substitutes',
    () async {
      DevIdentityVerificationApi.debugScan['+989120001111'] = {};
      final h = await nameStage();
      expect(
        h.container.read(identityFormControllerProvider).firstName,
        isEmpty,
      );
      expect(await h.form.submitNames(), isFalse);
      expect(
        h.container.read(identityFormControllerProvider).error,
        'invalid_name',
      );
      h.form.names('A\nB', 'Person');
      expect(await h.form.submitNames(), isFalse);
      expect(
        await h.commands.send(IdentityVerificationAction.name, {
          'name': 'Combined Person',
        }),
        isFalse,
      );
      expect(
        h.container.read(identityVerificationControllerProvider).snapshot!.step,
        IdentityVerificationStep.name,
      );
      h.form.names('  Corrected  ', '  Person  ');
      expect(await h.form.submitNames(), isTrue);
      expect(
        h.container
            .read(identityVerificationControllerProvider)
            .snapshot!
            .firstName,
        'Corrected',
      );
    },
  );
  test(
    'lost name ACK locks editing and retries identical accepted correction',
    () async {
      final h = await nameStage();
      h.form.names('Corrected', 'Person');
      var lost = false;
      h.backend.afterResponse = (uri, response) async {
        if (uri.path.endsWith('/identity/command') && !lost) {
          lost = true;
          throw const SocketException('Controlled lost name ACK');
        }
      };
      expect(await h.form.submitNames(), isFalse);
      expect(
        h.container
            .read(identityVerificationControllerProvider)
            .operationUncertain,
        isTrue,
      );
      h.form.names('Replacement', 'Forbidden');
      expect(
        h.container.read(identityFormControllerProvider).firstName,
        'Corrected',
      );
      expect(await h.form.submitNames(), isTrue);
      expect(
        h.container
            .read(identityVerificationControllerProvider)
            .snapshot!
            .firstName,
        'Corrected',
      );
    },
  );
  test('late name ACK cannot repopulate a changed account', () async {
    final h = await nameStage();
    final arrived = Completer<void>(), release = Completer<void>();
    h.backend.beforeResponse = (request, uri) async {
      if (uri.path.endsWith('/identity/command')) {
        arrived.complete();
        await release.future;
      }
    };
    h.form.names('Private', 'Correction');
    final pending = h.form.submitNames();
    await arrived.future;
    h.container.read(sessionScopeProvider.notifier).advance('another_actor');
    release.complete();
    expect(await pending, isFalse);
    expect(h.container.read(identityFormControllerProvider).firstName, isEmpty);
    expect(h.container.read(identityFormControllerProvider).birthDate, isNull);
  });
}
