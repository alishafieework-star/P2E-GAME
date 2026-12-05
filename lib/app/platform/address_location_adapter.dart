import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';

import '../../features/player_profile/player_profile.dart'
    show AddressCurrentLocation, AddressLocationFailure;
import '../../features/player_profile/player_profile_data.dart'
    show AddressCoordinate;

// PLATFORM(PE-016): one foreground fix; OS permission UI stays native.
final class SystemAddressCurrentLocation implements AddressCurrentLocation {
  SystemAddressCurrentLocation({required this.current});
  static const channel = MethodChannel('ir.mci.mygame.p2e/address_location');
  final bool Function() current;
  _LocationRequest? _pending;
  bool _disposed = false;

  @override
  Future<AddressCoordinate> locate() {
    if (_disposed || !current()) {
      return Future.error(AddressLocationFailure.cancelled);
    }
    final existing = _pending;
    if (existing != null) return existing.result.future;
    final random = Random.secure();
    final id = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final request = _LocationRequest(id);
    _pending = request;
    unawaited(_acquire(request));
    return request.result.future;
  }

  Future<void> _acquire(_LocationRequest request) async {
    try {
      final reply = await channel.invokeMapMethod<String, dynamic>('locate', {
        'id': request.id,
      });
      if (_pending != request) return;
      if (_disposed || !current()) throw AddressLocationFailure.cancelled;
      if (reply == null || reply['id'] != request.id) {
        throw AddressLocationFailure.unavailable;
      }
      final point = AddressCoordinate.fromJson(reply);
      if (point == null) throw AddressLocationFailure.unavailable;
      _pending = null;
      request.result.complete(point);
    } catch (error) {
      if (_pending != request) return;
      _pending = null;
      final failure = _disposed || !current()
          ? AddressLocationFailure.cancelled
          : error is AddressLocationFailure
          ? error
          : error is PlatformException
          ? switch (error.code) {
              'denied' => AddressLocationFailure.denied,
              'services_disabled' => AddressLocationFailure.servicesDisabled,
              'cancelled' => AddressLocationFailure.cancelled,
              _ => AddressLocationFailure.unavailable,
            }
          : AddressLocationFailure.unavailable;
      request.result.completeError(failure);
    }
  }

  @override
  Future<void> cancel() async {
    final request = _pending;
    if (request == null) return;
    _pending = null;
    request.result.completeError(AddressLocationFailure.cancelled);
    try {
      await channel.invokeMethod<void>('cancel', {'id': request.id});
    } catch (_) {
      /* Cancellation remains terminal if the OS channel detached. */
    }
  }

  void dispose() {
    _disposed = true;
    unawaited(cancel());
  }
}

final class _LocationRequest {
  _LocationRequest(this.id);
  final String id;
  final result = Completer<AddressCoordinate>();
}
