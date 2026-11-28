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
        $FunctionalProvider<IoJsonTransport, IoJsonTransport, IoJsonTransport>
    with $Provider<IoJsonTransport> {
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
  $ProviderElement<IoJsonTransport> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  IoJsonTransport create(Ref ref) {
    return jsonHttpTransport(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IoJsonTransport value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IoJsonTransport>(value),
    );
  }
}

String _$jsonHttpTransportHash() => r'9259db525e0d1b9889185a55c6ca600c402ea11f';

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
