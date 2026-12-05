import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/address_location_adapter.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(
    () => messenger.setMockMethodCallHandler(
      SystemAddressCurrentLocation.channel,
      null,
    ),
  );
  test('Location opens no permission channel until explicit locate and coalesces duplicate taps', () async {
    final calls = <MethodCall>[];
    final reply = Completer<Object?>();
    messenger.setMockMethodCallHandler(SystemAddressCurrentLocation.channel, (
      call,
    ) async {
      calls.add(call);
      return reply.future;
    });
    final adapter = SystemAddressCurrentLocation(current: () => true);
    addTearDown(adapter.dispose);
    expect(calls, isEmpty);
    final first = adapter.locate(), second = adapter.locate();
    await Future<void>.delayed(Duration.zero);
    expect(calls, hasLength(1));
    expect(identical(first, second), isTrue);
    final id = (calls.single.arguments as Map)['id'];
    expect(id, matches(RegExp(r'^[a-f0-9]{32}$')));
    reply.complete({'id': id, 'latitude': 35.756, 'longitude': 51.395});
    final point = await first;
    expect(point.latitude, 35.756);
    expect((await second).longitude, 51.395);
  });
  for (final (code, failure) in [
    ('denied', AddressLocationFailure.denied),
    ('services_disabled', AddressLocationFailure.servicesDisabled),
    ('cancelled', AddressLocationFailure.cancelled),
    ('unavailable', AddressLocationFailure.unavailable),
  ]) {
    test('Location maps OS $code and allows a new explicit Retry', () async {
      var count = 0;
      messenger.setMockMethodCallHandler(SystemAddressCurrentLocation.channel, (
        call,
      ) async {
        count++;
        throw PlatformException(code: code);
      });
      final adapter = SystemAddressCurrentLocation(current: () => true);
      addTearDown(adapter.dispose);
      await expectLater(adapter.locate(), throwsA(failure));
      await expectLater(adapter.locate(), throwsA(failure));
      expect(count, 2);
    });
  }
  test(
    'Location cancel targets only the owned request and drops a late point',
    () async {
      final calls = <MethodCall>[];
      final reply = Completer<Object?>();
      messenger.setMockMethodCallHandler(SystemAddressCurrentLocation.channel, (
        call,
      ) async {
        calls.add(call);
        return call.method == 'locate' ? reply.future : null;
      });
      final adapter = SystemAddressCurrentLocation(current: () => true);
      addTearDown(adapter.dispose);
      final point = adapter.locate();
      final rejected = expectLater(
        point,
        throwsA(AddressLocationFailure.cancelled),
      );
      await Future<void>.delayed(Duration.zero);
      final id = (calls.first.arguments as Map)['id'];
      await adapter.cancel();
      await rejected;
      expect(calls.last.method, 'cancel');
      expect((calls.last.arguments as Map)['id'], id);
      reply.complete({'id': id, 'latitude': 35.756, 'longitude': 51.395});
      await Future<void>.delayed(Duration.zero);
    },
  );
  test('Location stale scope, mismatched receipt and invalid coordinate never yield a point', () async {
    var current = true;
    final reply = Completer<Object?>();
    String? id;
    messenger.setMockMethodCallHandler(SystemAddressCurrentLocation.channel, (
      call,
    ) async {
      id = (call.arguments as Map)['id'] as String;
      return reply.future;
    });
    final adapter = SystemAddressCurrentLocation(current: () => current);
    addTearDown(adapter.dispose);
    final result = adapter.locate();
    final rejected = expectLater(
      result,
      throwsA(AddressLocationFailure.cancelled),
    );
    await Future<void>.delayed(Duration.zero);
    current = false;
    reply.complete({'id': id, 'latitude': 35.756, 'longitude': 51.395});
    await rejected;
    current = true;
    messenger.setMockMethodCallHandler(
      SystemAddressCurrentLocation.channel,
      (call) async => {'id': 'wrong', 'latitude': 35.756, 'longitude': 51.395},
    );
    await expectLater(
      adapter.locate(),
      throwsA(AddressLocationFailure.unavailable),
    );
    messenger.setMockMethodCallHandler(
      SystemAddressCurrentLocation.channel,
      (call) async => {
        'id': (call.arguments as Map)['id'],
        'latitude': 91,
        'longitude': 51.395,
      },
    );
    await expectLater(
      adapter.locate(),
      throwsA(AddressLocationFailure.unavailable),
    );
    adapter.dispose();
    await expectLater(
      adapter.locate(),
      throwsA(AddressLocationFailure.cancelled),
    );
  });
}
