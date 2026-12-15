// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transports.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(jsonHttpTransport)
final jsonHttpTransportProvider = JsonHttpTransportProvider._();

final class JsonHttpTransportProvider
    extends
        $FunctionalProvider<
          SessionTransport,
          SessionTransport,
          SessionTransport
        >
    with $Provider<SessionTransport> {
  JsonHttpTransportProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'jsonHttpTransportProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$jsonHttpTransportHash();

  @$internal
  @override
  $ProviderElement<SessionTransport> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SessionTransport create(Ref ref) {
    return jsonHttpTransport(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SessionTransport value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SessionTransport>(value),
    );
  }
}

String _$jsonHttpTransportHash() => r'54ec6a9a94c8d664529b46edb7de68b221a63a85';

@ProviderFor(devOtpTransport)
final devOtpTransportProvider = DevOtpTransportProvider._();

final class DevOtpTransportProvider
    extends
        $FunctionalProvider<
          IoDevOtpTransport,
          IoDevOtpTransport,
          IoDevOtpTransport
        >
    with $Provider<IoDevOtpTransport> {
  DevOtpTransportProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'devOtpTransportProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$devOtpTransportHash();

  @$internal
  @override
  $ProviderElement<IoDevOtpTransport> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  IoDevOtpTransport create(Ref ref) {
    return devOtpTransport(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IoDevOtpTransport value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IoDevOtpTransport>(value),
    );
  }
}

String _$devOtpTransportHash() => r'6723262e461edb6c9d27df8c2b016107fd334487';
