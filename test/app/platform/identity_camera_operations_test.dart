import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/identity_camera_operations.dart';
import 'package:mygame_p2e/shared/platform/identity_camera.dart';

void main() {
  test('retirement waits for late native file ownership and cleanup before allowing credential adoption', () async {
    final gate = Completer<void>();
    final operations = IdentityCameraOperations();
    final file = File(
      'build/settings/phase08-operation-owned-${DateTime.now().microsecondsSinceEpoch}.jpg',
    );
    await file.parent.create(recursive: true);
    addTearDown(() async {
      if (await file.exists()) await file.delete();
    });
    var disposed = false, credentialsAdopted = false;
    final capture = operations.run(() async {
      await gate.future;
      await file.writeAsBytes([255, 216, 255, 217]);
      expect(disposed, isFalse);
      // Models the adapter consuming/deleting its exact late SDK result.
      await file.readAsBytes();
      await file.delete();
    });
    final teardown = () async {
      await operations.retireAndDrain();
      disposed = true;
      expect(await file.exists(), isFalse);
      credentialsAdopted = true;
    }();
    await Future<void>.delayed(Duration.zero);
    expect(disposed, isFalse);
    expect(credentialsAdopted, isFalse);
    await expectLater(
      operations.run(() async {}),
      throwsA(
        isA<IdentityCameraFailure>().having(
          (e) => e.code,
          'code',
          'camera_closed',
        ),
      ),
    );
    gate.complete();
    await capture;
    await teardown;
    expect(disposed, isTrue);
    expect(credentialsAdopted, isTrue);
  });
  test('pending video start settles before stop can discover and dispose recording', () async {
    final operations = IdentityCameraOperations();
    final started = Completer<void>();
    var recording = false, disposed = false;
    final start = operations.run(() async {
      await started.future;
      recording = true;
    });
    final close = () async {
      await operations.retireAndDrain();
      if (recording) recording = false;
      disposed = true;
    }();
    await Future<void>.delayed(Duration.zero);
    expect(disposed, isFalse);
    started.complete();
    await start;
    await close;
    expect(disposed, isTrue);
    expect(recording, isFalse);
  });
  test('concurrent SDK actions reject; an operation error still drains before disposal', () async {
    final operations = IdentityCameraOperations();
    final complete = Completer<void>();
    final first = operations.run(() async {
      await complete.future;
      throw const IdentityCameraFailure('capture_failed');
    });
    final observed = expectLater(first, throwsA(isA<IdentityCameraFailure>()));
    await expectLater(
      operations.run(() async {}),
      throwsA(
        isA<IdentityCameraFailure>().having(
          (e) => e.code,
          'code',
          'camera_busy',
        ),
      ),
    );
    var drained = false;
    final close = operations.retireAndDrain().then((_) => drained = true);
    await Future<void>.delayed(Duration.zero);
    expect(drained, isFalse);
    complete.complete();
    await observed;
    await close;
    expect(drained, isTrue);
  });
}
